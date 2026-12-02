// exemples.typ — tous les mécanismes de ocg.typ et annot.typ, un exemple par fonction et par option.
//
// Compilation et post-traitement :
//   typst compile exemples.typ exemples.pdf
//   python ocgpp.py exemples.pdf exemples-ocg.pdf --scope explicit --layers-panel
//
// Chaque exemple montre son code (à gauche, ou au-dessus quand il est trop large) et son résultat. Le code affiché est
// exactement celui qui est exécuté (`eval`, avec toutes les fonctions de ocg.typ et annot.typ) : on peut le copier tel quel.
// `btn[…]` est un simple cadre qui sert de bouton.
//
// Lecteurs : Acrobat Reader exécute tout ; Firefox presque tout (pas le survol, ni le panneau) ;
// Foxit : tout sauf l'exclusivité des groupes radio dans le panneau. Voir le manuel, § « Lecteurs ».
// Chaque nom de calque ci-dessous est unique (préfixe de la section) sauf dans la section 14
// (portées), qui réutilise volontairement les mêmes noms.
// Section 16 : gapinline et ocg-zone-cue ; section 17 : le paramètre parent: (calques « enfants ») ; section 21 : correction-flow.
// Sections 18 et 19 : tableau triable (ocg-sort-table) et annotations (annot.typ).

#import "/ocg.typ": *
#import "/ocg.typ" as ocg-module
#import "/annot.typ" as annot-module
#import "@preview/cetz:0.5.2"
#import "@preview/fletcher:0.5.8" as fletcher: node, edge

#set page(paper: "a4", margin: (x: 2cm, y: 1.8cm), numbering: "1",
  foreground: render-correction-overlays(),
  footer: context align(center, text(size: 8pt, fill: gray)[Exemples millefeuille — page #counter(page).display()]))
#set text(lang: "fr", size: 10.5pt)
#set par(justify: false, leading: 0.6em)
#set heading(numbering: "1.")
#show heading.where(level: 1): set block(above: 1.8em, below: 0.7em)


#let btn(x) = box(inset: 4pt, stroke: 0.5pt, x)
#let note(x) = block(inset: 6pt, fill: luma(240), radius: 3pt, width: 100%, text(size: 9pt)[#x])

// Fonctions disponibles dans le code des exemples.
#let base-scope = dictionary(ocg-module) + dictionary(annot-module) + (btn: btn, cetz: cetz)
#let _cadre = 0.4pt + luma(215)

// Légende d'un exemple.
#let _legende(caption) = if caption != none {
  block(above: 1em, below: 0.4em, sticky: true, text(size: 9pt, style: "italic", fill: luma(80), caption))
}

// Exemple : le code à gauche et son résultat à droite ; l'un sous l'autre si le code est trop large
// (`side: "stack"` ou `"side"` pour imposer la disposition). Le code est celui qui est exécuté.
#let exemple(code, caption: none, scope: (:), side: auto) = {
  let src = code.text
  let result = eval(src, mode: "markup", scope: base-scope + scope)
  let code-text = text(size: 8pt, raw(src, lang: "typ", block: false))
  let code-block = block(width: 100%, fill: luma(246), inset: 6pt, radius: 3pt, stroke: _cadre, breakable: true, code-text)
  let result-block = block(width: 100%, inset: 6pt, stroke: _cadre, radius: 3pt, breakable: false, result)
  _legende(caption)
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

// Exemple au niveau de la page (le code peut contenir `page`, `pagebreak`…) : le code, puis son résultat sans cadre.
#let exemple-page(code, caption: none, scope: (:)) = {
  let src = code.text
  _legende(caption)
  block(width: 100%, fill: luma(246), inset: 6pt, radius: 3pt, stroke: _cadre, breakable: false,
    text(size: 8pt, raw(src, lang: "typ", block: false)))
  eval(src, mode: "markup", scope: base-scope + scope)
}


#align(center)[
  #underline(stroke: red, offset: 2pt, text(size: 20pt, weight: "bold")[Exemples : calques PDF avec `millefeuille`]) \
  #text(fill: gray)[un exemple par fonction et par option]
]

#note[
  *Mode d'emploi.* Ce PDF est produit par Typst, puis transformé par `ocgpp.py` : les contenus marqués deviennent de vrais calques (OCG),
  les zones encadrées deviennent des boutons, et les annotations sont créées. Le panneau Calques de votre lecteur liste les calques ; les boutons
  ne marchent que dans le PDF post-traité. Chaque exemple montre son code et son résultat.
]


= Calque simple et bouton : `ocg-layer`, `ocg-zone`

Un *calque* est un contenu qu'on peut afficher ou masquer ; une *zone* est le bouton qui le bascule. Un calque réserve sa place : on le met dans un `box` de la taille voulue.

