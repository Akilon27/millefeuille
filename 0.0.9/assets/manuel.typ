// manuel.typ — manuel de ocg.typ et ocgpp.py (calques PDF avec Typst)
// Compilation : typst compile manuel.typ manuel.pdf

#set document(title: "Calques PDF avec Typst — manuel", author: "Akilon")
#set page(paper: "a4", margin: (x: 2.2cm, y: 2cm), numbering: "1",
  footer: context align(center, text(size: 8pt, fill: gray)[Calques PDF avec Typst — page #counter(page).display()]))
#set text(lang: "fr", size: 10.5pt)
#set par(justify: true, leading: 0.62em)
#set heading(numbering: "1.1")
#show heading.where(level: 1): it => { pagebreak(weak: true); v(0.4em); it; v(0.3em) }
#show heading.where(level: 3): set text(size: 11pt)
#show raw.where(block: true): it => block(fill: luma(246), inset: 7pt, radius: 3pt, width: 100%, stroke: 0.4pt + luma(220), it)
#show raw.where(block: false): it => box(fill: luma(240), inset: (x: 2pt), outset: (y: 2.5pt), radius: 2pt, it)
#show link: set text(fill: rgb("#1a56a0"))

#let note(x) = block(inset: 8pt, fill: rgb("#eef4fb"), stroke: (left: 2pt + rgb("#4a7fb5")), radius: 2pt, width: 100%, x)
#let alerte(x) = block(inset: 8pt, fill: rgb("#fdf1e7"), stroke: (left: 2pt + rgb("#d9822b")), radius: 2pt, width: 100%, x)
#let tableau(..args) = {
  set par(justify: false)
  table(stroke: 0.4pt + luma(190), inset: 5pt, fill: (_, y) => if y == 0 { luma(235) }, ..args)
}

// Fiche de fonction : signature, description, tableau de paramètres, exemple.
#let fonction(sig, desc, params: (), ex: none) = block(breakable: true, below: 1.1em)[
  #block(sticky: true, above: 1em, below: 0.4em, text(weight: "bold", size: 10.5pt, raw(sig, lang: "typ")))
  #desc
  #if params.len() > 0 {
    v(0.2em)
    tableau(columns: (auto, 1fr), table.header[Paramètre][Rôle], ..params.map(p => (raw(p.at(0)), p.at(1))).flatten())
  }
  #if ex != none { ex }
]

#align(center)[
  #v(3cm)
  #text(size: 26pt, weight: "bold")[`Millefeuille` : Calques PDF avec Typst] \
  #v(0.4em)
  #text(size: 14pt, fill: gray)[Manuel de `Millefeuille`, `ocgpp.py` \ et `compat.pdf`]
  #v(1.2cm)
  #block(width: 12cm, text(size: 11pt)[Boutons, étapes de présentation, contenus conditionnels, survol, 
  impression, \ versions élève et corrigé : ce manuel décrit tout ce que permet le système.])
]
#v(1fr)
#note[
  *Fichiers fournis.* `Millefeuille` (bibliothèque Typst, avec les modules `ocg.typ` et `annot.typ` des calques et annotations PDF) · `ocgpp.py` ou `OCGStudio.exe` (transforme le PDF) ·
  `compat.pdf` (PDF de test pour vos lecteurs) · `exemples.typ` (un exemple par fonction et par option).
]
#pagebreak()
#outline(depth: 2, indent: 1.2em)

= Présentation

== Principe

Typst ne sait pas créer de calques PDF (OCG, _optional content groups_). Le système fonctionne en deux temps :

