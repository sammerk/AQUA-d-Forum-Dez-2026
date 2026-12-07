// SEM-/Regressionsabbildungen für die Folien „Messmodelle der KTT“
// Stil nach den TikZ-Vorgaben (sem_tikzstyle.typ):
//   latent circle 10 mm · manifest rectangle 10 mm · mean Dreieck 10 mm (alle thick)
//   paths ->, thick, latex-Spitze, \footnotesize, Label mit Hintergrund
//   variance <->, thin, Schleife · covariance <->, thin, flacher Bogen
#import "@preview/cetz:0.5.3": canvas, draw

// ---- Farben (CD Universität Tübingen) ----
#let ut-rot      = rgb("#A51E37")
#let ut-anthrazit = rgb("#32414B")
#let ut-hintergrund = rgb(241, 242, 243)   // Folienhintergrund

// ---- Strichstärken wie in TikZ ----
#let thick = 0.8pt
#let thin  = 0.4pt
#let fn(body) = text(size: 8pt, body)      // \footnotesize
#let tip(w) = (symbol: "triangle", fill: black, stroke: w, length: 1.6mm, width: 1.1mm)

// Restringierte (gleichgesetzte bzw. fixierte) Parameter werden rot hervorgehoben
#let hl(body) = text(fill: ut-rot, body)

// ---- Knoten ----
#let latent(pos, name, lab, r: 5mm) = {
  draw.circle(pos, radius: r, stroke: thick, name: name)
  draw.content(pos, lab)
}
#let manifest(pos, name, lab, size: 10mm) = {
  draw.rect((rel: (-size / 2, -size / 2), to: pos), (rel: (size, size)), stroke: thick, name: name)
  draw.content(pos, lab)
}
#let mean(pos, name, lab) = {
  let r = 5mm
  draw.line(
    (rel: (0mm, r), to: pos),
    (rel: (-r * calc.cos(30deg), -r * calc.sin(30deg)), to: pos),
    (rel: (r * calc.cos(30deg), -r * calc.sin(30deg)), to: pos),
    close: true, stroke: thick, name: name)
  draw.content((rel: (0mm, -0.8mm), to: pos), lab)
}

// ---- Kanten ----
// gerichteter Pfad; Label mittig (auf der Linie) mit Hintergrund
#let path(a, b, lab: none, offset: (0mm, 0mm), pos: 50%) = {
  draw.line(a, b, stroke: thick, mark: (end: tip(thick)), name: "p")
  if lab != none {
    draw.content((rel: offset, to: ("p.start", pos, "p.end")),
                 box(fill: ut-hintergrund, inset: 1.5pt, fn(lab)))
  }
}
// Varianzschleife; side: "north" | "south" | "east" | "west"
#let variance(node, side: "north", lab: none, circle: false) = {
  // Fußpunkte (±3 mm um den Seitenanker, funktioniert auch für breite Kästen),
  // Kontrollpunkt-Offsets (looseness ≈ 2,5) und Richtung
  let (f1, f2, o1, o2, d) = (
    north: ((-3mm, 0mm), (3mm, 0mm), (-3mm, 9mm), (3mm, 9mm), (0, 1)),
    south: ((-3mm, 0mm), (3mm, 0mm), (-3mm, -9mm), (3mm, -9mm), (0, -1)),
    east:  ((0mm, 3mm), (0mm, -3mm), (9mm, 3mm), (9mm, -3mm), (1, 0)),
    west:  ((0mm, 3mm), (0mm, -3mm), (-9mm, 3mm), (-9mm, -3mm), (-1, 0)),
  ).at(side)
  let (dx, dy) = d
  // bei Kreisen auf dem Rand bleiben: Winkelanker verwenden
  let ang = (north: (120deg, 60deg), south: (240deg, 300deg),
             east: (30deg, -30deg), west: (150deg, 210deg)).at(side)
  let p1 = (rel: f1, to: node + "." + side)
  let p2 = (rel: f2, to: node + "." + side)
  if circle {
    p1 = (name: node, anchor: ang.at(0))
    p2 = (name: node, anchor: ang.at(1))
  }
  let c1 = (rel: o1, to: p1)
  let c2 = (rel: o2, to: p2)
  draw.bezier(p1, p2, c1, c2, stroke: thin, mark: (start: tip(thin), end: tip(thin)))
  if lab != none {
    let anc = (north: "south", south: "north", east: "west", west: "east").at(side)
    draw.content((rel: (dx * 7.6mm, dy * 7.6mm), to: node + "." + side), anchor: anc,
                 box(inset: 1.5pt, fn(lab)))
  }
}

