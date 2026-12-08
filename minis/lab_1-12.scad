// 1:12 computer-lab furniture for 6-inch figures: gaming chair + shelf (+ gold trophies).
// Colors are separate prints, so there's no color switching: black, white, gold. Parts plug together.
//
// GAMING CHAIR: swivels on its gas cylinder, backrest reclines on a hinge (the hinge pin is a
//   3 cm piece of your 1.75 mm filament!), armrests plug in, pillows + gold stripes press in.
// SHELF: boards slide into grooves at 9 different heights, from the front.
//
// parts: "black", "white", "gold" (print plates), "preview"

part = "preview";
$fn = 32;

// ---------- chair sizes (1:12 of a real gaming chair) ----------
SEAT_Z = 35.5;          // bottom of the seat (cushion top ends up about 40 mm = 48 cm real)
SW = 46; SD = 42; ST = 4.5;         // seat width, depth, thickness
HINGE = [0, -SD / 2 - 3.8, 2.4];    // recline hinge axis (in seat coordinates), along x - set back so it can recline
PIN_HOLE = 1.85;                    // for a piece of 1.75 mm filament
BACK_TILT = 12;                     // how far the backrest leans back in the preview
PEG = 1.6; PEG_HOLE = 1.75;         // pillow / emblem pegs

module rounded_box(w, d, h, r) { hull() for (x = [-w / 2 + r, w / 2 - r], y = [-d / 2 + r, d / 2 - r]) translate([x, y, 0]) cylinder(r = r, h = h); }

// ---------- chair base: 5-star with casters + gas cylinder ----------
module chair_base() {
    R = 27;
    translate([0, 0, 3.4]) cylinder(d = 9, h = 4.4);                     // hub
    for (i = [0 : 4]) {
        a = 90 + i * 72;
        hull() {
            translate([0, 0, 4.2]) cylinder(d = 5, h = 2.8);
            translate([R * cos(a), R * sin(a), 3.4]) cylinder(d = 3.2, h = 2.4);
        }
        translate([R * cos(a), R * sin(a), 0]) {
            translate([0, 0, 2.8]) cylinder(d = 1.6, h = 1.2);              // caster stem
            rotate([0, 0, a]) translate([0, 0, 1.8]) rotate([90, 0, 0]) cylinder(d = 3.6, h = 2.2, center = true);   // wheel
        }
    }
    translate([0, 0, 7.8]) cylinder(d = 5.8, h = 12);                    // cylinder cover
    translate([0, 0, 7.8]) cylinder(d = 4.2, h = SEAT_Z - 7.8);         // gas cylinder
    translate([0, 0, SEAT_Z - 0.01]) cylinder(d = 3.0, h = 3.6);        // swivel pin (goes up into the seat)
}

// ---------- seat (printed right side up, flat bottom) ----------
SEAT_KNUCKLES = [[-15, -8.2], [8.2, 15]];   // x ranges of the seat's hinge knuckles
module seat() {
    difference() {
        union() {
            rounded_box(SW, SD, ST, 4);
            for (s = [-1, 1]) hull() for (y = [-SD / 2 + 4, SD / 2 - 3])     // side bolsters
                translate([s * (SW / 2 - 4), y, ST - 0.6]) sphere(r = 3.2, $fn = 20);
            translate([0, SD / 2 - 1.5, ST - 0.4]) rotate([0, 90, 0]) cylinder(r = 1.6, h = SW - 10, center = true);   // front roll
            for (s = [-1, 1]) translate([s * (SW / 2 + 2.2), 0, 0]) rounded_box(4.6, 12, ST, 1.2);   // armrest ears
            for (k = SEAT_KNUCKLES) {                                                               // hinge knuckles
                translate([k[0], HINGE[1], HINGE[2]]) rotate([0, 90, 0]) cylinder(r = 2.4, h = k[1] - k[0]);
                translate([k[0], HINGE[1], 0]) cube([k[1] - k[0], -SD / 2 + 2 - HINGE[1], HINGE[2] + 1.2]);
            }
        }
        translate([0, 0, -0.01]) cylinder(d = 3.0 + 0.45, h = 3.9);                 // swivel hole
        for (s = [-1, 1]) translate([s * (SW / 2 + 2.2) - 1.05, -1.05, -1]) cube([2.1, 2.1, ST + 2]);   // armrest holes
        translate([-20, HINGE[1], HINGE[2]]) rotate([0, 90, 0]) cylinder(d = PIN_HOLE, h = 40);       // hinge pin hole
        // keep the middle free for the backrest's knuckle to swing
        translate([-7.9, HINGE[1] - 3, -1]) cube([15.8, -SD / 2 + 0.6 - (HINGE[1] - 3), 8]);
        // stitching lines on the cushion
        for (x = [-9, 9]) translate([x, -SD / 2 + 4, ST - 0.3]) cube([0.6, SD - 8, 1]);
    }
}