#exemple(```typ
*Exercice.* Quelle est l'aire d'un carré de côté 4 cm ?

#box(width: 100%, height: 1.3em,
  ocg-layer("s1-indice", text(red)[Indice : aire = côté × côté.]))
#box(width: 100%, height: 1.3em,
  ocg-layer("s1-rappel", on: true,
    text(blue)[Rappel : 1 cm² est l'aire d'un carré de 1 cm de côté.]))

#ocg-zone("s1-indice", btn[Indice])
#ocg-zone("s1-rappel", btn[Rappel])
```, caption: [Le calque « s1-indice » est masqué à l'ouverture ; « s1-rappel » est visible (`on: true`).])


= Réponses masquables : `gap`, `correction-ocg`

`gap` réserve la place d'une réponse (des pointillés cliquables) ; `correction-ocg` réserve l'espace d'un bloc, cliquable lui-même, même masqué.

#exemple(```typ
Calculer : $12 + 7 =$ #gap[$19$] \
$5 times 6 =$ #gap(c: blue)[$30$]
```, caption: [Un trou par réponse ; `c` change la couleur des pointillés.])

#exemple(```typ
Résoudre $2x + 6 = 12$. \
D'abord $2x =$ #gap(name: "s2-eq")[$6$], \
donc $x =$ #gap(name: "s2-eq")[$3$].
```, caption: [Deux trous de même nom partagent le calque : un clic sur l'un affiche l'autre.])

#exemple(```typ
Résoudre $3x - 5 = 2x + 4$.

#correction-ocg(name: "s2-sol")[
  #text(red)[*Solution :* $3x - 2x = 4 + 5$, donc $x = 9$.]
]
#ocg-zone("s2-sol", btn[Afficher la solution])
```, caption: [Un clic sur le blanc réservé affiche aussi la solution.])

#exemple(```typ
#correction-ocg(name: "s2-over", overlay: true,
  fill: rgb("#fff8f6"))[
  #block(inset: 5pt, stroke: 0.6pt + red)[
    #text(red)[*Solution :* $x = 9$.]]
]
Ce texte suit l'appel de `correction-ocg` : tant que la solution est masquée, il se lit normalement ; dès qu'elle est affichée, elle le recouvre. \
#ocg-zone("s2-over", btn[Afficher / masquer])
```, caption: [Mode superposition (`overlay: true`) : la correction ne réserve pas d'espace ; elle recouvre la suite, avec un fond opaque `fill`.])


= Plusieurs calques à la fois : `ocg-zone-all`

#exemple(```typ
#let ligne(nom, texte) = box(width: 100%, height: 1.2em,
  ocg-layer(nom, texte))
#ligne("s3-hyp")[*Hypothèse :* ABC est rectangle en A, AB = 3, AC = 4.]
#ligne("s3-calc")[*Calcul :* $B C^2 = 3^2 + 4^2 = 25$.]
#ligne("s3-concl")[*Conclusion :* $B C = 5$.]

#let tous = ("s3-hyp", "s3-calc", "s3-concl")
#ocg-zone-all(mode: "on", names: tous, btn[Tout afficher])
#ocg-zone-all(mode: "off", names: tous, btn[Tout masquer])
#ocg-zone-all(mode: "toggle", names: tous, btn[Inverser])
#ocg-zone-all(mode: "on", names: ("s3-hyp", "s3-concl"),
  btn[Hypothèse et conclusion])
```)

#note[Sans `names`, l'action vise tous les calques du document (ou ceux de la portée courante). En mode « toggle », des calques dans des états différents restent différents.]


= Groupes radio : `ocg-radio`, `ocg-cycle`

Une seule des trois lignes est visible à la fois. Le groupe s'appelle « s4 » (`group:`).

#exemple(```typ
Trois méthodes pour résoudre $x^2 - 4 = 0$ :
#ocg-radio("s4-fact", "s4-iso", "s4-delta", group: "s4")
#let ligne(nom, texte, ..args) = box(width: 100%, height: 1.2em,
  ocg-layer(nom, texte, ..args))
#ligne("s4-fact", on: true)[Factoriser : $(x - 2)(x + 2) = 0$.]
#ligne("s4-iso")[Isoler : $x^2 = 4$, donc $x = plus.minus 2$.]
#ligne("s4-delta")[Discriminant : $Delta = 16 > 0$.]

#ocg-cycle("s4", "s4-fact", btn[Factoriser])
#ocg-cycle("s4", "s4-iso", btn[Isoler])
#ocg-cycle("s4", "s4-delta", btn[Discriminant])
#ocg-zone-all(mode: "off", names: ("s4-fact", "s4-iso", "s4-delta"),
  btn[Aucune])
