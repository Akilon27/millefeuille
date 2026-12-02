// manual.typ — manual of ocg_en.typ and ocgpp_en.py (PDF layers with Typst)
// Compilation: typst compile manual.typ manual.pdf

#set document(title: "PDF layers with Typst — manual", author: "Akilon")
#set page(paper: "a4", margin: (x: 2.2cm, y: 2cm), numbering: "1",
  footer: context align(center, text(size: 8pt, fill: gray)[PDF layers with Typst — page #counter(page).display()]))
#set text(lang: "en", size: 10.5pt)
#set par(justify: true, leading: 0.62em)
#set heading(numbering: "1.1")
#show heading.where(level: 1): it => { pagebreak(weak: true); v(0.4em); it; v(0.3em) }
#show heading.where(level: 3): set text(size: 11pt)
#show raw.where(block: true): it => block(fill: luma(246), inset: 7pt, radius: 3pt, width: 100%, stroke: 0.4pt + luma(220), it)
#show raw.where(block: false): it => box(fill: luma(240), inset: (x: 2pt), outset: (y: 2.5pt), radius: 2pt, it)
#show link: set text(fill: rgb("#1a56a0"))

#let note(x) = block(inset: 8pt, fill: rgb("#eef4fb"), stroke: (left: 2pt + rgb("#4a7fb5")), radius: 2pt, width: 100%, x)
#let caution(x) = block(inset: 8pt, fill: rgb("#fdf1e7"), stroke: (left: 2pt + rgb("#d9822b")), radius: 2pt, width: 100%, x)
#let tbl(..args) = {
  set par(justify: false)
  table(stroke: 0.4pt + luma(190), inset: 5pt, fill: (_, y) => if y == 0 { luma(235) }, ..args)
}

// Function sheet: signature, description, parameter table, example.
#let funcdoc(sig, desc, params: (), ex: none) = block(breakable: true, below: 1.1em)[
  #block(sticky: true, above: 1em, below: 0.4em, text(weight: "bold", size: 10.5pt, raw(sig, lang: "typ")))
  #desc
  #if params.len() > 0 {
    v(0.2em)
    tbl(columns: (auto, 1fr), table.header[Parameter][Role], ..params.map(p => (raw(p.at(0)), p.at(1))).flatten())
  }
  #if ex != none { ex }
]

#align(center)[
  #v(3cm)
  #text(size: 28pt, weight: "bold")[Millefeuille: PDF layers with Typst] \
  #v(0.4em)
  #text(size: 14pt, fill: gray)[Manual of `millefeuille`, `ocgpp_en.py` \ and `compat_en.pdf`]
  #v(1.2cm)
  #block(width: 11.5cm, text(size: 12pt)[Buttons, presentation steps, conditional content, hover, 
  printing, student and answer-key versions: this manual describes everything the system allows.])
]
#v(1fr)
#note[
  *Files provided.* `millefeuille` (Typst library, with the `ocg_en.typ` PDF layers module and `annot_en.typ` PDF annotations module) · `ocgpp_en.py` or `OCGStudio.exe` (transforms the PDF) ·
  `compat_en.pdf` (test PDF for your readers) · `examples.typ` (one example per function and per option).
]
#pagebreak()
#outline(depth: 2, indent: 1.2em)

= Overview

== Principle

Typst cannot create PDF layers (OCGs, _optional content groups_). The system works in two stages:

+ *Typst*: the functions of `millefeuille` mark the content to be put in layers (invisible markers made with `pdf.artifact`) and the clickable zones (special links).
+ *Post-processing*: `ocgpp_en.py` (which relies on PyMuPDF) reads the PDF, turns each marker into a real layer, each link into an action (show, hide, toggle…), and writes a new PDF.

Everything interactive (buttons, steps, hover) is therefore set in the Typst source; everything concerning the final file
(student or answer-key version, printing, name scopes) is set on the command line, without touching the source.

The same mechanism serves two other families of functions: *breakable links* (`ocg-link-inline`, § 3.9) and the *PDF annotations* of the `annot_en.typ` module (notes, highlighting, file attachments, § 3.10). Typst natively only writes link annotations: each of these functions places a "marker" link that `ocgpp_en.py` replaces, at the same position, by real links or by the wanted annotation. A PDF that only contains annotations or breakable links is processed without any layer.

== Requirements and quick start

- A version of Typst ($>=0.15.0$) whose `pdf.artifact` accepts `kind: "watermark"` (the one already used to develop this system).
- Python 3 with PyMuPDF: `pip install pymupdf`. The CeTZ and fletcher packages are only needed for `ocg-canvas` and `ocg-fletcher` or `OCGStudio`.
- Import `millefeuille`:

```typ
#import "@preview/millefeuille:0.1.0": ocgen
#import ocgen:*

Calculation: 12 + 7 = #gap[19]

#box(width: 8cm, height: 1.2em, ocg-layer("note", text(red)[A hidden remark.]))
#ocg-zone("note", box(inset: 4pt, stroke: 0.5pt)[Show / hide])
```

```
typst compile doc.typ doc.pdf
python ocgpp_en.py doc.pdf doc-ocg.pdf
```

Open `doc-ocg.pdf` in Acrobat Reader: the dots and the button work, and the Layers panel lists "gap-1" and "note".

#note[`python ocgpp_en.py --report doc-ocg.pdf` describes the content of a PDF: layers, states, buttons and their actions. It is the checking tool to keep at hand.]

= Basic notions

== Layers and names

A *layer* is content that can be shown or hidden. It is designated by a *name*: all the content with the same name forms the _same_ layer,
even if it is in different places or on different pages. A name can contain letters, digits, accents and spaces.
Avoid `,` `:` `(` `)` and `@`, which are used internally as separators. The word `all` is reserved for the options of the post-processor (§ 4.3).

Layers are created by `ocg-layer`, `gap`, `gapinline`, `correction-ocg`, `ocg-switch`, `correction-flow`, `ocg-canvas`, `ocg-fletcher`, `ocg-passes` and `ocg-steps`.
Automatic names (`gap-1`, `correction-2`…) are numbered in document order.

== Initial states

By default, a layer is *hidden* when the document opens. `on: true` makes it visible. For groups of figures (`ocg-canvas`…), `on:` is the list of
visible groups. The `--on` option of the post-processor makes everything visible. In a radio group or a series of steps, only one OCG must be visible at the start.

== Clickable zones

A *zone* is ordinary Typst content (a `box`, a text…) wrapped by a button function (`ocg-zone`, `ocg-cycle`, `ocg-stepper`…). The post-processor
attaches the action to it. The zones of `gap`, `gapinline`, `correction-ocg`, `correction-flow` and `ocg-switch` are built in: you click on the dots or on the reserved space.
A zone stays clickable even when its layer is hidden, since it is not inside it.

#caution[
  *Three rules for layer contents* (the compiler or the script warns you otherwise):
  + *no nesting*: a layer cannot contain another layer (nor `gap`, `gapinline`, `correction-ocg`, `correction-flow`, `ocg-when`, `ocg-canvas`). Place them side by side and, if one must only appear with the other, declare the dependency with `parent:` (§ 3.1, "Child layers");
    - Warning: a layer placed in `page(background: …)`, for example, loses its marker: Typst already tags the background as an artifact, and the post-processor then refuses the PDF.
  + *page break*: a flowing layer (`correction-flow`, or `ocg-layer` around content that flows) can be split by a page break; `gap` and `correction-ocg`, of fixed size, are not split;
  + a layer *reserves its space*: when hidden, it leaves a blank. Put it in a `box` or a `block` of the desired size (except `correction-ocg(overlay: true)` which does not take up space in the flow and is displayed on top of what follows).
]

== Post-processor modes

The script chooses on its own: *named mode* for documents made with `millefeuille` (named layers, groups, steps…), *legacy mode* for
old PDFs with numbered `gap` and `correction-ocg` (without names). The options `--strip`, `--reveal`, `--scope` and `--print/view/export-*`
only concern named mode.

= Reference of the Typst functions

In the signatures, the parameters are given with their default value. `body` designates the content to wrap.

== Layers and hideable answers

#funcdoc("ocg-layer(name, body, on: false, inline: false, parent: none, printocg: \"ifvisible\", viewocg: \"ifvisible\", exportocg: \"ifvisible\")",
  [Puts `body` in the layer `name`. This is the basic building block; the other layer functions rely on it.],
  params: (
    ("name", [name of the layer]),
    ("on", [visible when the document opens]),
    ("inline", [`true`: the layer is placed in the middle of a paragraph (without this option, registering the layer splits the paragraph). This is what `gapinline` and flowing answers use]),
    ("parent", [name of a parent layer: the content is only visible if the parent is too (see "Child layers")]),
    ("printocg, viewocg, exportocg", [usage states, see § 3.8]),
  ),
  ex: ```typ
#box(width: 9cm, height: 1.2em, ocg-layer("hint", text(red)[Think about the altitude.]))
#box(width: 9cm, height: 1.2em, ocg-layer("reminder", [Text visible as soon as the document opens], on: true))
// layer in the middle of a sentence, with a clickable zone and a line when it is hidden
Answer: #ocg-layer("ans", inline: true, ocg-zone-cue("ans", [an answer that can wrap onto the next line], c: blue)).
```)

