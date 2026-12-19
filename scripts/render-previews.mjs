#!/usr/bin/env node
import { execFileSync } from "node:child_process";
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { join } from "node:path";

// Renders every entry of examples/previews.typ to assets/<name>.svg.
// Examples import the package by its @preview name, so make sure the package
// is reachable from Typst's package cache (or TYPST_PACKAGE_PATH).
const root = fileURLToPath(new URL("../", import.meta.url));
const source = join(root, "examples/previews.typ");
const assets = join(root, "assets");
const typst = (args) => execFileSync("typst", args, { cwd: root, encoding: "utf8" });
const names = JSON.parse(typst([
  "eval", "query(<previews>).first().value", "--in", source, "--root", root,
]));

// Neutral inks used by the previews become `currentColor`, with an opacity
// that matches how they look on white. Accent colors and shaded fills are left
// untouched. Because the diagrams render unshaded regions and the frame as
// `none`, everything that remains follows the CSS `color` of the SVG.
const inks = [
  ["#000000", 1], // default ink: strokes, labels, marks, default shading
  ["#505050", 0.68], // default validity verdict, luma(80)
  ["#282828", 0.85], // custom ring stroke in the styles preview, luma(40)
  ["#464646", 0.72], // hatch lines in the styles preview, luma(70)
];
const themed = (svg) => {
  let out = svg;
  for (const [hex, opacity] of inks) {
    for (const prop of ["fill", "stroke"]) {
      const replacement = opacity === 1
        ? `${prop}="currentColor"`
        : `${prop}="currentColor" ${prop}-opacity="${opacity}"`;
      out = out.replaceAll(`${prop}="${hex}"`, replacement);
    }
  }
  return out;
};

// Standalone SVG documents (`<img>`, direct visits) pick a color from
// prefers-color-scheme. Inline SVGs never match `svg:root`, so they inherit
// the page's `color` and follow a manual theme switch. An `<img>` can force a
// scheme from the outside with CSS `color-scheme: light` / `dark`.
const style = `<style>
  svg:root { color: #000000; }
  @media (prefers-color-scheme: dark) {
    svg:root { color: #f0f6fc; }
  }
</style>`;

mkdirSync(assets, { recursive: true });
for (const name of names) {
  const output = join(assets, `${name}.svg`);
  typst(["compile", "--root", root, "--input", `preview=${name}`, source, output]);
  const svg = themed(readFileSync(output, "utf8"))
    .replace(/(<svg\b[^>]*>)/, `$1${style}`);
  writeFileSync(output, svg);
  console.log(`Rendered assets/${name}.svg`);
}
