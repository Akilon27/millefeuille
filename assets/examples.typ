// examples.typ — every mechanism of ocg_en.typ and annot_en.typ, one example per function and per option.
//
// Compilation and post-processing:
//   typst compile examples.typ examples.pdf
//   python ocgpp_en.py examples.pdf examples-ocg.pdf --scope explicit --layers-panel
//
// Each example shows its code (on the left, or above when it is too wide) and its result. The code shown is exactly the
// code that is run (`eval`, with every function of ocg_en.typ and annot_en.typ): it can be copied as it is.
// `btn[…]` is a simple frame used as a button.
//
// Readers: Acrobat Reader runs everything; Firefox almost everything (no hover, no panel);
// Foxit: everything except exclusivity of radio groups in the panel. See the manual, section "Readers".
// Each layer name below is unique (prefixed with the section number) except in section 14
// (scopes), which deliberately reuses the same names.
// Section 16: gapinline and ocg-zone-cue; section 17: the parent: parameter ("child" layers); section 21: correction-flow.
// Sections 18 and 19: sortable table (ocg-sort-table) and annotations (annot_en.typ).

#import "/ocg_en.typ": *
#import "/ocg_en.typ" as ocg-module
#import "/annot_en.typ" as annot-module
#import "@preview/cetz:0.5.2"
#import "@preview/fletcher:0.5.8" as fletcher: node, edge

#set page(paper: "a4", margin: (x: 2cm, y: 1.8cm), numbering: "1",
  foreground: render-correction-overlays(),
  footer: context align(center, text(size: 8pt, fill: gray)[millefeuille examples — page #counter(page).display()]))
#set text(lang: "en", size: 10.5pt)
#set par(justify: false, leading: 0.6em)
#set heading(numbering: "1.")
#show heading.where(level: 1): set block(above: 1.8em, below: 0.7em)


#let btn(x) = box(inset: 4pt, stroke: 0.5pt, x)
#let note(x) = block(inset: 6pt, fill: luma(240), radius: 3pt, width: 100%, text(size: 9pt)[#x])

// Functions available in the code of the examples.
#let base-scope = dictionary(ocg-module) + dictionary(annot-module) + (btn: btn, cetz: cetz)
#let _frame = 0.4pt + luma(215)

// Caption of an example.
#let _caption(caption) = if caption != none {
  block(above: 1em, below: 0.4em, sticky: true, text(size: 9pt, style: "italic", fill: luma(80), caption))
}

// Example: the code on the left and its result on the right; one under the other if the code is too wide
// (`side: "stack"` or `"side"` to force the layout). The code is the code that is run.
#let example(code, caption: none, scope: (:), side: auto) = {
  let src = code.text
  let result = eval(src, mode: "markup", scope: base-scope + scope)
  let code-text = text(size: 8pt, raw(src, lang: "typ", block: false))
  let code-block = block(width: 100%, fill: luma(246), inset: 6pt, radius: 3pt, stroke: _frame, breakable: true, code-text)
  let result-block = block(width: 100%, inset: 6pt, stroke: _frame, radius: 3pt, breakable: false, result)
  _caption(caption)
  if side == "stack" {
    block(breakable: true, { set block(spacing: 3pt); code-block; result-block })
  } else {
    layout(size => {
      let wide = measure(code-text).width + 12pt > (size.width - 8pt) / 2
      if (if side == auto { not wide } else { side == "side" }) {
        grid(columns: (1fr, 1fr), column-gutter: 8pt, align: top, code-block, result-block)
      } else {
        block(width: 100%, { set block(spacing: 3pt); code-block; result-block })
      }
    })
  }
}

// Page-level example (the code can contain `page`, `pagebreak`…): the code, then its result without a frame.
#let example-page(code, caption: none, scope: (:)) = {
  let src = code.text
  _caption(caption)
  block(width: 100%, fill: luma(246), inset: 6pt, radius: 3pt, stroke: _frame, breakable: false,
    text(size: 8pt, raw(src, lang: "typ", block: false)))
  eval(src, mode: "markup", scope: base-scope + scope)
}


#align(center)[
  #underline(stroke: red, offset: 2pt, text(size: 20pt, weight: "bold")[Examples: PDF layers with `millefeuille`]) \
  #text(fill: gray)[one example per function and per option]
]

