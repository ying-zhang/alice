// Measure actual typeset paragraphs before choosing text for an illustration.
// No words are rewritten: fragments concatenate back to the source paragraph.
#let engine(data, paragraph, art-path) = {
  let pair-gap = 14pt
  let image-max-height = 190mm

  let text-flow(paras, lang, width, mark: true) = block(width: width)[
    #for p in paras { paragraph(p, lang, width, mark: mark) }
  ]
  let height(paras, mode, width) = {
    if paras.len() == 0 { 0pt }
    else { measure(text-flow(paras, mode, width, mark: false)).height }
  }

  let slice-language(p, lang, start, end) = {
    let result = p
    result.insert(lang, if start == end { "" } else { p.at(lang).codepoints().slice(start, end).join("") })
    if lang == "en" {
      let italics = ()
      for (a, b) in p.layout.italic {
        let left = calc.max(a, start)
        let right = calc.min(b, end)
        if left < right { italics.push((left - start, right - start)) }
      }
      result.layout.italic = italics
      result.layout.line_breaks = p.layout.line_breaks.filter(b => start < b and b < end).map(b => b - start)
    }
    if start > 0 { result.insert("continued_" + lang, true) }
    result
  }

  let cut-points(p, lang) = {
    let chars = p.at(lang).codepoints()
    let points = (0,)
    for i in range(1, chars.len()) {
      if lang == "en" {
        if chars.at(i - 1) == " " { points.push(i) }
      } else if (chars.at(i - 1) not in ("“", "‘", "（", "《", "〈") and
        chars.at(i) not in ("，", "。", "！", "？", "；", "：", "”", "’", "）", "、", "》")) {
        points.push(i)
      }
    }
    points.push(chars.len())
    points
  }

  let fit-language(p, lang, width, max-height) = {
    if p.at(lang) == "" { return (head: p, tail: p, split: false) }
    let full-height = height((p,), lang, width)
    if full-height <= max-height {
      return (head: p, tail: slice-language(p, lang, p.at(lang).codepoints().len(), p.at(lang).codepoints().len()), split: false)
    }
    if p.layout.line_breaks.len() > 0 or p.zh.contains("\n") { return none }
    let points = cut-points(p, lang)
    let low = 0
    let high = points.len() - 1
    while low < high {
      let middle = calc.ceil((low + high + 1) / 2)
      let candidate = slice-language(p, lang, 0, points.at(middle))
      if height((candidate,), lang, width) <= max-height { low = middle }
      else { high = middle - 1 }
    }
    let cut = points.at(low)
    if cut < (if lang == "zh" { 8 } else { 18 }) { return none }
    (head: slice-language(p, lang, 0, cut),
     tail: slice-language(p, lang, cut, p.at(lang).codepoints().len()), split: true)
  }

  let fit-copy(candidates, mode, width, max-height) = {
    let chosen = ()
    let consumed = 0
    let rest = none
    for p in candidates {
      // Verse keeps its centered full-width block, never a narrow image inset.
      if p.layout.line_breaks.len() > 0 or p.zh.contains("\n") { break }
      if height(chosen + (p,), mode, width) <= max-height {
        chosen.push(p)
        consumed += 1
        continue
      }
      let used = height(chosen, mode, width)
      let remaining = max-height - used - (if chosen.len() > 0 { pair-gap } else { 0pt })
      if remaining <= 28pt { break }
        let result = fit-language(p, mode, width, remaining)
        if result == none { break }
        if height(chosen + (result.head,), mode, width) > max-height { break }
        chosen.push(result.head)
        rest = result.tail
      consumed += 1
      break
    }
    (paras: chosen, consumed: consumed, rest: rest,
      used-height: height(chosen, mode, width))
  }

  let image-size(n, width, fraction) = {
    let desired = width * fraction
    let ratio = data.art_aspects.at(str(n))
    let max-height = if n in (22, 40) { 204mm } else { image-max-height }
    let w = calc.min(desired, max-height * ratio)
    (width: w, height: w / ratio, desired: desired, limited: w < desired, max-height: max-height)
  }
  let art-marker(n, dims, body-width, kind) = context metadata((kind: "art", n: n,
    placement: kind, width: dims.width / 1pt, height: dims.height / 1pt,
    desired: dims.desired / 1pt, body-width: body-width / 1pt,
    height-limited: dims.limited, max-height: dims.max-height / 1pt, page: here().page()))

  let single-art(n, width) = {
    let dims = image-size(n, width, 0.80)
    block(width: width, breakable: false, above: 7pt, below: 7pt)[
      #align(center, image(art-path(n), width: dims.width))
      #art-marker(n, dims, width, "standalone-80")
    ]
  }

  let scene(n, candidates, mode, width) = {
    let special = n in (22, 40)
    let dims = image-size(n, width, if special { 1.0 } else { 0.55 })
    let image-x = if special { (width - dims.width) / 2 } else { 0pt }
    let text-x = if n == 22 { image-x + dims.width * 0.53 }
      else if n == 40 { image-x + dims.width * 0.56 }
      else { dims.width + 6mm }
    let text-y = if n == 22 { dims.height * 0.47 }
      else if n == 40 { dims.height * 0.025 } else { 0pt }
    let text-height = if n == 22 { dims.height * 0.48 }
      else if n == 40 { dims.height * 0.60 } else { dims.height }
    let text-width = width - text-x
    let fitted = fit-copy(candidates, mode, text-width, text-height)
    // A poem or an exceptionally short scene may not fit. Do not insert a
    // nearly empty narrow column merely to retain a side-by-side classification.
    if fitted.paras.len() == 0 {
      return (content: single-art(n, width), consumed: 0, rest: none)
    }
    let copy = text-flow(fitted.paras, mode, text-width)
    // A split English paragraph resumes below the image on the same 21pt
    // baseline rhythm. Align the narrow column's bottom with the image rather
    // than leaving its unused height between two lines of the same sentence.
    // Image 40 has only an upper white inset, so it keeps its existing position.
    let continuous = mode == "en" and fitted.rest != none and n != 40
    let copy-y = if continuous { dims.height - fitted.used-height } else { text-y }
    let content = block(width: width, height: dims.height, breakable: false, above: 7pt, below: 7pt)[
      #context {
        let print-page = counter(page).get().first()
        let image-right = not special and calc.odd(print-page)
        let actual-image-x = if image-right { width - dims.width } else { image-x }
        let actual-text-x = if image-right { 0pt } else { text-x }
        place(top + left, dx: actual-image-x, image(art-path(n), width: dims.width))
        place(top + left, dx: actual-text-x, dy: copy-y, copy)
        if continuous {
          metadata((kind: "scene-continuation", id: fitted.rest.id, n: n, page: here().page(),
            last-baseline: (here().position().y + dims.height - 2.8pt) / 1pt,
            copy-shift: (copy-y - text-y) / 1pt))
        }
        if not special {
          metadata((kind: "side-page", n: n, print-page: print-page, page: here().page(),
            side: if image-right { "right" } else { "left" },
            group-x: here().position().x / 1pt, image-x: actual-image-x / 1pt, text-x: actual-text-x / 1pt))
        }
      }
      #art-marker(n, dims, width, if special { "original-white-space" } else { "side-55" })
      #metadata((kind: "scene-fill", n: n, available: text-height / 1pt,
        used: fitted.used-height / 1pt, fill: fitted.used-height / text-height,
        fragments: fitted.paras.len(), mode: mode))
    ]
    (content: content, consumed: fitted.consumed, rest: fitted.rest)
  }

  let chapter-flow(ch, mode) = layout(size => {
    let width = size.width
    let index = 0
    let pending = none
    while index < ch.paragraphs.len() or pending != none {
      let p = if pending != none { pending } else { ch.paragraphs.at(index) }
      if pending != none { pending = none } else { index += 1 }
      let n = if p.art.len() > 0 { p.art.first() } else { none }
      let side = n != none and (n in (22, 40) or data.art_aspects.at(str(n)) <= 0.80)
      if side {
        let candidates = (p,)
        for next in ch.paragraphs.slice(index) {
          if next.art.len() > 0 { break }
          candidates.push(next)
        }
        let result = scene(n, candidates, mode, width)
        if result.consumed == 0 {
          paragraph(p, mode, width)
          result.content
        } else {
          result.content
          index += result.consumed - 1
          if result.rest != none {
            let tail = result.rest
            tail.art = ()
            pending = tail
          }
        }
      } else {
        paragraph(p, mode, width)
        if n != none { single-art(n, width) }
      }
    }
  })
  (chapter: chapter-flow)
}
