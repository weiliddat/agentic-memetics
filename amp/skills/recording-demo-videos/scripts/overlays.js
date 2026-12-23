// Prints the JavaScript for one demo overlay, ready for `agent-browser eval`.
// usage: node overlays.js <titlecard|storycard> args...
//   titlecard EYEBROW TITLE SUBTITLE
//   storycard TITLE SUBTITLE "step 1|step 2|..." Z_INDEX
// Values are embedded with JSON.stringify, so any text is safe. Styling lives in one injected
// <style id="demo-style"> block; change the look by editing CSS below, starting with the variables.
const [kind, ...args] = process.argv.slice(2)
const a = args.map((value) => JSON.stringify(value))

// The title card is an opaque gradient. The story card is dark tinted glass: a translucent fill over a light
// backdrop blur limited to the card's own area, which stays cheap in headless Chromium. Dark and serif set
// it apart from typical light, sans-serif app UI, so viewers do not mistake it for part of the product.
// Newsreader is installed by demo_open; Georgia and DejaVu Serif are fallbacks.
const css = `
.demo-ov { --demo-accent: #818cf8; --demo-ink: #f8fafc; --demo-muted: #cbd5e1; --demo-faint: #94a3b8; --demo-done: #34d399;
  --demo-serif: Newsreader, Georgia, 'DejaVu Serif', serif; --demo-sans: Inter, system-ui, -apple-system, sans-serif;
  font-family: var(--demo-sans); pointer-events: none; box-sizing: border-box; -webkit-font-smoothing: antialiased; }
.demo-ov * { box-sizing: border-box; }

#demo-title { position: fixed; inset: 0; z-index: 2147483647; display: flex; flex-direction: column; align-items: center;
  justify-content: center; padding: 0 120px; text-align: center; color: #fff; background: linear-gradient(135deg, #1e1b4b, #4338ca); }
#demo-title .demo-eyebrow { font-size: 15px; letter-spacing: .14em; text-transform: uppercase; opacity: .7; margin-bottom: 18px; }
#demo-title .demo-eyebrow:empty { display: none; }
#demo-title .demo-title { font-family: var(--demo-serif); font-size: 54px; font-weight: 500; line-height: 1.15; letter-spacing: -.01em; margin-bottom: 18px; }
#demo-title .demo-sub { font-family: var(--demo-serif); font-size: 23px; line-height: 1.5; opacity: .85; max-width: 900px; }

#demo-card { position: fixed; right: 16px; top: 96px; width: 340px; padding: 18px 18px 14px; border-radius: 20px; color: var(--demo-ink);
  font-family: var(--demo-serif);
  background: linear-gradient(155deg, rgba(15,23,42,.88), rgba(30,27,75,.80));
  backdrop-filter: blur(14px) saturate(170%); -webkit-backdrop-filter: blur(14px) saturate(170%);
  border: 1px solid rgba(255,255,255,.14);
  box-shadow: inset 0 1px 0 rgba(255,255,255,.10), 0 18px 40px -12px rgba(2,6,23,.55); }
#demo-card .demo-title { font-size: 23px; font-weight: 500; line-height: 1.25; letter-spacing: -.005em; margin: 0 4px 4px; }
#demo-card .demo-sub { font-size: 15.5px; line-height: 1.4; color: var(--demo-muted); margin: 0 4px 12px; }
/* Alignment is optical: text-box trims each text to its cap top and baseline, so padding and centring act on the
   visible letters rather than on font metrics (Newsreader's letters ride high in their line box). The mark is one
   cap tall and centres the circle on it, so the circle lines up with the first line when a step wraps. Mostly
   lowercase text reads lower than its cap middle, so the mark moves down to halfway between cap and x-height. */
#demo-card .demo-step { display: flex; gap: 10px; align-items: flex-start; padding: 13px 8px; border-radius: 12px; margin-top: 2px;
  font-size: 15.5px; line-height: 21px; color: var(--demo-faint); border: 1px solid transparent; transition: all .3s ease; }
#demo-card .demo-text { text-box: trim-both cap alphabetic; }
#demo-card .demo-mark { flex: none; width: 22px; height: 1cap; translate: 0 calc((1cap - 1ex) / 4); display: flex; align-items: center; justify-content: center; }
#demo-card .demo-num { flex: none; width: 22px; height: 22px; border-radius: 50%; display: flex; align-items: center; justify-content: center;
  font-family: var(--demo-sans); font-variant-numeric: lining-nums tabular-nums; font-size: 11px; font-weight: 650; line-height: 1;
  text-box: trim-both cap alphabetic; color: var(--demo-faint); background: rgba(148,163,184,.18); transition: all .3s ease; }
#demo-card .demo-step[data-state=active] { color: var(--demo-ink); font-weight: 500; background: rgba(255,255,255,.09);
  border-color: rgba(129,140,248,.40); }
#demo-card .demo-step[data-state=active] .demo-num { color: #fff; background: #6366f1; box-shadow: 0 0 0 4px rgba(129,140,248,.18); }
#demo-card .demo-step[data-state=done] { color: var(--demo-muted); }
#demo-card .demo-step[data-state=done] .demo-num { color: var(--demo-done); background: rgba(52,211,153,.16); }
`

const prelude = `
if (!document.getElementById('demo-style')) { const st = document.createElement('style'); st.id = 'demo-style'; st.textContent = ${JSON.stringify(css)}; document.head.append(st); }
const el = (tag, cls, text) => { const e = document.createElement(tag); e.className = cls; if (text !== undefined) e.textContent = text; return e; };`

const titlecard = `(() => {${prelude}
document.getElementById('demo-title')?.remove();
const d = el('div', 'demo-ov'); d.id = 'demo-title';
d.append(el('div', 'demo-eyebrow', ${a[0]}), el('div', 'demo-title', ${a[1]}), el('div', 'demo-sub', ${a[2]})); document.body.append(d); return 'ok'; })()`

const storycard = `(() => {${prelude}
document.getElementById('demo-card')?.remove();
const c = el('div', 'demo-ov'); c.id = 'demo-card'; c.style.zIndex = ${a[3]};
c.append(el('div', 'demo-title', ${a[0]}), el('div', 'demo-sub', ${a[1]}));
${a[2]}.split('|').forEach((text) => { const r = el('div', 'demo-step'); const m = el('span', 'demo-mark'); m.append(el('span', 'demo-num')); r.append(m, el('span', 'demo-text', text)); c.append(r); });
document.body.append(c);
window.__demoStep = (k) => document.querySelectorAll('#demo-card .demo-step').forEach((r, i) => {
  r.dataset.state = i === k - 1 ? 'active' : i < k - 1 ? 'done' : 'pending';
  r.querySelector('.demo-num').textContent = i < k - 1 ? '\\u2713' : String(i + 1); });
window.__demoStep(0); return 'ok'; })()`

const templates = { titlecard, storycard }
if (!templates[kind]) {
	console.error('usage: node overlays.js <titlecard|storycard> args...')
	process.exit(2)
}
console.log(templates[kind])
