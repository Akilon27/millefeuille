// #set page(width: 10cm, height: 6cm)
// #set par(justify: true, justification-limits: (spacing: (min: 100%, max: 150%), tracking: (min: -0.02em, max: 0.02em)))
// #text(overhang: true)[“Margin kerning” is needed -- yes.] \
// #text(fill: green)[#sym.checkmark ✓ ✔ ●] #text(font: "New Computer Modern Math")[$checkmark$]
// #rect(width: 3cm, height: 2cm, fill: tiling(size: (10pt, 10pt))[#circle(radius: 3pt, fill: red)])
// #set text(font: "New Computer Modern")
#import "ocg.typ": *

#set text(font: "New Computer Modern", size: 11pt, lang: "en")
#set par(justify: false)
#show link: set text(fill: rgb("#3333b2"))

// ------------------------------------------------------------------ aspect « beamer »
#let structure = rgb("#3333b2")
#let alert = rgb("#a60000")

#let slide(title: none, subtitle: none, body) = page(width: 128mm, height: 96mm, margin: 0pt)[
  #if title != none [
    #block(width: 100%, inset: (x: 3mm, top: 3.5mm, bottom: 1mm))[
      #text(fill: structure, size: 14pt, weight: "bold")[#title]
      #if subtitle != none [ \ #text(fill: structure, size: 8.5pt)[#subtitle] ]
    ]
  ]
  #pad(x: 3mm, body)
]

#let bblock(title, body, color: structure) = block(width: 100%, breakable: false, clip: true, radius: 2pt, stroke: 0.4pt + color.lighten(55%))[
  #block(width: 100%, fill: color, inset: (x: 5pt, y: 3pt))[#text(fill: white, weight: "bold", size: 9pt)[#title]]
  #block(width: 100%, fill: color.lighten(90%), inset: 5pt, spacing: 0pt)[#body]
]

// ------------------------------------------------------------------ outils de dessin
// place `body` centré sur le point (x, y), mesuré depuis le coin haut gauche du conteneur
#let at(x, y, body) = place(top + left, dx: x, dy: y, box(width: 0pt, height: 0pt, place(center + horizon, body)))
#let at2(x, y, body) = place(top + left, dx: x, dy: y, body)

#let node(body, size: 11pt) = box(stroke: 0.5pt, radius: 3pt, inset: 3pt, text(size: size, body))

#let checkmark(sz) = box(width: sz, height: sz, {
  let st = (paint: black, thickness: 1.2pt, cap: "round")
  place(line(start: (5%, 55%), end: (38%, 95%), stroke: st))
  place(line(start: (38%, 95%), end: (95%, 5%), stroke: st))
})

// « switch ocg with mark on={mark}{…} » : une case qui bascule `toggle` (un nom ou une liste de noms)
// et qui affiche une coche tant que le calque `mark` est visible
#let cbox(toggle, mark: auto, size: 4mm, radius: 1mm, fill: white, shadow: true) = {
  let names = if type(toggle) == str { (toggle,) } else { toggle }
  let mk = if mark == auto { names.first() } else { mark }
  box(width: size, height: size, {
    if shadow { place(top + left, dx: 0.6mm, dy: 0.6mm, box(width: size, height: size, radius: radius, fill: black.transparentize(55%))) }
    ocg-zone-all(mode: "toggle", names: names, box(width: size, height: size, radius: radius, stroke: 1pt, fill: fill))
    place(center + horizon, ocg-when(mk, checkmark(size * 0.8)))
  })
}

#let mix50(c) = color.mix((c, 50%), (white, 50%), space: rgb)

// ================================================================== 1. ocgx : exemple simple
#slide(
  title: [Typst, OCG & figures: `Millefeuille`],
  subtitle: [adapted from the `ocgx` demo by Paul #smallcaps[Gaborit] with help of Paul #smallcaps[Isambert]],
)[
  #bblock(color: alert, "PDF readers")[
    To fully enjoy this demonstration, use _Adobe Reader_, _Foxit Reader_ or _Firefox_!
  ]
  #v(2mm)
  #grid(columns: (0.6fr, 0.4fr), column-gutter: 3mm,
    bblock("Simple example: code")[
      #set text(size: 7pt)
      ```typ
      #ocg-layer("refmyfirstocg", on: true)[
        Some content...
      ]

      #ocg-zone("refmyfirstocg",
        text(fill: red)[Click me!])
      ```
    ],
    bblock("Simple example: result")[
      #ocg-layer("refmyfirstocg", on: true)[
        Some content...
      ]

      #ocg-zone("refmyfirstocg", text(fill: red)[Click me!])
    ],
  )
]