// ---- Einfaktorielles Messmodell (RAM-Notation, mit Mittelwertstruktur) ----
// lam, alp, the: Arrays mit je p Labels (Ladungen, Intercepts, Fehlervarianzen)
#let cfa(lam: (), alp: (), the: (), psi: $psi$, eta: $eta$, dx: 2.3, kappa: none, title: none) = canvas({
  let p = lam.len()
  let x0 = -(p - 1) * dx / 2
  let ym = -2.2
  let yt = -4.3
  latent((0, 0), "eta", eta)
  variance("eta", side: "north", lab: psi, circle: true)
  if alp.len() > 0 { mean((0, yt), "one", $1$) }
  if kappa != none {
    // latenter Mittelwert: eigenes Dreieck rechts neben η
    mean((2.3, 0), "one-k", $1$)
    path((2.3 - 0.45, 0), "eta.east", lab: kappa)
  }
  if title != none {
    draw.content((0, 1.75), anchor: "south", text(size: 10pt, weight: "bold", title))
  }
  for i in range(p) {
    let n = str(i + 1)
    let x = x0 + i * dx
    manifest((x, ym), "y" + n, $Y_#n$)
    variance("y" + n, side: if i < p / 2 { "west" } else { "east" }, lab: the.at(i))
    path("eta", "y" + n + ".north", lab: lam.at(i))
    if alp.len() > 0 {
      // Start am Dreiecksrand in Richtung des Ziels
      let (tx, ty) = (x, ym - 0.5)
      let (vx, vy) = (tx, ty - yt)
      let l = calc.sqrt(vx * vx + vy * vy)
      path((vx / l * 0.42, yt + vy / l * 0.42), "y" + n + ".south", lab: alp.at(i), pos: 42%)
    }
  }
})

