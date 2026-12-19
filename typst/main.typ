#set text(lang: "cs", region: "CZ", costs: (runt: 100%, hyphenation: 80%))

#set page(
  paper: "a4",
  margin: (left: 30mm, right: 30mm, top: 30mm, bottom: 30mm),
  footer-descent: 3em,
  numbering: "1"
)

#show regex("\b[ksvzouaiKSVZOUAI]\b\s"): it => [#it.text.trim()~]

#let leading = 0.65em

#set text(font: "Erode", size: 11pt, weight: "regular")

#show heading.where(level: 1): it => block(width: 100%, inset: (top: 3 * leading, bottom: 2 * leading))[
  #set par(leading: 0.4em, justify: false)
  #set text(23pt, weight: "medium", font: "Inter Tight", hyphenate: false)
  
  #text(it.body)
]

#show heading.where(level: 2): it => block(width: 100%, above: 3 * leading, below: 2 * leading)[
  #set par(leading: 0.6em, justify: false)
  #set text(18pt, weight: "medium", font: "Inter Tight", hyphenate: false)
  
  #text(it)
]

#show heading.where(level: 3): it => block(width: 100%, above: 3 * leading, below: 2 * leading)[
  #set par(leading: 0.6em, justify: false)
  #set text(14pt, weight: "medium", font: "Inter Tight", hyphenate: false)
  
  #text(it)
]


#set par(leading: leading, spacing: 2 * leading, first-line-indent: 0em, justify: true)

// terms
#set terms(spacing: 2 * leading)
#show terms: set block(above: 2 * leading, below: 2 * leading)

// lists
#set list(spacing: 2 * leading)
#show list: set block(inset: (left: leading, top: 0em, bottom: leading))

#set enum(spacing: 2 * leading)
#show enum: set block(inset: (top: leading, bottom: leading))


//table
#show figure: set block(above: 2 * leading, below: 2 * leading)
#show figure.caption: set block(inset: (top: leading, bottom: leading))
#show table.cell: set par(justify: false)
#show table.cell: set text(size: 9pt)
#show table.cell: set align(start)
#show table.cell.where(y: 0): set text(weight: "semibold")
#set table(
  stroke: 0.5pt + luma(140),
)
#set table.cell(breakable: false)

//raw
#show raw: set text(font: "SF Mono")

#show raw.where(block: true): it => align(center,
  block(
    width: 100%,
    fill: luma(250),
    inset: 16pt,
    radius: 0pt,
    stroke: luma(220) + 0.5pt,
    breakable: false,
  )[
    #set align(left)
    #it
  ]
)

#show raw.where(block: false): box.with(
  fill: luma(250),
  inset: (x: 4pt, y: 0pt),
  outset: (y: 3pt),
  radius: 0pt,
  stroke: luma(220) + 0.5pt,
)

#set document(
  title: "Vektorové databáze s pgvector",
  author: "Nikola Semerád",
)

#include "pages/title.typ"
#pagebreak()

#include "pages/outline.typ"
#pagebreak()

#include "pages/chapter_1.typ"
#include "pages/chapter_2.typ"
#include "pages/chapter_3.typ"
#include "pages/chapter_4.typ"
#include "pages/chapter_5.typ"
#include "pages/chapter_6.typ"
#include "pages/bibliography.typ"