#funcdoc("gap(body, name: auto, on: false, c: gray, redact: false, parent: none, maths: false, color: auto, fill-color: auto, height: 1.4em, baseline: 0.4em, printocg: …, viewocg: …, exportocg: …)",
  [Hideable answer inside a line: clickable dots reserve the space of `body`. By default the content is typeset as text or code (`maths: true` for a formula). The zone is a box of fixed size, which does not wrap: for a long answer, use `gapinline`, but use `gap` for a student version because the dots remain.],
  params: (
    ("name", [name of the layer; `auto` gives `gap-1`, `gap-2`… The same name shares the layer]),
    ("c", [colour of the dots]),
    ("redact", [option to fill the box with the colour `c`, for a redacted-text look]),
    ("color, fill-color", [colour of the answer and of its background]),
    ("parent", [parent layer (see "Child layers")]),
    ("maths", [`true`: the answer is typeset as a formula; `false` by default: the content is typeset as text or code]),
    ("height, baseline", [height of the reserved zone and position relative to the line of text (to be adjusted for code)]),
  ),
  ex: ```typ
$12 + 7 =$ #gap[$19$] \
$5 times 6 =$ #gap(c: blue)[$30$] \
The capital of France is #gap(math: false)[Paris].
```)

#funcdoc("correction-ocg(body, name: auto, on: false, parent: none, overlay: false, fill: auto, width-scale: 1, printocg: …, viewocg: …, exportocg: …)",
  [*Unbreakable* hideable block: by default (`overlay: false`), the reserved space (the white space when hidden) is itself clickable and is not split between two pages (for long content, use `correction-flow`). With `overlay: true`, the block does not reserve space in the flow: it starts at its call site and is displayed *on top* of the text that follows it in the document (requires `foreground: render-correction-overlays()` in `#set page(...)`). Automatic names `correction-1`…],
  params: (
    ("name", [name of the layer; `auto` gives `correction-1`, `correction-2`…]),
    ("on", [visible when the document opens]),
    ("parent", [parent layer (see "Child layers")]),
    ("overlay", [`true`: displays the solution on top of the following content without reserving space (via `render-correction-overlays()`)]),
    ("fill", [opaque background colour used when `overlay: true` to mask the text underneath; `auto`: the background of the page if it has one, otherwise none]),
    ("width-scale", [fraction of the available width in which the content is typeset in overlay mode (`1`: the full width; `0.8`: a narrower block)]),
  ),
  ex: ```typ
// Standard mode (space reserved in the flow)
#correction-ocg(name: "sol")[#text(red)[*Solution:* we factor, so $x = 3$.]]
#ocg-zone("sol", box(inset: 4pt, stroke: 0.5pt)[Show the solution])

// Overlay mode (on top of the following text, with #set page(foreground: render-correction-overlays()))
#correction-ocg(name: "sol-ov", overlay: true)[#text(red)[*Solution:* displayed over what follows.]]
```)

#funcdoc("render-correction-overlays()",
  [Deferred end-of-page rendering function to be placed in `#set page(foreground: render-correction-overlays())`. Draws all the `correction-ocg(..., overlay: true)` blocks of the current page on top of the content following their call site.])

#funcdoc("gapinline(body, name: auto, on: false, c: gray, stroke: auto, cue: true, parent: none, maths: false, color: auto, printocg: …, viewocg: …, exportocg: …)",
  [Hideable answer *inline, without a `box`*: the text is written only once, in the flow of the line, inside the layer, and the clickable zone surrounds it. Unlike `gap` (fixed-size zone), the answer can *wrap onto the next line*: the clickable zone and the line follow each line. When hidden, the answer leaves a blank of its size, with a line under it (see `stroke`). The automatic names are those of `gap` (`gap-1`, `gap-2`…).],
  params: (
    ("name", [name of the layer; `auto` gives `gap-1`, `gap-2`… The same name shares the layer]),
    ("c", [colour of the line; ignored if `stroke` gives one]),
    ("stroke", [look of the line under the hidden answer: any Typst stroke (see `ocg-zone-cue`). `none` removes the line]),
    ("cue", [`false`: no line (like `stroke: none`)]),
    ("parent", [parent layer (see "Child layers")]),
    ("maths", [`true`: the answer is typeset as a formula; `false` by default, like `gap`]),
    ("color", [colour of the text of the answer]),
  ),
  ex: ```typ
In a triangle, the sum of the angles is #gapinline[180°, whatever the shape of the triangle, provided we work in the plane]; that's all. \
The equation $2x + 1 = 7$ has the solution #gapinline(maths: true)[x = 3]. \
Look of the line: #gapinline(c: red)[red], #gapinline(stroke: (paint: blue, thickness: 1.5pt, dash: "dotted"))[blue dots], #gapinline(stroke: none)[no line].
```)

#funcdoc("correction-flow(body, name: auto, on: false, c: gray, stroke: auto, cue: true, parent: none, printocg: …, viewocg: …, exportocg: …)",
  [*Breakable* hideable block: like `correction-ocg`, but in the flow. The content is not in a fixed-size box: it can run onto the next page. It is written only once, in the layer, surrounded by the clickable zone (one zone per line of text, on each page); when hidden, it reserves the space of its content and a line is drawn under each line. Automatic names `correction-1`… (the same sequence as `correction-ocg`).
  A layer split by a page break produces one marker per page: each layer is closed by an empty marker, and the post-processor puts in the same layer all the preceding markers (Appendix A).],
  params: (
    ("name", [name of the layer; `auto` gives `correction-1`…]),
    ("c, stroke, cue", [colour, look and removal of the line: as for `gapinline`]),
    ("parent", [parent layer (see "Child layers")]),
  ),
  ex: ```typ
#correction-flow(name: "sol")[
  *Solving* $3x - 5 = 2x + 4$.

  Step 1: collect the terms in $x$ on the left. \
  $ 3x - 2x = 4 + 5 $
  Step 2: simplify. \
  $ x = 9 $
]
#ocg-zone("sol", box(inset: 4pt, stroke: 0.5pt)[Show the solution])
```)

#funcdoc("ocg-zone-cue(name, body, c: gray, stroke: auto)",
  [Like `ocg-zone`, with in addition a line (of small dots imitating those of `gap`) under the zone, *visible only when the layer is hidden* (warning, they disappear with `--strip gap-*`). This is the zone built into `gapinline` and `correction-flow`; use it directly, inside an `ocg-layer`, to build your own flowing answer.],
  params: (
    ("name", [name of the layer to toggle]),
    ("c", [colour of the line when `stroke` does not specify one (grey by default)]),
    ("stroke", [any Typst stroke: colour, thickness, dash pattern, caps (see below)]),
  ),
  ex: ```typ
#ocg-layer("ans", inline: true,
  ocg-zone-cue("ans", [an answer that can wrap onto the next line], stroke: (paint: blue, dash: "dashed")))
```)

*The line.* `stroke` accepts a Typst stroke value. Whatever is not specified keeps the default look (grey "dots"): for a solid line, you must therefore write `dash: "solid"`.

#tbl(columns: (1.3fr, 1fr),
  table.header[`stroke`][Look],
  [`auto`], [grey (`c`) dots imitating the ones from `gap`
  // , 0.8 pt, dashes 1 pt / 3 pt
],
  [`2pt + blue`], [blue dots of 2 pt],
  [`(paint: green, thickness: 1.5pt, dash: "dotted")`], [green dots of 1.5 pt],
  [`(dash: "loosely-dash-dotted")`], [spaced dash-dots (all Typst patterns are accepted)],
  [`(thickness: 0.6pt, paint: black, dash: "solid")`], [solid black line],
  [`(thickness: 2pt, cap: "round", dash: (array: (0.01pt, 5pt), phase: 0pt))`], [round dots],
  [`none`], [no line],
)

#note[
- `gap` has real clickable dots : those are dots in the page, visible in all readers and in print, with no dependency on the post-processor. In a student version (`--strip`), they stay as a "fill in the gap". 
- `gapinline` : the stroke is a conditional on the layer state, depends on the post-processor version and OCMD of the reader (disappear with `--strip`). OK in Acrobat, Foxit and Firefox, but not all readers.
]

