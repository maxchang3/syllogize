#import "@preview/cetz:0.5.2"
#import "@preview/cetz-venn:0.2.0": venn3

#import "logic.typ": _check-validity, _eval-premises, _parse-prop, _regions3, _validate-step, _validate-syllogism
#import "render.typ": _build-label, _build-mark, _fmt-prop, _maybe-hide, _venn-args, _with-locale

// Draw position of a mark covering one or two regions: the region's anchor,
// or the midpoint between two anchors (on the border between the regions).
#let _mark-position(regions) = {
  if regions.len() == 1 {
    "venn." + regions.at(0)
  } else {
    ("venn." + regions.at(0), 50%, "venn." + regions.at(1))
  }
}

/// Draw a categorical syllogism as a three-circle Venn diagram.
///
/// `major`, `minor`, and `conclusion` are three-letter proposition codes such
/// as `"MAP"` (see `proposition`). The subject and predicate of the conclusion
/// label the left (`a`) and right (`b`) circles; the remaining term is the
/// middle term and labels the bottom (`c`) circle.
///
/// Universal premises shade the regions they rule out. Particular premises
/// then place `mark` in their witness regions; a witness with two open regions
/// is marked on the border between them, meaning "at least one of the two".
/// The diagram is checked against the conclusion, and the verdict is returned
/// as a boolean.
///
/// Returns a dictionary `(diagram: content, formula: content, valid: bool)`:
/// the Venn diagram, the argument typeset as a formula (major premise, minor
/// premise, therefore conclusion), and a boolean that is `true` when the
/// syllogism is valid. `valid` always reflects both premises, even when `step`
/// hides them.
///
/// #example(`#let (diagram, formula, valid) = syllogism("MAP", "SIM", "SIP")`)
///
/// - major (str): Major premise, e.g. `"MAP"`.
/// - minor (str): Minor premise, e.g. `"SIM"`.
/// - conclusion (str): Conclusion, e.g. `"SIP"`.
/// - labels (dictionary): Content replacing term letters in the formula, e.g. `(M: [mammals])`. Only affects the formula, not the diagram.
/// - lang (str, dictionary, auto): Formula language: any built-in language tag (e.g. `"en"`, `"zh"`, `"zh-TW"`, `"ja"`, `"de"`, `"fr"`, …), a custom locale dictionary (keys `A`, `E`, `I`, `O`), or `auto` to follow `text.lang` and `text.region`.
/// - stars (bool): Off by default. Whether to mark terms with `*` following the star test from Harry J. Gensler's "Introduction to Logic" (premises star distributed terms, the conclusion stars terms that are not distributed). Purely notational: the stars are drawn but never counted, so `valid` does not depend on them.
/// - existential-import (bool): Whether to assume every term denotes something when checking validity (the Aristotelian standpoint). Affects `valid` for particular conclusions, never the drawing.
/// - step (int, none): Animation step. `none` shows the complete syllogism; `0` shows empty circles; `1` adds the major premise; `2` adds the minor premise; `3` adds the conclusion. Negative values hide content while keeping its space. `valid` is independent of `step`.
/// - length (length): Base canvas unit. Circle geometry, label offset, and internal font sizes all scale with it.
/// - shade (color, gradient, tiling, none): Fill for regions asserted to be empty.
/// - mark (content): Content marking a region (or a border between two regions) asserted to be non-empty.
/// - mark-bg (color, gradient, tiling, none): Optional background behind `mark`.
/// - label-offset (number): Distance of term labels from the circles, in canvas units.
/// - frame (auto, bool, stroke, none): Outer rectangle border. `auto` (default) or `true` follows `venn-style.stroke`; `none` or `false` hides the border; a stroke customizes it directly.
/// - venn-style (dictionary): Style attributes passed through to `venn3` (e.g. `stroke`, `fill`, `padding`). Unshaded regions and the frame are transparent by default; set `fill` or any `*-fill` key to opt out.
/// - label-style (dictionary): Text style for term labels.
/// - mark-style (dictionary): Text style for `mark`.
/// -> dictionary
#let syllogism(
  major,
  minor,
  conclusion,
  labels: (:),
  lang: auto,
  stars: false,
  existential-import: false,
  step: none,
  length: 1cm,
  shade: black,
  mark: $crossmark$,
  mark-bg: none,
  label-offset: 0.8,
  frame: auto,
  venn-style: (:),
  label-style: (:),
  mark-style: (:),
) = {
  _validate-step(step)
  let hidden(min-step) = step != none and step < min-step

  let p1 = _parse-prop(major)
  let p2 = _parse-prop(minor)
  let conc = _parse-prop(conclusion)
  let (term-a, term-b, term-c) = _validate-syllogism(p1, p2, conc)

  let slot-of(term) = {
    if term == term-a { "a" } else if term == term-b { "b" } else { "c" }
  }

  // Step 0: no premises; step 1: major premise; step 2 and later: both.
  let active-premises = if step == none or step >= 2 {
    (p1, p2)
  } else if step == 1 {
    (p1,)
  } else {
    ()
  }

  let (shaded, marks) = _eval-premises(active-premises, _regions3, slot-of)
  // Once both premises are visible, the drawing already reflects them; before
  // that, the verdict is still computed from the full set of premises so that
  // `valid` does not depend on the animation step.
  let full = if active-premises.len() == 2 {
    (shaded: shaded, marks: marks)
  } else {
    _eval-premises((p1, p2), _regions3, slot-of)
  }

  let valid = _check-validity(full, conc, slot-of, existential-import: existential-import)

  let fills = (:)
  for k in shaded { fills.insert(k + "-fill", shade) }
  let venn-args = _venn-args(venn-style, fills, frame: frame, frame-key: "not-abc-stroke")
  let mark-body = _build-mark(mark, length, mark-style, mark-bg)

  let diagram = _maybe-hide(hidden(0), cetz.canvas(length: length, {
    import cetz.draw: *
    venn3(name: "venn", ..venn-args)
    content((rel: (-label-offset, 0), to: "venn.a"), anchor: "east", _build-label(term-a, length, label-style))
    content((rel: (label-offset, 0), to: "venn.b"), anchor: "west", _build-label(term-b, length, label-style))
    content((rel: (0, -label-offset), to: "venn.c"), anchor: "north", _build-label(term-c, length, label-style))

    for m in marks {
      content(_mark-position(m), mark-body)
    }
  }))

  let formula = _with-locale(lang, locale => {
    grid(
      columns: 2,
      column-gutter: 0.35em,
      row-gutter: 0.45em,
      align: (right + horizon, left + horizon),
      [], _maybe-hide(hidden(1), _fmt-prop(p1, locale, labels: labels, stars: stars)),
      [], _maybe-hide(hidden(2), _fmt-prop(p2, locale, labels: labels, stars: stars)),
      _maybe-hide(hidden(3), $therefore$),
      _maybe-hide(hidden(3), _fmt-prop(conc, locale, labels: labels, stars: stars, is-conc: true)),
    )
  })

  (diagram: diagram, formula: formula, valid: valid)
}