```)

#exemple(```typ
#let ligne(nom, texte, ..args) = box(width: 100%, height: 1.2em,
  ocg-layer(nom, texte, ..args))
#ligne("s4b-q", on: true)[Question : combien font $7 times 8$ ?]
#ligne("s4b-r")[Réponse : $56$.]

#ocg-cycle("s4b", "s4b-q", btn[Question])
#ocg-cycle("s4b", "s4b-r", btn[Réponse])
```, caption: [Groupe créé par `ocg-cycle` seul (sans `ocg-radio`) : le groupe « s4b » existe parce que ces deux boutons le citent.])


= Parcourir des calques : `ocg-goto`, `ocg-step-zone`, `ocg-stepper`, `ocg-switch`

#exemple(```typ
#let etape(nom, texte) = box(width: 100%, height: 1.2em,
  ocg-layer(nom, texte))
Résoudre $3x - 5 = 2x + 4$ :
#etape("s5-1")[① Regrouper : $3x - 2x = 4 + 5$.]
#etape("s5-2")[② Simplifier : $x = 9$.]
#etape("s5-3")[③ Vérifier : $3 times 9 - 5 = 22 = 2 times 9 + 4$.]

#let etapes = ("s5-1", "s5-2", "s5-3")
*ocg-goto* : afficher les $k$ premières étapes.
#ocg-goto(etapes, 0, btn[0]) #ocg-goto(etapes, 2, btn[1–2])
#ocg-goto(etapes, "s5-3", btn[1–3])

*ocg-stepper* (cumulatif, avec boucle et « Précédent ») :
#ocg-stepper(etapes, prev: true)

*ocg-step-zone* seule, sur un autre bouton :
#ocg-step-zone(etapes, btn[Suivant ▶])
```, side: "stack")

#exemple(```typ
#ocg-stepper(("s5b-1", "s5b-2", "s5b-3"), mode: "replace",
  loop: false, prev: true)

#let variante(nom, x) = box(width: 100%, height: 1.2em, ocg-layer(nom, x))
#variante("s5b-1")[Variante 1 : $x^2 = 4$]
#variante("s5b-2")[Variante 2 : $(x - 2)(x + 2) = 0$]
#variante("s5b-3")[Variante 3 : $x = plus.minus 2$]
```, caption: [Mode exclusif, sans boucle : une seule variante à la fois, et la dernière est définitive.])

#exemple(```typ
#ocg-switch(
  name: "s5-switch",
  box(inset: 4pt, stroke: 0.5pt + gray)[
    *État 1/3 :* développer $(x - 2)(x + 2)$ (cliquer pour l'indice)],
  box(inset: 4pt, stroke: 0.5pt + blue)[
    *État 2/3 :* indice, identité remarquable $(a - b)(a + b)$],
  box(inset: 4pt, stroke: 0.5pt + red)[
    *État 3/3 :* réponse $x^2 - 4$ (cliquer pour revenir à 1/3)],
)
```, caption: [`ocg-switch` réserve l'espace du plus grand contenu et fait défiler les états au clic, directement sur la zone (en boucle).])


= Étapes numérotées (style Beamer) : `ocg-steps`, `ocg-uncover`, `ocg-only`

#exemple(```typ
#ocg-steps("s6", 4)
#ocg-uncover("s6", 1)[L1. Dès l'étape 1 (donc toujours)] \
#ocg-uncover("s6", 2)[L2. À partir de l'étape 2] \
#ocg-only("s6", 3)[L3. Seulement à l'étape 3] \
#ocg-uncover("s6", "2-3")[L4. Étapes 2 à 3] \
#ocg-uncover("s6", ("1-1", "4-"))[L5. Étapes 1 et 4] \
#ocg-uncover("s6", "-2")[L6. Jusqu'à l'étape 2]

#ocg-steps-nav("s6", prev: true)
#ocg-steps-goto("s6", 1, btn[→ 1]) #ocg-steps-goto("s6", 4, btn[→ 4])
```)

#note[Un entier seul signifie « à partir de cette étape » pour `ocg-uncover`, et « cette étape » pour `ocg-only`. Les étapes sont des calques « s6-1 » … « s6-4 », visibles dans le panneau.]


= Contenu conditionnel : `ocg-when`

Les calques A et B sont deux petites étiquettes ; les lignes dépendent de leur état.

#exemple(```typ
#box(width: 3cm, height: 1.2em, ocg-layer("s7-A", on: true, text(red)[A affichée]))
#box(width: 3cm, height: 1.2em, ocg-layer("s7-B", text(blue)[B affichée]))
#ocg-zone("s7-A", btn[A]) #ocg-zone("s7-B", btn[B])

#ocg-when(ocg-all("s7-A", ocg-not("s7-B")))[1. visible si A et non B] \
#ocg-when(ocg-any("s7-A", "s7-B"))[2. visible si A ou B] \
#ocg-when(ocg-not(ocg-any("s7-A", "s7-B")))[3. visible si ni A ni B] \
#ocg-when(ocg-not(ocg-all("s7-A", "s7-B")))[4. visible si non (A et B)]
```)


= Survol : `ocg-hover`, `hover-word`, `hover-phrase`

#note[Le survol ne marche que dans Acrobat et Foxit (voir le manuel, « Lecteurs »).]

#exemple(```typ
#box(width: 100%, height: 1.2em,
  ocg-layer("s8-indice", text(red)[Indice : pensez à la hauteur.]))