The colour must be a solid colour (no gradient or pattern) and its transparency is not carried over; thicknesses in `em` are accepted. Technically, the line is drawn by the post-processor in the page content, in a conditional content: it is only visible if the layer is hidden (or, for a child layer, if the layer or one of its parents is hidden, see "Child layers"). It is printed like the rest of the page content. The post-processor must be up to date: an old version does not recognise the `ocg-cue` link and the zone no longer toggles.

#funcdoc("code-gap(it, marker: \"@@\", ..options)  ·  code-gaps(doc, marker: \"@@\", ..options)",
  [*Gaps in a code block.* In a code block (`raw`), the text is literal: you cannot write `#gap[…]` in it. So the parts to hide are surrounded by *markers* (`@@` by default,
  the same before and after each answer; to be chosen so it is absent from the code), and `code-gap` turns each marked part into a `gap`. `code-gaps` is the show rule that automatically processes all the code blocks
  containing the marker.],
  params: (
    ("it", [the code block, markers included]),
    ("marker", [the delimiter; the same string opens and closes each answer]),
    ("options", [passed to `gap`: `name` (same name = a single layer for all the gaps of the block), `on`, `c`, `printocg`, `viewocg`, `exportocg`, `height`, `baseline`]),
    ("block-args", [options of the `block` that contains the code (background, margins, border…); a light grey background by default]),
    ("numbers", [`true`: numbers the lines of the code (the numbers are placed in the margin of the page)]),
  ),
  ex: ````typ
#code-gap(```python
def square(x):
    return @@x * x@@
```)

#[
  #show: code-gaps.with(name: "tp1")
  ```latex
  \int_0^1 @@x^2@@ \, dx = @@\frac{1}{3}@@
  ```
]
````)

Syntax highlighting is applied piece by piece (it ignores the context from one line to the next). Code blocks that do not contain the marker are left unchanged.

#funcdoc("ocg-scope(name, body)",
  [Namespace: all the names used in `body` receive the scope `name`. Scopes nest (`ex1/q2`). Without a post-processor option,
  scopes are *ignored*; with `--scope explicit` or `--scope page`, `solution@ex1` and `solution@ex2` become two distinct layers (§ 4.5).
  In a scope, `ocg-zone-all()` without names only acts on the layers of that scope. A name `n@other` targets another scope; `n@` stays global.],
  ex: ```typ
#let exercise(title) = {
  [*#title*: #gap[$a + b$]]
  h(1em)
  box(width: 4cm, height: 1.2em, ocg-layer("sol", text(red)[solution]))
  ocg-zone("sol", box(inset: 3pt, stroke: 0.5pt)[solution])
}
#ocg-scope("ex1", exercise("Exercise 1"))
#ocg-scope("ex2", exercise("Exercise 2"))
```)

=== "Child" layers: `parent:`

Typst only keeps the marker of the *outer* layer: a layer written in the body of another would have no marker in the PDF and would shift all the following ones. Nesting is therefore still refused (§ 2.3). It is obtained another way: the layers are written *side by side*, and `parent:` declares that a layer must only appear if another one does too.

#tbl(columns: (auto, 1fr),
  table.header[Function][Parameter],
  [`ocg-layer`, `gap`, `gapinline`, `correction-ocg`, `correction-flow`], [`parent: "A"`],
  [`ocg-canvas`, `ocg-fletcher`, `ocg-passes`], [`parents: (child: "parent", …)` (a dictionary: one entry per child group)],
)

- The content of the child is only visible if *all its ancestors and itself* are active: hiding "A" makes "B" disappear, even if the box of "B" stays ticked. Chains (C under B under A) work.
- In the Layers panel, the child is filed under its parent (tree `A [B [C]]`). A button on "B" toggles it normally.
- A child of `gapinline` or `correction-flow` shows its line as soon as the parent or the child is hidden.
- The parent must be a layer of the document: an unknown parent or a loop of parents gives a post-processor warning and the link is ignored; a layer cannot be its own parent (error at compilation).
- With `--reveal`, a parent made visible disappears from the condition; with `--strip`, a removed parent also removes its children.

```typ
#box(width: 100%, height: 2.3cm, {
  place(top + left, ocg-layer("frame", on: true, rect(width: 7cm, height: 2.1cm, stroke: 1pt)))
  place(top + left, dx: 0.5cm, dy: 0.4cm,
    ocg-layer("details", parent: "frame", on: true, circle(radius: 0.6cm, fill: aqua)))
  place(top + left, dx: 2.2cm, dy: 0.7cm,
    ocg-layer("caption", parent: "details", on: true)[Circle: a detail of the frame])
})
#ocg-zone("frame", box(inset: 4pt, stroke: 0.5pt)[frame]) #ocg-zone("details", box(inset: 4pt, stroke: 0.5pt)[details])
```

In a figure, the hierarchy is declared with `parents:`:

```typ
#import "@preview/cetz:0.5.2"
#ocg-canvas(cetz, length: 1cm, on: ("height",), parents: (area: "height", formula: "area"), {
  import cetz.draw: *
  line((0, 0), (6, 0), (4, 3.4), close: true)
  ocg-group("height", line((4, 3.4), (4, 0), stroke: (paint: red, dash: "dashed")))
  ocg-group("area", rect((0, 0), (6, 1.7), fill: blue.transparentize(80%)))
  ocg-group("formula", content((3, -0.9), $cal(A) = (b times h) / 2$))
})
```

The condition is written in the PDF (`/AllOn` on the parent and the child). Readers: Acrobat, Foxit and Firefox (test T19); also checked by rendering with pdfium (Chrome, Edge) and poppler (Evince, Okular); readers based on MuPDF (SumatraPDF) do not apply conditions on several layers (see § 5).

== Buttons

#funcdoc("ocg-zone(name, body)",
  [Zone that *toggles* the layer `name`. If `name` belongs to a radio group, the zone *selects* it (shows this member, hides the others). Several zones can target the same layer.],
  ex: ```typ
#ocg-zone("hint", box(inset: 4pt, stroke: 0.5pt)[Hint])
```)

#funcdoc("ocg-zone-all(body, mode: \"toggle\", names: ())",
  [Zone that acts on several layers at once.],
  params: (
    ("mode", [`"on"` show all, `"off"` hide all, `"toggle"` invert each layer (if the states differ, they stay different)]),
    ("names", [name or list of names; empty = all the layers of the document (or of the current scope)]),
  ),
  ex: ```typ
#ocg-zone-all(mode: "on", box(inset: 4pt, stroke: 0.5pt)[Show all])
#ocg-zone-all(mode: "off", names: ("a", "b"), box(inset: 4pt, stroke: 0.5pt)[Hide a and b])
```)

#funcdoc("ocg-radio(..names, group: none)",
  [Declares a "radio button" group: only one of the named OCGs is visible at a time. `group` gives the group an identifier (for `ocg-cycle`).
  To be declared once, anywhere. At most one member must be visible on opening (otherwise only the first is kept). A layer belongs to a single group.],
  ex: ```typ
#ocg-radio("choice-1", "choice-2", "choice-3", group: "choice")
```)

#funcdoc("ocg-cycle(group, name, body)",
  [Zone that *shows* `name` and *explicitly hides* the other members of the group `group` (result independent of how the reader handles radio groups).
  The group does not need to be declared: `ocg-cycle` creates it if it does not exist and adds `name` to it; the members are the union of the `ocg-radio`s and the `ocg-cycle`s of the same group.],
  ex: ```typ
#ocg-cycle("lines", "altitude", box(inset: 4pt, stroke: 0.5pt)[Altitude])
#ocg-cycle("lines", "median", box(inset: 4pt, stroke: 0.5pt)[Median])
```)

#funcdoc("ocg-goto(names, upto, body)",
  [Cumulative zone: shows the first `upto` layers of `names` and hides the following ones (`upto = 0` hides everything).],
  params: (("upto", [an integer, or the name of a layer of the list (shows up to and including that one)]),),
  ex: ```typ
#ocg-goto(("e1", "e2", "e3"), 2, box(inset: 4pt, stroke: 0.5pt)[Steps 1 to 2])
#ocg-goto(("e1", "e2", "e3"), "e3", box(inset: 4pt, stroke: 0.5pt)[All])
```)

== Stepping through steps

#funcdoc("ocg-step-zone(names, body, mode: \"add\", loop: true, dir: \"next\")",
  [*Sequential* zone: at each click on the same zone, the next step appears. The current state is read from the actual visibility of the layers (the
  "Reset" button therefore does reset the counter to zero). The layers of `names` must all be hidden on opening.],
  params: (
    ("mode", [`"add"` cumulative (previous steps stay) or `"replace"` exclusive (each step replaces the previous one)]),
    ("loop", [`true`: after the last step, a click hides everything and starts again from zero; `false`: the last step is final]),
    ("dir", [`"next"` or `"prev"`: with `"prev"`, goes back one step (and with `loop: true`, from the start, jumps to the last one)]),
  ),
  ex: ```typ