// ================================================================== 2. premier exemple de figure
#slide(title: [First example with shapes])[
  #align(center, box(width: 5cm, height: 3.1cm, {
    let (ox, oy) = (1cm, 0.5cm)
    ocg-layer("toto", on: true, {
      at2(ox, oy, circle(radius: 10pt, fill: orange, stroke: none))
      at2(ox, oy + 1cm, ocg-zone-all(mode: "off", names: ("toto",), node(size: 9pt)[Hide]))
      at2(ox + 2cm, oy + 1cm, ocg-zone("toto", node(size: 9pt)[Switch]))
    })
    at2(ox, oy + 2cm, ocg-zone-all(mode: "on", names: ("toto",), text(size: 9pt, fill: red)[Show]))
  }))

  #list(
    ocg-zone("toto")[
      #set text(size: 14pt, fill: red)
      A very long phrase to show that a link can be on multiple lines... #parbreak() And with two paragraphs!
    ],
    [The "Switch" button is *always* usable!],
  )
]

// ================================================================== 3. une pile ordonnée
#slide(title: [An ordered stack])[
  #align(center, {
    let s = 0.85
    let cols = (rgb("#ff0000"), rgb("#ff8000"), rgb("#ffff00"), rgb("#bfff00"), rgb("#00ffff"), rgb("#0000ff"), rgb("#800080"))
    box(width: 8cm, height: 5.1cm, {
      let (ox, oy) = (4cm + 0.3cm * s, 2.55cm)
      for c in range(1, 8) {
        let rad = 8 - c
        let (w, h) = (1.1 * rad * s * 1cm, 0.9 * rad * s * 1cm)
        let cx = ox - 0.3cm * c * s
        let num = if calc.odd(c) { 1 } else { 2 }
        // une même OCG (s1 ou s2) apparaît à plusieurs endroits de la pile : l'ordre d'empilement est conservé
        ocg-layer("s" + str(num), on: true, {
          at(cx + 1mm, oy + 1mm, ellipse(width: w, height: h, fill: black.transparentize(55%), stroke: none))
          at(cx, oy, ellipse(width: w, height: h, stroke: 1pt, fill: color.mix((cols.at(c - 1), 70%), (white, 30%), space: rgb)))
          at(cx + w / 2 - 3pt - 6pt, oy, circle(radius: 6pt, inset: 0pt, stroke: none, fill: white.transparentize(50%), align(center + horizon, text(size: 7pt)[S#num])))
        })
      }
    })
  })
  #v(-1mm)
  #align(center, stack(dir: ttb, spacing: 3pt,
    box[#cbox("s1", size: 4mm, radius: 2mm, fill: mix50(rgb("#bfff00"))) #h(1mm) Switch S1],
    box[#cbox("s2", size: 4mm, radius: 2mm, fill: mix50(rgb("#bfff00"))) #h(1mm) Switch S2],
  ))
]

// ================================================================== 4. modèles de couleurs RGB et CMY
#let model-diagram(prefix, label, colors, ox, oy) = {
  let pol(angle, r) = (r * calc.cos(angle * 1deg), -r * calc.sin(angle * 1deg))
  at(ox, oy + pol(90, 25mm).at(1), text(size: 10pt)[#label])
  // remplissages semi-transparents : un calque par cercle, sous les contours
  for (name, angle, col) in colors {
    let (dx, dy) = pol(angle, 5mm)
    ocg-layer(prefix + name, on: true, at(ox + dx, oy + dy, circle(radius: 10mm, stroke: none, fill: col.transparentize(50%))))
  }
  for (name, angle, col) in colors {
    let (dx, dy) = pol(angle, 5mm)
    at(ox + dx, oy + dy, circle(radius: 10mm, stroke: 1pt, fill: none))
  }
  for (name, angle, col) in colors {
    let (dx, dy) = pol(angle, 20mm)
    at(ox + dx, oy + dy, cbox(prefix + name, size: 3mm, radius: 1mm, fill: col.transparentize(50%)))
  }
}

// (rgb("#00ffff"), 50%)
#let rgbs = (("red", 0, rgb(100%, 0%, 0%)), ("yellow", 60, rgb(100%, 100%, 0%)), ("green", 120, rgb(0%, 100%, 0%)),
  ("cyan", 180, rgb(0%, 100%, 100%)), ("blue", 240, rgb(0%, 0%, 100%)), ("magenta", 300, rgb(100%, 0%, 100%)))
  
#let cmys = (("red", 0, cmyk(0%, 100%, 100%, 0%)), ("yellow", 60, cmyk(0%, 0%, 100%, 0%)), ("green", 120, cmyk(100%, 0%, 100%, 0%)),
  ("cyan", 180, cmyk(100%, 0%, 0%, 0%)), ("blue", 240, cmyk(100%, 100%, 0%, 0%)), ("magenta", 300, cmyk(0%, 100%, 0%, 0%)))