#ocg-hover("s8-indice", btn[Survolez pour voir l'indice])

#box(width: 100%, height: 1.2em,
  ocg-layer("s8-defn", on: true,
    [*Définition :* un carré a quatre côtés égaux.]))
#ocg-hover("s8-defn", mode: "hide", btn[Survolez pour masquer])
```, caption: [`mode: "show"` affiche le calque pendant le survol ; `mode: "hide"` le masque pendant le survol.])

#exemple(```typ
Survolez chaque mot pour lire la phrase :
#hover-phrase("La somme des angles d'un triangle vaut 180°.")

Le résultat est #hover-word[$x = 9$].
```, caption: [`hover-word` révèle un mot (ou une formule) ; `hover-phrase` fait un `hover-word` par mot. Les calques sont nommés automatiquement (« hw-1 », « hw-2 »…).])

#exemple(```typ
#hover-phrase("Cette phrase disparaît mot à mot.", mode: "hide")

Définition : un #hover-word(mode: "hide", name: "s8-carre")[carré]
est un quadrilatère à quatre côtés égaux et quatre angles droits.
```, caption: [Mode `hide` : le mot est visible à l'ouverture et disparaît pendant le survol (utile pour un auto-test : on retrouve le mot).])


= Figures CeTZ : `ocg-canvas`, `ocg-group`

Les points sont des variables (le milieu et le pied de la hauteur sont calculés) : modifier `A`, `B` ou `C` redessine toute la figure.

#exemple(```typ
#let (A, B, C) = ((0, 0), (5, 0), (1.5, 3))
#let H = (C.at(0), 0)                  // pied de la hauteur issue de C
#let M = ((A.at(0) + B.at(0)) / 2, 0)  // milieu de [AB]

#ocg-canvas(cetz, length: 0.8cm, on: ("s9-hauteur",), {
  import cetz.draw: *
  line(A, B, C, close: true, stroke: 1.2pt)
  content(A, $A$, anchor: "north-east", padding: 0.15)
  content(B, $B$, anchor: "north-west", padding: 0.15)
  content(C, $C$, anchor: "south", padding: 0.15)
  ocg-group("s9-hauteur", {
    line(C, H, stroke: (paint: blue, thickness: 1.5pt))
    line((H.at(0) + 0.3, 0), (H.at(0) + 0.3, 0.3), (H.at(0), 0.3),
      stroke: 0.6pt + blue)                       // angle droit
    content(H, text(blue)[$H$], anchor: "north", padding: 0.15)
  })
  ocg-group("s9-mediane", {
    line(C, M, stroke: (paint: red, thickness: 1.5pt))
    content(M, text(red)[$M$], anchor: "north", padding: 0.15)
  })
  ocg-group("s9-mediatrice", line((M.at(0), -0.5), (M.at(0), 3.4),
    stroke: (paint: green.darken(20%), dash: "dashed")))
})
#ocg-cycle("s9", "s9-hauteur", btn[Hauteur])
#ocg-cycle("s9", "s9-mediane", btn[Médiane])
#ocg-cycle("s9", "s9-mediatrice", btn[Médiatrice de [AB]])
#ocg-zone-all(mode: "off", names: ("s9-hauteur", "s9-mediane", "s9-mediatrice"),
  btn[Aucune])
