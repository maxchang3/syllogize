// Exhaustive verification of all 256 standard categorical syllogisms
// (4 figures x 4^3 moods) against the canonical Boolean (15) and
// Aristotelian (24) validity tables.

#import "/src/logic.typ": _check-validity, _eval-premises, _parse-prop, _regions3, _validate-syllogism
#import "/src/lib.typ": forms, syllogism

// Canonical lookup table (test oracle).
#let boolean-valid = (
  // Figure 1: M-P, S-M |- S-P
  "AAA-1",
  "AII-1",
  "EAE-1",
  "EIO-1",
  // Figure 2: P-M, S-M |- S-P
  "AEE-2",
  "AOO-2",
  "EAE-2",
  "EIO-2",
  // Figure 3: M-P, M-S |- S-P
  "AII-3",
  "EIO-3",
  "IAI-3",
  "OAO-3",
  // Figure 4: P-M, M-S |- S-P
  "AEE-4",
  "EIO-4",
  "IAI-4",
)

#let existential-only-valid = (
  "AAI-1",
  "EAO-1",
  "AEO-2",
  "EAO-2",
  "AAI-3",
  "EAO-3",
  "AAI-4",
  "AEO-4",
  "EAO-4",
)

#let aristotelian-valid = boolean-valid + existential-only-valid

#let build-form(fig, m1, m2, c) = {
  if fig == 1 { ("M" + m1 + "P", "S" + m2 + "M", "S" + c + "P") } else if fig == 2 {
    ("P" + m1 + "M", "S" + m2 + "M", "S" + c + "P")
  } else if fig == 3 { ("M" + m1 + "P", "M" + m2 + "S", "S" + c + "P") } else {
    ("P" + m1 + "M", "M" + m2 + "S", "S" + c + "P")
  }
}

#let eval-valid(major, minor, conc, existential-import: false) = {
  let p1 = _parse-prop(major)
  let p2 = _parse-prop(minor)
  let pc = _parse-prop(conc)
  let (term-a, term-b, term-c) = _validate-syllogism(p1, p2, pc)
  let slot-of(term) = if term == term-a { "a" } else if term == term-b { "b" } else { "c" }
  let res = _eval-premises((p1, p2), _regions3, slot-of)
  _check-validity(res, pc, slot-of, existential-import: existential-import)
}

#let kinds = ("A", "E", "I", "O")
#let checked = 0

#{
  for fig in (1, 2, 3, 4) {
    for m1 in kinds {
      for m2 in kinds {
        for c in kinds {
          let id = m1 + m2 + c + "-" + str(fig)
          let (major, minor, conc) = build-form(fig, m1, m2, c)

          let got-bool = eval-valid(major, minor, conc, existential-import: false)
          let exp-bool = id in boolean-valid
          assert.eq(got-bool, exp-bool, message: "Boolean mismatch for " + id)

          let got-arist = eval-valid(major, minor, conc, existential-import: true)
          let exp-arist = id in aristotelian-valid
          assert.eq(got-arist, exp-arist, message: "Aristotelian mismatch for " + id)

          // Swapping major and minor premises preserves validity.
          assert.eq(
            eval-valid(minor, major, conc, existential-import: false),
            exp-bool,
            message: "Swapped premises mismatch for " + id,
          )
          checked += 1
        }
      }
    }
  }
  assert.eq(checked, 256)
}

// Verify public API `valid` matches and is independent of `step`.
#{
  for s in (none, -1, 0, 1, 2, 3) {
    let res = syllogism("MAP", "SIM", "SIP", step: s)
    assert.eq(res.valid, true)
  }
  let darapti-bool = syllogism(..forms.darapti)
  let darapti-arist = syllogism(..forms.darapti, existential-import: true)
  assert.eq(darapti-bool.valid, false)
  assert.eq(darapti-arist.valid, true)
}

// Verify all 24 exported named forms: 24 unique tuples, 15 Boolean-valid, 24 Aristotelian-valid.
#{
  assert.eq(forms.len(), 24)
  assert.eq(forms.values().dedup().len(), 24)
  let bool-count = 0
  let arist-count = 0
  for (name, args) in forms {
    if eval-valid(..args, existential-import: false) { bool-count += 1 }
    let is-arist = eval-valid(..args, existential-import: true)
    assert(is-arist, message: "Named form " + name + " should be valid under existential import")
    if is-arist { arist-count += 1 }
  }
  assert.eq(bool-count, 15)
  assert.eq(arist-count, 24)
}
