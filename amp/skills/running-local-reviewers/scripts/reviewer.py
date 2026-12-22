"""Run one local Amp review turn. Read the brief from stdin and print the URL and report."""

import argparse
import json
import subprocess
import sys
import tempfile
from contextlib import contextmanager
from pathlib import Path


def parse_args():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    start = commands.add_parser("start", help="Start a private reviewer")
    start.add_argument("--keep-visible", action="store_true", help="Leave the reviewer in the sidebar")
    start.add_argument("--title", required=True)
    start.add_argument("--model", help="Amp provider/model ID")
    start.add_argument("--effort", help="Reasoning effort supported by the model")
    resume = commands.add_parser("continue", help="Resume an idle reviewer in this checkout")
    resume.add_argument("thread_id", help="Exact T-… ID from the original review")
    args = parser.parse_args()
    if args.command == "continue" and not args.thread_id.startswith("T-"):
        parser.error("Supply the original T-… thread ID, not a URL or alias.")
    if sys.stdin.isatty():
        parser.error("Pipe a brief to stdin or redirect it with < brief.md.")
    return args


@contextmanager
def restore_for_follow_up(thread_id):
    matches = subprocess.check_output(
        ["amp", "threads", "search", f"id:{thread_id} archived:true", "--json"]
    )
    if not any(thread["id"] == thread_id for thread in json.loads(matches)):
        yield
        return

    archive = ["amp", "threads", "archive", thread_id]
    subprocess.run([*archive, "--unarchive"], check=True, stdout=sys.stderr)
    try:
        yield
    finally:
        subprocess.run(archive, check=True, stdout=sys.stderr)


def run_turn(command, prompt, expected_id):
    with subprocess.Popen(command, stdin=prompt, stdout=subprocess.PIPE, text=True) as process:
        session_id = None
        last = None
        for line in process.stdout:
            if not line.strip():
                continue
            event = json.loads(line)
            if not isinstance(event, dict):
                raise ValueError("Unexpected Amp event. Check the thread before retrying.")
            if last is None:
                session_id = event.get("session_id")
                if event.get("type") != "system" or event.get("subtype") != "init" or not session_id:
                    raise ValueError("Missing Amp thread ID. Check the thread list before retrying.")
                print(f"https://ampcode.com/threads/{session_id}", flush=True)
                if expected_id and session_id != expected_id:
                    raise ValueError("Amp resumed a different thread. Check both threads.")
            last = event

    if process.returncode:
        raise SystemExit(f"Amp exited with status {process.returncode}. Check stderr and the thread.")
    if not last or not (
        last.get("type") == "result"
        and last.get("session_id") == session_id
        and last.get("subtype") == "success"
        and last.get("is_error") is False
        and isinstance(last.get("result"), str)
        and last["result"].strip()
    ):
        raise SystemExit("No successful report for this thread. Inspect it for partial findings.")
    print(last["result"])


def main():
    args = parse_args()
    brief = sys.stdin.read().strip()
    if not brief:
        raise SystemExit("The review brief is empty. Supply a question or review assignment.")

    if args.command == "start":
        command = [
            "amp",
            "-x",
            "--executor",
            "local",
            "--visibility",
            "private",
            "--title",
            args.title,
        ]
        if args.keep_visible:
            command.append("--no-archive-after-execute")
        if args.model:
            command.extend(["--model", args.model])
        if args.effort:
            command.extend(["--effort", args.effort])
    else:
        command = ["amp", "threads", "continue", args.thread_id, "-x"]
    command.append("--stream-json")

    root = Path.cwd()
    backup = root / ".amp/in/orb-backup"
    backup.mkdir(parents=True, exist_ok=True)
    scratch = Path(tempfile.mkdtemp(prefix="review-", dir=backup))
    with tempfile.TemporaryFile(mode="w+", encoding="utf-8", dir=scratch) as prompt:
        if args.command == "start":
            instructions = Path(__file__).resolve().parents[1] / "reviewer-instructions.md"
            print(instructions.read_text(encoding="utf-8"), file=prompt)
        print(
            f"Checkout: {root}\nScratch directory: {scratch}\nBrowser session: {scratch.name}\n",
            file=prompt,
        )
        print(brief, file=prompt)
        prompt.seek(0)
        if args.command == "start":
            run_turn(command, prompt, None)
        else:
            with restore_for_follow_up(args.thread_id):
                run_turn(command, prompt, args.thread_id)


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        raise SystemExit(f"Review failed: {error}") from error
