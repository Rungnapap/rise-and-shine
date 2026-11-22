// Copies the printable binder's own pictures (drawn for LEM's Rise & Shine Morning Binder)
// into the app as plain SVG files, with the binder's colours written into each shape, so
// flutter_svg can show them without CSS.
//
//   node tool/export_binder_pics.js "C:\Live Product\App\morning-binder"
//
// Writes assets/pics/<name>.svg (pictures) and assets/pics/animal-<name>.svg (animal friends).
"use strict";
const fs = require("fs");
const path = require("path");

const binder = process.argv[2] || "C:\\Live Product\\App\\morning-binder";
const icons = require(path.join(binder, "src", "icons.js"));
const out = path.join(__dirname, "..", "assets", "pics");
fs.mkdirSync(out, { recursive: true });

// Colours from the binder's styles.css (colour edition).
const INK = "#3b3330";
const FILL = {
  y: "#f5d47e", o: "#f0a86c", r: "#e0857a", b: "#8fbcdb", n: "#5f7d9c", g: "#9dc28a", p: "#b49cd0",
  pk: "#f2afa8", k: "#f3d2b2", br: "#b98a66", gr: "#d6d2cd", w: "#ffffff", cr: "#fbeccf",
};
// What each class sets, as SVG attributes.
function attrsFor(cls) {
  const a = {};
  for (const c of cls.split(/\s+/).filter(Boolean)) {
    if (FILL[c]) a.fill = FILL[c];
    else if (c === "ink") Object.assign(a, { fill: INK, stroke: "none" });
    else if (c === "wd") Object.assign(a, { fill: "#ffffff", stroke: "none" });
    else if (c === "ck") Object.assign(a, { fill: "#f48fb1", stroke: "none" });
    else if (c === "rs") a.stroke = FILL.r;
    else if (c === "tx") Object.assign(a, { fill: INK, stroke: "none", "font-family": "Playpen Sans", "font-weight": "800" });
    else if (c === "wt") a.fill = "#ffffff";
    else if (c === "shd") a.fill = "none";
    else throw new Error("Unknown class " + c);
  }
  return a;
}

function inline(svg) {
  // Drop the class and aria parts of the outer <svg>; draw everything with the binder's outline.
  const inner = svg.replace(/^<svg[^>]*>/, "").replace(/<\/svg>$/, "");
  const body = inner.replace(/<(\w+)([^>]*?) class="([^"]*)"([^>]*?)(\/?)>/g, (m, tag, a, cls, b, close) => {
    const rest = a + b;
    const extra = Object.entries(attrsFor(cls))
      .filter(([k]) => !new RegExp(`\\s${k}=`).test(rest))
      .map(([k, v]) => ` ${k}="${v}"`)
      .join("");
    return `<${tag}${rest}${extra}${close}>`;
  });
  return (
    `<svg xmlns="http://www.w3.org/2000/svg" viewBox="-3 -3 70 70">` +
    `<g fill="none" stroke="${INK}" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round">` +
    body +
    `</g></svg>\n`
  );
}

let n = 0;
for (const name of icons.names) {
  fs.writeFileSync(path.join(out, `${name}.svg`), inline(icons.icon(name)));
  n++;
}
for (const name of icons.animals) {
  fs.writeFileSync(path.join(out, `animal-${name}.svg`), inline(icons.icon(name)));
  n++;
}
console.log(`Wrote ${n} pictures to ${out}`);
