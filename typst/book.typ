// Shared print layout. Images are the same files used by the HTML edition.
#let data = json("book-data.json")
#let ink = rgb("302b26")
#let muted = rgb("766b5b")
#let hairline = rgb("ded8ce")
#let en-font = "Libertinus Serif"
#let zh-font = "Noto Serif CJK SC"
#let zh-verse-font = "KaiTi"
#let en-size = 14pt
#let zh-size = 14pt
// Explicit text edges give a 14pt line box in both fonts. Adding 7pt leading
// yields 21pt English and 25pt Chinese baselines. Paragraphs use 28pt.
#let en-leading = 7pt
#let zh-leading = 11pt
#let paragraph-gap = 14pt
#let pair-gap = 14pt

#let art-path(n) = "../images/" + (if n < 10 { "0" } else { "" }) + str(n) + ".jpg"
#let fit-art(n, width: 47mm, height: 102mm) = image(art-path(n), width: calc.min(width, height * data.art_aspects.at(str(n))))
#let audit(p, lang, width) = context {
  let pos = here().position()
  let continued = p.at("continued_" + lang, default: false)
  let location = (id: p.id, lang: lang, page: pos.page, x: pos.x / 1pt, y: pos.y / 1pt)
  if not continued { metadata((kind: "paragraph", ..location)) }
  metadata((kind: "fragment", text: p.at(lang), continued: continued,
    width: width / 1pt, ..location))
}

#let english-content(p, verse: false) = {
  let chars = p.en.codepoints()
  let italic = p.layout.italic
  let breaks = p.layout.line_breaks
  let italic-count = italic.map(r => r.at(1) - r.at(0)).sum(default: 0)
  let original-verse-italic = italic-count > chars.len() * 0.6
  let points = (0, chars.len()) + breaks
  for range in italic { points += range }
  points = points.sorted().dedup()
  for (a, b) in points.windows(2) {
    if a in breaks { linebreak() }
    let piece = chars.slice(a, b).join("")
    let marked = italic.any(r => r.at(0) <= a and b <= r.at(1))
    if verse {
      text(style: if marked == original-verse-italic { "italic" } else { "normal" }, piece)
    } else if marked { emph(piece) } else { piece }
  }
}

#let paragraph(p, lang, width, mark: true, centered: false) = {
  if p.at(lang) == "" { return }
  let continued = p.at("continued_" + lang, default: false)
  set text(font: if lang == "zh" { zh-font } else { en-font },
    lang: if lang == "zh" { "zh" } else { "en" },
    size: if lang == "zh" { zh-size } else { en-size }, fill: ink,
    top-edge: 0.8em, bottom-edge: -0.2em)
  set par(justify: true, leading: if lang == "zh" { zh-leading } else { en-leading },
    first-line-indent: (amount: if not continued { if lang == "zh" { 2em } else { 1.5em } } else { 0pt }, all: true), spacing: paragraph-gap)
  if mark { audit(p, lang, width) }
  let verse = p.id != "p-2-3" and (p.layout.line_breaks.len() > 0 or p.zh.contains("\n") or p.id == "p-3-34")
  if verse {
    if lang == "zh" { set text(font: zh-verse-font) }
    else { set text(style: "italic") }
    if mark { context metadata((kind: "verse", id: p.id, lang: lang, page: here().page())) }
  }
  if lang == "en" and p.id == "p-3-34" {
    block(width: 100%, above: paragraph-gap, below: paragraph-gap)[
      #align(center, image("../images/mouse-tail.svg", height: 155mm, alt: p.en))
    ]
  } else if p.id == "p-2-3" {
    let lines = if lang == "zh" { p.zh.split("\n") } else {
      ("Alice’s Right Foot, Esq.", "Hearthrug,", "near the Fender,", "(with Alice’s love).")
    }
    let address-width = calc.min(width, lines.enumerate().map(((i, line)) => measure(text(font: if lang == "zh" { zh-verse-font } else { en-font }, style: if lang == "en" { "italic" } else { "normal" }, line)).width + i * 14pt).fold(0pt, (a, b) => calc.max(a, b)))
    let address = block(width: address-width, breakable: false, above: paragraph-gap, below: paragraph-gap)[
      #set align(left)
      #if mark and centered { context metadata((kind: "centered-poem", id: p.id, lang: lang, page: here().page(), x: here().position().x / 1pt, width: address-width / 1pt)) }
      #set text(font: if lang == "zh" { zh-verse-font } else { en-font }, style: if lang == "en" { "italic" } else { "normal" })
      #set par(first-line-indent: 0pt, justify: false)
      #for (i, line) in lines.enumerate() {
        block(inset: (left: i * 1em), above: 0pt, below: if i == 3 { 0pt } else { if lang == "zh" { zh-leading } else { en-leading } })[#line]
      }
    ]
    if centered { align(center, address) } else { address }
    if mark { context metadata((kind: "address", lang: lang, page: here().page(), centered: centered)) }
  } else if lang == "zh" and verse {
    let poem-width = calc.min(width, p.zh.split("\n").map(line => measure(text(font: zh-verse-font, line)).width).fold(0pt, (a, b) => calc.max(a, b)))
    let poem = block(width: if centered { poem-width } else { width }, breakable: false, inset: (left: if centered { 0pt } else { 1em }), above: paragraph-gap, below: paragraph-gap)[
      #set align(left)
      #if mark and centered { context metadata((kind: "centered-poem", id: p.id, lang: lang, page: here().page(), x: here().position().x / 1pt, width: poem-width / 1pt)) }
      #set text(font: zh-verse-font)
      #set par(first-line-indent: 0pt, justify: false, leading: zh-leading)
      #for (i, line) in p.zh.split("\n").enumerate() {
        if i > 0 { linebreak() }
        line
      }
    ]
    if centered { align(center, poem) } else { poem }
  } else if lang == "en" and verse {
    let chars = p.en.codepoints()
    let boundaries = (0,) + p.layout.line_breaks + (chars.len(),)
    let poem-width = calc.min(width, boundaries.windows(2).map(((a,b)) => measure(text(style: "italic", chars.slice(a,b).join(""))).width).fold(0pt, (a, b) => calc.max(a, b)) + 1pt)
    let poem = block(width: if centered { poem-width } else { width }, breakable: false, inset: (left: if centered { 0pt } else { 1em }), above: paragraph-gap, below: paragraph-gap)[
      #set align(left)
      #if mark and centered { context metadata((kind: "centered-poem", id: p.id, lang: lang, page: here().page(), x: here().position().x / 1pt, width: poem-width / 1pt)) }
      #set text(style: "italic")
      #set par(first-line-indent: 0pt, justify: false)
      #english-content(p, verse: true)
    ]
    if centered { align(center, poem) } else { poem }
  } else {
    if lang == "en" { english-content(p) } else { p.zh }
    parbreak()
  }
}