#ocg-step-zone(("e1", "e2", "e3"), box(inset: 4pt, stroke: 0.5pt)[Next ▶])
```)

#funcdoc("ocg-stepper(names, mode: \"add\", loop: true, prev: false, next-label: …, reset-label: …, prev-label: …)",
  [Ready-made component: [↺ Reset], [◀ Previous] (if `prev: true`) and [Next step ▶]. Same `mode` and `loop` parameters as `ocg-step-zone`.],
  ex: ```typ
#ocg-stepper(("e1", "e2", "e3"), prev: true)
#ocg-stepper(("v1", "v2", "v3"), mode: "replace", loop: false)
```)

#note[Each sequential zone is a stack of link annotations, each active for a given state. In Acrobat and Firefox everything works; in `add` mode, a reader that ignored
the visibility expression `/VE` *and* gave the click to the lowest annotation would get stuck (`replace` mode does not have this flaw). See test T12 of the compatibility file.]

#funcdoc("ocg-switch(..bodies, name: auto, parent: none, fill: white, printocg: …, viewocg: …, exportocg: …)",
  [Interactive zone that superimposes several contents (at least 2), reserves the exact space of the largest one (maximum width and height) and cycles through them in a loop when clicking directly on the zone (1st shown on opening → click → 2nd shown → click → 3rd → … → back to 1st).],
  params: (
    ("..bodies", [contents to cycle through (at least 2 positional arguments)]),
    ("name", [prefix of the generated layers (`switch-1-1`, `switch-1-2`… by default)]),
    ("parent", [optional parent layer passed to each content]),
    ("fill", [background colour applied to each layer to cleanly mask the previous content (`white` by default)]),
  ),
  ex: ```typ
#ocg-switch(
  [Case 1: $a > 0$ (click for next)],
  [Case 2: $a < 0$],
  [Case 3: $a = 0$],
)
```)

#note[Each sequential zone is a stack of link annotations, each active for a given state. In Acrobat and Firefox everything works; in `add` mode, a reader that ignored
the visibility expression `/VE` *and* gave the click to the lowest annotation would get stuck (`replace` mode does not have this flaw). See test T12 of the compatibility file.]

== Numbered steps (Beamer / Touying style)

Content is attached to step *numbers*, without naming layers.

#funcdoc("ocg-steps(id, n, start: 1)",
  [Declares `n` numbered steps of the set `id`: only one is visible at a time, `start` at the beginning. They appear as layers `id-1` … `id-n` in the panel.])

#funcdoc("ocg-uncover(id, spec, body)  ·  ocg-only(id, spec, body)",
  [Content visible only at certain steps (the space stays reserved when hidden). `spec` designates the steps:],
  params: (
    ("2", [`ocg-uncover`: from step 2 on; `ocg-only`: step 2 only]),
    ("\"2-3\"", [steps 2 to 3]),
    ("\"2-\"  ·  \"-3\"", [from step 2 to the end  ·  from the start to step 3]),
    ("(1, \"4-\")", [union of several ranges (warning: the lone integer `1` means "from 1 on" for `ocg-uncover`, so all the steps; write `\"1-1\"` for step 1 alone)]),
  ),
  ex: ```typ
#ocg-steps("demo", 4)
#ocg-uncover("demo", 2)[From step 2] \
#ocg-only("demo", 3)[Only at step 3] \
#ocg-uncover("demo", ("1-1", "4-"))[Steps 1 and 4]
```)

#funcdoc("ocg-steps-nav(id, loop: true, prev: false, next-label: …, prev-label: …)  ·  ocg-steps-zone(id, body, dir: \"next\", loop: true)  ·  ocg-steps-goto(id, k, body)",
  [Navigation: `ocg-steps-nav` provides [◀ Previous] and [Next step ▶]; `ocg-steps-zone` is its "free zone" version; `ocg-steps-goto` goes directly to step `k`.
  With `loop: true`, you go from the last step to the first (and vice versa with `prev`); with `false`, you stop.],
  ex: ```typ
#ocg-steps-nav("demo", prev: true)
#ocg-steps-goto("demo", 3, box(inset: 4pt, stroke: 0.5pt)[→ step 3])
```)

== Conditional content

#funcdoc("ocg-when(expr, body)",
  [`body` is only visible if the expression `expr` on layers is true (evaluated continuously by the reader). Like a layer: space reserved, neither nested nor split by a page break.],
  params: (
    ("\"name\"", [true if the layer is shown]),
    ("ocg-all(e, …)", [and]),
    ("ocg-any(e, …)", [or]),
    ("ocg-not(e)", [not]),
  ),
  ex: ```typ
#ocg-when(ocg-all("a", ocg-not("b")))[visible if a is shown and b hidden]
#ocg-when(ocg-any("a", "b"))[visible if a or b]
```)

#note[Expressions of the form "and", "or" or "not (or)" on simple names are written with an OCMD policy, very widely supported. Mixed expressions ("a and not b", "not (a and b)")
use a visibility expression `/VE`: handled by Acrobat, Foxit and Firefox; ignored by MuPDF-based readers (Sumatra), which then display the content permanently.]

== Hover

#funcdoc("ocg-hover(names, body, mode: \"show\")",
  [Zone that shows the layers `names` *as long as the mouse hovers over it* (`mode: "show"`), or hides them during hover (`mode: "hide"`). The script places on the zone a transparent form
  button carrying the enter and exit actions (like the LaTeX package `ocg-p`). The zone does not react to clicks.],
  ex: ```typ
#ocg-hover("hint", box(inset: 4pt, stroke: 0.5pt)[Hover for the hint])
#ocg-hover("hint", box(inset: 4pt, stroke: 0.5pt)[Hover: hide], mode: "hide")
```)

#funcdoc("hover-word(body, name: auto, mode: \"show\", on: auto, ..args)",
  [Word (or formula, or piece of text) *revealed by hovering*: the content is put in a layer hidden on opening, and the hovered zone is the content itself; its room is reserved even when hidden, so the layout does not move. With `mode: "hide"`, it is visible on opening and disappears during hover. Each word has its own layer, named automatically `hw-1`, `hw-2`…],
  params: (
    ("name", [name of the layer; `auto` gives `hw-n`, n being the rank of the word in the document]),
    ("mode", [`"show"` (revealed during hover) or `"hide"` (hidden during hover)]),
    ("on", [visible on opening; `auto`: no with `"show"`, yes with `"hide"`]),
    ("args", [other `ocg-layer` options: `printocg`, `viewocg`, `exportocg`…]),
  ),
  ex: ```typ
The result is #hover-word[$x = 9$].
This word #hover-word(mode: "hide", name: "visible-word")[disappears] when hovered.
```)

#funcdoc("hover-phrase(phrase, mode: \"show\", on: auto, ..args)",
  [Sentence whose *every word* is revealed (or hidden) by hovering: one `hover-word` per word of `phrase` (a text whose words are separated by spaces). The sentence can wrap between two words. Same options as `hover-word`, except `name` (the layers are numbered automatically).],
  ex: ```typ
#hover-phrase("The angles of a triangle add up to 180°.")
#hover-phrase("This sentence disappears word by word.", mode: "hide")
```)

#note[Acrobat and Foxit run these actions; Firefox, Chrome, Edge and Sumatra do not. A simple link with hover actions does not work in any tested reader, hence the form button.]

== Figures: CeTZ, fletcher, custom figures

The figure is built once per group; in each copy, whatever does not belong to the group is hidden (but keeps its place), then the copies are superimposed.

#funcdoc("ocg-group(name, ..bodies)",
  [Marks the elements that belong to the layer `name` inside a figure. Several `ocg-group`s with the same name form a single layer. With fletcher, it is written with `..` in front (the elements are arguments of the diagram).])

#funcdoc("ocg-canvas(cetz, body, on: (), parents: (:), printocg: …, viewocg: …, exportocg: …, ..args)",
  [CeTZ canvas whose `ocg-group`s become layers. `parents: (child: \"parent\")` declares "child" groups (see "Child layers", § 3.1). The first argument is the imported module (`#import "@preview/cetz:…"`); the body is written like that of `cetz.canvas` and the named arguments (`length`…) are passed to it. Whatever is outside a group always stays visible.],
  ex: ```typ
#import "@preview/cetz:0.5.2"
#ocg-canvas(cetz, length: 0.8cm, on: ("altitude",), {
  import cetz.draw: *
  line((0, 0), (5, 0), (1.5, 3), close: true)
  ocg-group("altitude", { line((1.5, 0), (1.5, 3), stroke: blue) })
  ocg-group("median", { line((2.5, 0), (1.5, 3), stroke: red) })
})
#ocg-cycle("lines", "altitude", box(inset: 4pt, stroke: 0.5pt)[Altitude])
#ocg-cycle("lines", "median", box(inset: 4pt, stroke: 0.5pt)[Median])
```)