#note[
  *How to use.* This PDF is produced by Typst, then transformed by `ocgpp_en.py`: the marked contents become real layers (OCGs),
  the framed zones become buttons, and the annotations are created. The Layers panel of your reader lists the layers; the buttons
  only work in the post-processed PDF. Each example shows its code and its result.
]


= Simple layer and button: `ocg-layer`, `ocg-zone`

A *layer* is content that can be shown or hidden; a *zone* is the button that toggles it. A layer reserves its room: put it in a `box` of the size you want.

#example(```typ
*Exercise.* What is the area of a square with a 4 cm side?

#box(width: 100%, height: 1.3em,
  ocg-layer("s1-hint", text(red)[Hint: area = side × side.]))
#box(width: 100%, height: 1.3em,
  ocg-layer("s1-reminder", on: true,
    text(blue)[Reminder: 1 cm² is the area of a square with a 1 cm side.]))

#ocg-zone("s1-hint", btn[Hint])
#ocg-zone("s1-reminder", btn[Reminder])
```, caption: [The layer "s1-hint" is hidden on opening; "s1-reminder" is visible (`on: true`).])


= Hideable answers: `gap`, `correction-ocg`

`gap` reserves the room of an answer (clickable dots); `correction-ocg` reserves the space of a block, itself clickable even when hidden.

#example(```typ
Compute: $12 + 7 =$ #gap[$19$] \
$5 times 6 =$ #gap(c: blue)[$30$]
```, caption: [One gap per answer; `c` changes the colour of the dots.])

#example(```typ
Solve $2x + 6 = 12$. \
First $2x =$ #gap(name: "s2-eq")[$6$], \
so $x =$ #gap(name: "s2-eq")[$3$].
```, caption: [Two gaps with the same name share the layer: a click on one shows the other.])

#example(```typ
Solve $3x - 5 = 2x + 4$.

#correction-ocg(name: "s2-sol")[
  #text(red)[*Solution:* $3x - 2x = 4 + 5$, so $x = 9$.]
]
#ocg-zone("s2-sol", btn[Show the solution])
```, caption: [A click on the reserved blank also shows the solution.])

#example(```typ
#correction-ocg(name: "s2-over", overlay: true,
  fill: rgb("#fff8f6"))[
  #block(inset: 5pt, stroke: 0.6pt + red)[
    #text(red)[*Solution:* $x = 9$.]]
]
This text follows the `correction-ocg` call: while the solution is hidden it reads normally; as soon as it is shown, it covers the text. \
#ocg-zone("s2-over", btn[Show / hide])
```, caption: [Overlay mode (`overlay: true`): the correction reserves no space; it covers what follows, with an opaque `fill`.])


= Several layers at once: `ocg-zone-all`

#example(```typ
#let line(name, text) = box(width: 100%, height: 1.2em,
  ocg-layer(name, text))
#line("s3-hyp")[*Hypothesis:* ABC is right-angled at A, AB = 3, AC = 4.]
#line("s3-calc")[*Computation:* $B C^2 = 3^2 + 4^2 = 25$.]
#line("s3-concl")[*Conclusion:* $B C = 5$.]

#let all = ("s3-hyp", "s3-calc", "s3-concl")
#ocg-zone-all(mode: "on", names: all, btn[Show all])
#ocg-zone-all(mode: "off", names: all, btn[Hide all])
#ocg-zone-all(mode: "toggle", names: all, btn[Invert])
#ocg-zone-all(mode: "on", names: ("s3-hyp", "s3-concl"),
  btn[Hypothesis and conclusion])
```)

#note[Without `names`, the action targets all the layers of the document (or those of the current scope). In "toggle" mode, layers in different states stay different.]


= Radio groups: `ocg-radio`, `ocg-cycle`

Only one of the three lines is visible at a time. The group is called "s4" (`group:`).

#example(```typ
Three methods to solve $x^2 - 4 = 0$:
#ocg-radio("s4-fact", "s4-iso", "s4-delta", group: "s4")
#let line(name, text, ..args) = box(width: 100%, height: 1.2em,
  ocg-layer(name, text, ..args))
#line("s4-fact", on: true)[Factorise: $(x - 2)(x + 2) = 0$.]
#line("s4-iso")[Isolate: $x^2 = 4$, so $x = plus.minus 2$.]
#line("s4-delta")[Discriminant: $Delta = 16 > 0$.]