```, side: "stack")


= Diagrammes fletcher : `ocg-fletcher`

#exemple(```typ
#ocg-fletcher(fletcher, spacing: (3cm, 1.2cm), node-stroke: 0.6pt,
  node((0, 0), [Énoncé], name: <fa>),
  node((1, 0), [Méthode], name: <fb>),
  edge(<fa>, <fb>, "->"),
  ..ocg-group("s10-calcul",
    node((2, 0), [Calcul], name: <fc>),
    edge(<fb>, <fc>, "->", [puis])),
  ..ocg-group("s10-verif",
    node((1, 1), [Vérification], name: <fd>, fill: yellow.lighten(60%)),
    edge(<fb>, <fd>, "->", bend: 20deg)),
)
#ocg-zone("s10-calcul", btn[Calcul]) #ocg-zone("s10-verif", btn[Vérification])
```, side: "stack", scope: (fletcher: fletcher, node: node, edge: edge))


= Figure sur mesure : `ocg-passes`

Toute figure qu'on sait « cacher » sans changer sa place peut avoir des calques : la fonction reçoit `none` pour le fond ou le nom d'un calque, et doit produire des figures de même taille.

#exemple(```typ
#ocg-passes(("s11-rond", "s11-carre"), cible => {
  set align(horizon)
  let montre(nom, x) = if cible == nom { x } else { hide(x) }
  box(width: 7cm, height: 1.6cm, stroke: 0.5pt + gray, stack(dir: ltr,
    spacing: 1cm,
    h(0.5cm),
    montre("s11-rond", circle(radius: 0.6cm, fill: aqua)),
    montre("s11-carre", rect(width: 1.2cm, height: 1.2cm, fill: orange)),
    [fond]))
})
#ocg-zone("s11-rond", btn[Rond]) #ocg-zone("s11-carre", btn[Carré])
```)


= Impression, affichage, export : `printocg`, `viewocg`, `exportocg`

Trois paramètres (valeurs : `"ifvisible"` par défaut, `"always"`, `"never"`) disponibles pour `ocg-layer`, `gap`, `gapinline`, `correction-ocg`, `correction-flow`, `ocg-canvas`, `ocg-fletcher` et `ocg-passes`.

#exemple(```typ
#let ligne(nom, texte, ..args) = box(width: 100%, height: 1.2em,
  ocg-layer(nom, texte, ..args))
#ligne("s12-toujours", printocg: "always")[
  A. Masqué à l'écran, toujours imprimé]
#ligne("s12-jamais", on: true, printocg: "never")[
  B. Affiché, jamais imprimé]
#ligne("s12-ouverture", viewocg: "always")[
  C. Masqué, mais affiché à l'ouverture (`viewocg`)]
#ligne("s12-export", on: true, exportocg: "never")[
  D. Affiché, exclu de l'export (`exportocg`)]

#ocg-zone("s12-toujours", btn[A]) #ocg-zone("s12-jamais", btn[B])
```)

#note[Pour imposer ces états sans toucher au document : `--print-on`, `--print-off`, `--view-on`, … (voir le manuel).]


= Liens colorés à l'écran : `ocg-link`, `ocg-colorlinks`, `ocg-link-inline`

Équivalent d'`ocgcolorlinks` : le lien est mis en valeur à l'écran (couleur, cadre) mais imprimé dans l'aspect normal du texte.

#exemple(```typ
#ocg-link("https://typst.app")[typst.app] \
#ocg-link("https://www.ctan.org", color: none,
  stroke: 0.6pt + green.darken(30%), fill: green.lighten(85%))[
  cadre seul, texte inchangé] \
#ocg-link("https://example.org", print-stroke: 0.4pt + black)[
  coloré à l'écran, encadré à l'impression]
```, caption: [`ocg-link` : lien individuel (la boîte ne se coupe pas en fin de ligne).])

#exemple(```typ
#ocg-link("https://typst.app", color: red, url-color: green)[
  adresse (vert)] et
#ocg-link(<s13-cible>, color: red, url-color: green)[
  renvoi interne (rouge)] vers #box[la cible] <s13-cible>