#funcdoc("ocg-fletcher(fletcher, ..args, on: (), parents: (:), printocg: …, viewocg: …, exportocg: …)",
  [Fletcher diagram whose `ocg-group`s become layers (`parents:` as for `ocg-canvas`); the named arguments go to `fletcher.diagram`. Hidden elements keep their geometry (arrows still aim at hidden nodes).],
  ex: ```typ
#import "@preview/fletcher:0.5.8" as fletcher: node, edge
#ocg-fletcher(fletcher, spacing: 3cm,
  node((0, 0), [Start], name: <a>),
  ..ocg-group("next", node((1, 0), [Step], name: <b>), edge(<a>, <b>, "->")),
)
```)

#funcdoc("ocg-passes(names, render, on: (), parents: (:), printocg: …, viewocg: …, exportocg: …)",
  [General version (`parents:` as for `ocg-canvas`), for any figure that can be "hidden" without changing its place. `render(target)` receives `none` (the background) or the name of a layer and must produce figures *of the same size*.],
  ex: ```typ
#ocg-passes(("circle", "square"), target => {
  let show-if(name, x) = if target == name { x } else { hide(x) }
  stack(dir: ltr, spacing: 1cm,
    show-if("circle", circle(radius: 0.6cm, fill: aqua)),
    show-if("square", rect(width: 1.2cm, height: 1.2cm, fill: orange)))
})
```)

Limits: the stacking order is "background, then each group in the order of its first appearance"; no nested `ocg-group` nor inside a CeTZ `group` (for a logical nesting, use `parents:`).

== Printing, display, export

Three parameters, available for `ocg-layer`, `gap`, `gapinline`, `correction-ocg`, `correction-flow`, `ocg-switch`, `ocg-canvas`, `ocg-fletcher` and `ocg-passes` (same vocabulary as the LaTeX package `ocgx2`):

#tbl(columns: (auto, auto, 1fr),
  table.header[Parameter][Value][Effect],
  [`printocg`], [`"ifvisible"` (default)], [the layer is printed only if it is shown],
  [], [`"always"`  ·  `"never"`], [always printed, even hidden  ·  never printed, even shown],
  [`viewocg`], [`"always"`  ·  `"never"`], [shown  ·  hidden when the reader applies the view state (on opening)],
  [`exportocg`], [`"always"`  ·  `"never"`], [included  ·  excluded on export (Acrobat: save as text or image)],
)

`true` and `false` mean `"always"` and `"never"`. For figures, you can pass a dictionary per group: `printocg: (solution: "never", construction: "always")`.
These are *usage states*: the user can still toggle the layer. Depending on the reader, not all of them are applied (§ 5): the `"never"` state is the most widely respected, and it is the one to use to prevent an answer from being printed. To impose them without modifying the document, see the options `--print-*`, `--view-*` and `--export-*` (§ 4.3).

```typ
#box(width: 9cm, height: 1.2em, ocg-layer("print-mark", [Visible only when printed], printocg: "always"))
#gap(printocg: "never")[$x = 3$]
```

== Links highlighted on screen (equivalent of ocgcolorlinks)

Like the `ocgcolorlinks` option of hyperref and `ocgx2`: the link is highlighted on screen (colour, frame) but printed with the normal look of the text.
The text is written twice at the same place: a highlighted copy (shown, never printed) and a normal copy (hidden, always printed). Only two layers are created for all the links: `links-screen` and `links-print`.

#funcdoc("ocg-link(dest, body, color: blue, stroke: none, fill: none, outset: 1pt, radius: 0pt, print-stroke: none, url-color: auto, url-stroke: auto, url-fill: auto, url-print-stroke: auto, screen: \"links-screen\", print: \"links-print\")",
  [Individual link. `dest` is an address or a label, as for `link`.],
  params: (
    ("color", [colour of the text on screen; `none`: colour unchanged (for a frame only)]),
    ("stroke, fill", [frame and background around the link on screen, e.g. `0.6pt + blue`]),
    ("outset, radius", [outset of the frame (does not enlarge the layout) and rounded corners]),
    ("print-stroke", [optional frame in the printed version (none by default)]),
    ("url-color, url-stroke,\nurl-fill, url-print-stroke", [look of links to an address (destination of type string); the other links (label, position) are "internal"; `auto`: same values as `color`, `stroke`, `fill` and `print-stroke`]),
  ),
  ex: ```typ
#ocg-link("https://typst.app")[typst.app]
#ocg-link("https://www.ctan.org", color: none, stroke: 0.6pt + green, fill: green.lighten(85%))[frame only]
// address in green, internal link in red
#ocg-link("https://typst.app", color: red, url-color: green)[address] and #ocg-link(<target>, color: red, url-color: green)[internal link] to #box[the target] <target>
```)

#funcdoc("ocg-colorlinks(doc, color: blue, stroke: none, fill: none, outset: 1pt, radius: 0pt, print-stroke: none, url-color: auto, url-stroke: auto, url-fill: auto, url-print-stroke: auto, inline: false, line: none, url-line: auto)",
  [Show rule: all the links of `doc` become `ocg-link`s (or `ocg-link-inline`s with `inline: true`; the links of `millefeuille` and of `annot_en.typ` are spared). The `url-…` parameters give links to an address another look; `auto`: same values as the others. `line` and `url-line` (line under the link) are only used with `inline: true`. `@label` references are not modified.],
  ex: ```typ
#show: ocg-colorlinks.with(color: blue, stroke: 0.6pt + blue, url-color: red, url-stroke: 0.6pt + red)
Address: #link("https://typst.app")[typst.app], cross-reference: #link(<target>)[to the target].
#heading(level: 2)[The target] <target>
```)

Limits: the text of the link does not break at the end of a line (the box is unbreakable: for a link that must wrap, see `ocg-link-inline` below); an `ocg-link` cannot be placed inside another layer; copy-pasting from the PDF sees the text twice; printing only applies the print state in readers that handle it (Acrobat), otherwise it keeps the screen look.

#funcdoc("ocg-link-inline(dest, body, color: blue, stroke: none, fill: none, line: none, outset: 1pt, radius: 0pt, print-stroke: none, url-color: auto, url-stroke: auto, url-fill: auto, url-line: auto, url-print-stroke: auto, screen: \"links-screen\", print: \"links-print\")",
  [*Breakable* variant of `ocg-link`: the text stays in the flow, as a *single copy*, and can wrap onto several lines. The link, frame, background and line under the text are placed *line by line* by `ocgpp_en.py`, which replaces the marker link by real links (one per line) and draws the highlighting in two layers created if needed: `screen` (shown, never printed) and `print` (hidden on screen, always printed). A breakable link can therefore be placed *inside another layer* (`gap`, `gapinline`, `ocg-layer`): its highlighting is then visible only if that layer is.],
  params: (
    ("color", [colour of the text, on screen *and* when printed (there is only one copy of the text); `none`: unchanged]),
    ("stroke, fill", [frame and background of each line of the link on screen; a background with transparency is drawn on top of the text]),
    ("line", [line under each line of the link on screen]),
    ("outset, radius", [outset of the frame and background (does not enlarge the layout); rounded corners]),
    ("print-stroke", [optional frame in the printed version (none by default)]),
    ("url-color, url-stroke, url-fill,\nurl-line, url-print-stroke", [look of links to an address; `auto`: same values as the parameters without `url-`]),
    ("screen, print", [names of the two highlighting layers]),
  ),
  ex: ```typ
#block(width: 7cm)[
  See #ocg-link-inline("https://typst.app/docs", stroke: 0.5pt + blue, radius: 2pt)[the Typst documentation, whose title is long enough to wrap onto the next line] for the rest.
]
// address underlined in green, internal link underlined in blue
#ocg-link-inline("https://typst.app", line: 0.6pt + blue, url-line: 0.6pt + green, url-color: green)[address]
#ocg-link-inline(<target>, line: 0.6pt + blue)[internal link] to #box[the target] <target>
```)

#caution[
  *Limits of `ocg-link-inline`.* Without the (up-to-date) post-processor, the link does nothing. The colour of the text also applies when printed, since there is only one copy of the text; the frame, background and line, however, are not printed. An opaque background is drawn *under* the text and stays invisible if the page has a background (`page.fill`): give a semi-transparent background instead, drawn on top.
]

== PDF annotations (`annot_en.typ` module)

