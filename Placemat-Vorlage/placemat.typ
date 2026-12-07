// Placemat-Vorlage (DIN A3 quer) – Corporate Design Universität Tübingen
// In jedem Randfeld und im Mittelfeld ein Koordinatenkreuz:
//   oben: produktiv · unten: unproduktiv · rechts: Do! · links: Don't!
// Kompilieren:  typst compile --font-path fonts placemat.typ

// ── Farben Uni Tübingen ─────────────────────────────────────────
#let uni-rot   = rgb(165, 30, 55)    // #A51E37
#let uni-gold  = rgb(180, 160, 105)  // #B4A069
#let anthrazit = rgb(50, 65, 75)     // #32414B

// ── Seite ──────────────────────────────────────────────────────
#let PW = 420mm
#let PH = 297mm
#let M  = 10mm
#set page(width: PW, height: PH, margin: 0mm)
#set text(font: ("Source Sans 3", "Source Sans Pro", "Liberation Sans", "DejaVu Sans"), fill: anthrazit)
#set smartquote(enabled: false)

// Placemat-Geometrie
#let ox0 = M
#let oy0 = M
#let ox1 = PW - M
#let oy1 = PH - M
#let IW = 150mm                // Breite Mittelfeld
#let IH = 100mm                // Höhe Mittelfeld
#let ix0 = (PW - IW) / 2
#let iy0 = (PH - IH) / 2
#let ix1 = ix0 + IW
#let iy1 = iy0 + IH

// ── Beschriftung & Stil der Achsen ─────────────────────────────
#let lbl-oben   = [produktiv]
#let lbl-unten  = [unproduktiv]
#let lbl-rechts = [Do!]
#let lbl-links  = [Don't!]
#let col-pos = uni-rot       // produktiv / Do!
#let col-neg = anthrazit     // unproduktiv / Don't!
#let axis-col = anthrazit

// Pfeilspitze an (x, y), Richtung (ux, uy) als Einheitsvektor
#let head(x, y, ux, uy, col, len: 4.2mm, wid: 3.2mm) = {
  let bx = x - ux * len
  let by = y - uy * len
  place(top + left, polygon(fill: col, stroke: none,
    (x, y),
    (bx - uy * wid / 2, by + ux * wid / 2),
    (bx + uy * wid / 2, by - ux * wid / 2)))
}

// Koordinatenkreuz in einer Box w × h (Leserichtung des Lesers)
#let kreuz(w, h, ts: 17pt, sw: 1.6pt) = box(width: w, height: h, context {
  let cx = w / 2
  let cy = h / 2
  let lab(c, col) = text(size: ts, weight: "semibold", fill: col, c)
  // Platz für die seitlichen Beschriftungen
  let gl = measure(lab(lbl-links, col-neg)).width + 3mm
  let gr = measure(lab(lbl-rechts, col-pos)).width + 3mm
  let x0 = gl
  let x1 = w - gr
  let lh = measure(lab(lbl-oben, col-pos)).height
  let y0 = 0mm
  let y1 = h

  let st = (paint: axis-col, thickness: sw, cap: "butt")
  // waagrechte Achse
  place(top + left, line(start: (x0 + 3mm, cy), end: (x1 - 3mm, cy), stroke: st))
  head(x1, cy, 1, 0, axis-col)
  head(x0, cy, -1, 0, axis-col)
  // senkrechte Achse
  place(top + left, line(start: (cx, y0 + 3mm), end: (cx, y1 - 3mm), stroke: st))
  head(cx, y0, 0, -1, axis-col)
  head(cx, y1, 0, 1, axis-col)
  // kleiner Ursprungspunkt
  place(top + left, dx: cx - 1.3mm, dy: cy - 1.3mm, circle(radius: 1.3mm, fill: axis-col))

  // Beschriftungen
  place(top + left, dx: x1 + 2.5mm, dy: cy - lh / 2 - 0.6mm, lab(lbl-rechts, col-pos))
  place(top + right, dx: -(w - x0 + 2.5mm), dy: cy - lh / 2 - 0.6mm, lab(lbl-links, col-neg))
  place(top + left, dx: cx + 3.5mm, dy: y0 - 0.8mm, lab(lbl-oben, col-pos))
  place(top + left, dx: cx + 3.5mm, dy: y1 - lh - 0.4mm, lab(lbl-unten, col-neg))
})

// Kreuz zentriert um (cx, cy), gedreht um rot
#let kreuz-an(cx, cy, w, h, rot) = {
  let (bw, bh) = if rot == 90deg or rot == -90deg { (h, w) } else { (w, h) }
  place(top + left, dx: cx - bw / 2, dy: cy - bh / 2,
    rotate(rot, reflow: true, kreuz(w, h)))
}

// ── Placemat-Linien ────────────────────────────────────────────
#let lst = (paint: anthrazit, thickness: 3.2pt, join: "miter")
#place(top + left, dx: ox0, dy: oy0, rect(width: ox1 - ox0, height: oy1 - oy0, stroke: lst))
#place(top + left, line(start: (ox0, oy0), end: (ix0, iy0), stroke: lst))
#place(top + left, line(start: (ox1, oy0), end: (ix1, iy0), stroke: lst))
#place(top + left, line(start: (ox1, oy1), end: (ix1, iy1), stroke: lst))
#place(top + left, line(start: (ox0, oy1), end: (ix0, iy1), stroke: lst))
#place(top + left, dx: ix0, dy: iy0,
  rect(width: IW, height: IH, stroke: 5pt + uni-rot, fill: uni-gold.lighten(85%)))

// ── Kreuze in den Feldern (Breite × Höhe aus Sicht der Person) ─
#let T-w = 250mm             // oben/unten: breit und flach
#let T-h = 72mm
#let S-w = 165mm             // links/rechts
#let S-h = 96mm
#let C-w = 134mm             // Mitte
#let C-h = 84mm

#kreuz-an(PW / 2, (iy1 + oy1) / 2, T-w, T-h, 0deg)        // unten
#kreuz-an(PW / 2, (oy0 + iy0) / 2, T-w, T-h, 180deg)      // oben
#kreuz-an((ox0 + ix0) / 2 - 4mm, PH / 2, S-w, S-h, 90deg)       // links
#kreuz-an((ix1 + ox1) / 2 + 4mm, PH / 2, S-w, S-h, -90deg)      // rechts
#kreuz-an(PW / 2, PH / 2, C-w, C-h, 0deg)                 // Mitte