```, caption: [Les paramètres `url-color`, `url-stroke`, `url-fill`, `url-print-stroke` donnent un autre aspect aux liens vers une adresse (destination de type texte) ; les renvois internes gardent `color`, `stroke`… (`auto` : mêmes valeurs).])

#exemple(```typ
#block(width: 7.5cm)[
  Voir #ocg-link-inline("https://typst.app/docs",
    stroke: 0.5pt + blue, radius: 2pt)[la documentation de Typst, dont le titre
    est assez long pour passer à la ligne] pour la suite.
]
```, caption: [`ocg-link-inline` : lien *sécable*. Le texte reste dans le flux (une seule copie) ; le cadre, le fond et le trait sont dessinés ligne par ligne par le post-processeur.])

#exemple(```typ
#[
  #show: ocg-colorlinks.with(inline: true, color: blue,
    stroke: 0.5pt + blue, url-stroke: none, url-line: 0.6pt + green)
  #block(width: 7.5cm)[
    Une adresse : #link("https://typst.app/docs")[la documentation de Typst,
    dont le titre est assez long pour passer à la ligne], et un renvoi interne :
    #link(<s13b-cible>)[vers la cible]. #h(1fr) #box[Cible] <s13b-cible>
  ]
]
```, caption: [Règle pour un bloc entier : avec `inline: true`, tous les `link` deviennent des `ocg-link-inline` (trait vert sous les adresses, cadre bleu pour les renvois internes).])

#note[`ocg-link-inline` demande un post-processeur à jour : sans lui, le lien ne fait rien. Sa couleur de texte vaut aussi à l'impression (il n'y a qu'une copie du texte) ; le cadre, le fond et le trait, eux, ne s'impriment pas.]


= Espaces de noms : `ocg-scope`

Le même code est utilisé pour deux exercices, avec les mêmes noms « sol » et « e1 ». Sans option, ils seraient partagés ; avec `--scope explicit` (ou `--scope page`), chaque exercice est indépendant.

#exemple(```typ
#let exercice(titre, calcul, reponse) = [
  *#titre* : #calcul #gap[#reponse]
  #box(width: 3.5cm, height: 1.2em,
    ocg-layer("sol", text(red)[solution de #titre]))
  #ocg-zone("sol", btn[solution])
  #ocg-zone-all(mode: "on", btn[Tout afficher (cet exercice)])
]
#ocg-scope("exo1", exercice("Exercice 1", $2 + 3 =$, $5$))

#ocg-scope("exo2", exercice("Exercice 2", $4 times 3 =$, $12$))

#ocg-zone-all(mode: "off", btn[Tout masquer (tout le document)])
```, side: "stack")


= Trous dans un bloc de code : `code-gap`, `code-gaps`

Options de `code-gap` : `marker` (le délimiteur, « @@ » par défaut) et celles de `gap` (`name`, `on`, `c`, `printocg`…). La coloration syntaxique s'applique morceau par morceau. `gap(maths: false)` compose la réponse comme du texte ou du code ; `numbers: true` numérote les lignes dans la marge de la page.

#exemple(````typ
#code-gap(
  ```python
def carre(x):
    return @@x * x@@

for n in range(@@1, 6@@):
    print(n, carre(n))
```, fill-color: luma(246))
````, caption: [`code-gap` : un bloc de code dont les parties entre « @@ » sont des trous cliquables.])

#exemple(````typ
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
  btn[Montrer / cacher les trous])
````, caption: [`code-gaps` traite tous les blocs qui contiennent le marqueur ; ici un seul calque « tp1 » est partagé par les trous du bloc (un clic les montre tous).])


= Réponses en ligne et blocs sécables : `gapinline`, `correction-flow`, `ocg-zone-cue`

`gapinline` écrit la réponse une seule fois, dans le flux de la ligne : elle peut *passer à la ligne*, et la zone cliquable comme le trait suivent chaque ligne. Un clic sur le texte ou sur le trait la montre ou la cache.

#exemple(```typ
Dans un triangle, la somme des angles vaut
#gapinline(name: "s16-angles")[180°, quelle que soit la forme du triangle, à condition de se placer dans un plan euclidien].

L'équation $2x + 1 = 7$ a pour solution
#gapinline(name: "s16-x", maths: true)[$x = 3$].
```, side: "stack")

#exemple(```typ
Aspect du trait, avec `c` ou `stroke` (tout trait Typst) :
#gapinline(name: "s16-rouge", c: red)[rouge],
#gapinline(name: "s16-points", stroke: (paint: blue, thickness: 1.5pt,
  cap: "round", dash: "dotted"))[points bleus],
#gapinline(name: "s16-tirets", stroke: (dash: "dashed"))[tirets],
#gapinline(name: "s16-plein", stroke: (thickness: 0.6pt, paint: black,
  dash: "solid"))[trait plein],
#gapinline(name: "s16-rond", stroke: (thickness: 2pt, cap: "round",
  dash: (array: (0.01pt, 5pt), phase: 0pt)))[points ronds],
#gapinline(name: "s16-sans", stroke: none)[sans trait].
```, side: "stack")

#exemple(```typ
Sa propre réponse en flux, avec `ocg-zone-cue` dans un `ocg-layer` en ligne :
#ocg-layer("s16-perso", inline: true,
  ocg-zone-cue("s16-perso", [une réponse « maison » qui passe peut-être à la ligne suivante],
    stroke: (paint: green.darken(20%), thickness: 1pt, dash: "loosely-dashed")))

#ocg-zone-all(mode: "toggle",
  names: ("s16-angles", "s16-x", "s16-rouge", "s16-points", "s16-tirets",
    "s16-plein", "s16-rond", "s16-sans", "s16-perso"),
  btn[Tout afficher / masquer (section 16)])
