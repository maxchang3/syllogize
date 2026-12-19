// Rendering helpers for syllogize: localized formula formatting, step hiding,
// and CeTZ drawing utilities.

/* Localization */

// Wording of the four categorical proposition kinds (`A`, `E`, `I`, and `O`).
#let _i18n = (
  ar: (
    A: (s, p) => [كل #(s) هو #(p)],
    E: (s, p) => [لا شيء من #(s) هو #(p)],
    I: (s, p) => [بعض #(s) هو #(p)],
    O: (s, p) => [بعض #(s) ليس #(p)],
  ),
  ca: (
    A: (s, p) => [Tots els #s són #p],
    E: (s, p) => [Cap #s és #p],
    I: (s, p) => [Alguns #s són #p],
    O: (s, p) => [Alguns #s no són #p],
  ),
  cs: (
    A: (s, p) => [Všechna #s jsou #p],
    E: (s, p) => [Žádné #s není #p],
    I: (s, p) => [Některá #s jsou #p],
    O: (s, p) => [Některá #s nejsou #p],
  ),
  da: (
    A: (s, p) => [Alle #s er #p],
    E: (s, p) => [Ingen #s er #p],
    I: (s, p) => [Nogle #s er #p],
    O: (s, p) => [Nogle #s er ikke #p],
  ),
  de: (
    A: (s, p) => [Alle #s sind #p],
    E: (s, p) => [Keine #s sind #p],
    I: (s, p) => [Einige #s sind #p],
    O: (s, p) => [Einige #s sind nicht #p],
  ),
  en: (
    A: (s, p) => [All #s are #p],
    E: (s, p) => [No #s are #p],
    I: (s, p) => [Some #s are #p],
    O: (s, p) => [Some #s are not #p],
  ),
  es: (
    A: (s, p) => [Todos los #s son #p],
    E: (s, p) => [Ningún #s es #p],
    I: (s, p) => [Algunos #s son #p],
    O: (s, p) => [Algunos #s no son #p],
  ),
  et: (
    A: (s, p) => [Kõik #s on #p],
    E: (s, p) => [Ükski #s ei ole #p],
    I: (s, p) => [Mõned #s on #p],
    O: (s, p) => [Mõned #s ei ole #p],
  ),
  fi: (
    A: (s, p) => [Kaikki #s ovat #p],
    E: (s, p) => [Mikään #s ei ole #p],
    I: (s, p) => [Jotkin #s ovat #p],
    O: (s, p) => [Jotkin #s eivät ole #p],
  ),
  fr: (
    A: (s, p) => [Tous les #s sont #p],
    E: (s, p) => [Aucun #s n'est #p],
    I: (s, p) => [Quelques #s sont #p],
    O: (s, p) => [Quelques #s ne sont pas #p],
  ),
  it: (
    A: (s, p) => [Tutti gli #s sono #p],
    E: (s, p) => [Nessun #s è #p],
    I: (s, p) => [Alcuni #s sono #p],
    O: (s, p) => [Alcuni #s non sono #p],
  ),
  ja: (
    A: (s, p) => [すべての #(s) は #(p) である],
    E: (s, p) => [いかなる #(s) も #(p) でない],
    I: (s, p) => [ある #(s) は #(p) である],
    O: (s, p) => [ある #(s) は #(p) でない],
  ),
  ko: (
    A: (s, p) => [모든  #(s) 는  #(p) 이다],
    E: (s, p) => [어떤  #(s) 도  #(p) 가 아니다],
    I: (s, p) => [어떤  #(s) 는  #(p) 이다],
    O: (s, p) => [어떤  #(s) 는  #(p) 가 아니다],
  ),
  pt: (
    A: (s, p) => [Todos os #s são #p],
    E: (s, p) => [Nenhum #s é #p],
    I: (s, p) => [Alguns #s são #p],
    O: (s, p) => [Alguns #s não são #p],
  ),
  ru: (
    A: (s, p) => [Все #s являются #p],
    E: (s, p) => [Ни один #s не является #p],
    I: (s, p) => [Некоторые #s являются #p],
    O: (s, p) => [Некоторые #s не являются #p],
  ),
  zh: (
    A: (s, p) => [所有的 #(s)是 #(p)],
    E: (s, p) => [没有 #(s) 是 #(p)],
    I: (s, p) => [有的 #(s) 是 #(p)],
    O: (s, p) => [有的 #(s) 不是 #(p)],
  ),
  zh-tw: (
    A: (s, p) => [所有的 #(s) 是 #(p)],
    E: (s, p) => [沒有 #(s) 是 #(p)],
    I: (s, p) => [有的 #(s) 是 #(p)],
    O: (s, p) => [有的 #(s) 不是 #(p)],
  ),
)

/* Visibility */

#let _maybe-hide(hidden, body) = if hidden { hide(body) } else { body }

/* Locale lookup */

// Resolves a BCP-47 language tag (and optional `text.region`) to a key in
// `_i18n`, or `none` if unsupported. Handles Traditional Chinese tags such as
// `"zh-TW"`, `"zh-Hant"`, and `lang: "zh", region: "TW"`.
#let _resolve-locale(tag, region: none) = {
  if type(tag) != str { return none }
  let parts = lower(tag).split(regex("[-_]"))
  let base = parts.first()
  if base == "zh" {
    let is-trad = (
      parts.any(p => p in ("tw", "hk", "mo", "hant")) or (type(region) == str and lower(region) in ("tw", "hk", "mo"))
    )
    return if is-trad { "zh-tw" } else { "zh" }
  }
  if base in _i18n { base } else { none }
}

// Calls `fn` with the wording table for `lang`.
// - `auto`: resolved from the document's `text.lang` and `text.region` at
//   layout time, falling back to English.
// - `str`: matched by normalized language tag (e.g. `"en"`, `"zh-TW"`, `"ja"`).
// - `dictionary`: merged over the English defaults for custom languages or
//   wording.
#let _with-locale(lang, fn) = {
  if lang == auto {
    context {
      let key = _resolve-locale(text.lang, region: text.region)
      fn(_i18n.at(if key != none { key } else { "en" }))
    }
  } else if type(lang) == dictionary {
    fn(_i18n.en + lang)
  } else {
    let key = _resolve-locale(lang)
    assert(
      key != none,
      message: "Unsupported lang "
        + repr(lang)
        + ": expected one of "
        + _i18n.keys().map(repr).join(", ")
        + ", a custom locale dictionary, or auto.",
    )
    fn(_i18n.at(key))
  }
}

/* Formula formatting */

// Typesets a parsed proposition in normal body text (only default single-letter
// terms use math italic). `labels` replaces term letters with custom content;
// `stars` marks terms following Gensler's star test (distributed terms in
// premises, undistributed terms in the conclusion); `is-conc` flips the rule
// for the conclusion line.
#let _fmt-prop(prop, locale, labels: (:), stars: false, is-conc: false) = {
  let star-s = stars and ((prop.kind in ("A", "E")) != is-conc)
  let star-p = stars and ((prop.kind in ("E", "O")) != is-conc)
  let node(term, starred) = {
    if term in labels {
      let base = labels.at(term)
      if starred { [#base#super[#h(0.06em)\*]] } else { base }
    } else {
      // `eval(term, mode: "math")` produces a true math identifier so OpenType
      // MATH italic correction keeps the superscript `*` clear of leaning
      // glyphs like `P`, `S`, and `F`.
      let sym = eval(term, mode: "math")
      if starred { $#sym^*$ } else { $#sym$ }
    }
  }
  (locale.at(prop.kind))(node(prop.subj, star-s), node(prop.pred, star-p))
}

/* Drawing helpers */

// Builds the argument dictionary for `venn2` / `venn3`. Unlike raw cetz-venn,
// regions and the frame are transparent by default, so diagrams sit on any
// background. Setting `fill` or any `*-fill` key in `venn-style` opts out.
// `frame` controls the outer rectangle stroke (`auto`/`true` inherits stroke,
// `none`/`false` hides it, or pass a custom stroke). Fills for shaded regions
// always take precedence.
#let _venn-args(venn-style, fills, frame: auto, frame-key: "not-abc-stroke") = {
  let has-fill = venn-style.keys().any(k => k == "fill" or k.ends-with("-fill"))
  let defaults = if has-fill { (:) } else { (fill: none) }
  let frame-override = if frame == auto or frame == true {
    (:)
  } else if frame == false or frame == none {
    ((frame-key): none)
  } else {
    ((frame-key): frame)
  }
  defaults + venn-style + frame-override + fills
}

// Sizes and styles the existential mark relative to the canvas unit.
#let _build-mark(mark, length, mark-style, mark-bg) = {
  let style = (size: 0.4 * length) + mark-style
  let body = text(..style, mark)
  if mark-bg == none {
    body
  } else {
    box(fill: mark-bg, inset: 0.08 * length, radius: 0.08 * length, body)
  }
}

// Sizes and styles a term label relative to the canvas unit.
#let _build-label(term, length, label-style) = {
  let style = (size: 0.4 * length) + label-style
  text(..style, $#math.italic(term)$)
}
