// Tineco Floor One S7 Stretch – Zubehörhalter, EIN Teil (passt auf 256er Bambu-Bett)
// openscad -o komplett.stl komplett.scad
//
// Grundplatte 10 mm, Rollen stecken frei auf Zapfen (Ø33, 50 mm).
// Draufsicht (vorne = unten):
//   +---------------- Bedienungsanleitung 23 x 1,5 ----------------+
//   | Flasche   |B|   Luftfilter 2   |B|  Flasche                   |   B = Block mit Bürstenloch (links)
//   |  500 ml   | |   Luftfilter 1   | |   500 ml                   |
//   |           |                    |                              |
//   |   Rolle         Rolle (nass)          Rolle                    |
//   +--------------------------------------------------------------+

platte = 10;
w      = 3;     // Wandstärke
s      = 1.5;   // Spiel je Seite
rand   = 3;
$fn    = 96;

// Rollen
rolle_d = 70; rk = rolle_d + 3;   // Platzbedarf je Rolle
zap_d = 33; zap_h = 50;
rippe_h = 3;

// Flaschen
fl_b = 60 + 2*s;  fl_t = 80 + 2*s;  fl_tief = 50;
fl_H = platte + 45;

// Filter
fi_b = 63 + 2*s;  fi_t = 61 + 2*s;
fi_H = platte + 22;

// Bürste
bu_d = 11; bu_tief = 50;

// Anleitung
an_b = 230 + 2; an_d = 15 + 2; an_tief = 55;
an_H = an_tief + 3;

// Layout
B   = 247;
y_r = rand + 3 + rk/2;                       // Rollenreihe vorne
y2  = y_r + rk/2 + 2;                        // Beginn hintere Zone
fi_x = B/2 - fi_b/2 - w;                     // Filterspalte (außen)
y_an = y2 + 2*(fi_t + w) + w + 1;            // Anleitung (außen)
T   = y_an + an_d + 2*w + rand;
fl_y = y_an - (fl_t + 2*w);                  // Flaschen direkt vor der Anleitung

module rbox(x, y, z, r=3) linear_extrude(z) offset(r) offset(-r) square([x, y]);

module zapfen(cx, cy) translate([cx, cy, platte - 0.01]) {
  cylinder(d = zap_d, h = zap_h - 4);
  translate([0, 0, zap_h - 4]) cylinder(d1 = zap_d, d2 = zap_d - 8, h = 4);
  for (a = [0:60:359]) rotate(a) translate([zap_d/2 - 1, -1.5, 0]) cube([rolle_d/2 - zap_d/2 - 2, 3, rippe_h]);
}

// Rahmen: x,y = Außenecke
module rahmen(x, y, b, t, H, tief, r=3) difference() {
  translate([x, y, 0]) rbox(b + 2*w, t + 2*w, H, r + w);
  translate([x + w, y + w, H - tief]) rbox(b, t, tief + 1, r);
}

// Grundplatte
rbox(B, T, platte, 6);

// 3 Rollen nebeneinander vorne
for (dx = [-(rk + 4), 0, rk + 4]) zapfen(B/2 + dx, y_r);

// Flaschen hinten außen, direkt vor der Anleitung
rahmen(rand, fl_y, fl_b, fl_t, fl_H, fl_tief);
rahmen(B - rand - fl_b - 2*w, fl_y, fl_b, fl_t, fl_H, fl_tief);

// 2 Luftfilter in der Mitte
for (i = [0, 1]) {
  fy = y2 + i*(fi_t + w);
  rahmen(fi_x, fy, fi_b, fi_t, fi_H, fi_H - platte);
  for (k = [1:4]) translate([fi_x + w + k*fi_b/5 - 1, fy + w + 2, platte - 0.01]) cube([2, fi_t - 4, 4]);
}

// Bürste: massiver Block zwischen linker Flasche, Filter und Anleitung (bricht nicht ab)
bu_x0 = rand + fl_b + 2*w - 1;  bu_x1 = fi_x + 1;
bu_y0 = y_an - 22;
difference() {
  translate([bu_x0, bu_y0, 0]) cube([bu_x1 - bu_x0, y_an - bu_y0 + 1, an_H]);
  translate([(bu_x0 + bu_x1)/2, y_an - 10, an_H - bu_tief]) cylinder(d = bu_d, h = bu_tief + 1);
}

// Anleitung ganz hinten
difference() {
  rahmen((B - an_b)/2 - w, y_an, an_b, an_d, an_H, an_tief, 1);
  translate([B/2 - 25, y_an - 1, an_H - 25]) cube([50, w + 2, 26]);   // Griffmulde
}

echo(str("Masse B x T = ", B, " x ", T, " mm; Bürstenblock-Breite ", bu_x1 - bu_x0, " mm"));