```, side: "stack")

#note[Pour `correction-flow` (un bloc de correction qui peut se couper entre deux pages), voir la section 21.]


= Calques « enfants » : `parent:`

Typst ne permet pas d'écrire un calque dans un autre. On écrit donc les calques côte à côte, et `parent:` déclare qu'un calque n'apparaît que si son parent l'est aussi : « s17-details » exige « s17-cadre », et « s17-legende » exige « s17-details ». Dans le panneau Calques, ils sont rangés les uns sous les autres.

#exemple(```typ
#box(width: 100%, height: 2.3cm, {
  place(top + left, ocg-layer("s17-cadre", on: true,
    rect(width: 7cm, height: 2.1cm, stroke: 1pt)))
  place(top + left, dx: 0.5cm, dy: 0.4cm,
    ocg-layer("s17-details", parent: "s17-cadre", on: true,
      circle(radius: 0.6cm, fill: aqua)))
  place(top + left, dx: 2.2cm, dy: 0.7cm,
    ocg-layer("s17-legende", parent: "s17-details", on: true)[
      Cercle : un détail du cadre])
})
#ocg-zone("s17-cadre", btn[cadre]) #ocg-zone("s17-details", btn[détails])
#ocg-zone("s17-legende", btn[légende])

Un `gapinline` peut aussi dépendre d'un calque : la réponse
#gapinline(name: "s17-rep", parent: "s17-cadre", on: true)[n'est visible que si le cadre l'est].
```, caption: [Essayez de masquer « cadre » : « détails » et « légende » disparaissent aussi.], side: "stack")

#exemple(```typ
#let (A, B, C) = ((0, 0), (6, 0), (4, 3.4))
#let H = (C.at(0), 0)                  // pied de la hauteur issue de C
#align(center, ocg-canvas(cetz, length: 0.8cm, on: ("s17-hauteur",),
  parents: ("s17-aire": "s17-hauteur", "s17-formule": "s17-aire"), {
  import cetz.draw: *
  line(A, B, C, close: true, stroke: 1pt)
  content(A, $A$, anchor: "east", padding: 0.15)
  content(B, $B$, anchor: "west", padding: 0.15)
  content(C, $C$, anchor: "south", padding: 0.15)
  ocg-group("s17-hauteur", {
    line(C, H, stroke: (paint: red, thickness: 1pt, dash: "dashed"))
    content((H.at(0), C.at(1) / 2), text(fill: red)[$h$], anchor: "west",
      padding: 0.15)
  })
  ocg-group("s17-aire", rect(A, (B.at(0), C.at(1) / 2),
    fill: blue.transparentize(82%), stroke: (paint: blue, dash: "dotted")))
  ocg-group("s17-formule", content((3, -0.9),
    text(size: 12pt)[$cal(A) = (b times h) / 2$], anchor: "north"))
}))
#ocg-zone("s17-hauteur", btn[hauteur]) #ocg-zone("s17-aire", btn[aire])
#ocg-zone("s17-formule", btn[formule])
```, caption: [Dans une figure, la hiérarchie se déclare avec `parents:` : la formule n'a de sens qu'avec l'aire, qui n'a de sens qu'avec la hauteur.], side: "stack")


= Tableau triable : `ocg-sort-table`

Une variante du tableau est dessinée pour chaque tri possible (une OCG chacune, toutes empilées au même endroit) ; un clic sur un en-tête affiche la variante triée sur cette colonne. Les valeurs d'une même colonne doivent être comparables entre elles.

#exemple(```typ
#let notes = (
  ("Jean", "Dupont", 5), ("Alice", "Martin", 18),
  ("Zoé", "Bernard", 12), ("Marc", "Alvarez", 9),
)
#ocg-sort-table(("Prénom", "Nom", "Note"), notes, name: "s18-a")
```, caption: [Un clic sur un titre trie par ordre croissant sur cette colonne (ici « Prénom » à l'ouverture).])

#exemple(```typ
#let notes = (
  ("Jean", "Dupont", 5), ("Alice", "Martin", 18),
  ("Zoé", "Bernard", 12), ("Marc", "Alvarez", 9),
)
#ocg-sort-table(("Prénom", "Nom", "Note"), notes, name: "s18-b",
  toggle-order: true, default: 1,
  align: (left, left, right), inset: 5pt)
```, caption: [`toggle-order: true` : chaque en-tête porte deux flèches, ▲ (croissant) et ▼ (décroissant) ; `default: 1` trie sur « Nom » à l'ouverture ; les autres arguments (`align`, `inset`…) vont à `table`.])

#exemple(```typ
#let notes = (
  ("Jean", "Dupont", 5), ("Alice", "Martin", 18),
  ("Zoé", "Bernard", 12), ("Marc", "Alvarez", 9),
)
#ocg-sort-table(("Prénom", "Nom", "Note"), notes, name: "s18-c",
  default: none, reset: true)