#ocg-cycle("s4", "s4-fact", btn[Factorise])
#ocg-cycle("s4", "s4-iso", btn[Isolate])
#ocg-cycle("s4", "s4-delta", btn[Discriminant])
#ocg-zone-all(mode: "off", names: ("s4-fact", "s4-iso", "s4-delta"),
  btn[None])
```)

#example(```typ
#let line(name, text, ..args) = box(width: 100%, height: 1.2em,
  ocg-layer(name, text, ..args))
#line("s4b-q", on: true)[Question: what is $7 times 8$?]
#line("s4b-r")[Answer: $56$.]

#ocg-cycle("s4b", "s4b-q", btn[Question])
#ocg-cycle("s4b", "s4b-r", btn[Answer])
```, caption: [Group created by `ocg-cycle` alone (without `ocg-radio`): the group "s4b" exists because these two buttons name it.])


= Stepping through layers: `ocg-goto`, `ocg-step-zone`, `ocg-stepper`, `ocg-switch`

#example(```typ
#let step(name, text) = box(width: 100%, height: 1.2em,
  ocg-layer(name, text))
Solve $3x - 5 = 2x + 4$:
#step("s5-1")[① Collect: $3x - 2x = 4 + 5$.]
#step("s5-2")[② Simplify: $x = 9$.]
#step("s5-3")[③ Check: $3 times 9 - 5 = 22 = 2 times 9 + 4$.]

#let steps = ("s5-1", "s5-2", "s5-3")
*ocg-goto*: show the first $k$ steps.
#ocg-goto(steps, 0, btn[0]) #ocg-goto(steps, 2, btn[1–2])
#ocg-goto(steps, "s5-3", btn[1–3])

*ocg-stepper* (cumulative, with loop and "Previous"):
#ocg-stepper(steps, prev: true)

*ocg-step-zone* alone, on another button:
#ocg-step-zone(steps, btn[Next ▶])
```, side: "stack")

#example(```typ
#ocg-stepper(("s5b-1", "s5b-2", "s5b-3"), mode: "replace",
  loop: false, prev: true)

#let variant(name, x) = box(width: 100%, height: 1.2em, ocg-layer(name, x))
#variant("s5b-1")[Variant 1: $x^2 = 4$]
#variant("s5b-2")[Variant 2: $(x - 2)(x + 2) = 0$]
#variant("s5b-3")[Variant 3: $x = plus.minus 2$]
```, caption: [Exclusive mode, without loop: one variant at a time, and the last one is final.])

#example(```typ
#ocg-switch(
  name: "s5-switch",
  box(inset: 4pt, stroke: 0.5pt + gray)[
    *State 1/3:* expand $(x - 2)(x + 2)$ (click for the hint)],
  box(inset: 4pt, stroke: 0.5pt + blue)[
    *State 2/3:* hint, identity $(a - b)(a + b)$],
  box(inset: 4pt, stroke: 0.5pt + red)[
    *State 3/3:* answer $x^2 - 4$ (click to go back to 1/3)],
)
```, caption: [`ocg-switch` reserves the space of the largest content and cycles through the states on click, directly on the zone (looping).])


= Numbered steps (Beamer style): `ocg-steps`, `ocg-uncover`, `ocg-only`

#example(```typ
#ocg-steps("s6", 4)
#ocg-uncover("s6", 1)[L1. From step 1 (so always)] \
#ocg-uncover("s6", 2)[L2. From step 2 on] \
#ocg-only("s6", 3)[L3. Only at step 3] \
#ocg-uncover("s6", "2-3")[L4. Steps 2 to 3] \
#ocg-uncover("s6", ("1-1", "4-"))[L5. Steps 1 and 4] \
#ocg-uncover("s6", "-2")[L6. Up to step 2]