// Typst n'autorise pas la transparence sur une couleur CMJN (cmyk) : on utilise ici des valeurs RVB qui
// approchent les teintes que donnent les encres CMJN à l'écran (la démo LaTeX utilise des couleurs cmyk).
#let cmys = (("red", 0, rgb("#ed1c24")), ("yellow", 60, rgb("#fff200")), ("green", 120, rgb("#00a651")),
  ("cyan", 180, rgb("#00aeef")), ("blue", 240, rgb("#2e3192")), ("magenta", 300, rgb("#ec008c")))


#slide(title: [RGB and CMY-like color models])[
  #box(width: 100%, height: 62mm, {
    [Typst doesn't allow transparency for `cmyk` colors, so the colors on the right are `RGB` (close to the original `cmyk` ones).]
    let (ox, oy) = (25mm, 41mm)
    model-diagram("RGB", "RGB color", rgbs, ox, oy)
    model-diagram("CMY", " \"CMY\" color", cmys, ox + 70mm, oy)

    // boutons de groupes, au milieu
    let group-a = ("red", "green", "blue")
    let group-b = ("cyan", "magenta", "yellow")
    let names(g) = g.map(n => "RGB" + n) + g.map(n => "CMY" + n)
    let gbtn(mode, g, label) = ocg-zone-all(mode: mode, names: names(g),
      box(fill: white, stroke: 0.5pt, radius: 1mm, inset: 1mm, text(size: 6pt)[#label]))
    let heading(t) = text(size: 6pt)[#t]
    place(top + left, dx: ox + 35mm - 15mm, dy: oy - 20mm, box(width: 30mm, align(center, stack(dir: ttb, spacing: 0.5mm,
      heading[Toggle groups],
      gbtn("toggle", group-a, [red, green, blue]),
      gbtn("toggle", group-b, [cyan, magenta, yellow]),
      heading[Show groups],
      gbtn("on", group-a, [red, green, blue]),
      gbtn("on", group-b, [cyan, magenta, yellow]),
      heading[Hide groups],
      gbtn("off", group-a, [red, green, blue]),
      gbtn("off", group-b, [cyan, magenta, yellow]),
    ))))
  })
]

// ================================================================== 5 et 6. fonds en mosaïque (cigale)
// motifs vectoriels remplaçant les fichiers images (curtain1.png… mosaic4.png)
#let band(w, h, c) = box(width: w, height: h, fill: gradient.linear(dir: ltr, (c.transparentize(100%), 0%), (c.transparentize(35%), 50%), (c.transparentize(100%), 100%)))
#let curtain1 = (32.7pt, 96mm, band(32.7pt, 96mm, rgb("#d03030")))
#let curtain2 = (90pt, 96mm, band(90pt, 96mm, rgb("#3050d0")))
#let curtain3 = (210.9pt, 96mm, band(210.9pt, 96mm, rgb("#30a030")))
#let mosaic1 = (30pt, 30pt, box(width: 30pt, height: 30pt, align(center + horizon, rotate(45deg, rect(width: 14pt, height: 14pt, stroke: none, fill: rgb("#d03030").transparentize(35%))))))
#let mosaic2 = (70pt, 70pt, box(width: 70pt, height: 70pt, align(center + horizon, circle(radius: 24pt, fill: none, stroke: 5pt + rgb("#3050d0").transparentize(40%)))))
#let mosaic3 = (110pt, 110pt, box(width: 110pt, height: 110pt, align(center + horizon, polygon.regular(vertices: 3, size: 62pt, stroke: none, fill: rgb("#30a030").transparentize(45%)))))
#let mosaic4 = (110pt, 110pt, box(width: 110pt, height: 110pt, align(center + horizon, {
  rect(width: 60pt, height: 14pt, stroke: none, fill: rgb("#e0a000").transparentize(35%))
  place(center + horizon, rect(width: 14pt, height: 60pt, stroke: none, fill: rgb("#e0a000").transparentize(35%)))
})))