// ---- Regressionsanalytische Darstellung τ_i = α_i + λ_i · η ----
// lines: Array aus (alpha, lambda, label)
#let regplot(lines, xmax: 6.6, ymax: 8, extra: none) = canvas(length: 0.62cm, {
  import draw: *
  set-style(stroke: thin)
  line((0, 0), (xmax + 0.5, 0), mark: (end: tip(thin)))
  line((0, 0), (0, ymax + 0.5), mark: (end: tip(thin)))
  content((xmax + 0.6, 0), anchor: "west", $eta$)
  content((0, ymax + 0.6), anchor: "south", $tau_i$)
  for k in range(1, 7) {
    line((k, 0), (k, -0.15))
    content((k, -0.25), anchor: "north", fn[#k])
    line((0, k), (-0.15, k))
    content((-0.25, k), anchor: "east", fn[#k])
  }
  for (a, l, lab) in lines {
    // bis zum Rand der Zeichenfläche
    let xe = calc.min(xmax, (ymax - a) / l)
    line((0, a), (xe, a + l * xe), stroke: thick)
    content((xe + 0.15, a + l * xe), anchor: "south-west", lab)
  }
  if extra != none { extra }
})

// ---- Abb. 23.1: intraindividuelle Verteilungen (wahrer Wert = Erwartungswert) ----
#let truescoreplot(persons: ("Jakob", "Rosa", "Joshua", "Johanna"),
                   taus: (2.3, 1.5, 2.8, 1.9), k: 12, sp: 1.4) = canvas(length: 1cm, {
  import draw: *
  let xmax = (persons.len() + 0.5) * sp
  line((0, 0), (xmax, 0), stroke: thin)
  line((0, 0), (0, 3.9), stroke: thin, mark: (end: tip(thin)))
  content((0, 4.0), anchor: "south", $Y$)
  for v in (1, 2, 3) {
    line((0, v), (-0.12, v), stroke: thin)
    content((-0.2, v), anchor: "east", fn[#v])
  }
  // deterministische Pseudo-Zufallszahlen (LCG), damit die Abbildung stabil bleibt
  let s = 11
  let best = (0, 0)
  for (j, name) in persons.enumerate() {
    let x = (j + 1) * sp
    content((x, -0.2), anchor: "north", fn(name))
    let t = taus.at(j)
    for m in range(k) {
      s = calc.rem(s * 1103515245 + 12345, 2147483648)
      let u1 = s / 2147483648
      s = calc.rem(s * 1103515245 + 12345, 2147483648)
      let u2 = s / 2147483648
      let e = (u1 + u2 - 1) * 0.95
      let jit = (m - (k - 1) / 2) * 0.05
      circle((x + jit, t + e), radius: 0.05, stroke: thin + ut-anthrazit, fill: white,
             name: "d" + str(j) + "-" + str(m))
      if j == 0 and calc.abs(e) > calc.abs(best.at(1)) { best = (x + jit, e) }
    }
    if j == 0 {
      // Messfehler der am stärksten abweichenden Einzelmessung einzeichnen
      let (bx, be) = best
      line((bx - 0.12, t), (bx - 0.12, t + be), stroke: thin + ut-rot)
      content((bx - 0.2, t + be / 2), anchor: "east", fn(text(fill: ut-rot, $epsilon_(m i)$)))
    }
    line((x - 0.38, t), (x + 0.38, t), stroke: 1.6pt + ut-rot)
  }
  // Legende unter der Abbildung
  circle((0.6, -1.0), radius: 0.05, stroke: thin + ut-anthrazit, fill: white)
  content((0.75, -1.0), anchor: "west", fn[beobachteter Wert $y_(m i)$])
  line((3.9, -1.0), (4.2, -1.0), stroke: 1.6pt + ut-rot)
  content((4.3, -1.0), anchor: "west", fn[wahrer Wert $tau_(m i)$])
})

// ---- Zerlegung Y = τ + ε als Pfadmodell ----
#let decomp() = canvas({
  latent((-2.2, 0), "tau", $tau$)
  latent((2.2, 0), "eps", $epsilon$)
  manifest((0, -2.2), "y", $Y$)
  variance("tau", side: "north", lab: $"Var"(tau)$, circle: true)
  variance("eps", side: "north", lab: $"Var"(epsilon)$, circle: true)
  path("tau", "y.north-west", lab: $1$)
  path("eps", "y.north-east", lab: $1$)
  draw.content((0, -3.2), anchor: "north", fn[$"Var"(Y) = "Var"(tau) + "Var"(epsilon)$])
})

// ---- Abb. 23.4: Hierarchie der Testmodelle ----
#let hierarchy() = {
  let bx(title, body) = box(stroke: thick + ut-anthrazit, inset: 6pt, radius: 2pt,
    fill: white, width: 5.2cm, align(center)[*#title* \ #text(size: 9pt, body)])
  canvas({
    import draw: *
    content((0, 0), bx[τ-kongenerisch][$tau_i = alpha_i + lambda_i dot eta$], name: "k")
    content((0, -2.3), bx[essenziell τ-äquivalent][$tau_i = alpha_i + eta$], name: "ea")
    content((-3.4, -4.8), bx[τ-äquivalent][$tau_i = alpha + eta$ \ (gleiche $alpha$)], name: "a")
    content((3.4, -4.8), bx[essenziell τ-parallel][$tau_i = alpha_i + eta$ \ $"Var"(epsilon_i) = "Var"(epsilon)$], name: "ep")
    content((0, -7.4), bx[τ-parallel][$tau_i = alpha + eta$ \ $"Var"(epsilon_i) = "Var"(epsilon)$], name: "p")
    let ar(a, b) = line(a, b, stroke: thick, mark: (end: tip(thick)))
    ar("k.south", "ea.north")
    ar("ea.south", "a.north")
    ar("ea.south", "ep.north")
    ar("a.south", "p.north")
    ar("ep.south", "p.north")
  })
}

// ---- Ergänzungen für reflektive vs. formative Messmodelle ----
// manifeste Variable als Rechteck mit freier Breite/Höhe (z. B. für Itemtexte)
#let indicator(pos, name, lab, w: 30mm, h: 12mm) = {
  draw.rect((rel: (-w / 2, -h / 2), to: pos), (rel: (w, h)), stroke: thick, name: name)
  draw.content(pos, box(width: w - 3mm, align(center, text(size: 9pt, lab))))
}
// Kovarianz als flacher Bogen zwischen zwei Ankern (bend < 0: nach unten)
#let covariance(a, b, lab: none, bend: 6mm) = {
  draw.bezier(a, b, (rel: (0mm, bend), to: a), (rel: (0mm, bend), to: b),
              stroke: thin, mark: (start: tip(thin), end: tip(thin)), name: "cov")
  if lab != none {
    draw.content((rel: (0mm, bend * 0.8), to: "cov.mid"), box(inset: 1.5pt, fn(lab)))
  }
}
// drei Auslassungspunkte (weitere Indikatoren)
#let dots(pos) = {
  for k in (-1, 0, 1) { draw.circle((rel: (k * 0.32, 0), to: pos), radius: 0.07, stroke: thin) }
}