// ---------- backrest (local frame: hinge axis = x axis through the origin) ----------
BW = 46; BH = 72; BT = 4;
PEGS = [[-4, 66], [4, 66], [-6, 16], [6, 16], [0, 40]];
module backrest_shape() {   // outline in X (width) / Z (height)
    polygon([[-19, 5], [19, 5], [22, 30], [23, 50], [20, 60], [17, 72], [-17, 72], [-20, 60], [-23, 50], [-22, 30]]);
}
module backrest() {
    difference() {
        union() {
            translate([0, -2.4 + BT, 0]) rotate([90, 0, 0]) linear_extrude(height = BT) backrest_shape();   // panel: y -2.4 .. 1.6
            for (s = [-1, 1]) hull() {                                                                     // side wings
                translate([s * 19.5, 1.6, 10]) sphere(r = 2.6, $fn = 20);
                translate([s * 21.5, 1.6, 50]) sphere(r = 2.6, $fn = 20);
            }
            translate([-7.6, 0, 0]) rotate([0, 90, 0]) cylinder(r = 2.4, h = 15.2);   // hinge knuckle
            translate([-7.6, -2.4, 0]) cube([15.2, 4.0, 6]);                         // knuckle-to-panel
        }
        translate([-10, 0, 0]) rotate([0, 90, 0]) cylinder(d = PIN_HOLE, h = 20);   // hinge pin hole
        for (s = [-1, 1]) translate([s * 12 - 2, -5, 57]) cube([4, 10, 6]);         // harness slots
        for (s = [-1, 1]) translate([s * 15.2 - 1.2, 0.8, 10]) cube([2.4, 3, 38]);  // grooves for the gold stripes
    }
    // pegs on the front face: headrest pillow, lumbar pillow, emblem (they print pointing up)
    for (p = PEGS) translate([p[0], 1.59, p[1]]) rotate([-90, 0, 0]) cylinder(d = PEG, h = 1.2);
}

// ---------- armrest (post plugs down into the seat ear) ----------
module armrest() {
    translate([-0.95, -0.95, -ST]) cube([1.9, 1.9, ST + 16]);          // post (goes into the 2.1 mm hole)
    translate([-1.8, -6.5, 16]) rounded_box_y();                       // pad
}
module rounded_box_y() { hull() for (y = [0.8, 12.2]) translate([1.8, y, 0]) cylinder(r = 1.8, h = 1.5); }

// ---------- white pillows, gold stripes + emblem ----------
module pillow(w, h) {   // modelled lying flat (back on bed), pegs pointing down
    hull() for (x = [-w / 2 + h / 2, w / 2 - h / 2]) translate([x, 0, 0]) scale([1, 1, 0.55]) sphere(d = h, $fn = 24);
}
// pillow: flat back with two peg holes, printed back-down
module white_pillow(w, h, holes) {
    difference() {
        intersection() { pillow(w, h); translate([-50, -50, 0]) cube(100); }
        for (x = holes) translate([x, 0, -0.01]) cylinder(d = PEG_HOLE, h = 1.8);
    }
}
module gold_stripe() { cube([2.25, 37.8, 0.9]); }
// emblem: printed face-down (hexagon recessed into the face), hole in the back for the peg
module emblem() {
    difference() {
        cylinder(d = 6.4, h = 2.0);
        translate([0, 0, -0.01]) cylinder(d = 3.4, h = 0.35, $fn = 6);
        translate([0, 0, 2.0 - 1.3]) cylinder(d = PEG_HOLE, h = 1.4);
    }
}

// ---------- shelf (1:12 of 80 x 30 x 120 cm) ----------
SH_W = 67; SH_D = 25; SH_H = 100; WALL = 1.6;
GROOVES = [for (z = [14 : 9 : 90]) z];
GROOVE_H = 1.55; GROOVE_D = 0.8;
module shelf_frame() {
    difference() {
        union() {
            cube([WALL, SH_D, SH_H]);                                   // left side
            translate([SH_W - WALL, 0, 0]) cube([WALL, SH_D, SH_H]);    // right side
            translate([0, 0, SH_H - WALL]) cube([SH_W, SH_D, WALL]);    // top
            translate([0, 0, 4]) cube([SH_W, SH_D, WALL]);              // bottom board
            translate([0, 1.5, 0]) cube([SH_W, WALL, 4]);               // kick plate
            // back: frame + X brace (all in the back plane)
            translate([0, SH_D - WALL, 4]) {
                cube([SH_W, WALL, 2]); translate([0, 0, SH_H - 4 - 2]) cube([SH_W, WALL, 2]);
                for (d = [0, 1]) hull() {
                    translate([d == 0 ? 1 : SH_W - 3.2, 0, 1]) cube([2.2, WALL, 2.2]);
                    translate([d == 0 ? SH_W - 3.2 : 1, 0, SH_H - 4 - 3.2]) cube([2.2, WALL, 2.2]);
                }
                translate([0, 0, (SH_H - 4) / 2 - 1]) cube([SH_W, WALL, 2]);
            }
        }
        // shelf grooves on both inner side faces, open at the front
        for (z = GROOVES) {
            translate([WALL - GROOVE_D, -1, z]) cube([GROOVE_D + 0.01, SH_D - WALL + 1, GROOVE_H]);
            translate([SH_W - WALL - 0.01, -1, z]) cube([GROOVE_D + 0.01, SH_D - WALL + 1, GROOVE_H]);
        }
        // little decorative cut on the top edge
        translate([4, -1, SH_H - 0.6]) cube([SH_W - 8, 2, 1]);
    }
}
module shelf_board() { cube([SH_W - 2 * WALL + 2 * GROOVE_D - 0.25, SH_D - WALL - 0.3, 1.2]); }