#import "flow.typ": engine

#let chapter-notes(ch) = {
  block(above: 8mm)[
    #set text(font: zh-font, size: 11.5pt, fill: muted, lang: "zh")
    #set par(leading: 3.5pt, justify: true, first-line-indent: 0pt)
    #line(length: 24mm, stroke: 0.4pt + hairline)
    #v(1mm)
    #text(weight: "bold")[本章译注]
    #for (i, n) in ch.notes.enumerate() {
      block(above: 2mm)[
        #context metadata((kind: "note", id: n.id, page: here().position().page))
        #text(size: 8pt)[#(i+1).] #n.text
      ]
    }
  ]
}

#let cover(mode) = page(header: none, footer: none)[
  #align(center)[
    #v(5mm)
    #text(font: if mode == "en" { en-font } else { zh-font }, size: 16pt, tracking: 1.5pt, fill: muted)[#if mode == "en" { [LEWIS CARROLL] } else { [刘易斯·卡罗尔 著] }]
    #v(8mm)
    #if mode == "en" {
      text(font: en-font, size: 34pt, weight: "bold")[Alice’s Adventures\ in Wonderland]
    } else {
      text(font: zh-font, size: 28pt)[爱丽丝梦游奇境记]
      v(4mm)
      text(font: en-font, size: 16pt)[Alice’s Adventures in Wonderland]
    }
    #v(7mm)
    #image(art-path(0), height: 100mm)
    #metadata((kind: "art", n: 0))
    #v(6mm)
    #text(font: if mode == "en" { en-font } else { zh-font }, size: 14pt)[#if mode == "en" { [Illustrations by John Tenniel] } else { [约翰·坦尼尔 绘] }]
    #v(3mm)
    #if mode != "en" {
      text(font: zh-font, size: 14pt)[GPT-6.1-Sol 译]
      linebreak()
      text(font: zh-font, size: 14pt, fill: muted)[Grok-4.6 · DeepSeek-v4.1-flash-1017 参与审校]
    }
  ]
]