// Reflektives Modell: Konstrukt → Indikatoren (+ Messfehler)
#let reflective(construct: [Verträg-\ lichkeit], items: ([Ich habe oft Streit mit anderen.], [Ich vertraue anderen leicht.], [Ich bin hilfsbereit.])) = canvas({
  let n = items.len()
  let dx = 3.6
  let x0 = -(n - 1) * dx / 2
  latent((0, 0), "eta", text(size: 9pt, construct), r: 9mm)
  variance("eta", side: "north", lab: $psi$, circle: true)
  for (i, it) in items.enumerate() {
    let k = str(i + 1)
    let x = x0 + i * dx
    indicator((x, -3.2), "y" + k, it)
    path("eta", "y" + k + ".north", lab: $lambda_#k$)
    variance("y" + k, side: "south", lab: $theta_#k$)
  }
  dots((x0 + (n - 1) * dx + 2.4, -3.2))
})

// Formatives Modell: Indikatoren → Konstrukt (+ Residuum auf Konstruktebene)
#let formative(construct: [SES], items: ([Einkommen], [Bildung], [Berufsprestige])) = canvas({
  let n = items.len()
  let dx = 3.6
  let x0 = -(n - 1) * dx / 2
  latent((0, 0), "eta", text(size: 9pt, construct), r: 9mm)
  variance("eta", side: "north", lab: $zeta$, circle: true)
  for (i, it) in items.enumerate() {
    let k = str(i + 1)
    let x = x0 + i * dx
    indicator((x, -3.2), "x" + k, it)
    path("x" + k + ".north", "eta", lab: $gamma_#k$)
  }
  // Indikatoren dürfen beliebig (auch gar nicht) korrelieren
  let at(k, off) = (rel: (off, 0mm), to: "x" + str(k) + ".south")
  for i in range(1, n) {
    covariance(at(i, 5mm), at(i + 1, -5mm), bend: -7mm)
  }
  if n > 2 { covariance(at(1, -5mm), at(n, 5mm), bend: -15mm) }
  dots((x0 + (n - 1) * dx + 2.4, -3.2))
})

// ---- Messinvarianz: zwei Gruppen nebeneinander ----
// spec(g) liefert für Gruppe g ("A" oder "B") ein Dictionary mit cfa-Argumenten
#let migroups(spec, groups: ("A", "B")) = grid(
  columns: groups.len(), column-gutter: 1.2cm, align: bottom,
  ..groups.map(g => cfa(dx: 2.3, title: [Gruppe #g], ..spec(g))),
)