The `annot_en.typ` module writes *real PDF annotations*. Typst natively only writes link annotations: each function places a "marker" link on some content, and `ocgpp_en.py` replaces it, at the same position, by the wanted annotation. Without the post-processor, the markers do nothing. The reader can read, edit or delete these annotations, and finds them in the Comments panel. A PDF that only contains annotations is processed without any layer.

#funcdoc("annot-note(message, body: none, title: none, icon: \"Note\", color: yellow, open: false, side: none, print: false)",
  [*Note*: an icon that the reader opens to read the text. Without `body`, the icon is placed at the insertion point; with `body`, it is placed at the start of that content, which stays displayed as it is. The text is *plain text*: no formatting, no formulas.],
  params: (
    ("message", [text of the note]),
    ("body", [content the note is attached to; `none`: at the insertion point]),
    ("title", [title of the note (author shown by the reader)]),
    ("icon", [`"Note"`, `"Comment"`, `"Help"`, `"Insert"`, `"Key"`, `"NewParagraph"` or `"Paragraph"`]),
    ("color, open", [colour of the icon; note open when the document is opened]),
    ("side", [`"left"` or `"right"`: puts the icon in the margin of the page, at the height of the text (it no longer hides anything)]),
    ("print", [the note is printed with the page (not by default: it is a comment)]),
  ),
  ex: ```typ
Check this calculation. #annot-note("Redo the calculation with the exact value.", title: "Teacher")
#annot-note("Mind the sign!", body: [$x = -3$], side: "right", icon: "Comment", color: red)
```)

#funcdoc("annot-highlight(body, note: none, kind: \"highlight\", color: yellow, title: none, opacity: auto, print: true)",
  [*Text markup*: highlight, underline, squiggly line or strikeout of the content, with an optional comment that opens on click. The content can wrap onto several lines (one zone per line).],
  params: (
    ("note, title", [comment (plain text) and its title]),
    ("kind", [`"highlight"`, `"underline"`, `"squiggly"` or `"strikeout"`]),
    ("color, opacity", [colour of the marking; opacity from 0 to 1 (`auto`: that of the reader)]),
    ("print", [marking printed with the page (yes by default)]),
  ),
  ex: ```typ
The result is a positive #annot-highlight(note: "To be justified.", title: "Teacher")[whole number].
#annot-highlight(kind: "underline", color: red)[underlined], #annot-highlight(kind: "squiggly", color: blue)[squiggly]
```)

#funcdoc("annot-attach(path, data: auto, body: auto, label: auto, description: none, relationship: auto, mime-type: auto, embed: true, fill: luma(245), stroke: 0.5pt + luma(130), inset: (x: 5pt, y: 2.5pt), radius: 3pt)",
  [*File attachment with a button.* Attaches a file to the PDF (like `pdf.attach`) and creates in the body of the document a *button* that gives access to it, which Typst does not offer: a "file attachment" annotation is placed exactly on the button, without an icon of its own, and designates the attached file (it is written only once). Depending on the reader, a click (or a double-click) offers to open or save the file.],
  params: (
    ("path", [path of the file (as for `pdf.attach`); Typst stores it in the PDF under its path from the project root (for example `folder/data.csv`), and the script finds it by the end of the path]),
    ("data", [content of the file (`bytes`); `auto`: read from `path`]),
    ("body, label", [`body` replaces the button entirely (image, text…); `label` changes the text of the default button (`auto`: the file name)]),
    ("description, relationship,\nmime-type", [passed to `pdf.attach`]),
    ("embed", [`false`: button only, to a file already attached (by another button or by `pdf.attach`)]),
    ("fill, stroke, inset, radius", [look of the default button (a small grey frame "↓ file name")]),
  ),
  ex: ```typ
The measurements: #annot-attach("measures.csv", description: "Three measurements", data: bytes("x,y\n0,1\n1,3\n2,5\n"))
#annot-attach("measures.csv", embed: false, body: underline[or this link to the same file])
```)

#note[
  *What is checked, and what is not.* The creation of the annotations (types, positions, text, attached file shared by the buttons) was checked by reading the produced PDF with PyMuPDF and by rendering. Their behaviour in each reader (display of the icons, opening of the comments, effect of a click on the attachment button) is not yet in the compatibility file: test it with your readers. Annotations added afterwards are not in the tag tree of the PDF (PDF/UA accessibility).
]

== Sortable table

#funcdoc("ocg-sort-table(headers, rows, name: auto, sortable: auto, default: 0, toggle-order: false, sort-indicator: true, reset: false, ..table-args)",
  [Table *sortable by clicking on the headers* (equivalent of `ocgtabular` of `ocg-p`). One variant of the table is drawn for each possible sort, each in an OCG, all stacked at the same place; a click on a header shows the variant sorted on that column and hides the others. The values of a column must be comparable with each other (numbers with numbers, text with text). The layers and their radio group are created automatically.],
  params: (
    ("headers, rows", [titles of the columns; rows (a list of values per row)]),
    ("name", [prefix of the names of the layers (letters, digits, `-` and `_`); `auto` gives `sort-tbl-n`, n being the rank of the table in the document; the layers are called `prefix-column-asc` or `-desc`, and `prefix-none` for the initial order]),
    ("sortable", [indices (from 0) of the sortable columns; `auto`: all]),
    ("default", [index of the column sorted in ascending order when opened; `none`: the initial order of the rows]),
    ("toggle-order", [adds to each sortable header two arrows, ▲ (ascending) and ▼ (descending); without this option, the title sorts in ascending order]),
    ("sort-indicator", [shows the direction of the sort: an arrow on the active column (without `toggle-order`), or the active arrow in a darker colour (with)]),
    ("reset", [`true`: a small × in the header of the last column brings back the table as it was when opened; a content (for example `[↺]`) replaces the ×]),
    ("table-args", [arguments passed to `table` (`columns`, `align`, `stroke`, `fill`, `inset`…), which replace the default values]),
  ),
  ex: ```typ
#let grades = (("John", "Doe", 5), ("Alice", "Martin", 18), ("Zoe", "Bernard", 12), ("Mark", "Alvarez", 9))
#ocg-sort-table(("First name", "Last name", "Grade"), grades, name: "grades")
#ocg-sort-table(("First name", "Last name", "Grade"), grades, name: "grades2", toggle-order: true, default: 1, reset: true,
  align: (left, left, right))
```)

#note[
  *Why two arrows rather than a click that reverses the direction?* The variants are stacked, and the links of a hidden variant stay clickable in several readers (Foxit, Firefox): the top link would receive the click. The links must therefore be identical (same position, same target) in all variants; the target cannot depend on the current sort, hence one zone per direction. For the same reason, the × of `reset` and the room of the arrows are fixed.
]

== Hidden content and Touying

`hide` removes the links and markers of its content but keeps the counter updates. Touying uses it for `#pause`, `#uncover` and `#alternatives` (default cover). Without precautions, a layer written in a hidden part would advance the internal numbering without leaving a definition or a marker in the PDF, and all the following layers would be shifted.

#funcdoc("ocg-hide-aware(doc)",
  [Show rule that tells `millefeuille` when it is inside a `hide`: in that area, `ocg-layer` and `ocg-when` (and therefore `gap`, `gapinline`, `correction-*`, `ocg-canvas`, `ocg-uncover`…) do not register and just return their content. To be placed once, at the beginning of the document, before the theme's rule.],
  params: (("doc", [the document (`show:` rule)]),),
  ex: ```typ
#import "@preview/touying:0.8.1": *
#import themes.simple: *
#import "ocg_en.typ": *

#show: ocg-hide-aware
#show: simple-theme.with(aspect-ratio: "16-9")

== Exercise
Calculation: $12 + 7 =$ #gap[$19$] \
#pause
A second question: $5 times 6 =$ #gap[$30$]
```)

*Limits*: each subslide is a separate page. A `gap` without a name becomes a different layer on each page (`gap-1`, `gap-4`…) and toggles independently, whereas a named layer (`name: "sol"`) stays shared across pages. If a Touying cover hides the content some other way than `hide` (a colour change, for example), the content is emitted normally and the rule is not needed.

= The post-processor

== Command line

```
python ocgpp_en.py input.pdf output.pdf [options]
python ocgpp_en.py --report file.pdf
```

The script writes a summary (number of layers, groups, forced states), then warnings marked `!` if any. The return code is 1 in case of error (no file is written).

== Options