#ocg-steps-nav("s6", prev: true)
#ocg-steps-goto("s6", 1, btn[→ 1]) #ocg-steps-goto("s6", 4, btn[→ 4])
```)

#note[A lone integer means "from this step on" for `ocg-uncover`, and "this step" for `ocg-only`. The steps are layers "s6-1" … "s6-4", visible in the panel.]


= Conditional content: `ocg-when`

Layers A and B are two small labels; the lines depend on their state.

#example(```typ
#box(width: 3cm, height: 1.2em, ocg-layer("s7-A", on: true, text(red)[A shown]))
#box(width: 3cm, height: 1.2em, ocg-layer("s7-B", text(blue)[B shown]))
#ocg-zone("s7-A", btn[A]) #ocg-zone("s7-B", btn[B])

#ocg-when(ocg-all("s7-A", ocg-not("s7-B")))[1. visible if A and not B] \
#ocg-when(ocg-any("s7-A", "s7-B"))[2. visible if A or B] \
#ocg-when(ocg-not(ocg-any("s7-A", "s7-B")))[3. visible if neither A nor B] \
#ocg-when(ocg-not(ocg-all("s7-A", "s7-B")))[4. visible if not (A and B)]
```)


= Hover: `ocg-hover`, `hover-word`, `hover-phrase`

#note[Hover only works in Acrobat and Foxit (see the manual, "Readers").]

#example(```typ
#box(width: 100%, height: 1.2em,
  ocg-layer("s8-hint", text(red)[Hint: think about the height.]))
#ocg-hover("s8-hint", btn[Hover to see the hint])

#box(width: 100%, height: 1.2em,
  ocg-layer("s8-defn", on: true,
    [*Definition:* a square has four equal sides.]))
#ocg-hover("s8-defn", mode: "hide", btn[Hover to hide])
```, caption: [`mode: "show"` shows the layer during hover; `mode: "hide"` hides it during hover.])

#example(```typ
Hover over each word to read the sentence:
#hover-phrase("The angles of a triangle add up to 180°.")

The result is #hover-word[$x = 9$].
```, caption: [`hover-word` reveals a word (or a formula); `hover-phrase` makes one `hover-word` per word. The layers are named automatically ("hw-1", "hw-2"…).])

#example(```typ
#hover-phrase("This sentence disappears word by word.", mode: "hide")

Definition: a #hover-word(mode: "hide", name: "s8-square")[square]
is a quadrilateral with four equal sides and four right angles.
```, caption: [`hide` mode: the word is visible on opening and disappears during hover (useful for a self-test: recall the word).])


= CeTZ figures: `ocg-canvas`, `ocg-group`

The points are variables (the midpoint and the foot of the altitude are computed): changing `A`, `B` or `C` redraws the whole figure.

#example(```typ
#let (A, B, C) = ((0, 0), (5, 0), (1.5, 3))
#let H = (C.at(0), 0)                  // foot of the altitude from C
#let M = ((A.at(0) + B.at(0)) / 2, 0)  // midpoint of [AB]

#ocg-canvas(cetz, length: 0.8cm, on: ("s9-altitude",), {
  import cetz.draw: *
  line(A, B, C, close: true, stroke: 1.2pt)
  content(A, $A$, anchor: "north-east", padding: 0.15)
  content(B, $B$, anchor: "north-west", padding: 0.15)
  content(C, $C$, anchor: "south", padding: 0.15)
  ocg-group("s9-altitude", {
    line(C, H, stroke: (paint: blue, thickness: 1.5pt))
    line((H.at(0) + 0.3, 0), (H.at(0) + 0.3, 0.3), (H.at(0), 0.3),
      stroke: 0.6pt + blue)                       // right angle
    content(H, text(blue)[$H$], anchor: "north", padding: 0.15)
  })
  ocg-group("s9-median", {
    line(C, M, stroke: (paint: red, thickness: 1.5pt))
    content(M, text(red)[$M$], anchor: "north", padding: 0.15)
  })
  ocg-group("s9-bisector", line((M.at(0), -0.5), (M.at(0), 3.4),
    stroke: (paint: green.darken(20%), dash: "dashed")))
})
#ocg-cycle("s9", "s9-altitude", btn[Altitude])
#ocg-cycle("s9", "s9-median", btn[Median])
#ocg-cycle("s9", "s9-bisector", btn[Perpendicular bisector of [AB]])
#ocg-zone-all(mode: "off", names: ("s9-altitude", "s9-median", "s9-bisector"),
  btn[None])