#let opening(mode) = {
  heading(level: 1, outlined: false, bookmarked: true, if mode == "en" { [Opening Poem] } else { [卷首献诗] })
  v(3mm)
  for (stanza-index, s) in data.poem.enumerate() {
    if stanza-index == 3 or (mode != "en" and stanza-index == 5) { pagebreak() }
    let stanza(lang, available, centered: false) = context {
      let lines = if lang == "zh" { s.zh } else { s.english }
      let poetry-width = calc.min(available, lines.enumerate().map(((i,line)) => measure(text(font: if lang == "zh" { zh-verse-font } else { en-font }, style: if lang == "en" { "italic" } else { "normal" }, size: 14pt, line)).width + if calc.odd(i) { 19.6pt } else { 0pt }).fold(0pt, (a, b) => calc.max(a, b)) + 1pt)
      let stanza-body = block(width: if centered { poetry-width } else { available }, breakable: false)[
      #set align(left)
      #if centered { context metadata((kind: "centered-poem", id: s.id, lang: lang, page: here().page(), x: here().position().x / 1pt, width: poetry-width / 1pt)) }
      #set text(font: if lang == "zh" { zh-verse-font } else { en-font },
        style: if lang == "en" { "italic" } else { "normal" },
        size: 14pt, lang: lang, top-edge: 0.8em, bottom-edge: -0.2em)
      #set par(justify: false, leading: if lang == "zh" { zh-leading } else { en-leading })
      #audit((id: s.id, en: s.english.join("
"), zh: s.zh.join("
")), lang, 132mm)
      #let lines = ()
      #for (i, line) in (if lang == "zh" { s.zh } else { s.english }).enumerate() {
        lines.push(block(inset: (left: if calc.odd(i) { 1.4em } else { 0pt }))[
          #if lang == "en" {
            let ranges = s.italic.filter(r => r.line == i)
            if ranges.len() == 0 { line } else {
              let r = ranges.first()
              let chars = line.codepoints()
              chars.slice(0, r.start).join(""); emph(chars.slice(r.start, r.end).join("")); chars.slice(r.end).join("")
            }
          } else { line }
        ])
      }
      #context metadata((kind: "verse", id: s.id, lang: lang, page: here().page()))
      #grid(columns: 1, rows: if lang == "zh" { 25pt } else { 21pt }, ..lines)
      ]
      if centered { align(center, stanza-body) } else { stanza-body }
    }
    stanza(mode, 132mm, centered: true)
    v(paragraph-gap)
  }
}

#let sources(mode) = {
  pagebreak()
  heading(level: 1, outlined: false, bookmarked: true, if mode == "en" { [Text and Illustrations] } else { [版本与来源] })
  v(4mm)
  if mode == "en" {
    [The opening poem and twelve chapters follow the 1897 Macmillan text as reproduced in the Princeton University Press 150th-anniversary edition (2015), with reference to Project Gutenberg electronic texts. Historical spelling and punctuation have been retained.]
    parbreak()
    [The forty-two original illustrations by John Tenniel are from the Alice-in-wonderland.net illustration collection.]
    parbreak()
    [Prepared in late November 2026.]
  } else {
    [收录卷首献诗与十二章正文。英文以 Princeton University Press 2015 年版所收 1897 年 Macmillan 定本为校订依据，参照古腾堡计划电子文本，保留底本旧式拼写及标点。]
    parbreak()
    [中文为 GPT-6.1-Sol 译，Grok-4.6、DeepSeek-v4.1-flash-1017 参与审校；主要参考日暮译本（人民邮电出版社，2018）与吴钧陶译本（安徽人民出版社，2013）。诗歌采用较自由的汉语节奏，双关作有限变通，详见各章译注。]
    parbreak()
    [约翰·坦尼尔原书版画四十二幅，来自 Alice-in-wonderland.net 插图集。]
    parbreak()
    [2026年11月底制作。]
  }
}

#let book(mode) = {
  assert(mode in ("en", "zh"), message: "Choose en or zh for a B5 edition.")
  let flow = engine(data, paragraph.with(centered: true), art-path)
  let header = context {
    let page = here().page()
    let headings = query(heading.where(level: 1)).filter(h => h.location().page() <= page)
    if headings.len() > 0 {
      let current = headings.last()
      if current.location().page() != page {
        align(right, text(font: if mode == "en" { en-font } else { zh-font }, size: 8pt, fill: muted, current.body))
      }
    }
  }
  set document(title: if mode == "en" { "Alice’s Adventures in Wonderland" } else { "爱丽丝梦游奇境记" }, author: "Lewis Carroll")
  set page(width: 176mm, height: 250mm,
    margin: (top: 22mm, bottom: 21mm, inside: 23mm, outside: 21mm),
    header: header,
    footer: context align(center, text(font: en-font, size: 9pt, counter(page).display("1"))))
  set text(font: if mode == "en" { en-font } else { zh-font }, size: if mode == "en" { en-size } else { zh-size }, lang: if mode == "en" { "en" } else { "zh" }, fill: ink)
  set text(top-edge: 0.8em, bottom-edge: -0.2em)
  set par(justify: true, leading: 7pt, spacing: paragraph-gap)
  show heading.where(level: 1): it => block(above: 8mm, below: 7mm)[
    #set text(size: 20pt, weight: "regular")
    #it.body
  ]
  cover(mode)
  counter(page).update(1)
  set page(numbering: none, header: none, footer: none)
  outline(title: if mode == "en" { [Contents] } else { [目录] }, indent: 0pt, depth: 1)
  pagebreak()
  counter(page).update(1)
  set page(numbering: "i", header: none, footer: context align(center, text(font: en-font, size: 9pt, counter(page).display("i"))))
  opening(mode)
  pagebreak()
  counter(page).update(1)
  set page(numbering: "1", header: header,
    footer: context align(center, text(font: en-font, size: 9pt, counter(page).display("1"))))
  for ch in data.chapters {
    if ch.number > 1 { pagebreak() }
    let title = if mode == "en" { [#ch.number. #ch.en] } else { [第#ch.number 章　#ch.zh] }
    heading(level: 1, title)
    (flow.chapter)(ch, mode)
    if mode != "en" { chapter-notes(ch) }
  }
  sources(mode)
}