#tbl(columns: (auto, 1fr),
  table.header[Option][Effect],
  [`--on`], [all layers visible on opening],
  [`--scope none|explicit|page`], [namespaces (§ 4.5); `none` by default],
  [`--strip PATTERNS`], [*removes* the content of these layers (student version)],
  [`--reveal PATTERNS`], [makes this content *permanently visible* (answer-key version)],
  [`--print-on` / `--print-off` / `--print-auto PATTERNS`], [printing: always / never / according to display],
  [`--view-on` / `--view-off` / `--view-auto PATTERNS`], [display on opening: always / never / no forced state],
  [`--export-on` / `--export-off` / `--export-auto PATTERNS`], [export: always / never / no forced state],
  [`--layers-panel`], [opens the Layers panel when the PDF opens (essential for Foxit)],
  [`--untag`], [removes the accessibility tags (tagged PDF) once the layers are created, which makes the file lighter],
  [`--force`], [produces the PDF despite a mismatch between declared layers and markers (not recommended)],
  [`--garbage 0…4`], [PyMuPDF cleaning level (3 by default)],
  [`--report`], [describes a PDF without modifying it],
  [`--only gap|correction`, `--no-actions`], [diagnostic (legacy mode) / obsolete],
)

#note[
  *Making the PDF lighter: `--untag`.* For the post-processor to be able to turn marked content into layers, the document must be compiled with accessibility tags (tagged PDF): `pdf.artifact` only writes its markers on this condition, and the file is noticeably bigger as a result. Once the layers are created, these tags are no longer useful: `--untag` removes them (tagged content, accessibility structure, neutralised annotations). The layers and buttons are not touched; only the final PDF is lighter, and it is no longer a tagged PDF.
]

== Patterns

The options taking `PATTERNS` accept a comma-separated list, with wildcards `*` `?` `[ab]`. A pattern without `/` is also compared with the bare name: `solution` targets `solution` and `ex1/solution`. The word `all` designates *all* the layers
(`--strip all`, `--print-off all`, `--view-auto all`…). A pattern that matches nothing is reported.

The options `--print-*`, `--view-*` and `--export-*` replace the `printocg`, `viewocg` and `exportocg` values written in Typst. They apply in the order `-on`, `-off`, `-auto`: `-auto` wins last and also erases the state declared in Typst.

== Student and answer-key versions

```
python ocgpp_en.py doc.pdf student.pdf --strip  "solution,gap-*"
python ocgpp_en.py doc.pdf answers.pdf --reveal "solution,gap-*"
```

- *`--strip`* really removes the content of the layers (it can no longer be extracted from the PDF) and neutralises the buttons that targeted these layers (they stay drawn, but are inactive).
- *`--reveal`* keeps the content and removes the layer condition: it becomes normal content, and the corresponding layers disappear.
- Both combine well with each other and with the other options. Conditions (`ocg-when`, `ocg-uncover`) that depend on removed layers are simplified: true for a revealed layer, false for a stripped layer.
- For a static PDF that works everywhere (Chrome, Edge, Sumatra…), strip or reveal everything: `--strip all` or `--reveal all`.
- For an interactive version that is *printable without answers*: add `--print-off "solution,gap-*"` (see the warning of § 5: without it, Chrome also prints hidden layers). Only `--strip` guarantees that the answers are not in the file.

== Namespaces

With `ocg-scope`, the same code (an exercise macro, for example) can be used several times with the same names.

#tbl(columns: (auto, 1fr),
  table.header[`--scope`][Effect],
  [`none`], [scopes are ignored: a name designates the same layer throughout the document (default behaviour)],
  [`explicit`], [`name@ex1` is a layer distinct from `name` and from `name@ex2` (displayed `ex1/name`); names without a scope stay global],
  [`page`], [like `explicit`, and any name *without* an explicit scope receives that of its page (`p3/name`): the same code reused on several pages no longer gets mixed up, without touching the source],
)

A `name@` (trailing at sign) stays global. In a scope, `ocg-zone-all()` without names only acts on the layers of that scope; outside a scope it acts on the whole document (in `page` mode, on its page only).

== Safeguards and messages

- *Mismatch*: if the number of markers does not match the number of declared layers (layer nested in a PDF produced with an old version, another `watermark`, `pdf.artifact(kind: "page")` used elsewhere in the document…), the script *refuses* to write the file; `--force` produces it anyway. A layer split by a page break is no longer a cause of mismatch (Appendix A).
- *Nested layer*: refused at Typst compilation, with a message that names the offending layer and suggests `parent:`.
- *Unknown parent, loop of parents*: warning; the parent link is ignored (§ 3.1, "Child layers").
- *Unknown layer*: a button or a condition that cites a name without a layer produces a warning; the button is neutralised.
- *Inconsistent states*: several visible members of a radio group, steps visible on opening… are reported and corrected when possible.
- *Breakable links and annotations*: processed in two passes independent of the mode (named layers or old mode), after the layers; the report shows the "Breakable links" and "Annotations" lines with the number of items processed.
- *Attachment not found*: an `annot-attach` that designates a name that `pdf.attach` did not attach produces the warning `! annot-attach: no attached file named…`, which lists the known attached files; the button stays without effect. If the file is attached but is not found in the tree of attached files of the PDF, the script reports it (`~ annot-attach: …`) and gives the button a copy of the file: the button works, but the file is then present twice in the PDF.

= Readers: what works

Results of the compatibility file (`ocg_compat_test_en.py`) on the readers tested:

#tbl(columns: (auto, 0.45fr, .9fr, 1.0fr, 1.6fr),
  table.header[Feature][Acrobat][Foxit][Firefox][Chrome, Edge, Sumatra],
  [Layers, initial states], [yes], [yes], [yes], [yes],
  [Buttons (click, steps,\ radio, goto)], [yes], [yes (radio: explicit actions)], [yes], [no],
  [Conditional content], [yes], [yes], [yes], [initial states; `/VE` ignored by Sumatra],
  [Hover (`ocg-hover`)], [yes], [yes], [no], [no],
  [Layers panel], [yes], [with `--layers-panel`], [yes], [no (pdf24, Evince: yes)],
  [Forced states: printing,\ display (T17, T18)], [yes], [yes], ["never" states only: "always" states are ignored], [Chrome and other readers tested: "never" and "always" applied, but *every other layer is printed, even hidden*],
)

#caution[
  *Printing from Chrome, Edge and other readers: hidden layers are printed anyway.* These readers do not apply the default rule ("printed only if shown"):
  when printing, all the layers without an explicit print state appear superimposed, answers included. Only a `"never"` state is respected everywhere.\ To make sure an answer never goes onto paper:
  + mark it `printocg: "never"` in Typst, or pass `--print-off "solution,gap-*"` to the post-processor (respected by Acrobat, Foxit, Firefox and Chrome according to tests T17);
  + for an absolute guarantee, distribute a student version without the answers (`--strip`, § 4.4): a removed layer no longer exists in the file.
]

#note[pdf24 and Evince list the layers but do not run the buttons. For an audience that may use a reader without actions (Chrome, Edge, Sumatra), distribute a *static* version (`--strip all` or `--reveal all`).]

Firefox specifics: it applies the "never" usage states (`printocg: "never"`, `viewocg: "never"`) but ignores the "always" states; its forced view states therefore do not make a hidden layer visible (T18). Like Foxit, Firefox does not honour the “hidden” flag (/F 2) of annotations: a hidden annotation still receives clicks (T9). Hover fails on a link (T14) as well as on a form button (T16).

"Child" layers and conditions on several layers (`parent:`, `ocg-when`): according to rendering tests, pdfium (Chrome, Edge) and poppler (Evince, Okular) correctly apply the `/AllOn` condition; MuPDF (SumatraPDF) ignores it and shows the child even if the parent is hidden. The conditional lines of `gapinline` and `correction-flow` (page content whose visibility depends on the layer and its parents) were checked the same way, in the hidden and shown states, with pdfium and poppler; Acrobat, Foxit and Firefox pass tests T19 and T20 of the compatibility file.

Annotations (`annot_en.typ`) and breakable links (`ocg-link-inline`): they are not yet in the compatibility file, so no per-reader result is given here. Notes and markings are standard annotations (`Text` type and text markup); the effect of a click on an attachment button (open, save, nothing) depends on the reader. The links recreated by the script are plain PDF links (address or destination in the document). For `ocg-sort-table`, the links of hidden variants stay clickable in Foxit and Firefox (see above): the function is written so that this has no effect.

Foxit specifics: the exclusivity of radio groups is not applied to actions (the script therefore writes explicit `OFF`s); hidden annotations still receive clicks (the script neutralises its links with a zero-area rectangle); the Layers panel only appears with `--layers-panel`, sometimes only for a locally generated file rather than a downloaded one.

= Troubleshooting

