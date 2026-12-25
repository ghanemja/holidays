// Every Day a Door, the wish page. By Janelle Ghanem (janelle.builds, github.com/ghanemja). MIT License.
// From the widget (?send=1) it sends a wish. From a friend's message it is a door to open.
const WIDGET = "https://claude.ai/artifact/HBbMjRHeeCLY4gcPaUowuL";   // the widget itself. It must be shared for others to open it.
const COUPON = null;   // a real offer goes here: { text: "Here's 10% off at SHOP from Janelle, code CODE." }
const LOOKS = ["sculpted", "engraved", "embroidered", "watercolor"];
const { n, name, colors } = window.DAY, $ = id => document.getElementById(id), stage = $("stage");
const q = new URLSearchParams(location.search), look = LOOKS[q.get("look")] ? +q.get("look") : 0, sending = q.has("send");
const art = `../../${LOOKS[look]}/${String(n).padStart(2, "0")}/`, happy = window.DAY.greet ?? `Happy ${name}!`;
document.documentElement.style.setProperty("--wall", colors[look][0]);
document.documentElement.style.setProperty("--ink", colors[look][1]);

const put = (el, x, y, w, h) => Object.assign(el.style, { left: x + "px", top: y + "px", width: w + "px", height: h + "px" });
function fit() {
  const W = innerWidth, H = innerHeight, wide = W > H * 1.1, [w, h] = wide ? [742, 358] : [342, 554], [cx, sill, u] = wide ? [232, 304, 208] : [199, 300, 190];   // the same places as in the widget
  stage.classList.toggle("wide", wide);
  stage.style.setProperty("--k", Math.min((W - 16) / w, (H - (wide ? 84 : 100)) / h, 2.4));
  const src = art + (wide ? "frame-wide.jpg" : "frame-tall.jpg");
  if (!$("frame").src.endsWith(src.slice(6))) $("frame").src = src;
  for (const id of ["open", "closed", "thing"]) put($(id), cx - u, sill - 1.4 * u, 1.72 * u, 1.6 * u);
  put($("leaf"), cx - .38 * u, sill - 1.165 * u, .76 * u, 1.165 * u);
  if ($("head")) put($("head"), cx - .31 * u, sill - .92 * u, .72 * u, .72 * u);
  put($("door"), cx - .4 * u, sill - 1.165 * u, .8 * u, 1.165 * u);
  if (wide) put($("words"), 384, 94, 308, 180); else put($("words"), 40, 346, 262, 170);
}
for (const id of ["open", "closed", "leaf", "thing"]) $(id).src = art + id + ".png";
if (n === 7) $("head").src = art + "head.png"; else $("head").remove();

function show() {
  const opened = stage.classList.contains("opened");
  $("title").textContent = sending ? window.DAY.ask ?? `Wish someone a happy ${name}` : opened ? happy : "Someone sent you a door";
  $("main").textContent = sending ? "Send it" : opened ? "Get the widget" : "Open it";
  $("more").textContent = sending ? "" : "Send it to someone";
  $("more").hidden = sending || !opened;
  $("door").setAttribute("aria-label", opened ? name : "Open the door");
}
const open = () => { stage.classList.add("opened"); show(); };
async function send() {
  const url = new URL(location.pathname + "?look=" + look, location.origin).href;
  const text = [`${happy} I left you a little surprise behind this door.`, COUPON?.text, "You can get the widget there too, for a new door every day."].filter(Boolean).join(" ");
  if (navigator.share) { try { await navigator.share({ text, url }); } catch (e) { if (e.name !== "AbortError") location.href = "sms:?&body=" + encodeURIComponent(text + " " + url); } return; }
  try { await navigator.clipboard.writeText(text + " " + url); $(sending ? "main" : "more").textContent = "Copied, now paste it"; } catch { location.href = "sms:?&body=" + encodeURIComponent(text + " " + url); }
}
$("door").onclick = open;
$("main").onclick = () => sending ? send() : stage.classList.contains("opened") ? (location.href = WIDGET) : open();
$("more").onclick = send;
addEventListener("resize", fit);
fit(); if (sending) stage.classList.add("opened"); show(); stage.classList.add("ready");