#let tile-slide(name, url, ltx-url, tiles) = page(width: 128mm, height: 96mm, margin: 0pt, {
  for (pic, (w, h, art)) in tiles {
    place(top + left, ocg-layer(pic, on: true, rect(width: 128mm, height: 96mm, stroke: none, fill: tiling(size: (w, h), art))))
  }
  align(center + horizon, stack(dir: ttb, spacing: 1em,
    block(fill: white.transparentize(25%), radius: 2mm, inset: 3mm, align(center, {
      text(size: 20pt)[#name] + linebreak()
      text(size: 5.5pt, weight: "bold")[#link(url)] + linebreak()
      text(size: 5.5pt, weight: "bold")[(LaTeX #link(ltx-url))]
    })),
    ..tiles.map(((pic, _)) => box(width: 3cm, fill: black.transparentize(50%), inset: 3pt, align(center, text(fill: white, weight: "bold")[#h(5mm)#pic]))
      + place(left + horizon, dx: 5.2cm, cbox(pic, size: 3mm, radius: 1mm, fill: white.transparentize(50%)))),
  ))
})

#tile-slide("The Big Show",
  "http://designfestival.com/the-cicada-principle-and-why-it-matters-to-web-designers/",
  "http://latex-community.org/know-how/433-tiled-backgrounds",
  (("curtain1", curtain1), ("curtain2", curtain2), ("curtain3", curtain3)))

#tile-slide("Mosaic",
  "http://designfestival.com/cicada/break-it-down/?id=95",
  "http://latex-community.org/know-how/433-tiled-backgrounds",
  (("mosaic1", mosaic1), ("mosaic2", mosaic2), ("mosaic3", mosaic3), ("mosaic4", mosaic4)))

// ================================================================== 7 et 8. microtype
#let sample-text = [Margin kerning is the adjustments of the characters at the margins of a typeset text. A simplified employment of margin kerning is hanging punctuation. Margin kerning is needed for optical alignment of the margins of a typeset text, because mechanical justification of the margins makes them look rather ragged. Some characters can make a line appear shorter to the human eye than others. Shifting such characters by an appropriate amount into the margins would greatly improve the appearance of a typeset text.]

// protrusion = text(overhang: …) ; expansion = marges de manœuvre sur l'espacement des lettres (par.justification-limits)
#let sample(protrusion, expansion) = box(width: 11cm, inset: (x: 1.5cm, y: 1cm), fill: yellow.lighten(80%), stroke: 0.5pt + gray, {
  set text(size: 9pt, overhang: protrusion)
  set par(justify: true, justification-limits: if expansion {
    (spacing: (min: 100%, max: 150%), tracking: (min: -0.01em, max: 0.02em))
  } else {
    (spacing: (min: 100%, max: 150%), tracking: (min: 0em, max: 0em))
  })
  sample-text
})

#let mt-checks(prot-toggle, prot-mark, exp-toggle, exp-mark) = [
  Typography:
  #cbox(prot-toggle, mark: prot-mark, size: 3.5mm, radius: 1.75mm, fill: color.mix((white, 50%), (rgb("#00ffff"), 50%), space: rgb)) with protrusion (`text.overhang`)
  #cbox(exp-toggle, mark: exp-mark, size: 3.5mm, radius: 1.75mm, fill: color.mix((white, 50%), (rgb("#00ffff"), 50%), space: rgb)) with expansion (`par.justification-limits`)
]

// ---- 7. première version, sans hiérarchie : une variante est visible si DEUX calques le sont (ET)
#slide(title: [Typography demo])[// (first version without hierarchy)
  // déclaration des quatre calques (leur état initial) ; aucun contenu
  #ocg-layer("protrusion", on: true, [])
  #ocg-layer("no-protrusion", on: false, [])
  #ocg-layer("expansion", on: true, [])
  #ocg-layer("no-expansion", on: false, [])
  #align(center, box(width: 11cm, height: 5.5cm, {
    place(top + left, ocg-when(ocg-all("protrusion", "expansion"), sample(true, true)))
    place(top + left, ocg-when(ocg-all("protrusion", "no-expansion"), sample(true, false)))
    place(top + left, ocg-when(ocg-all("no-protrusion", "expansion"), sample(false, true)))
    place(top + left, ocg-when(ocg-all("no-protrusion", "no-expansion"), sample(false, false)))
  }))
  #mt-checks(("protrusion", "no-protrusion"), "protrusion", ("expansion", "no-expansion"), "expansion")
]

// ---- 8. seconde version, avec hiérarchie : « with expansion » est un calque enfant de « with protrusion »
// #slide(title: [Typography demo (second version with hierarchy)])[
//   #ocg-layer("pro", on: true, [])
//   #ocg-layer("no-pro", on: false, [])
//   #align(center, box(width: 11cm, height: 5.5cm, {
//     place(top + left, ocg-layer("pro-exp", parent: "pro", on: true, sample(true, true)))
//     place(top + left, ocg-layer("pro-no-exp", parent: "pro", on: false, sample(true, false)))
//     place(top + left, ocg-layer("no-pro-exp", parent: "no-pro", on: true, sample(false, true)))
//     place(top + left, ocg-layer("no-pro-no-exp", parent: "no-pro", on: false, sample(false, false)))
//   }))
//   #mt-checks(("pro", "no-pro"), "pro", ("pro-exp", "pro-no-exp", "no-pro-exp", "no-pro-no-exp"), "pro-exp")
// ]