#tbl(columns: (1fr, 1.2fr, 1.6fr),
  table.header[Symptom][Probable cause][Remedy],
  [Typst error "nested layer"], [a layer (`gap`, `gapinline`, `correction-ocg`, `correction-flow`, `ocg-when`…) inside another], [take the layer out of the other's body; place them side by side, e.g. in a `box` with `place`, and declare the dependency with `parent:`],
  [The script refuses: "artifacts … for … declared layers"], [PDF produced with an old `millefeuille`, another `watermark`, or `pdf.artifact(kind: "page")` used elsewhere in the document], [recompile with the current version of `millefeuille`; as a last resort `--force`],
  [A child layer stays visible while its parent is hidden], [MuPDF-based reader (SumatraPDF), which ignores conditions on several layers], [open the PDF in Acrobat, Chrome or Edge, or distribute a static version (`--strip all` or `--reveal all`)],
  [Warning "unknown parent" or "parents in a loop"], [typo in `parent:`, or two layers designating each other], [fix the name; the parent link is ignored in the meantime],
  [The dots of `gapinline` or `correction-flow` do not show, or the zone no longer toggles], [PDF post-processed with an old `ocgpp_en.py`, which does not know the `ocg-cue` link], [update `ocgpp_en.py` and run the post-processing again],
  [The dots stay visible when the answer is shown], [PDF post-processed with an old `ocgpp_en.py` (line drawn as an annotation, which Chrome and Edge do not erase), or reader that ignores conditions on several layers (MuPDF, for a child layer)], [update `ocgpp_en.py` and run the post-processing again; otherwise `cue: false` (or `stroke: none`), or another reader],
  [Button has no effect], [reader without actions, or missing name], [check with `--report`; open in Acrobat Reader],
  [Warning "no named OCG"], [typo, or layer removed by `--strip`/`--reveal`], [fix the name; if intentional, the button is simply neutralised],
  [The same name acts on all the exercises], [scopes ignored by default], [use `ocg-scope` and `--scope explicit`, or `--scope page`],
  [Steps stuck in a reader], [`/VE` ignored and click given to the lowest annotation], [`replace` mode, or `ocg-steps` + `ocg-steps-nav` (exclusive steps)],
  [Conditional content is always visible], [mixed expression in a reader without `/VE` (Sumatra)], [write the condition with simple "and", "or" or "not (or)", or distribute a static PDF],
  [The Layers panel is empty in Foxit], [Foxit does not open it by itself], [`--layers-panel`],
  [Coloured link that wraps onto the next line as a whole], [the box of `ocg-link` is unbreakable], [use `ocg-link-inline` (breakable), or shorten the link text, or use a plain `link`],
  [An `ocg-link-inline`, a note, a highlight or an attachment button does nothing or does not appear], [PDF not post-processed, or post-processed with an old `ocgpp_en.py` (these items are only marker links in the Typst PDF)], [run or update `ocgpp_en.py` and post-process again],
  [The frame or line of a breakable link stays displayed while the layer that contains it is hidden], [post-processor older than `ocg-link-inline`], [update `ocgpp_en.py`],
  [Warning "no attached file named…"], [`annot-attach` with `embed: false` while no button and no `pdf.attach` attaches the file, or a different path (the message lists the known attached files)], [attach the file once (`embed: true`) and use the same path everywhere; if two attached files have the same name in different folders, give a path long enough to tell them apart (for example `a/data.csv`)],
  [Message `~ annot-attach: … the button gets a copy of the file`], [the file is attached, but the script did not find it in the tree of attached files of the PDF (unusual structure)], [the button works; to avoid the copy, report the case with the Typst and PyMuPDF versions],
  [`ocg-sort-table`: several tables stacked after a click], [PDF compiled with an old version of the function (the initial-order layer was not in the group)], [recompile with the current version of `millefeuille`],
  [Hover has no effect], [reader without hover actions], [use Acrobat Reader or Foxit, or replace with a button],
  [With Touying, after a `#pause`, the following buttons stop working], [layers written in hidden content (`hide`): the internal numbering is shifted], [add `#show: ocg-hide-aware` before the theme (see "Hidden content and Touying")],
)

= Appendices

== Appendix A — Internal links

The functions of `millefeuille` write special links that the script reads and then removes or transforms. Knowing them helps to interpret a PDF that has not been post-processed.

#tbl(columns: (auto, 1fr),
  table.header[Link][Role],
  [`ocg-def:n:state[flags]:name[^parent]`], [declares the layer `name` (visible if state = 1); flags: `p`/`n` printing, `v`/`h` display, `e`/`x` export (always/never); `^parent` (optional): parent layer, see `parent:`],
  [`ocg-cond:n:expression`], [declares conditional content (`ocg-when`, `ocg-uncover`, `ocg-only`)],
  [`ocg-steps:id:n:start`], [declares `n` numbered steps],
  [`ocg-radio:group:names`], [declares a radio group],
  [`ocg-toggle:name`], [`ocg-zone` zone],
  [`ocg-cue:RRGGBB;w=…;d=…;p=…;cap=…:name`], [`ocg-zone-cue` zone: like `ocg-toggle`, plus a line under the zone, visible only when the layer is hidden; `RRGGBB` colour, `w` thickness (pt), `d` dash lengths (pt, empty = solid line), `p` phase, `cap` caps. The old form `ocg-cue:RRGGBB:name` is still accepted],
  [`ocg-all:mode:names`], [`ocg-zone-all` zone],
  [`ocg-cycle:group:name`], [`ocg-cycle` zone],
  [`ocg-goto:k:names`], [`ocg-goto` zone],
  [`ocg-step:mode:loop:direction:names`], [`ocg-step-zone` / `ocg-stepper` zone],
  [`ocg-stepnav:direction:loop:id`  ·  `ocg-stepgo:id:k`], [`ocg-steps-zone` / `ocg-steps-goto` zones],
  [`ocg-hover:mode:names`], [`ocg-hover` zone],
  [`ocg-linkdeco:id=…&(url=…|pg=…&x=…&y=…)
  &sc=…&pr=…&o=…&r=…&st=…&ln=…&ps=…
  &f=…&fa=…&in=…`], [breakable link (`ocg-link-inline`): destination (`url`, or page and position `pg`, `x`, `y` in points from the top of the page), layer names `sc` (screen) and `pr` (print), outset `o` and radius `r`, frame `st`, line `ln`, printed frame `ps` (same form as `ocg-cue`), background `f` and opacity `fa`, `in`: layer that contains the link. The script replaces it by real links, one per line],
  [`annot-note:id=…&msg=…&…`  ·\  `annot-hl:id=…&kind=…&…`  ·\  `annot-attach:id=…&name=…&…`], [annotations of `annot_en.typ` (note, text markup, file attachment); the values are percent-encoded]
)

One last marker is not a link: after each layer, `millefeuille` writes an *empty* PDF artifact of type `page` (`/Artifact<</Type/Page>>`), which closes the layer. A layer split by a page break gives one `watermark` marker per page; the post-processor puts in the same layer all the markers located before the next sentinel. Because of this, `pdf.artifact(kind: "page")` must not be used elsewhere in a document that uses `millefeuille`. A PDF produced without sentinels (old version) is processed as before: one marker per layer.

#pagebreak()
== Appendix B — The compatibility file

// `python ocg_compat_test_en.py compat.pdf [--panel]` produces 

`compat_en.pdf` is a PDF of 20 tests to open in each reader; each test displays OK or KO after the click (or on opening), and 
the last page gives the observed results (Acrobat, Foxit, Firefox) and a table to complete. \ //`--panel` 
It requests that the Layers panel be opened by the reader on opening.

#tbl(columns: (auto, 1fr),
  table.header[Test][Checks],
  [T1, T2], [`Toggle` action; multiple `ON`/`OFF` actions],
  [T3], [exclusivity of radio groups applied to actions],
  [T4 to T7, T11], [`/OC` condition on an annotation: hidden layer, the topmost receives the click, `AllOff`, `AnyOn` policies, `/VE` expression],
  [T8], [initial states],
  [T9], [hidden annotation not clickable],
  [T10], [full Layers panel],
  [T12, T13], ["next step" stacks (cumulative, exclusive)],
  [T14, T16], [hover on a link (non-standard); on a form button (used by `ocg-hover`)],
  [T15], [conditional content with a `/VE` expression],
  [T17], [forced print states, and the principle of `ocgcolorlinks`],
  [T18], [forced view state],
  [T19], [child layers (`parent:`): page content conditional on two layers (`/AllOn`)],
  [T20], [line of `gapinline` / `correction-flow`: page content visible only when a layer is hidden (`/AllOff`)],
)

// == Appendix C — Ideas not carried out

// Buttons reflecting the state of the layer; native check boxes and radio buttons; highlighting on click and customisable tooltip; nested layers written as such in the source (today: `parent:` with layers side by side); locking layers in the panel; reset on opening of each page; JavaScript (toggle button, counters); other packages (lilaq, cetz-plot, touying); single command with a `--watch` mode; `--strict` mode.
