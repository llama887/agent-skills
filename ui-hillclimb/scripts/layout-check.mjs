#!/usr/bin/env node
// Load a URL in headless Chrome at given viewports and report layout problems:
// page-level horizontal overflow, elements extending past the viewport, and
// console errors or uncaught exceptions.
// Usage: node layout-check.mjs URL WIDTHxHEIGHT[@SCALE] [...]
// Exit code 1 when any viewport has a problem.
// ACTION='js' runs page JavaScript (async allowed; a returned value is printed) after load and before the probe,
// to check interactive states such as an open drawer or expanded row.
import { spawn } from "node:child_process";
import { mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import path from "node:path";

const [url, ...specs] = process.argv.slice(2);
if (!url || !specs.length) {
  console.error("usage: layout-check.mjs URL WIDTHxHEIGHT[@SCALE] [...]");
  process.exit(2);
}
const CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome";
const WAIT_MS = Number(process.env.WAIT_MS || 6000);
const profile = mkdtempSync(path.join(tmpdir(), "ui-layout-"));
const port = 9300 + Math.floor(Math.random() * 500);
const chrome = spawn(CHROME, ["--headless=new", `--remote-debugging-port=${port}`, `--user-data-dir=${profile}`, "--no-first-run", "--disable-gpu", "about:blank"], { stdio: "ignore" });
const cleanup = () => { try { chrome.kill(); } catch {} try { rmSync(profile, { recursive: true, force: true }); } catch {} };
process.on("exit", cleanup);

async function wsUrl() {
  for (let i = 0; i < 50; i++) {
    try {
      const r = await fetch(`http://127.0.0.1:${port}/json/list`);
      const page = (await r.json()).find((t) => t.type === "page");
      if (page) return page.webSocketDebuggerUrl;
    } catch {}
    await new Promise((r) => setTimeout(r, 200));
  }
  throw new Error("Chrome DevTools endpoint did not come up");
}

const ws = new WebSocket(await wsUrl());
await new Promise((r) => ws.addEventListener("open", r, { once: true }));
let seq = 0;
const pending = new Map();
const events = [];
ws.addEventListener("message", (m) => {
  const msg = JSON.parse(m.data);
  if (msg.id && pending.has(msg.id)) { pending.get(msg.id)(msg); pending.delete(msg.id); }
  else if (msg.method) events.push(msg);
});
const send = (method, params = {}) => new Promise((res) => { const id = ++seq; pending.set(id, res); ws.send(JSON.stringify({ id, method, params })); });

const probe = `(() => {
  const vw = document.documentElement.clientWidth;
  const out = { vw, scrollWidth: document.documentElement.scrollWidth, offenders: [], clipped: 0 };
  for (const el of document.body.querySelectorAll("*")) {
    const r = el.getBoundingClientRect();
    if (!r.width || !r.height) continue;
    const own = getComputedStyle(el);
    if (own.visibility === "hidden") continue;
    let p = el.parentElement, contained = own.position === "fixed";
    while (!contained && p && p !== document.body) {
      const s = getComputedStyle(p);
      if (/(auto|scroll|hidden|clip)/.test(s.overflowX) || s.position === "fixed") contained = true;
      p = p.parentElement;
    }
    if (r.right > vw + 1 && !contained) {
      const name = el.tagName.toLowerCase() + (el.id ? "#" + el.id : "") + (el.className && typeof el.className === "string" ? "." + el.className.trim().split(/\\s+/).join(".") : "");
      out.offenders.push({ el: name, right: Math.round(r.right), text: (el.textContent || "").trim().slice(0, 50) });
    }
    if (el.scrollWidth > el.clientWidth + 1 && /(hidden|clip)/.test(getComputedStyle(el).overflowX) && !/ellipsis/.test(getComputedStyle(el).textOverflow)) out.clipped++;
  }
  out.offenders = out.offenders.slice(0, 15);
  return JSON.stringify(out);
})()`;

await send("Runtime.enable");
await send("Log.enable");
await send("Page.enable");
let failed = false;
for (const spec of specs) {
  const m = spec.match(/^(\d+)x(\d+)(?:@(\d+(?:\.\d+)?))?$/);
  if (!m) { console.error(`bad viewport ${spec}`); process.exit(2); }
  const [w, h, s] = [Number(m[1]), Number(m[2]), Number(m[3] || 1)];
  events.length = 0;
  await send("Emulation.setDeviceMetricsOverride", { width: w, height: h, deviceScaleFactor: s, mobile: false });
  await send("Page.navigate", { url });
  await new Promise((r) => setTimeout(r, WAIT_MS));
  if (process.env.ACTION) {
    const a = await send("Runtime.evaluate", { expression: `(async () => { ${process.env.ACTION} })()`, awaitPromise: true, returnByValue: true });
    if (a.result.exceptionDetails) console.log(`     action error: ${a.result.exceptionDetails.exception?.description || a.result.exceptionDetails.text}`);
    else if (a.result.result.value !== undefined) console.log(`     action: ${JSON.stringify(a.result.result.value)}`);
    await new Promise((r) => setTimeout(r, Number(process.env.ACTION_WAIT_MS || 1500)));
  }
  const res = await send("Runtime.evaluate", { expression: probe, returnByValue: true });
  const report = JSON.parse(res.result.result.value);
  const errors = events.filter((e) => e.method === "Runtime.exceptionThrown" || (e.method === "Runtime.consoleAPICalled" && e.params.type === "error") || (e.method === "Log.entryAdded" && e.params.entry.level === "error"))
    .map((e) => e.params.exceptionDetails?.exception?.description || e.params.exceptionDetails?.text || e.params.entry?.text || JSON.stringify(e.params.args?.map((a) => a.value ?? a.description)));
  const ok = report.scrollWidth <= report.vw + 1 && !report.offenders.length && !errors.length;
  if (!ok) failed = true;
  console.log(`${ok ? "OK  " : "FAIL"} ${spec}: viewport ${report.vw}px, document ${report.scrollWidth}px, ${report.offenders.length} overflowing element(s), ${errors.length} console error(s)`);
  for (const o of report.offenders) console.log(`     overflow: ${o.el} right=${o.right} "${o.text}"`);
  for (const e of errors) console.log(`     error: ${String(e).slice(0, 300)}`);
}
ws.close();
cleanup();
process.exit(failed ? 1 : 0);