```, side: "stack")


= Fletcher diagrams: `ocg-fletcher`

#example(```typ
#ocg-fletcher(fletcher, spacing: (3cm, 1.2cm), node-stroke: 0.6pt,
  node((0, 0), [Problem], name: <fa>),
  node((1, 0), [Method], name: <fb>),
  edge(<fa>, <fb>, "->"),
  ..ocg-group("s10-compute",
    node((2, 0), [Computation], name: <fc>),
    edge(<fb>, <fc>, "->", [then])),
  ..ocg-group("s10-check",
    node((1, 1), [Check], name: <fd>, fill: yellow.lighten(60%)),
    edge(<fb>, <fd>, "->", bend: 20deg)),
)
#ocg-zone("s10-compute", btn[Computation]) #ocg-zone("s10-check", btn[Check])
```, side: "stack", scope: (fletcher: fletcher, node: node, edge: edge))


= Custom figure: `ocg-passes`

Any figure that can be "hidden" without moving it can have layers: the function receives `none` for the background or the name of a layer, and must produce figures of the same size.

#example(```typ
#ocg-passes(("s11-circle", "s11-square"), target => {
  set align(horizon)
  let show-if(name, x) = if target == name { x } else { hide(x) }
  box(width: 7cm, height: 1.6cm, stroke: 0.5pt + gray, stack(dir: ltr,
    spacing: 1cm,
    h(0.5cm),
    show-if("s11-circle", circle(radius: 0.6cm, fill: aqua)),
    show-if("s11-square", rect(width: 1.2cm, height: 1.2cm, fill: orange)),
    [background]))
})
#ocg-zone("s11-circle", btn[Circle]) #ocg-zone("s11-square", btn[Square])
```)


= Printing, display, export: `printocg`, `viewocg`, `exportocg`

Three parameters (values: `"ifvisible"` by default, `"always"`, `"never"`) available for `ocg-layer`, `gap`, `gapinline`, `correction-ocg`, `correction-flow`, `ocg-canvas`, `ocg-fletcher` and `ocg-passes`.

#example(```typ
#let line(name, text, ..args) = box(width: 100%, height: 1.2em,
  ocg-layer(name, text, ..args))
#line("s12-always", printocg: "always")[
  A. Hidden on screen, always printed]
#line("s12-never", on: true, printocg: "never")[
  B. Shown, never printed]
#line("s12-opening", viewocg: "always")[
  C. Hidden, but shown on opening (`viewocg`)]
#line("s12-export", on: true, exportocg: "never")[
  D. Shown, excluded from export (`exportocg`)]

#ocg-zone("s12-always", btn[A]) #ocg-zone("s12-never", btn[B])
```)

#note[To force these states without touching the document: `--print-on`, `--print-off`, `--view-on`, … (see the manual).]


= Links coloured on screen: `ocg-link`, `ocg-colorlinks`, `ocg-link-inline`

Equivalent of `ocgcolorlinks`: the link is highlighted on screen (colour, frame) but printed with the normal look of the text.

#example(```typ
#ocg-link("https://typst.app")[typst.app] \
#ocg-link("https://www.ctan.org", color: none,
  stroke: 0.6pt + green.darken(30%), fill: green.lighten(85%))[
  frame only, text unchanged] \
#ocg-link("https://example.org", print-stroke: 0.4pt + black)[
  coloured on screen, framed when printed]
```, caption: [`ocg-link`: individual link (the box does not break at the end of a line).])

#example(```typ
#ocg-link("https://typst.app", color: red, url-color: green)[
  address (green)] and
#ocg-link(<s13-target>, color: red, url-color: green)[
  internal link (red)] to #box[the target] <s13-target>