+ *Typst* : les fonctions de `Millefeuille` marquent les contenus à mettre en calque (marqueurs invisibles avec `pdf.artifact`) et les zones cliquables (liens spéciaux).
+ *Post-traitement* : `ocgpp.py` (qui s'appuie sur PyMuPDF) lit le PDF, transforme chaque marqueur en vrai calque, chaque lien en action (afficher, masquer, basculer…), et écrit un nouveau PDF.

Tout ce qui est interactif (boutons, étapes, survol) se règle donc dans le source Typst ; tout ce qui concerne le fichier final
(version élève ou corrigé, impression, portées de noms) se règle en ligne de commande, sans toucher au source.

Le même mécanisme sert à deux autres familles de fonctions : les *liens sécables* (`ocg-link-inline`, § 3.9) et les *annotations PDF* du module `annot.typ` (notes, surlignage, pièces jointes, § 3.10). Typst n'écrit nativement que des annotations de lien : chacune de ces fonctions pose un lien « marqueur » que `ocgpp.py` remplace, à la même position, par de vrais liens ou par l'annotation voulue. Un PDF qui ne contient que des annotations ou des liens sécables est traité sans calque.

== Prérequis et démarrage rapide

- Une version de Typst ($>=0.15.0$) dont `pdf.artifact` accepte `kind: "watermark"` (celle déjà utilisée pour développer ce système).
- Python 3 avec PyMuPDF : `pip install pymupdf`. Les paquets CeTZ et fletcher ne sont nécessaires que pour `ocg-canvas` et `ocg-fletcher` ou `OCGStudio`.
- Importer `millefeuille`, puis :

```typ
#import "@preview/millefeuille:0.1.0": ocgfr
#import ocgfr:*

Calcul : 12 + 7 = #gap[19]

#box(width: 8cm, height: 1.2em, ocg-layer("note", text(red)[Une remarque cachée.]))
#ocg-zone("note", box(inset: 4pt, stroke: 0.5pt)[Afficher / masquer])
```

```
typst compile doc.typ doc.pdf
python ocgpp.py doc.pdf doc-ocg.pdf
```

Ouvrez `doc-ocg.pdf` dans Acrobat Reader : les pointillés et le bouton fonctionnent, et le panneau Calques liste « gap-1 » et « note ».

#note[`python ocgpp.py --report doc-ocg.pdf` décrit le contenu d'un PDF : calques, états, boutons et leurs actions. C'est l'outil de contrôle à garder sous la main.]

= Notions de base

== Calques et noms

Un *calque* est un contenu qui peut être affiché ou masqué. Il est désigné par un *nom* : tous les contenus de même nom forment le _même_ calque,
même s'ils sont à des endroits ou sur des pages différents. Un nom peut contenir des lettres, des chiffres, des accents et des espaces.
Évitez `,` `:` `(` `)` et `@`, qui servent de séparateurs en interne. Le mot `all` est réservé aux options du post-processeur (§ 4.3).

Les calques sont créés par `ocg-layer`, `gap`, `gapinline`, `correction-ocg`, `correction-flow`, `ocg-switch`, `ocg-canvas`, `ocg-fletcher`, `ocg-passes` et `ocg-steps`.
Les noms automatiques (`gap-1`, `correction-2`…) sont numérotés dans l'ordre du document.

== États initiaux

Par défaut, un calque est *masqué* à l'ouverture. `on: true` le rend visible. Pour les groupes de figures (`ocg-canvas`…), `on:` est la liste des
groupes visibles. L'option `--on` du post-processeur rend tout visible. Dans un groupe radio ou une série d'étapes, une seule OCG doit être visible au départ.

== Zones cliquables

Une *zone* est du contenu Typst ordinaire (un `box`, un texte…) enveloppé par une fonction de bouton (`ocg-zone`, `ocg-cycle`, `ocg-stepper`…). Le post-processeur
y colle l'action. Les zones de `gap`, `gapinline`, `correction-ocg`, `correction-flow` et `ocg-switch` sont intégrées : on clique sur les pointillés ou sur l'espace blanc réservé.
Une zone reste cliquable même quand son calque est masqué, puisqu'elle n'est pas dedans.

#alerte[
  *Trois règles pour les contenus de calques* (le compilateur ou le script vous prévient sinon) :
  + *pas d'imbrication* : un calque ne peut pas contenir un autre calque (ni `gap`, `gapinline`, `correction-ocg`, `correction-flow`, `ocg-when`, `ocg-canvas`). Placez-les côte à côte et, si l'un ne doit apparaître qu'avec l'autre, déclarez la dépendance avec `parent:` (§ 3.1, « Calques enfants ») ;
    - Attention : un calque placé dans `page(background: …)`, par exemple, perd son marqueur : Typst balise déjà l’arrière-plan comme artefact, et le post-processeur refuse alors le PDF.
  + *saut de page* : un calque en flux (`correction-flow`, ou `ocg-layer` autour d'un contenu qui s'écoule) peut être coupé par un saut de page ; `gap` et `correction-ocg`, de taille fixe, ne se coupent pas ;
  + un calque *réserve sa place* : masqué, il laisse un blanc. Mettez-le dans un `box` ou un `block` de taille voulue (sauf `correction-ocg(overlay: true)` qui n'occupe pas d'espace dans le flux et s'affiche par-dessus la suite).
]

== Modes du post-processeur

Le script choisit seul : *mode nommé* pour les documents faits avec `Millefeuille` (calques nommés, groupes, étapes…), *mode ancien* pour de
vieux PDF à `gap` et `correction-ocg` numérotés (sans nom). Les options `--strip`, `--reveal`, `--scope` et `--print/view/export-*`
ne concernent que le mode nommé.

= Référence des fonctions Typst

Dans les signatures, les paramètres sont donnés avec leur valeur par défaut. `body`/`contenu` désigne le contenu à envelopper.

== Calques et réponses masquables

#fonction("ocg-layer(name, body, on: false, inline: false, parent: none, printocg: \"ifvisible\", viewocg: \"ifvisible\", exportocg: \"ifvisible\")",
  [Met `body` dans le calque `name`. C'est la brique de base ; les autres fonctions de calques s'appuient dessus.],
  params: (
    ("name", [nom du calque]),
    ("on", [visible à l'ouverture]),
    ("inline", [`true` : le calque est placé au milieu d'un paragraphe (sans cette option, l'enregistrement du calque coupe le paragraphe). C'est ce qu'utilisent `gapinline` et les réponses en flux]),
    ("parent", [nom d'un calque parent : le contenu n'est visible que si le parent l'est aussi (voir « Calques enfants »)]),
    ("printocg, viewocg, exportocg", [états d'usage, voir § 3.8]),
  ),
  ex: ```typ
#box(width: 9cm, height: 1.2em, ocg-layer("indice", text(red)[Pensez à la hauteur.]))
#box(width: 9cm, height: 1.2em, ocg-layer("rappel", [Texte visible dès l'ouverture], on: true))
// calque au milieu d'une phrase, avec une zone cliquable et un trait quand il est masqué
Réponse : #ocg-layer("rep", inline: true, ocg-zone-cue("rep", [une réponse qui peut passer à la ligne], c: blue)).
```)

#fonction("gap(body, name: auto, on: false, c: gray, redact:false, parent: none, maths: false, color: auto, fill-color: auto, height: 1.4em, baseline: 0.4em, printocg: …, viewocg: …, exportocg: …)",
  [Réponse masquable à l'intérieur d'une ligne : des pointillés cliquables réservent la place de `body`. Par défaut le contenu est composé comme du texte ou du code (`maths: true` pour une formule). La zone est une boîte de taille fixe, qui ne passe pas à la ligne : pour une réponse longue, utilisez `gapinline`, mais utilisez `gap` pour une version élève car les pointillés restent. ],
  params: (
    ("name", [nom du calque ; `auto` donne `gap-1`, `gap-2`… Un même nom partage le calque]),
    ("c", [couleur des pointillés]),
    ("redact", [Option pour avoir la boite remplie en couleur `c` pour une apparence texte censuré]),
    ("color, fill-color", [Couleur de la réponse et de son fond]),
    ("parent", [calque parent (voir « Calques enfants »)]),
    ("maths", [`true` : la réponse est composée comme une formule ; `false` par défaut : le contenu est composé comme du texte ou du code]),
    ("height, baseline", [hauteur de la zone réservée et position par rapport à la ligne de texte (à ajuster pour du code)]),
  ),
  ex: ```typ
$12 + 7 =$ #gap[$19$] \
$5 times 6 =$ #gap(c: blue)[$30$] \
La capitale de la France est #gap(maths: false)[Paris].
```)

#fonction("correction-ocg(body, name: auto, on: false, parent: none, overlay: false, fill: auto, width-scale: 1, printocg: …, viewocg: …, exportocg: …)",
  [Bloc masquable *insécable* : par défaut (`overlay: false`), l'espace réservé (le blanc quand il est masqué) est lui-même cliquable et ne se coupe pas entre deux pages (pour un contenu long, utilisez `correction-flow`). Avec `overlay: true`, le bloc ne réserve pas d'espace dans le flux : il démarre à l'endroit de son appel et s'affiche *par-dessus* le texte qui le suit dans le document (nécessite `foreground: render-correction-overlays()` dans `#set page(...)`). Noms automatiques `correction-1`…],
  params: (
    ("name", [nom du calque ; `auto` donne `correction-1`, `correction-2`…]),
    ("on", [visible à l'ouverture]),
    ("parent", [calque parent (voir « Calques enfants »)]),
    ("overlay", [`true` : affiche la correction par-dessus le contenu suivant sans réserver d'espace (via `render-correction-overlays()`)]),
    ("fill", [couleur de fond opaque utilisée lorsque `overlay: true` pour masquer le texte situé dessous ; `auto` : le fond de la page s'il y en a un, sinon aucun]),
    ("width-scale", [fraction de la largeur disponible dans laquelle le contenu est composé en mode superposition (`1` : toute la largeur ; `0.8` : un bloc plus étroit)]),
  ),
  ex: ```typ
// Mode standard (espace réservé dans le flux)
#correction-ocg(name: "sol")[#text(red)[*Solution :* on factorise, donc $x = 3$.]]
#ocg-zone("sol", box(inset: 4pt, stroke: 0.5pt)[Afficher la solution])

// Mode superposition (par-dessus le texte suivant, avec #set page(foreground: render-correction-overlays()))
#correction-ocg(name: "sol-ov", overlay: true)[#text(red)[*Solution :* affichée par-dessus la suite.]]
```)

#fonction("render-correction-overlays()",
  [Fonction de rendu différé en fin de page à placer dans `#set page(foreground: render-correction-overlays())`. Dessine toutes les `correction-ocg(..., overlay: true)` de la page courante au-dessus du contenu qui suit leur point d'appel.])

#fonction("gapinline(body, name: auto, on: false, c: gray, stroke: auto, cue: true, parent: none, maths: false, color: auto, printocg: …, viewocg: …, exportocg: …)",
  [Réponse masquable *en ligne, sans `box`* : le texte est écrit une seule fois, dans le flux de la ligne, à l'intérieur du calque, et la zone cliquable l'entoure. Contrairement à `gap` (zone de taille fixe), la réponse peut *passer à la ligne* : la zone cliquable et le trait suivent chaque ligne. Masquée, la réponse laisse un blanc de sa taille, avec un trait dessous (voir `stroke`, disparaît en mode élève : avec `--strip`). Les noms automatiques sont ceux de `gap` (`gap-1`, `gap-2`…).],
  params: (
    ("name", [nom du calque ; `auto` donne `gap-1`, `gap-2`… Un même nom partage le calque]),
    ("c", [couleur du trait ; ignorée si `stroke` en donne une]),
    ("stroke", [aspect du trait sous la réponse masquée : n'importe quel trait Typst (voir `ocg-zone-cue`). `none` retire le trait]),
    ("cue", [`false` : pas de trait (comme `stroke: none`)]),
    ("parent", [calque parent (voir « Calques enfants »)]),
    ("maths", [`true` : la réponse est composée comme une formule ; `false` par défaut, comme pour `gap`]),
    ("color", [couleur du texte de la réponse]),
  ),
  ex: ```typ
Dans un triangle, la somme des angles vaut #gapinline[180°, quelle que soit la forme du triangle, à condition de se placer dans le plan] ; c'est tout. \
L'équation $2x + 1 = 7$ a pour solution #gapinline(maths: true)[$x = 3$]. \
Aspect du trait : #gapinline(c: red)[rouge], #gapinline(stroke: (paint: blue, thickness: 1.5pt, dash: "dotted"))[points bleus], #gapinline(stroke: none)[sans trait].
```)

#fonction("correction-flow(body, name: auto, on: false, c: gray, stroke: auto, cue: true, parent: none, printocg: …, viewocg: …, exportocg: …)",
  [Bloc masquable *sécable* : comme `correction-ocg`, mais en flux. Le contenu n'est pas dans une boîte de taille fixe : il peut passer à la page suivante. Il est écrit une seule fois, dans le calque, entouré de la zone cliquable (une zone par ligne de texte, sur chaque page) ; masqué, il réserve la place de son contenu et un trait est tracé sous chaque ligne. Noms automatiques `correction-1`… (la même suite que `correction-ocg`).
  Un calque coupé par un saut de page produit un marqueur par page : chaque calque est fermé par un marqueur vide, et le post-processeur range dans le même calque tous les marqueurs qui précèdent (Annexe A).],
  params: (
    ("name", [nom du calque ; `auto` donne `correction-1`…]),
    ("c, stroke, cue", [couleur, aspect et suppression du trait : comme pour `gapinline`]),
    ("parent", [calque parent (voir « Calques enfants »)]),
  ),
  ex: ```typ
#correction-flow(name: "sol")[
  *Résolution de* $3x - 5 = 2x + 4$.

  Étape 1 : regrouper les termes en $x$ à gauche. \
  $ 3x - 2x = 4 + 5 $
  Étape 2 : simplifier. \
  $ x = 9 $
]
#ocg-zone("sol", box(inset: 4pt, stroke: 0.5pt)[Afficher la solution])
```)

#fonction("ocg-zone-cue(name, body, c: gray, stroke: auto)",
  [Comme `ocg-zone`, avec en plus un trait (en petits ronds imitant ceux de `gap`) sous la zone, *visible seulement quand le calque est masqué* (attention, le trait disparait avec `--strip gap-*`). C'est la zone intégrée à `gapinline` et à `correction-flow` ; on l'utilise directement, à l'intérieur d'un `ocg-layer`, pour construire sa propre réponse en flux.],
  params: (
    ("name", [nom du calque à basculer]),
    ("c", [couleur du trait quand `stroke` n'en précise pas (gris par défaut)]),
    ("stroke", [n'importe quel trait Typst : couleur, épaisseur, motif de tirets, extrémités (voir ci-dessous)]),
  ),
  ex: ```typ
#ocg-layer("rep", inline: true,
  ocg-zone-cue("rep", [une réponse qui peut passer à la ligne], stroke: (paint: blue, dash: "dashed")))
```)

*Le trait.* `stroke` accepte une valeur de trait Typst. Ce qui n'est pas précisé garde l'aspect par défaut (gris, 0,8 pt, tirets de 1 pt et 3 pt, extrémités plates) : pour un trait plein, il faut donc écrire `dash: "solid"`.

#tableau(columns: (1.3fr, 1fr),
  table.header[`stroke`][Aspect],
  [`auto`], [gris (`c`), points ronds "comme" ceux de gap
    // gris (`c`), 0,8 pt, tirets 1 pt / 3 pt
  ],
  [`2pt + blue`], [
    bleu, points ronds de 2 pt
    // bleu, 2 pt, tirets par défaut
  ],
  [`(paint: green, thickness: 1.5pt, dash: "dotted")`], [points verts de 1,5 pt],
  [`(dash: "loosely-dash-dotted")`], [tirets-points espacés (tous les motifs de Typst sont acceptés)],
  [`(thickness: 0.6pt, paint: black, dash: "solid")`], [trait plein noir],
  [`(thickness: 2pt, cap: "round", dash: (array: (0.01pt, 5pt), phase: 0pt))`], [points ronds],
  [`none`], [pas de trait],
)

_Remarque_ : 
- `gap` a des *pointillés réels* : ce sont des caractères de la page, donc visibles dans tous les lecteurs et à l’impression, sans dépendre du post-processeur. Dans une version élève (`--strip`), ils restent comme espace à compléter. 
- `gapinline` : Le trait est un contenu de page conditionné par l’état du calque, qui dépend de la version du post-processeur et du support des OCMD (il disparaît avec `--strip`). OK dans Acrobat, Foxit et Firefox, mais pas avec tous les lecteurs.

La couleur doit être unie (ni dégradé ni motif) et sa transparence n'est pas reprise ; les épaisseurs en `em` sont acceptées. Techniquement, le trait est dessiné par le post-processeur dans le contenu de la page, dans un contenu conditionnel : il n'est visible que si le calque est masqué (ou, pour un calque enfant, si le calque ou l'un de ses parents est masqué, voir « Calques enfants »). Il s'imprime comme le reste du contenu de la page. Le post-processeur doit être à jour : une ancienne version ne reconnaît pas le lien `ocg-cue` et la zone ne bascule plus.

#fonction("code-gap(it, marker: \"@@\", ..options)  ·  code-gaps(doc, marker: \"@@\", ..options)",
  [*Trous dans un bloc de code.* Dans un bloc de code (`raw`), le texte est littéral : on ne peut pas y écrire `#gap[…]`. On entoure donc les parties à cacher de *marqueurs* (`@@` par défaut,
  le même avant et après chaque réponse ; à choisir absent du code), et `code-gap` transforme chaque partie marquée en `gap`. `code-gaps` est la règle d'affichage qui traite automatiquement tous les blocs
  de code contenant le marqueur.],
  params: (
    ("it", [le bloc de code, marqueurs compris]),
    ("marker", [le délimiteur ; une même chaîne ouvre et ferme chaque réponse]),
    ("options", [transmises à `gap` : `name` (même nom = un seul calque pour tous les trous du bloc), `on`, `c`, `printocg`, `viewocg`, `exportocg`, `height`, `baseline`]),
    ("block-args", [options du `block` qui contient le code (fond, marges, bordure…) ; par défaut un fond gris clair]),
    ("numbers", [`true` : numérote les lignes du code (les numéros sont placés dans la marge de la page)]),
  ),
  ex: ````typ
#code-gap(```python
def carre(x):
    return @@x * x@@
```)

#[
  #show: code-gaps.with(name: "tp1")
  ```latex
  \int_0^1 @@x^2@@ \, dx = @@\frac{1}{3}@@
  ```
]
````)

La coloration syntaxique est appliquée morceau par morceau (elle ignore le contexte d'une ligne à l'autre). Les blocs de code qui ne contiennent pas le marqueur restent inchangés.

#fonction("ocg-scope(name, body)",
  [Espace de noms : tous les noms utilisés dans `body` reçoivent la portée `name`. Les portées s'emboîtent (`ex1/q2`). Sans option du post-processeur,
  les portées sont *ignorées* ; avec `--scope explicit` ou `--scope page`, `solution@ex1` et `solution@ex2` deviennent deux calques distincts (§ 4.5).
  Dans une portée, `ocg-zone-all()` sans noms n'agit que sur les calques de cette portée. Un nom `n@autre` vise une autre portée ; `n@` reste global.],
  ex: ```typ
#let exercice(titre) = {
  [*#titre* : #gap[$a + b$]]
  h(1em)
  box(width: 4cm, height: 1.2em, ocg-layer("sol", text(red)[solution]))
  ocg-zone("sol", box(inset: 3pt, stroke: 0.5pt)[solution])
}
#ocg-scope("exo1", exercice("Exercice 1"))
#ocg-scope("exo2", exercice("Exercice 2"))
```)

=== Calques « enfants » : `parent:`

Typst ne garde que le marqueur du calque *extérieur* : un calque écrit dans le corps d'un autre n'aurait aucun marqueur dans le PDF et décalerait tous les suivants. L'imbrication reste donc refusée (§ 2.3). On l'obtient autrement : les calques s'écrivent *côte à côte*, et `parent:` déclare qu'un calque ne doit apparaître que si un autre l'est aussi.

#tableau(columns: (auto, 1fr),
  table.header[Fonction][Paramètre],
  [`ocg-layer`, `gap`, `gapinline`, `correction-ocg`, `correction-flow`], [`parent: "A"`],
  [`ocg-canvas`, `ocg-fletcher`, `ocg-passes`], [`parents: (enfant: "parent", …)` (un dictionnaire : une entrée par groupe enfant)],
)

- Le contenu de l'enfant n'est visible que si *tous ses ancêtres et lui-même* sont actifs : masquer « A » fait disparaître « B », même si la case de « B » reste cochée. Les chaînes (C sous B sous A) fonctionnent.
- Dans le panneau Calques, l'enfant est rangé sous son parent (arbre `A [B [C]]`). Un bouton sur « B » le bascule normalement.
- Un enfant de `gapinline` ou de `correction-flow` affiche son trait dès que le parent ou l'enfant est masqué.
- Le parent doit être un calque du document : un parent inconnu ou une boucle de parents donne un avertissement du post-processeur et le lien est ignoré ; un calque ne peut pas être son propre parent (erreur à la compilation).
- Avec `--reveal`, un parent rendu visible disparaît de la condition ; avec `--strip`, un parent supprimé supprime aussi ses enfants.

```typ
#box(width: 100%, height: 2.3cm, {
  place(top + left, ocg-layer("cadre", on: true, rect(width: 7cm, height: 2.1cm, stroke: 1pt)))
  place(top + left, dx: 0.5cm, dy: 0.4cm,
    ocg-layer("détails", parent: "cadre", on: true, circle(radius: 0.6cm, fill: aqua)))
  place(top + left, dx: 2.2cm, dy: 0.7cm,
    ocg-layer("légende", parent: "détails", on: true)[Cercle : un détail du cadre])
})
#ocg-zone("cadre", box(inset: 4pt, stroke: 0.5pt)[cadre]) #ocg-zone("détails", box(inset: 4pt, stroke: 0.5pt)[détails])
```

Dans une figure, on déclare la hiérarchie avec `parents:` :

```typ
#import "@preview/cetz:0.5.2"
#ocg-canvas(cetz, length: 1cm, on: ("hauteur",), parents: (aire: "hauteur", formule: "aire"), {
  import cetz.draw: *
  line((0, 0), (6, 0), (4, 3.4), close: true)
  ocg-group("hauteur", line((4, 3.4), (4, 0), stroke: (paint: red, dash: "dashed")))
  ocg-group("aire", rect((0, 0), (6, 1.7), fill: blue.transparentize(80%)))
  ocg-group("formule", content((3, -0.9), $cal(A) = (b times h) / 2$))
})
```

La condition est écrite dans le PDF (`/AllOn` sur le parent et l'enfant). Lecteurs : Acrobat, Foxit et Firefox (test T19) ; vérifié aussi par rendu avec pdfium (Chrome, Edge) et poppler (Evince, Okular) ; les lecteurs fondés sur MuPDF (SumatraPDF) n'appliquent pas les conditions à plusieurs calques (voir § 5).

== Boutons

#fonction("ocg-zone(name, body)",
  [Zone qui *bascule* le calque `name`. Si `name` appartient à un groupe radio, la zone le *sélectionne* (affiche ce membre, masque les autres). Plusieurs zones peuvent viser le même calque.],
  ex: ```typ
#ocg-zone("indice", box(inset: 4pt, stroke: 0.5pt)[Indice])
```)

#fonction("ocg-zone-all(body, mode: \"toggle\", names: ())",
  [Zone qui agit sur plusieurs calques à la fois.],
  params: (
    ("mode", [`"on"` tout afficher, `"off"` tout masquer, `"toggle"` inverser chaque calque (si les états diffèrent, ils restent différents)]),
    ("names", [nom ou liste de noms ; vide = tous les calques du document (ou de la portée courante)]),
  ),
  ex: ```typ
#ocg-zone-all(mode: "on", box(inset: 4pt, stroke: 0.5pt)[Tout afficher])
#ocg-zone-all(mode: "off", names: ("a", "b"), box(inset: 4pt, stroke: 0.5pt)[Masquer a et b])
```)

#fonction("ocg-radio(..names, group: none)",
  [Déclare un groupe « boutons radio » : une seule des OCG nommées est visible à la fois. `group` donne un identifiant au groupe (pour `ocg-cycle`).
  À déclarer une fois, n'importe où. Au plus un membre doit être visible à l'ouverture (sinon seul le premier est gardé). Un calque appartient à un seul groupe.],
  ex: ```typ
#ocg-radio("choix-1", "choix-2", "choix-3", group: "choix")
```)

#fonction("ocg-cycle(group, name, body)",
  [Zone qui *affiche* `name` et *masque explicitement* les autres membres du groupe `group` (résultat indépendant de la gestion des groupes radio par le lecteur).
  Le groupe n'a pas besoin d'être déclaré : `ocg-cycle` le crée s'il n'existe pas et y ajoute `name` ; les membres sont la réunion des `ocg-radio` et des `ocg-cycle` de même groupe.],
  ex: ```typ
#ocg-cycle("droites", "hauteur", box(inset: 4pt, stroke: 0.5pt)[Hauteur])
#ocg-cycle("droites", "mediane", box(inset: 4pt, stroke: 0.5pt)[Médiane])
```)

#fonction("ocg-goto(names, upto, body)",
  [Zone cumulative : affiche les `upto` premiers calques de `names` et masque les suivants (`upto = 0` masque tout).],
  params: (("upto", [un entier, ou le nom d'un calque de la liste (affiche jusqu'à celui-ci inclus)]),),
  ex: ```typ
#ocg-goto(("e1", "e2", "e3"), 2, box(inset: 4pt, stroke: 0.5pt)[Étapes 1 à 2])
#ocg-goto(("e1", "e2", "e3"), "e3", box(inset: 4pt, stroke: 0.5pt)[Tout])
```)

== Parcourir des étapes

#fonction("ocg-step-zone(names, body, mode: \"add\", loop: true, dir: \"next\")",
  [Zone *séquentielle* : à chaque clic sur la même zone, l'étape suivante apparaît. L'état courant est lu dans la visibilité réelle des calques (le bouton
  « Réinitialiser » remet donc bien le compteur à zéro). Les calques de `names` doivent être tous masqués à l'ouverture.],
  params: (
    ("mode", [`"add"` cumulatif (les étapes précédentes restent) ou `"replace"` exclusif (chaque étape remplace la précédente)]),
    ("loop", [`true` : après la dernière étape, un clic masque tout et repart de zéro ; `false` : la dernière étape est définitive]),
    ("dir", [`"next"` ou `"prev"` : avec `"prev"`, revient d'une étape (et avec `loop: true`, depuis le début, saute à la dernière)]),
  ),
  ex: ```typ
#ocg-step-zone(("e1", "e2", "e3"), box(inset: 4pt, stroke: 0.5pt)[Suivant ▶])
```)

#fonction("ocg-stepper(names, mode: \"add\", loop: true, prev: false, next-label: …, reset-label: …, prev-label: …)",
  [Composant prêt à l'emploi : [↺ Réinitialiser], [◀ Précédent] (si `prev: true`) et [Étape suivante ▶]. Mêmes paramètres `mode` et `loop` que `ocg-step-zone`.],
  ex: ```typ
#ocg-stepper(("e1", "e2", "e3"), prev: true)
#ocg-stepper(("v1", "v2", "v3"), mode: "replace", loop: false)
```)

#fonction("ocg-switch(..bodies, name: auto, parent: none, fill: white, printocg: …, viewocg: …, exportocg: …)",
  [Zone interactive qui superpose plusieurs contenus (au moins 2), réserve exactement la place du plus grand d'entre eux (largeur et hauteur maximales) et les fait défiler en boucle au clic directement sur la zone (1er affiché à l'ouverture → clic → 2nd affiché → clic → 3e → … → retour au 1er).],
  params: (
    ("..bodies", [contenus à faire défiler (au moins 2 arguments positionnels)]),
    ("name", [préfixe des calques générés (`switch-1-1`, `switch-1-2`… par défaut)]),
    ("parent", [calque parent éventuel transmis à chaque contenu]),
    ("fill", [couleur de fond appliquée à chaque calque pour masquer proprement le contenu précédent (`white` par défaut)]),
  ),
  ex: ```typ
#ocg-switch([Cas 1 : $a > 0$ (cliquer pour la suite)],
            [Cas 2 : $a < 0$],
            [Cas 3 : $a = 0$],)
```)

#note[Chaque zone séquentielle est un empilement d'annotations de lien, chacune active pour un état donné. Dans Acrobat et Firefox tout fonctionne ; en mode `add`, un lecteur qui ignorerait
l'expression de visibilité `/VE` *et* donnerait le clic à l'annotation la plus basse se bloquerait (le mode `replace` n'a pas ce défaut). Voir le test T12 du fichier de compatibilité.]

== Étapes numérotées (style Beamer / Touying)

On rattache le contenu aux *numéros* d'étape, sans nommer de calques.

#fonction("ocg-steps(id, n, start: 1)",
  [Déclare `n` étapes numérotées de l'ensemble `id` : une seule est visible à la fois, `start` au départ. Elles apparaissent comme des calques `id-1` … `id-n` dans le panneau.])

#fonction("ocg-uncover(id, spec, body)  ·  ocg-only(id, spec, body)",
  [Contenu visible seulement à certaines étapes (l'espace reste réservé quand il est masqué). `spec` désigne les étapes :],
  params: (
    ("2", [`ocg-uncover` : à partir de l'étape 2 ; `ocg-only` : l'étape 2 seulement]),
    ("\"2-3\"", [étapes 2 à 3]),
    ("\"2-\"  ·  \"-3\"", [de l'étape 2 à la fin  ·  du début à l'étape 3]),
    ("(1, \"4-\")", [union de plusieurs plages (attention : l'entier `1` seul signifie « à partir de 1 » pour `ocg-uncover`, donc toutes les étapes ; écrire `\"1-1\"` pour l'étape 1 seule)]),
  ),
  ex: ```typ
#ocg-steps("demo", 4)
#ocg-uncover("demo", 2)[Dès l'étape 2] \
#ocg-only("demo", 3)[Seulement à l'étape 3] \
#ocg-uncover("demo", ("1-1", "4-"))[Étapes 1 et 4]
```)

#fonction("ocg-steps-nav(id, loop: true, prev: false, next-label: …, prev-label: …)  ·  ocg-steps-zone(id, body, dir: \"next\", loop: true)  ·  ocg-steps-goto(id, k, body)",
  [Navigation : `ocg-steps-nav` fournit [◀ Précédent] et [Étape suivante ▶] ; `ocg-steps-zone` en est la version « zone libre » ; `ocg-steps-goto` va directement à l'étape `k`.
  Avec `loop: true`, on passe de la dernière étape à la première (et inversement avec `prev`) ; avec `false`, on s'arrête.],
  ex: ```typ
#ocg-steps-nav("demo", prev: true)
#ocg-steps-goto("demo", 3, box(inset: 4pt, stroke: 0.5pt)[→ étape 3])
```)

== Contenu conditionnel

#fonction("ocg-when(expr, body)",
  [`body` n'est visible que si l'expression `expr` sur des calques est vraie (évaluée en continu par le lecteur). Comme un calque : espace réservé, ni imbriqué ni coupé par un saut de page.],
  params: (
    ("\"nom\"", [vrai si le calque est affiché]),
    ("ocg-all(e, …)  ·  ocg-any(e, …)  ·  ocg-not(e)", [et  · ou  ·  non]),
    // ("ocg-any(e, …)", [ou]),
    // ("ocg-not(e)", [non]),
  ),
  ex: ```typ
#ocg-when(ocg-all("a", ocg-not("b")))[visible si a est affiché et b masqué]
#ocg-when(ocg-any("a", "b"))[visible si a ou b]
```)

#note[Les expressions de la forme « et », « ou » ou « non (ou) » sur des noms simples s'écrivent avec une politique d'OCMD, très largement gérée. Les expressions mixtes (« a et non b », « non (a et b) »)
utilisent une expression de visibilité `/VE` : gérée par Acrobat, Foxit et Firefox ; ignorée par les lecteurs basés sur MuPDF (Sumatra), qui affichent alors le contenu en permanence.]

== Survol

#fonction("ocg-hover(names, body, mode: \"show\")",
  [Zone qui affiche les calques `names` *tant que la souris la survole* (`mode: "show"`), ou qui les masque pendant le survol (`mode: "hide"`). Le script pose sur la zone un bouton de formulaire
  transparent portant les actions d'entrée et de sortie (comme le paquet LaTeX `ocg-p`). La zone ne réagit pas au clic.],
  ex: ```typ
#ocg-hover("indice", box(inset: 4pt, stroke: 0.5pt)[Survolez pour l'indice])
#ocg-hover("indice", box(inset: 4pt, stroke: 0.5pt)[Survol : masquer], mode: "hide")
```)

#fonction("hover-word(body, name: auto, mode: \"show\", on: auto, ..args)",
  [Mot (ou formule, ou morceau de texte) *révélé par le survol* : le contenu est mis dans un calque masqué à l'ouverture, et la zone survolée est ce contenu lui-même ; sa place est réservée même masqué, donc la mise en page ne bouge pas. Avec `mode: "hide"`, il est visible à l'ouverture et disparaît pendant le survol. Chaque mot a son propre calque, nommé automatiquement `hw-1`, `hw-2`…],
  params: (
    ("name", [nom du calque ; `auto` donne `hw-n`, n étant le rang du mot dans le document]),
    ("mode", [`"show"` (révélé pendant le survol) ou `"hide"` (masqué pendant le survol)]),
    ("on", [visible à l'ouverture ; `auto` : non avec `"show"`, oui avec `"hide"`]),
    ("args", [autres options d'`ocg-layer` : `printocg`, `viewocg`, `exportocg`…]),
  ),
  ex: ```typ
Le résultat est #hover-word[$x = 9$].
Ce mot #hover-word(mode: "hide", name: "mot-visible")[disparaît] quand on le survole.
```)

#fonction("hover-phrase(phrase, mode: \"show\", on: auto, ..args)",
  [Phrase dont *chaque mot* est révélé (ou masqué) par le survol : un `hover-word` par mot de `phrase` (un texte dont les mots sont séparés par des espaces). La phrase peut passer à la ligne entre deux mots. Mêmes options que `hover-word`, sauf `name` (les calques sont numérotés automatiquement).],
  ex: ```typ
#hover-phrase("La somme des angles d'un triangle vaut 180°.")
#hover-phrase("Cette phrase disparaît mot à mot.", mode: "hide")
```)

#note[Acrobat et Foxit exécutent ces actions ; Firefox, Chrome, Edge et Sumatra non. Un simple lien avec des actions de survol ne fonctionne dans aucun lecteur testé, d'où le bouton de formulaire.]

== Figures : CeTZ, fletcher, figures sur mesure

La figure est construite une fois par groupe ; dans chaque copie, ce qui n'appartient pas au groupe est caché (mais garde sa place), puis les copies sont superposées.

#fonction("ocg-group(name, ..bodies)",
  [Marque les éléments qui appartiennent au calque `name` à l'intérieur d'une figure. Plusieurs `ocg-group` de même nom forment un seul calque. Avec fletcher, on l'écrit avec `..` devant (les éléments sont des arguments du diagramme).])

#fonction("ocg-canvas(cetz, body, on: (), parents: (:), printocg: …, viewocg: …, exportocg: …, ..args)",
  [Canvas CeTZ dont les `ocg-group` deviennent des calques. `parents: (enfant: \"parent\")` déclare des groupes « enfants » (voir « Calques enfants », § 3.1). Le premier argument est le module importé (`#import "@preview/cetz:…"`) ; le corps s'écrit comme celui de `cetz.canvas` et les arguments nommés (`length`…) lui sont transmis. Ce qui est hors d'un groupe reste toujours visible.],
  ex: ```typ
#import "@preview/cetz:0.5.2"
#ocg-canvas(cetz, length: 0.8cm, on: ("hauteur",), {
  import cetz.draw: *
  line((0, 0), (5, 0), (1.5, 3), close: true)
  ocg-group("hauteur", { line((1.5, 0), (1.5, 3), stroke: blue) })
  ocg-group("mediane", { line((2.5, 0), (1.5, 3), stroke: red) })
})
#ocg-cycle("droites", "hauteur", box(inset: 4pt, stroke: 0.5pt)[Hauteur])
#ocg-cycle("droites", "mediane", box(inset: 4pt, stroke: 0.5pt)[Médiane])
```)

#fonction("ocg-fletcher(fletcher, ..args, on: (), parents: (:), printocg: …, viewocg: …, exportocg: …)",
  [Diagramme fletcher dont les `ocg-group` deviennent des calques (`parents:` comme pour `ocg-canvas`) ; les arguments nommés vont à `fletcher.diagram`. Les éléments cachés gardent leur géométrie (les flèches visent encore les nœuds cachés).],
  ex: ```typ
#import "@preview/fletcher:0.5.8" as fletcher: node, edge
#ocg-fletcher(fletcher, spacing: 3cm,
  node((0, 0), [Départ], name: <a>),
  ..ocg-group("suite", node((1, 0), [Étape], name: <b>), edge(<a>, <b>, "->")),
)
```)

#fonction("ocg-passes(names, render, on: (), parents: (:), printocg: …, viewocg: …, exportocg: …)",
  [Version générale (`parents:` comme pour `ocg-canvas`), pour toute figure qu'on sait « cacher » sans changer sa place. `render(cible)` reçoit `none` (le fond) ou le nom d'un calque et doit produire des figures *de même taille*. #v(1cm)],
  ex: ```typ
#ocg-passes(("rond", "carre"), cible => {
  let montre(nom, x) = if cible == nom { x } else { hide(x) }
  stack(dir: ltr, spacing: 1cm,
    montre("rond", circle(radius: 0.6cm, fill: aqua)),
    montre("carre", rect(width: 1.2cm, height: 1.2cm, fill: orange)))
})
```)

Limites : l'ordre d'empilement est « fond, puis chaque groupe dans l'ordre de sa première apparition » ; pas d'`ocg-group` imbriqué ni à l'intérieur d'un `group` CeTZ (pour un emboîtement logique, utilisez `parents:`).

== Impression, affichage, export

Trois paramètres, disponibles pour `ocg-layer`, `gap`, `gapinline`, `correction-ocg`, `ocg-switch`, `correction-flow`, `ocg-canvas`, `ocg-fletcher` et `ocg-passes` (même vocabulaire que le paquet LaTeX `ocgx2`) :

#tableau(columns: (auto, auto, 1fr),
  table.header[Paramètre][Valeur][Effet],
  [`printocg`], [`"ifvisible"` (défaut)], [le calque s'imprime seulement s'il est affiché],
  [], [`"always"`  ·  `"never"`], [toujours imprimé, même masqué  ·  jamais imprimé, même affiché],
  [`viewocg`], [`"always"`  ·  `"never"`], [affiché  ·  masqué quand le lecteur applique l'état d'affichage (à l'ouverture)],
  [`exportocg`], [`"always"`  ·  `"never"`], [inclus  ·  exclu à l'export (Acrobat : enregistrer en texte ou en image)],
)

`true` et `false` valent `"always"` et `"never"`. Pour les figures, on peut passer une table par groupe : `printocg: (solution: "never", construction: "always")`.
Ce sont des *états d'usage* : l'utilisateur peut encore basculer le calque. Selon le lecteur, ils ne sont pas tous appliqués (§ 5) : l'état `"never"` est le plus largement respecté, et c'est celui à utiliser pour empêcher l'impression d'une réponse. Pour les imposer sans modifier le document, voir les options `--print-*`, `--view-*` et `--export-*` (§ 4.3).

```typ
#box(width: 9cm, height: 1.2em, ocg-layer("repere", [Visible seulement à l'impression], printocg: "always"))
#gap(printocg: "never")[$x = 3$]
```

== Liens mis en valeur à l'écran (équivalent d'ocgcolorlinks)

Comme l'option `ocgcolorlinks` de hyperref et d'`ocgx2` : le lien est mis en valeur à l'écran (couleur, cadre) mais imprimé dans l'aspect normal du texte.
Le texte est écrit deux fois au même endroit : une copie mise en valeur (affichée, jamais imprimée) et une copie normale (masquée, toujours imprimée). Seuls deux calques sont créés pour tous les liens : `links-screen` et `links-print`.

#fonction("ocg-link(dest, body, color: blue, stroke: none, fill: none, outset: 1pt, radius: 0pt, print-stroke: none, url-color: auto, url-stroke: auto, url-fill: auto, url-print-stroke: auto, screen: \"links-screen\", print: \"links-print\")",
  [Lien individuel. `dest` est une adresse ou une étiquette, comme pour `link`.],
  params: (
    ("color", [couleur du texte à l'écran ; `none` : couleur inchangée (pour un cadre seul)]),
    ("stroke, fill", [cadre et fond autour du lien à l'écran, par ex. `0.6pt + blue`]),
    ("outset, radius", [débord du cadre (n'agrandit pas la mise en page) et coins arrondis]),
    ("print-stroke", [cadre éventuel dans la version imprimée (aucun par défaut)]),
    ("url-color, url-stroke,\nurl-fill, url-print-stroke", [aspect des liens vers une adresse (destination de type texte) ; les autres liens (étiquette, position) sont « internes » ; `auto` : mêmes valeurs que `color`, `stroke`, `fill` et `print-stroke`]),
  ),
  ex: ```typ
#ocg-link("https://typst.app")[typst.app]
#ocg-link("https://www.ctan.org", color: none, stroke: 0.6pt + green, fill: green.lighten(85%))[cadre seul]
// adresse en vert, renvoi interne en rouge
#ocg-link("https://typst.app", color: red, url-color: green)[adresse] et #ocg-link(<cible>, color: red, url-color: green)[renvoi interne] vers #box[la cible] <cible>
```)

#fonction("ocg-colorlinks(doc, color: blue, stroke: none, fill: none, outset: 1pt, radius: 0pt, print-stroke: none, url-color: auto, url-stroke: auto, url-fill: auto, url-print-stroke: auto, inline: false, line: none, url-line: auto)",
  [Règle d'affichage : tous les liens de `doc` deviennent des `ocg-link` (ou des `ocg-link-inline` avec `inline: true` ; les liens de `Millefeuille` et d'`annot.typ` sont épargnés). Les paramètres `url-…` donnent un autre aspect aux liens vers une adresse ; `auto` : mêmes valeurs que les autres. `line` et `url-line` (trait sous le lien) ne servent qu'avec `inline: true`. Les références `@étiquette` ne sont pas modifiées.],
  ex: ```typ
#show: ocg-colorlinks.with(color: blue, stroke: 0.6pt + blue, url-color: red, url-stroke: 0.6pt + red)
Adresse : #link("https://typst.app")[typst.app], renvoi : #link(<cible>)[vers la cible].
#heading(level: 2)[La cible] <cible>
```)

Limites : le texte du lien ne se coupe pas en fin de ligne (la boîte est insécable : pour un lien qui doit passer à la ligne, voir `ocg-link-inline` ci-dessous) ; un `ocg-link` ne peut pas être placé dans un autre calque ; un copier-coller du PDF voit le texte deux fois ; l'impression n'applique l'état d'impression que dans les lecteurs qui le gèrent (Acrobat), sinon elle garde l'aspect de l'écran.

#fonction("ocg-link-inline(dest, body, color: blue, stroke: none, fill: none, line: none, outset: 1pt, radius: 0pt, print-stroke: none, url-color: auto, url-stroke: auto, url-fill: auto, url-line: auto, url-print-stroke: auto, screen: \"links-screen\", print: \"links-print\")",
  [Variante *sécable* d'`ocg-link` : le texte reste dans le flux, en *une seule copie*, et peut passer à la ligne. Le lien, le cadre, le fond et le trait sous le texte sont posés *ligne par ligne* par `ocgpp.py`, qui remplace le lien marqueur par de vrais liens (un par ligne) et dessine la mise en valeur dans deux calques créés au besoin : `screen` (affiché, jamais imprimé) et `print` (masqué à l'écran, toujours imprimé). Un lien sécable peut donc se trouver *dans un autre calque* (`gap`, `gapinline`, `ocg-layer`) : sa mise en valeur n'est alors visible que si ce calque l'est.],
  params: (
    ("color", [couleur du texte, à l'écran *et* à l'impression (il n'y a qu'une copie du texte) ; `none` : inchangée]),
    ("stroke, fill", [cadre et fond de chaque ligne du lien à l'écran ; un fond avec transparence est dessiné par-dessus le texte]),
    ("line", [trait sous chaque ligne du lien à l'écran]),
    ("outset, radius", [débord du cadre et du fond (n'agrandit pas la mise en page) ; coins arrondis]),
    ("print-stroke", [cadre éventuel dans la version imprimée (aucun par défaut)]),
    ("url-color, url-stroke, url-fill,\nurl-line, url-print-stroke", [aspect des liens vers une adresse ; `auto` : mêmes valeurs que les paramètres sans `url-`]),
    ("screen, print", [noms des deux calques de mise en valeur]),
  ),
  ex: ```typ
#block(width: 7cm)[Voir #ocg-link-inline("https://typst.app/docs", stroke: 0.5pt + blue, radius: 2pt)[la documentation de Typst, dont le titre est assez long pour passer à la ligne] pour la suite.]
// adresse soulignée en vert, renvoi interne souligné en bleu
#ocg-link-inline("https://typst.app", line: 0.6pt + blue, url-line: 0.6pt + green, url-color: green)[adresse]
#ocg-link-inline(<cible>, line: 0.6pt + blue)[renvoi interne] vers #box[la cible] <cible>
```)

#alerte[
  *Limites de `ocg-link-inline`.* Sans le post-processeur (à jour), le lien ne fait rien. La couleur du texte vaut aussi à l'impression, puisqu'il n'y a qu'une copie du texte ; le cadre, le fond et le trait, eux, ne s'impriment pas. Un fond opaque est dessiné *sous* le texte et reste invisible si la page a un fond (`page.fill`) : donnez alors un fond semi-transparent, dessiné par-dessus.
]

== Annotations PDF (module `annot.typ`)

Le module `annot.typ` écrit de *vraies annotations PDF*. Typst n'écrit nativement que des annotations de lien : chaque fonction pose un lien « marqueur » sur un contenu, et `ocgpp.py` le remplace, à la même position, par l'annotation voulue. Sans le post-processeur, les marqueurs ne font rien. Le lecteur peut lire, modifier ou supprimer ces annotations, et les retrouve dans son panneau Commentaires. Un PDF qui ne contient que des annotations est traité sans calque.

#fonction("annot-note(message, body: none, title: none, icon: \"Note\", color: yellow, open: false, side: none, print: false)",
  [*Note* : une icône que le lecteur ouvre pour lire le texte. Sans `body`, l'icône est posée au point d'insertion ; avec `body`, elle est posée au début de ce contenu, qui reste affiché tel quel. Le texte est du *texte brut* : ni mise en forme ni formule.],
  params: (
    ("message", [texte de la note]),
    ("body", [contenu auquel la note est attachée ; `none` : au point d'insertion]),
    ("title", [titre de la note (auteur affiché par le lecteur)]),
    ("icon", [`"Note"`, `"Comment"`, `"Help"`, `"Insert"`, `"Key"`, `"NewParagraph"` ou `"Paragraph"`]),
    ("color, open", [couleur de l'icône ; note ouverte à l'ouverture du document]),
    ("side", [`"left"` ou `"right"` : range l'icône dans la marge de la page, à la hauteur du texte (elle ne cache plus rien)]),
    ("print", [la note est imprimée avec la page (par défaut non : c'est un commentaire)]),
  ),
  ex: ```typ
Vérifier ce calcul. #annot-note("Refaire le calcul avec la valeur exacte.", title: "Professeur")
#annot-note("Attention au signe !", body: [$x = -3$], side: "right", icon: "Comment", color: red)
```)

#fonction("annot-highlight(body, note: none, kind: \"highlight\", color: yellow, title: none, opacity: auto, print: true)",
  [*Marquage de texte* : surlignage, soulignement, trait ondulé ou barré du contenu, avec un commentaire facultatif qui s'ouvre au clic. Le contenu peut passer à la ligne (une zone par ligne).],
  params: (
    ("note, title", [commentaire (texte brut) et son titre]),
    ("kind", [`"highlight"`, `"underline"`, `"squiggly"` (ondulé) ou `"strikeout"` (barré)]),
    ("color, opacity", [couleur du marquage ; opacité de 0 à 1 (`auto` : celle du lecteur)]),
    ("print", [marquage imprimé avec la page (par défaut oui)]),
  ),
  ex: ```typ
Le résultat est #annot-highlight(note: "À justifier.", title: "Professeur")[un nombre entier] positif.
#annot-highlight(kind: "underline", color: red)[souligné], #annot-highlight(kind: "squiggly", color: blue)[ondulé]
```)

#fonction("annot-attach(path, data: auto, body: auto, label: auto, description: none, relationship: auto, mime-type: auto, embed: true, fill: luma(245), stroke: 0.5pt + luma(130), inset: (x: 5pt, y: 2.5pt), radius: 3pt)",
  [*Pièce jointe avec bouton.* Joint un fichier au PDF (comme `pdf.attach`) et crée dans le corps du document un *bouton* qui y donne accès, ce que Typst ne propose pas : une annotation « pièce jointe » est posée exactement sur le bouton, sans icône propre, et désigne le fichier joint (il n'est écrit qu'une fois). Selon le lecteur, un clic (ou un double-clic) propose d'ouvrir ou d'enregistrer le fichier.],
  params: (
    ("path", [chemin du fichier (comme pour `pdf.attach`) ; Typst le range dans le PDF sous son chemin depuis la racine du projet (par exemple `dossier/data.csv`), et le script le retrouve par la fin du chemin]),
    ("data", [contenu du fichier (`bytes`) ; `auto` : lu depuis `path`]),
    ("body, label", [`body` remplace entièrement le bouton (image, texte…) ; `label` change le texte du bouton par défaut (`auto` : le nom du fichier)]),
    ("description, relationship,\nmime-type", [transmis à `pdf.attach`]),
    ("embed", [`false` : bouton seul vers un fichier déjà joint (par un autre bouton ou par `pdf.attach`)]),
    ("fill, stroke, inset, radius", [aspect du bouton par défaut (un petit cadre gris « ↓ nom du fichier »)]),
  ),
  ex: ```typ
Les mesures : #annot-attach("mesures.csv", description: "Trois mesures", data: bytes("x,y\n0,1\n1,3\n2,5\n"))
#annot-attach("mesures.csv", embed: false, body: underline[ou ce lien vers le même fichier])
```)

#note[
  *Ce qui est vérifié, et ce qui ne l'est pas.* La création des annotations (types, positions, texte, fichier joint partagé par les boutons) a été contrôlée en relisant le PDF produit avec PyMuPDF et par rendu. Leur comportement dans chaque lecteur (affichage des icônes, ouverture des commentaires, effet d'un clic sur le bouton de pièce jointe) n'est pas encore dans le fichier de compatibilité : à tester avec vos lecteurs. Les annotations ajoutées après coup ne figurent pas dans l'arbre de balises du PDF (accessibilité PDF/UA).
]

== Tableau triable

#fonction("ocg-sort-table(headers, rows, name: auto, sortable: auto, default: 0, toggle-order: false, sort-indicator: true, reset: false, ..table-args)",
  [Tableau *triable par clic sur les en-têtes* (équivalent de `ocgtabular` de `ocg-p`). Une variante du tableau est dessinée pour chaque tri possible, chacune dans une OCG, toutes empilées au même endroit ; un clic sur un en-tête affiche la variante triée sur cette colonne et masque les autres. Les valeurs d'une même colonne doivent être comparables entre elles (nombres avec nombres, textes avec textes). Les calques et leur groupe radio sont créés automatiquement.],
  params: (
    ("headers, rows", [titres des colonnes ; lignes (une liste de valeurs par ligne)]),
    ("name", [préfixe des noms des calques (lettres, chiffres, `-` et `_`) ; `auto` donne `sort-tbl-n`, n étant le rang du tableau dans le document ; les calques s'appellent `préfixe-colonne-asc` ou `-desc`, et `préfixe-none` pour l'ordre initial]),
    ("sortable", [indices (à partir de 0) des colonnes triables ; `auto` : toutes]),
    ("default", [indice de la colonne triée par ordre croissant à l'ouverture ; `none` : l'ordre initial des lignes]),
    ("toggle-order", [ajoute à chaque en-tête triable deux flèches, ▲ (croissant) et ▼ (décroissant) ; sans cette option, le titre trie par ordre croissant]),
    ("sort-indicator", [montre le sens du tri : une flèche sur la colonne active (sans `toggle-order`), ou la flèche active plus foncée (avec)]),
    ("reset", [`true` : un petit × dans l'en-tête de la dernière colonne ramène au tableau tel qu'il était à l'ouverture ; un contenu (par exemple `[↺]`) remplace le ×]),
    ("table-args", [arguments transmis à `table` (`columns`, `align`, `stroke`, `fill`, `inset`…), qui remplacent les valeurs par défaut]),
  ),
  ex: ```typ
#let notes = (("Jean", "Dupont", 5), ("Alice", "Martin", 18), ("Zoé", "Bernard", 12), ("Marc", "Alvarez", 9))
#ocg-sort-table(("Prénom", "Nom", "Note"), notes, name: "notes")
#ocg-sort-table(("Prénom", "Nom", "Note"), notes, name: "notes2", toggle-order: true, default: 1, reset: true,
  align: (left, left, right))
```)

#note[
  *Pourquoi deux flèches plutôt qu'un clic qui inverse le sens ?* Les variantes sont superposées, et les liens d'une variante masquée restent cliquables dans plusieurs lecteurs (Foxit, Firefox) : le lien du dessus recevrait le clic. Les liens doivent donc être identiques (même position, même cible) dans toutes les variantes ; la cible ne peut pas dépendre du tri courant, d'où une zone par sens. Pour la même raison, le × de `reset` et la place des flèches sont fixes.
]

== Contenu caché et Touying

`hide` supprime les liens et les marqueurs de son contenu, mais conserve les mises à jour de compteurs. Touying l'utilise pour `#pause`, `#uncover` et `#alternatives` (couverture par défaut). Sans précaution, un calque écrit dans une partie cachée ferait avancer la numérotation interne sans laisser de définition ni de marqueur dans le PDF, et tous les calques suivants seraient décalés.

#fonction("ocg-hide-aware(doc)",
  [Règle d'affichage qui signale à `Millefeuille` qu'on est dans un `hide` : dans cette zone, `ocg-layer` et `ocg-when` (donc aussi `gap`, `gapinline`, `correction-*`, `ocg-canvas`, `ocg-uncover`…) ne s'enregistrent pas et rendent seulement leur contenu. À placer une fois, au début du document, avant la règle du thème.],
  params: (("doc", [le document (règle `show:`)]),),
  ex: ```typ
#import "@preview/touying:0.8.1": *
#import themes.simple: *
#import "ocg.typ": *

#show: ocg-hide-aware
#show: simple-theme.with(aspect-ratio: "16-9")

== Exercice
Calcul : $12 + 7 =$ #gap[$19$] \
#pause
Une seconde question : $5 times 6 =$ #gap[$30$]
```)

*Limites* : chaque sous-diapositive est une page distincte. Un `gap` sans nom y devient un calque différent à chaque page (`gap-1`, `gap-4`…) et se bascule indépendamment, alors qu'un calque nommé (`name: "sol"`) reste partagé entre les pages. Si une couverture de Touying cache le contenu autrement que par `hide` (changement de couleur, par exemple), le contenu reste émis normalement et la règle n'est pas nécessaire.

= Le post-processeur

== Ligne de commande

```
python ocgpp.py entrée.pdf sortie.pdf [options]
python ocgpp.py --report fichier.pdf
```

Le script écrit un résumé (nombre de calques, groupes, états forcés), puis des avertissements marqués `!` s'il y a lieu. Le code de retour est 1 en cas d'erreur (aucun fichier n'est écrit).

== Options

#tableau(columns: (auto, 1fr),
  table.header[Option][Effet],
  [`--on`], [tous les calques visibles à l'ouverture],
  [`--scope none|explicit|page`], [espaces de noms (§ 4.5) ; `none` par défaut],
  [`--strip MOTIFS`], [*supprime* le contenu de ces calques (version élève)],
  [`--reveal MOTIFS`], [rend ce contenu *définitivement visible* (version corrigé)],
  [`--print-on` / `--print-off` / `--print-auto MOTIFS`], [impression : toujours / jamais / selon l'affichage],
  [`--view-on` / `--view-off` / `--view-auto MOTIFS`], [affichage à l'ouverture : toujours / jamais / aucun état forcé],
  [`--export-on` / `--export-off` / `--export-auto MOTIFS`], [export : toujours / jamais / aucun état forcé],
  [`--layers-panel`], [ouvre le panneau Calques à l'ouverture du PDF (indispensable pour Foxit)],
  [`--untag`], [retire les balises d'accessibilité (PDF balisé) une fois les calques créés, ce qui allège le fichier],
  [`--force`], [produit le PDF malgré un décalage entre calques déclarés et marqueurs (déconseillé)],
  [`--garbage 0…4`], [niveau de nettoyage de PyMuPDF (3 par défaut)],
  [`--report`], [décrit un PDF sans le modifier],
  [`--only gap|correction`, `--no-actions`], [diagnostic (mode ancien) / obsolète],
)

#note[
  *Alléger le PDF : `--untag`.* Pour que le post-processeur puisse transformer les contenus marqués en calques, le document doit être compilé avec les balises d'accessibilité (PDF balisé) : `pdf.artifact` n'écrit ses marqueurs qu'à cette condition, et le fichier en est nettement plus gros. Une fois les calques créés, ces balises ne servent plus : `--untag` les retire (contenus balisés, structure d'accessibilité, annotations neutralisées). Les calques et les boutons ne sont pas touchés ; seul le PDF final est plus léger, et il n'est plus un PDF balisé.
]

== Motifs

Les options à `MOTIFS` prennent une liste séparée par des virgules, avec jokers `*` `?` `[ab]`. Un motif sans `/` est comparé aussi au nom seul : `solution` vise `solution` et `ex1/solution`. Le mot `all` désigne *tous* les calques
(`--strip all`, `--print-off all`, `--view-auto all`…). Un motif qui ne correspond à rien est signalé.

Les options `--print-*`, `--view-*` et `--export-*` remplacent les valeurs `printocg`, `viewocg` et `exportocg` écrites dans Typst. Elles s'appliquent dans l'ordre `-on`, `-off`, `-auto` : `-auto` gagne en dernier et efface aussi l'état déclaré dans Typst.

== Versions élève et corrigé

```
python ocgpp.py doc.pdf eleve.pdf   --strip  "solution,gap-*"
python ocgpp.py doc.pdf corrige.pdf --reveal "solution,gap-*"
```

- *`--strip`* supprime réellement le contenu des calques (il n'est plus extractible du PDF) et neutralise les boutons qui visaient ces calques (ils restent dessinés, mais sont inactifs).
- *`--reveal`* garde le contenu et enlève la condition de calque : il devient du contenu normal, et les calques correspondants disparaissent.
- Les deux combinent bien entre eux et avec les autres options. Les conditions (`ocg-when`, `ocg-uncover`) qui dépendent de calques retirés sont simplifiées : vraies pour un calque révélé, fausses pour un calque supprimé.
- Pour un PDF statique qui marche partout (Chrome, Edge, Sumatra…), supprimez ou révélez tout : `--strip all` ou `--reveal all`.
- Pour une version interactive *imprimable sans réponses* : ajoutez `--print-off "solution,gap-*"` (voir l'alerte du § 5 : sans cela, Chrome imprime aussi les calques masqués). Seul `--strip` garantit que les réponses ne sont pas dans le fichier.

== Espaces de noms

Avec `ocg-scope`, un même code (une macro d'exercice, par exemple) peut être utilisé plusieurs fois avec les mêmes noms.

#tableau(columns: (auto, 1fr),
  table.header[`--scope`][Effet],
  [`none`], [les portées sont ignorées : un nom désigne le même calque dans tout le document (comportement par défaut)],
  [`explicit`], [`nom@exo1` est un calque distinct de `nom` et de `nom@exo2` (affiché `exo1/nom`) ; les noms sans portée restent globaux],
  [`page`], [comme `explicit`, et tout nom *sans* portée explicite reçoit celle de sa page (`p3/nom`) : le même code réutilisé sur plusieurs pages ne se mélange plus, sans toucher au source],
)

Un `nom@` (arobase final) reste global. Dans une portée, `ocg-zone-all()` sans noms n'agit que sur les calques de cette portée ; hors portée il agit sur tout le document (en mode `page`, sur sa page seulement).

== Garde-fous et messages

- *Décalage* : si le nombre de marqueurs ne correspond pas au nombre de calques déclarés (calque imbriqué dans un PDF produit avec une ancienne version, autre `watermark`, `pdf.artifact(kind: "page")` utilisé ailleurs dans le document…), le script *refuse* d'écrire le fichier ; `--force` le produit quand même. Un calque coupé par un saut de page n'est plus une cause de décalage (Annexe A).
- *Calque imbriqué* : refusé à la compilation Typst, avec un message qui nomme le calque fautif et suggère `parent:`.
- *Parent inconnu, boucle de parents* : avertissement ; le lien de parenté est ignoré (§ 3.1, « Calques enfants »).
- *Calque inconnu* : un bouton ou une condition qui cite un nom sans calque produit un avertissement ; le bouton est neutralisé.
- *États incohérents* : plusieurs membres visibles d'un groupe radio, étapes visibles à l'ouverture… sont signalés et corrigés quand c'est possible.
- *Liens sécables et annotations* : traités dans deux passes indépendantes du mode (calques nommés ou ancien mode), après les calques ; le compte rendu affiche les lignes « Liens sécables » et « Annotations » avec le nombre d'éléments traités.
- *Pièce jointe introuvable* : un `annot-attach` qui désigne un nom que `pdf.attach` n'a pas joint produit l'avertissement `! annot-attach : aucun fichier joint nommé…`, qui liste les fichiers joints connus ; le bouton reste sans effet. Si le fichier est bien joint mais n'est pas retrouvé dans l'arbre des fichiers joints du PDF, le script le signale (`~ annot-attach : …`) et donne au bouton une copie du fichier : le bouton marche, mais le fichier est alors présent deux fois dans le PDF.

= Lecteurs : ce qui fonctionne

Résultats du fichier de compatibilité (`ocg_compat_test.py`) sur les lecteurs testés :

#v(-.5em)
#tableau(columns: (auto, 0.45fr, .6fr, 1.0fr, 1.6fr),
  table.header[Fonction][Acrobat][Foxit][Firefox][Chrome, Edge, Sumatra],
  [Calques, états initiaux], [oui], [oui], [oui], [oui],
  [Boutons (clic, étapes, \
  radio, goto)], [oui], [oui (radio : actions explicites)], [oui], [non],
  [Contenu conditionnel], [oui], [oui], [oui], [états initiaux ; `/VE` ignoré par Sumatra],
  [Survol (`ocg-hover`)], [oui], [oui], [non], [non],
  [Panneau Calques], [oui], [avec `--layers-panel`], [oui], [non (pdf24, Evince : oui)],
  [États forcés :\ impression,\ affichage (T17, T18)], [oui], [oui], [états « jamais » seulement : les états « toujours » sont ignorés], [Chrome et autres lecteurs testés : « jamais » et « toujours » appliqués, mais *tout autre calque s'imprime, même masqué*],
)

#v(-.5em)
#alerte[
  *Imprimer depuis Chrome, Edge et d'autres lecteurs : les calques masqués s'impriment quand même.* Ces lecteurs n'appliquent pas la règle par défaut (« imprimé seulement si affiché ») :
  à l'impression, tous les calques sans état d'impression explicite apparaissent superposés, réponses comprises.\ Seul un état `"never"` est respecté partout. Pour qu'une réponse ne parte jamais sur papier :
  + marquez-la `printocg: "never"` dans Typst, ou passez `--print-off "solution,gap-*"` au post-processeur (respecté par Acrobat, Foxit, Firefox et Chrome d'après les tests T17) ;
  + pour une garantie absolue, diffusez une version élève sans les réponses (`--strip`, § 4.4) : un calque supprimé n'existe plus dans le fichier.
]

#v(-.5em)
#note[pdf24 et Evince listent bien les calques mais n’exécutent pas les boutons. Pour un public utilisant un lecteur sans actions (Chrome, Edge, Sumatra), diffusez une version *statique* (`--strip all` ou `--reveal all`).]

Particularités de Firefox : il applique les états d'usage « jamais » (`printocg: "never"`, `viewocg: "never"`) mais ignore les états « toujours » ; ses états d'affichage forcés ne rendent donc pas visible un calque masqué (T18). Comme Foxit, Firefox ne respecte pas le drapeau « masqué » (/F 2) des annotations : une annotation masquée reçoit encore les clics (T9). Le survol échoue sur un lien comme sur un bouton de formulaire (T14-16).

Calques « enfants » et conditions à plusieurs calques (`parent:`, `ocg-when`) : d'après des essais de rendu, pdfium (Chrome, Edge) et poppler (Evince, Okular) appliquent correctement la condition `/AllOn` ; MuPDF (SumatraPDF) l'ignore et affiche l'enfant même si le parent est masqué. Les traits conditionnels de `gapinline` et `correction-flow` (contenu de page dont la visibilité dépend du calque et de ses parents) ont été vérifiés de la même façon, dans les états masqué et affiché, avec pdfium et poppler ; Acrobat, Foxit et Firefox passent les tests T19 et T20 du fichier de compatibilité.

Annotations (`annot.typ`) et liens sécables (`ocg-link-inline`) : ils ne figurent pas encore dans le fichier de compatibilité, donc aucun résultat par lecteur n'est donné ici. Les notes et marquages sont des annotations standard (type `Text` et marquage de texte) ; l'effet d'un clic sur un bouton de pièce jointe (ouvrir, enregistrer, rien) dépend du lecteur. Les liens recréés par le script sont de simples liens PDF (adresse ou destination dans le document). Pour `ocg-sort-table`, les liens des variantes masquées restent cliquables dans Foxit et Firefox (voir plus haut) : la fonction est écrite pour que ce soit sans effet.

Particularités de Foxit : l'exclusivité des groupes radio n'est pas appliquée aux actions (le script écrit donc les `OFF` explicites) ; les annotations masquées reçoivent encore les clics (le script neutralise ses liens par un rectangle de surface nulle) ; le panneau Calques n'apparaît qu'avec `--layers-panel`, parfois seulement pour un fichier généré localement plutôt que téléchargé.

= Dépannage

#tableau(columns: (1fr, 1.2fr, 1.6fr),
  table.header[Symptôme][Cause probable][Remède],
  [Erreur Typst « calque imbriqué »], [un calque (`gap`, `gapinline`, `correction-ocg`, `correction-flow`, `ocg-when`…) dans un autre], [sortir le calque du corps de l'autre ; les placer côte à côte, par ex. dans une `box` avec `place`, et déclarer la dépendance avec `parent:`],
  [Le script refuse : « artefacts … pour … calques déclarés »], [PDF produit avec une ancienne `Millefeuille`, autre `watermark`, ou `pdf.artifact(kind: "page")` utilisé ailleurs dans le document], [recompiler avec la version actuelle de `Millefeuille` ; en dernier recours `--force`],
  [Un calque enfant reste visible alors que son parent est masqué], [lecteur fondé sur MuPDF (SumatraPDF), qui ignore les conditions à plusieurs calques], [ouvrir le PDF dans Acrobat, Chrome ou Edge, ou diffuser une version statique (`--strip all` ou `--reveal all`)],
  [Avertissement « parent inconnu » ou « parents en boucle »], [faute de frappe dans `parent:`, ou deux calques qui se désignent mutuellement], [corriger le nom ; le lien de parenté est ignoré en attendant],
  [Les pointillés de `gapinline` ou `correction-flow` ne s'affichent pas, ou la zone ne bascule plus], [PDF post-traité avec une ancienne `ocgpp.py`, qui ne connaît pas le lien `ocg-cue`], [mettre à jour `ocgpp.py` et relancer le post-traitement],
  [Les pointillés restent visibles quand la réponse est affichée], [PDF post-traité avec une ancienne `ocgpp.py` (trait dessiné en annotation, que Chrome et Edge n'effacent pas), ou lecteur qui ignore les conditions à plusieurs calques (MuPDF, pour un calque enfant)], [mettre à jour `ocgpp.py` et relancer le post-traitement ; sinon `cue: false` (ou `stroke: none`), ou un autre lecteur],
  [Bouton sans effet], [lecteur sans actions, ou nom absent], [vérifier avec `--report` ; ouvrir dans Acrobat Reader],
  [Avertissement « aucune OCG nommée »], [faute de frappe, ou calque retiré par `--strip`/`--reveal`], [corriger le nom ; si c'est volontaire, le bouton est simplement neutralisé],
  [Le même nom agit sur tous les exercices], [portées ignorées par défaut], [utiliser `ocg-scope` et `--scope explicit`, ou `--scope page`],
  [Étapes bloquées dans un lecteur], [`/VE` ignoré et clic donné à l'annotation la plus basse], [mode `replace`, ou `ocg-steps` + `ocg-steps-nav` (étapes exclusives)],
  [Un contenu conditionnel est toujours visible], [expression mixte dans un lecteur sans `/VE` (Sumatra)], [écrire la condition avec « et », « ou » ou « non (ou) » simples, ou diffuser un PDF statique],
  [Le panneau Calques est vide dans Foxit], [Foxit ne l'ouvre pas de lui-même], [`--layers-panel`],
  [Lien coloré qui passe à la ligne suivante en entier], [la boîte de `ocg-link` est insécable], [utiliser `ocg-link-inline` (sécable), ou raccourcir le texte du lien, ou utiliser `link` simple],
  [Un `ocg-link-inline`, une note, un surlignage ou un bouton de pièce jointe ne fait rien ou n'apparaît pas], [PDF non post-traité, ou post-traité avec une ancienne `ocgpp.py` (ces éléments ne sont que des liens marqueurs dans le PDF de Typst)], [lancer ou mettre à jour `ocgpp.py` et relancer le post-traitement],
  [Le cadre ou le trait d'un lien sécable reste affiché alors que le calque qui le contient est masqué], [post-processeur plus ancien que `ocg-link-inline`], [mettre à jour `ocgpp.py`],
  [Avertissement « aucun fichier joint nommé… »], [`annot-attach` avec `embed: false` sans qu'aucun bouton ni `pdf.attach` ne joigne le fichier, ou chemin différent (le message liste les fichiers joints connus)], [joindre le fichier une fois (`embed: true`) et citer le même chemin partout ; si deux fichiers joints ont le même nom dans des dossiers différents, donner un chemin assez long pour les distinguer (par exemple `a/data.csv`)],
  [Message `~ annot-attach : … le bouton reçoit une copie du fichier`], [le fichier est joint, mais le script ne l'a pas retrouvé dans l'arbre des fichiers joints du PDF (structure inhabituelle)], [le bouton fonctionne ; pour éviter la copie, signaler le cas avec les versions de Typst et de PyMuPDF],
  [`ocg-sort-table` : plusieurs tableaux superposés après un clic], [PDF compilé avec une ancienne version de la fonction (le calque d'ordre initial n'était pas dans le groupe)], [recompiler avec la version actuelle de `Millefeuille`],
  [Survol sans effet], [lecteur sans actions de survol], [utiliser Acrobat Reader ou Foxit, ou remplacer par un bouton],
  [Avec Touying, après un `#pause`, les boutons suivants ne fonctionnent plus], [calques écrits dans un contenu caché (`hide`) : la numérotation interne est décalée], [ajouter `#show: ocg-hide-aware` avant le thème (voir « Contenu caché et Touying »)],
)

= Annexes

== Annexe A — Liens internes

Les fonctions de `Millefeuille` écrivent des liens spéciaux que le script lit puis supprime ou transforme. Les connaître aide à interpréter un PDF non post-traité.

#tableau(columns: (auto, 1fr),
  table.header[Lien][Rôle],
  [`ocg-def:n:état[drapeaux]:nom[^parent]`], [déclare le calque `nom` (visible si état = 1) ; drapeaux : `p`/`n` impression, `v`/`h` affichage, `e`/`x` export (toujours/jamais) ; `^parent` (facultatif) : calque parent, voir `parent:`],
  [`ocg-cond:n:expression`], [déclare un contenu conditionnel (`ocg-when`, `ocg-uncover`, `ocg-only`)],
  [`ocg-steps:id:n:début`], [déclare `n` étapes numérotées],
  [`ocg-radio:groupe:noms`], [déclare un groupe radio],
  [`ocg-toggle:nom`], [zone `ocg-zone`],
  [`ocg-cue:RRGGBB;w=…;d=…;p=…;cap=…:nom`], [zone `ocg-zone-cue` : comme `ocg-toggle`, plus un trait sous la zone, visible seulement quand le calque est masqué ; `RRGGBB` couleur, `w` épaisseur (pt), `d` longueurs des tirets (pt, vide = trait plein), `p` phase, `cap` extrémités. L'ancienne forme `ocg-cue:RRGGBB:nom` reste acceptée],
  [`ocg-all:mode:noms`], [zone `ocg-zone-all`],
  [`ocg-cycle:groupe:nom`], [zone `ocg-cycle`],
  [`ocg-goto:k:noms`], [zone `ocg-goto`],
  [`ocg-step:mode:boucle:sens:noms`], [zone `ocg-step-zone` / `ocg-stepper`],
  [`ocg-stepnav:sens:boucle:id`  ·  `ocg-stepgo:id:k`], [zones `ocg-steps-zone` / `ocg-steps-goto`],
  [`ocg-hover:mode:noms`], [zone `ocg-hover`],
  [`ocg-linkdeco:id=…&(url=…|pg=…&x=…&y=…)
  &sc=…&pr=…&o=…&r=…&st=…&ln=…&ps=…
  &f=…&fa=…&in=…`], [lien sécable (`ocg-link-inline`) : destination (`url`, ou page et position `pg`, `x`, `y` en points depuis le haut de la page), noms des calques `sc` (écran) et `pr` (impression), débord `o` et rayon `r`, cadre `st`, trait `ln`, cadre imprimé `ps` (même forme que `ocg-cue`), fond `f` et opacité `fa`, `in` : calque qui contient le lien. Le script le remplace par de vrais liens, un par ligne],
  [`annot-note:id=…&msg=…&…`  ·\  `annot-hl:id=…&kind=…&…`  ·\  `annot-attach:id=…&name=…&…`], [annotations de `annot.typ` (note, marquage de texte, pièce jointe) ; les valeurs sont encodées en pourcentage]
)

Un dernier marqueur n'est pas un lien : après chaque calque, `Millefeuille` écrit un artefact PDF *vide* de type `page` (`/Artifact<</Type/Page>>`), qui ferme le calque. Un calque coupé par un saut de page donne un marqueur `watermark` par page ; le post-processeur range dans le même calque tous les marqueurs situés avant la sentinelle suivante. À cause de cela, `pdf.artifact(kind: "page")` ne doit pas être utilisé ailleurs dans un document qui emploie `Millefeuille`. Un PDF produit sans sentinelles (ancienne version) est traité comme avant : un marqueur par calque.

== Annexe B — Le fichier de compatibilité

// `python ocg_compat_test.py compat.pdf [--panel]` produit

`compat.pdf` est un PDF de 20 tests à ouvrir dans chaque lecteur ; chaque test affiche OK ou KO après le clic (ou à l'ouverture), et la dernière page donne les résultats observés (Acrobat, Foxit, Firefox) et un tableau à compléter. //`--panel` 
Ce pdf demande au lecteur l'ouverture du panneau Calques.

#tableau(columns: (auto, 1fr),
  table.header[Test][Vérifie],
  [T1, T2], [action `Toggle` ; actions `ON`/`OFF` multiples],
  [T3], [exclusivité des groupes radio appliquée aux actions],
  [T4 à T7, T11], [condition `/OC` sur une annotation : calque masqué, la plus haute reçoit le clic, politiques `AllOff`, `AnyOn`, expression `/VE`],
  [T8], [états initiaux],
  [T9], [annotation masquée non cliquable],
  [T10], [panneau Calques complet],
  [T12, T13], [empilements « étape suivante » (cumulatif, exclusif)],
  [T14, T16], [survol sur un lien (non standard) ; sur un bouton de formulaire (utilisé par `ocg-hover`)],
  [T15], [contenu conditionnel avec expression `/VE`],
  [T17], [états d'impression forcés, et principe d'`ocgcolorlinks`],
  [T18], [état d'affichage forcé],
  [T19], [calques enfants (`parent:`) : contenu de page conditionné par deux calques (`/AllOn`)],
  [T20], [trait de `gapinline` / `correction-flow` : contenu de page visible seulement si un calque est masqué (`/AllOff`)]
)

// == Annexe C — Idées non réalisées

// Boutons reflétant l'état du calque ; cases à cocher et boutons radio natifs ; surbrillance au clic et infobulle personnalisable ; calques imbriqués écrits tels quels dans le source (aujourd'hui : `parent:` avec des calques côte à côte) ; verrouillage des calques dans le panneau ; remise à zéro à l'ouverture de chaque page ; JavaScript (bouton alterné, compteurs) ; autres paquets (lilaq, cetz-plot, ...) ; commande unique avec mode `--watch` ; mode `--strict`.