```, caption: [`default: none` : l'ordre initial des lignes à l'ouverture ; `reset: true` ajoute le petit × (grisé quand on y est déjà) qui y ramène.])

#note[Pourquoi deux flèches plutôt qu'un clic qui inverse le sens ? Les variantes sont superposées et les liens d'une variante masquée restent cliquables : les liens doivent être identiques (même position, même cible) dans toutes les variantes.]


= Annotations PDF : `annot-note`, `annot-highlight`, `annot-attach`

Le module `annot.typ` écrit de vraies annotations PDF : le post-processeur remplace un lien marqueur par l'annotation, à la même position. Le lecteur peut les lire, les modifier ou les supprimer, et les retrouve dans son panneau Commentaires. Typst n'écrit nativement que des liens : sans le post-processeur, les marqueurs ne font rien.

#exemple(```typ
Vérifier ce calcul.
#annot-note("Refaire le calcul avec la valeur exacte.",
  title: "Professeur")
```, caption: [`annot-note` : une icône de note posée au point d'insertion ; le texte s'ouvre au clic (texte brut : pas de formule).])

#exemple(```typ
#annot-note("Attention au signe !", body: [$x = -3$],
  side: "right", icon: "Comment", color: red)
```, caption: [Note attachée à un contenu (`body`), rangée dans la marge de droite (`side`) : l'icône ne cache plus le texte.])

#exemple(```typ
Le résultat est
#annot-highlight(note: "À justifier.", title: "Professeur")[
  un nombre entier] positif.

Autres marquages : #annot-highlight(kind: "underline", color: red)[souligné],
#annot-highlight(kind: "squiggly", color: blue)[ondulé] et
#annot-highlight(kind: "strikeout")[barré].
```, caption: [`annot-highlight` : surlignage, soulignement, trait ondulé ou barré (`kind`), avec un commentaire facultatif (`note`) ; le texte marqué peut passer à la ligne.])

#exemple(```typ
Les mesures :
#annot-attach("mesures.csv", description: "Trois mesures",
  data: bytes("x,y\n0,1\n1,3\n2,5\n"))

#annot-attach("mesures.csv", embed: false,
  body: underline[ou ce lien vers le même fichier])
```, caption: [`annot-attach` joint un fichier au PDF (comme `pdf.attach`) et crée un bouton qui y donne accès ; `embed: false` ajoute un second bouton vers le même fichier, `body` remplace le bouton par défaut.])

#note[Selon le lecteur, un clic (ou un double-clic) sur un bouton de pièce jointe propose d'ouvrir ou d'enregistrer le fichier ; ce comportement n'est pas vérifié dans tous les lecteurs. Le fichier est aussi listé dans le panneau des pièces jointes.]


= Versions élève et corrigé

Les calques `s2-sol`, `s2-eq` et `s1-indice` ci-dessus servent d'exemples. Depuis le PDF post-traité :

```
python ocgpp.py exemples.pdf eleve.pdf   --scope explicit --strip  "s2-*"
python ocgpp.py exemples.pdf corrige.pdf --scope explicit --reveal "s2-*"
python ocgpp.py exemples.pdf statique.pdf --scope explicit --strip all --print-auto all
```

La première commande supprime réellement les réponses (version élève) ; la deuxième les rend définitivement visibles (version corrigé) ; la troisième supprime tous les calques et leur contenu.


= Un bloc de correction coupé par un saut de page : `correction-flow`

Cette section est la dernière parce que l'exemple ajoute des mini-pages : il s'exécute au niveau de la page et interrompt le flux A4.

#exemple-page(```typ
#page(width: 11cm, height: 6.2cm, margin: 0.9cm, footer: none)[
  #v(1fr)
  *`correction-flow` : correction coupée par un saut de page.* Cette mini-page force la coupure : un clic sur le texte ou sur les pointillés affiche la correction en entier, sur les deux pages.

  #correction-flow(name: "s21-corr")[
    *Résolution de* $3x - 5 = 2x + 4$.

    Étape 1 : regrouper les termes en $x$ à gauche. \
    $ 3x - 2x = 4 + 5 $

    #pagebreak()
    Étape 2 : simplifier. \
    $ x = 9 $
    Étape 3 : vérifier : $3 times 9 - 5 = 22$ et $2 times 9 + 4 = 22$.
  ]

  #ocg-zone("s21-corr", btn[Afficher / masquer la correction])
]
```, caption: [`correction-flow` : bloc de correction qui peut se couper entre deux pages. L'exemple s'exécute au niveau de la page : il ajoute deux mini-pages (la suite du document reprend ensuite en A4).])