```, caption: [The parameters `url-color`, `url-stroke`, `url-fill`, `url-print-stroke` give another look to links to an address (destination of type string); internal links keep `color`, `stroke`… (`auto`: same values).])

#example(```typ
#block(width: 7.5cm)[
  See #ocg-link-inline("https://typst.app/docs",
    stroke: 0.5pt + blue, radius: 2pt)[the Typst documentation, whose title
    is long enough to wrap onto the next line] for the rest.
]
```, caption: [`ocg-link-inline`: *breakable* link. The text stays in the flow (a single copy); the frame, background and line are drawn line by line by the post-processor.])

#example(```typ
#[
  #show: ocg-colorlinks.with(inline: true, color: blue,
    stroke: 0.5pt + blue, url-stroke: none, url-line: 0.6pt + green)
  #block(width: 7.5cm)[
    An address: #link("https://typst.app/docs")[the Typst documentation,
    whose title is long enough to wrap onto the next line], and an internal link:
    #link(<s13b-target>)[to the target]. #h(1fr) #box[Target] <s13b-target>
  ]
]
```, caption: [Rule for a whole block: with `inline: true`, every `link` becomes an `ocg-link-inline` (green line under addresses, blue frame for internal links).])

#note[`ocg-link-inline` needs an up-to-date post-processor: without it, the link does nothing. Its text colour also applies when printing (there is only one copy of the text); the frame, background and line, however, are not printed.]


= Namespaces: `ocg-scope`

The same code is used for two exercises, with the same names "sol" and "e1". Without an option they would be shared; with `--scope explicit` (or `--scope page`), each exercise is independent.

#example(```typ
#let exercise(title, computation, answer) = [
  *#title*: #computation #gap[#answer]
  #box(width: 3.5cm, height: 1.2em,
    ocg-layer("sol", text(red)[solution of #title]))
  #ocg-zone("sol", btn[solution])
  #ocg-zone-all(mode: "on", btn[Show all (this exercise)])
]
#ocg-scope("exo1", exercise("Exercise 1", $2 + 3 =$, $5$))

#ocg-scope("exo2", exercise("Exercise 2", $4 times 3 =$, $12$))

#ocg-zone-all(mode: "off", btn[Hide all (whole document)])
```, side: "stack")


= Gaps in a code block: `code-gap`, `code-gaps`

Options of `code-gap`: `marker` (the delimiter, "@@" by default) and those of `gap` (`name`, `on`, `c`, `printocg`…). Syntax highlighting is applied piece by piece. `gap(maths: false)` typesets the answer as text or code; `numbers: true` numbers the lines in the page margin.

#example(````typ
#code-gap(
  ```python
def square(x):
    return @@x * x@@

for n in range(@@1, 6@@):
    print(n, square(n))
```, fill-color: luma(246))
````, caption: [`code-gap`: a code block whose parts between "@@" are clickable gaps.])

#example(````typ
#[
  #show: code-gaps.with(name: "tp1", c: blue,
    fill-color: luma(246))
  ```latex
  \begin{equation}
    \int_0^1 @@x^2@@ \, dx = @@\frac{1}{3}@@
  \end{equation}
  ```
]
#ocg-zone-all(mode: "toggle", names: "tp1",
  btn[Show / hide the gaps])
````, caption: [`code-gaps` processes every block that contains the marker; here a single layer "tp1" is shared by the gaps of the block (one click shows them all).])


= Inline answers and breakable blocks: `gapinline`, `correction-flow`, `ocg-zone-cue`

`gapinline` writes the answer once, in the flow of the line: it can *wrap onto the next line*, and the clickable zone and the line follow each line. A click on the text or on the line shows or hides it.

#example(```typ
In a triangle, the sum of the angles is
#gapinline(name: "s16-angles")[180°, whatever the shape of the triangle, provided we work in a Euclidean plane].

The equation $2x + 1 = 7$ has solution
#gapinline(name: "s16-x", maths: true)[$x = 3$].
```, side: "stack")

#example(```typ
Look of the line, with `c` or `stroke` (any Typst stroke):
#gapinline(name: "s16-red", c: red)[red],
#gapinline(name: "s16-dots", stroke: (paint: blue, thickness: 1.5pt,
  cap: "round", dash: "dotted"))[blue dots],
#gapinline(name: "s16-dashes", stroke: (dash: "dashed"))[dashes],
#gapinline(name: "s16-solid", stroke: (thickness: 0.6pt, paint: black,
  dash: "solid"))[solid line],
#gapinline(name: "s16-round", stroke: (thickness: 2pt, cap: "round",
  dash: (array: (0.01pt, 5pt), phase: 0pt)))[round dots],
#gapinline(name: "s16-none", stroke: none)[no line].
```, side: "stack")

#example(```typ
Your own flowing answer, with `ocg-zone-cue` in an inline `ocg-layer`:
#ocg-layer("s16-custom", inline: true,
  ocg-zone-cue("s16-custom", [a "home-made" answer that may wrap onto the next line],
    stroke: (paint: green.darken(20%), thickness: 1pt, dash: "loosely-dashed")))