module trophy() {   // gold trophy, about 1 cm tall
    translate([-2.6, -2.6, 0]) cube([5.2, 5.2, 1.6]);
    translate([0, 0, 1.6]) cylinder(d1 = 3.4, d2 = 1.4, h = 1.2);
    translate([0, 0, 2.8]) cylinder(d = 1.2, h = 2.4);
    difference() {
        translate([0, 0, 5.2]) cylinder(d1 = 1.6, d2 = 5.0, h = 4.2);
        translate([0, 0, 6.6]) cylinder(d1 = 0.4, d2 = 3.8, h = 3.0);
    }
    for (s = [-1, 1]) translate([s * 2.3, 0, 7.6]) rotate([90, 0, 0]) difference() {   // handles
        cylinder(d = 2.4, h = 0.8, center = true); cylinder(d = 1.2, h = 1, center = true);
    }
}

// ---------- assembled preview ----------
module chair_assembled() {
    color([0.12, 0.12, 0.13]) render() chair_base();
    translate([0, 0, SEAT_Z]) {
        color([0.14, 0.14, 0.15]) render() seat();
        for (s = [-1, 1]) color([0.12, 0.12, 0.13]) translate([s * (SW / 2 + 2.2), 0, ST]) armrest();
        translate(HINGE) rotate([-BACK_TILT, 0, 0]) {
            color([0.14, 0.14, 0.15]) render() backrest();
            color([0.93, 0.93, 0.9]) {
                translate([0, 1.6, 66]) rotate([-90, 0, 0]) white_pillow(17, 8, [-4, 4]);
                translate([0, 1.6, 16]) rotate([-90, 0, 0]) white_pillow(24, 7, [-6, 6]);
            }
            color([0.85, 0.68, 0.2]) {
                for (s = [-1, 1]) translate([s * 15.2 - 1.125, 0.8, 10.1]) cube([2.25, 0.9, 37.8]);
                translate([0, 1.6 + 2.0, 40]) rotate([90, 0, 0]) emblem();
            }
        }
    }
}
module shelf_assembled() {
    color([0.12, 0.12, 0.13]) render() shelf_frame();
    color([0.93, 0.93, 0.9]) for (z = [GROOVES[1], GROOVES[4], GROOVES[6]]) translate([WALL - GROOVE_D + 0.12, 0, z + 0.15]) shelf_board();
    color([0.85, 0.68, 0.2]) {
        translate([18, 10, GROOVES[6] + 1.35]) trophy();
        translate([34, 10, GROOVES[6] + 1.35]) scale(0.8) trophy();
    }
}

// ---------- print plates ----------
module plate_black() {
    // chair base upright, seat upright, backrest lying on its back, armrests upside-down, shelf lying on its back
    translate([30, 30, 0]) chair_base();
    translate([95, 30, 0]) seat();
    translate([150, 30, 2.4]) rotate([90, 0, 0]) translate([0, 0, 0]) backrest();
    for (i = [0, 1]) translate([185 + i * 10, 15, 17.5]) rotate([180, 0, 0]) armrest();
    translate([220, 0, SH_D]) rotate([-90, 0, 0]) shelf_frame();
}
module plate_white() {
    for (i = [0 : 3]) translate([0, i * 26, 0]) shelf_board();
    translate([90, 10, 0]) white_pillow(17, 8, [-4, 4]);
    translate([90, 30, 0]) white_pillow(24, 7, [-6, 6]);
}
module plate_gold() {
    for (i = [0, 1]) translate([i * 5, 0, 0]) gold_stripe();
    translate([16, 5, 0]) emblem();
    translate([28, 5, 0]) trophy();
    translate([40, 5, 0]) trophy();
}

if (part == "preview") { chair_assembled(); translate([40, 40, 0]) shelf_assembled(); }
if (part == "black") plate_black();
if (part == "white") plate_white();
if (part == "gold") plate_gold();
