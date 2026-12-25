// Rendering and API smoke tests for `proposition`, `syllogism`, and CeTZ draw helpers.

#import "@preview/cetz:0.5.3"
#import "/src/lib.typ": draw-proposition, draw-syllogism, forms, proposition, syllogism

#set text(font: ("Libertinus Serif", "Noto Naskh Arabic", "Noto Serif CJK SC"))

// Equation numbering should not leak into syllogism formulas.
#set math.equation(numbering: "(1)")

// Dictionary return shapes
#{
  let p = proposition("MAP")
  assert.eq(p.keys().sorted(), ("diagram", "formula"))

  let s = syllogism("MAP", "SIM", "SIP")
  assert.eq(s.keys().sorted(), ("diagram", "formula", "valid"))
  assert.eq(s.valid, true)
}

// Propositions (A, E, I, O)
#for code in ("MAP", "MEP", "MIP", "MOP") {
  let (diagram, formula) = proposition(code, length: 0.7cm)
  [#formula #diagram]
}

// Syllogism with labels, stars, and normalized lang tag
#let zh-res = syllogism(
  "MEP",
  "SIM",
  "SOP",
  labels: (M: [哺乳动物], P: [昆虫], S: [海洋生物]),
  lang: "zh-Hans-CN",
  stars: true,
  length: 0.7cm,
)
#assert.eq(zh-res.valid, true)
#zh-res.formula
#zh-res.diagram

// Test all built-in locales + region tags
#for l in (
  "ar",
  "ca",
  "cs",
  "da",
  "de",
  "en",
  "es",
  "et",
  "fi",
  "fr",
  "it",
  "ja",
  "ko",
  "pt",
  "ru",
  "zh",
  "zh-TW",
  "zh-Hant",
  "zh-Hans-CN",
) {
  let r = proposition("MEP", lang: l, length: 0.5cm)
  [#r.formula ]
}

// RTL syllogism formula (Arabic)
#syllogism(..forms.barbara, lang: "ar", length: 0.6cm).formula

// Custom locale dictionary
#let custom-locale = (
  A: (s, p) => [Every #s is #p],
  E: (s, p) => [No #s is #p],
  I: (s, p) => [At least one #s is #p],
  O: (s, p) => [At least one #s is not #p],
)
#let custom-res = syllogism("MAP", "SAM", "SAP", lang: custom-locale, length: 0.7cm)
#assert.eq(custom-res.valid, true)
#custom-res.formula

// Frame options: hidden (`none` / `false`), custom stroke, and partial `*-fill`
#proposition("MAP", frame: none, length: 0.6cm).diagram
#syllogism("MAP", "SIM", "SIP", frame: false, length: 0.6cm).diagram
#syllogism("MAP", "SIM", "SIP", frame: (paint: gray, dash: "dashed"), length: 0.6cm).diagram
#box(fill: luma(230), inset: 6pt, syllogism("MAP", "SIM", "SIP", venn-style: (not-abc-fill: rgb("#ddeeff")), length: 0.6cm).diagram)

// Dark-mode adaptation: stroke and `shade: auto` follow `text.fill`
#box(fill: rgb("#1e1e2e"), inset: 8pt, {
  set text(fill: rgb("#cdd6f4"))
  let res = syllogism(..forms.darii, length: 0.6cm)
  stack(dir: ltr, spacing: 1em, res.formula, res.diagram)
})

// CeTZ draw-level primitives with forwarded anchors
#cetz.canvas(length: 0.6cm, {
  import cetz.draw: content, line, translate
  draw-proposition("MAP", name: "p")
  line((0, 2.4), "p.a", stroke: red)
  translate((6.5, 0))
  draw-syllogism(..forms.darii, name: "s", shade: luma(180))
  line((2.5, 2.5), "s.abc", stroke: blue)
  content((2.5, 2.8), anchor: "south", [witness])
})

// Circle `layout` (`top` and custom dictionary) and `existential-import`
#syllogism(..forms.darii, layout: top, length: 0.6cm).diagram
#syllogism("HAD", "FED", "HEF", layout: (top: "H", left: "D", right: "F"), length: 0.6cm).diagram
#syllogism(..forms.darapti, existential-import: true, length: 0.6cm).diagram
#cetz.canvas(length: 0.6cm, {
  import cetz.draw: line
  draw-syllogism(..forms.darii, name: "s", layout: top)
  line((0, 0), "s.abc", stroke: blue)
})

// Steps -1..3 and tiling shade
#let hatch = tiling(size: (6pt, 6pt))[
  #place(line(start: (0%, 100%), end: (100%, 0%), stroke: 0.6pt + luma(70)))
]
#for s in (-1, 0, 1, 2, 3) {
  let res = syllogism("MIP", "MAS", "SIP", step: s, shade: hatch, length: 0.6cm)
  [#res.formula #res.diagram]
}