#ocg-zone-all(mode: "toggle",
  names: ("s16-angles", "s16-x", "s16-red", "s16-dots", "s16-dashes",
    "s16-solid", "s16-round", "s16-none", "s16-custom"),
  btn[Show / hide all (section 16)])
```, side: "stack")

#note[For `correction-flow` (a correction block that can be cut between two pages), see section 21.]


= "Child" layers: `parent:`

Typst does not allow writing a layer inside another. The layers are therefore written side by side, and `parent:` declares that a layer only appears if its parent does: "s17-details" requires "s17-frame", and "s17-caption" requires "s17-details". In the Layers panel, they are filed one under the other.

#example(```typ
#box(width: 100%, height: 2.3cm, {
  place(top + left, ocg-layer("s17-frame", on: true,
    rect(width: 7cm, height: 2.1cm, stroke: 1pt)))
  place(top + left, dx: 0.5cm, dy: 0.4cm,
    ocg-layer("s17-details", parent: "s17-frame", on: true,
      circle(radius: 0.6cm, fill: aqua)))
  place(top + left, dx: 2.2cm, dy: 0.7cm,
    ocg-layer("s17-caption", parent: "s17-details", on: true)[
      Circle: a detail of the frame])
})
#ocg-zone("s17-frame", btn[frame]) #ocg-zone("s17-details", btn[details])
#ocg-zone("s17-caption", btn[caption])

A `gapinline` can also depend on a layer: the answer
#gapinline(name: "s17-ans", parent: "s17-frame", on: true)[is only visible if the frame is].
```, caption: [Try hiding "frame": "details" and "caption" disappear too.], side: "stack")

#example(```typ
#let (A, B, C) = ((0, 0), (6, 0), (4, 3.4))
#let H = (C.at(0), 0)                  // foot of the altitude from C
#align(center, ocg-canvas(cetz, length: 0.8cm, on: ("s17-altitude",),
  parents: ("s17-area": "s17-altitude", "s17-formula": "s17-area"), {
  import cetz.draw: *
  line(A, B, C, close: true, stroke: 1pt)
  content(A, $A$, anchor: "east", padding: 0.15)
  content(B, $B$, anchor: "west", padding: 0.15)
  content(C, $C$, anchor: "south", padding: 0.15)
  ocg-group("s17-altitude", {
    line(C, H, stroke: (paint: red, thickness: 1pt, dash: "dashed"))
    content((H.at(0), C.at(1) / 2), text(fill: red)[$h$], anchor: "west",
      padding: 0.15)
  })
  ocg-group("s17-area", rect(A, (B.at(0), C.at(1) / 2),
    fill: blue.transparentize(82%), stroke: (paint: blue, dash: "dotted")))
  ocg-group("s17-formula", content((3, -0.9),
    text(size: 12pt)[$cal(A) = (b times h) / 2$], anchor: "north"))
}))
#ocg-zone("s17-altitude", btn[altitude]) #ocg-zone("s17-area", btn[area])
#ocg-zone("s17-formula", btn[formula])
```, caption: [In a figure, the hierarchy is declared with `parents:`: the formula only makes sense with the area, which only makes sense with the altitude.], side: "stack")


= Sortable table: `ocg-sort-table`

One variant of the table is drawn for each possible sort (one OCG each, all stacked at the same place); a click on a header shows the variant sorted on that column. The values of a column must be comparable with each other.

#example(```typ
#let grades = (
  ("John", "Doe", 5), ("Alice", "Martin", 18),
  ("Zoe", "Bernard", 12), ("Mark", "Alvarez", 9),
)
#ocg-sort-table(("First name", "Last name", "Grade"), grades, name: "s18-a")
```, caption: [A click on a title sorts that column in ascending order (here "First name" when opened).])

#example(```typ
#let grades = (
  ("John", "Doe", 5), ("Alice", "Martin", 18),
  ("Zoe", "Bernard", 12), ("Mark", "Alvarez", 9),
)
#ocg-sort-table(("First name", "Last name", "Grade"), grades, name: "s18-b",
  toggle-order: true, default: 1,
  align: (left, left, right), inset: 5pt)
```, caption: [`toggle-order: true`: each header carries two arrows, ▲ (ascending) and ▼ (descending); `default: 1` sorts on "Last name" when opened; the other arguments (`align`, `inset`…) go to `table`.])

#example(```typ
#let grades = (
  ("John", "Doe", 5), ("Alice", "Martin", 18),
  ("Zoe", "Bernard", 12), ("Mark", "Alvarez", 9),
)
#ocg-sort-table(("First name", "Last name", "Grade"), grades, name: "s18-c",
  default: none, reset: true)
```, caption: [`default: none`: the initial order of the rows when opened; `reset: true` adds the small × (greyed out when already there) that brings back to it.])

#note[Why two arrows rather than a click that reverses the direction? The variants are stacked and the links of a hidden variant stay clickable: the links must be identical (same position, same target) in all variants.]


= PDF annotations: `annot-note`, `annot-highlight`, `annot-attach`

The `annot_en.typ` module writes real PDF annotations: the post-processor replaces a marker link by the annotation, at the same position. The reader can read, edit or delete them, and finds them in the Comments panel. Typst natively only writes links: without the post-processor, the markers do nothing.

#example(```typ
Check this calculation.
#annot-note("Redo the calculation with the exact value.",
  title: "Teacher")
```, caption: [`annot-note`: a note icon placed at the insertion point; the text opens on click (plain text: no formulas).])

#example(```typ
#annot-note("Mind the sign!", body: [$x = -3$],
  side: "right", icon: "Comment", color: red)
```, caption: [Note attached to some content (`body`), placed in the right margin (`side`): the icon no longer hides the text.])

#example(```typ
The result is a positive
#annot-highlight(note: "To be justified.", title: "Teacher")[
  whole number].

Other markings: #annot-highlight(kind: "underline", color: red)[underlined],
#annot-highlight(kind: "squiggly", color: blue)[squiggly] and
#annot-highlight(kind: "strikeout")[struck out].
```, caption: [`annot-highlight`: highlight, underline, squiggly line or strikeout (`kind`), with an optional comment (`note`); the marked text can wrap onto the next line.])

#example(```typ
The measurements:
#annot-attach("measures.csv", description: "Three measurements",
  data: bytes("x,y\n0,1\n1,3\n2,5\n"))

#annot-attach("measures.csv", embed: false,
  body: underline[or this link to the same file])
```, caption: [`annot-attach` attaches a file to the PDF (like `pdf.attach`) and creates a button that gives access to it; `embed: false` adds a second button to the same file, `body` replaces the default button.])

#note[Depending on the reader, a click (or double-click) on an attachment button offers to open or save the file; this behaviour has not been checked in all readers. The file is also listed in the attachments panel.]


= Student and answer-key versions

The layers `s2-sol`, `s2-eq` and `s1-hint` above serve as examples. From the post-processed PDF:

```
python ocgpp_en.py examples.pdf student.pdf    --scope explicit --strip  "s2-*"
python ocgpp_en.py examples.pdf answer-key.pdf --scope explicit --reveal "s2-*"
python ocgpp_en.py examples.pdf static.pdf     --scope explicit --strip all --print-auto all
```

The first command really removes the answers (student version); the second makes them permanently visible (answer-key version); the third removes all the layers and their content.


= A correction block cut by a page break: `correction-flow`

This section comes last because the example adds mini-pages: it runs at page level and interrupts the A4 flow.

#example-page(```typ
#page(width: 11cm, height: 6.2cm, margin: 0.9cm, footer: none)[
  #v(1fr)
  *`correction-flow`: a correction cut by a page break.* This mini-page forces the cut: a click on the text or on the dots shows the whole correction, across both pages.

  #correction-flow(name: "s21-corr")[
    *Solving* $3x - 5 = 2x + 4$.

    Step 1: collect the terms in $x$ on the left. \
    $ 3x - 2x = 4 + 5 $

    #pagebreak()
    Step 2: simplify. \
    $ x = 9 $
    Step 3: check: $3 times 9 - 5 = 22$ and $2 times 9 + 4 = 22$.
  ]

  #ocg-zone("s21-corr", btn[Show / hide the correction])
]
```, caption: [`correction-flow`: correction block that can be cut between two pages. The example runs at page level: it adds two mini-pages (the document then resumes in A4).])
