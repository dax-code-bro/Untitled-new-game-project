// 1:12 SV-98-style bolt-action sniper rifle kit, full 3D. 0.08 mm layers + TREE SUPPORTS.
// Rifle (thumbhole stock, bolt handle, rail), 2 x 10-round box magazines (click-in),
// push-on suppressor, long-range scope with two ring clamps for the rail.
//
// parts: "kit", "preview", "preview_plain"

part = "kit";
$fn = 36;

BORE_Z = 10.6;
STOCK_W = 3.2;
RAIL = [31, 53, 12.0, 3.4];   // x0, x1, z, width
MAGB = [34.6, 39.4];          // magazine front-back span
TABR = [35.4, 38.6, 1.4, 3.0];  // tab: x0, x1, width, height
FIT = 0.18; BUMP = 0.25;

module slab(w) { rotate([90, 0, 0]) linear_extrude(height = w, center = true) children(); }
module rodx(x0, x1, d, z = BORE_Z, y = 0) { translate([x0, y, z]) rotate([0, 90, 0]) cylinder(d = d, h = x1 - x0); }

module stock() {
    difference() {
        slab(STOCK_W) polygon([[0, 2.4], [1.5, 2.2], [16, 6.0], [20, 6.6], [23.5, 6.8], [24.4, 1.6], [28.6, 1.2], [29.6, 6.8],
                               [34, 7.0], [52, 7.2], [72, 7.4], [73, 8.2], [73, 10.4], [54, 10.4], [30, 9.6], [22, 10.6],
                               [14, 12.0], [4, 12.8], [0, 12.8]]);
        slab(STOCK_W + 1) polygon([[17, 8.0], [22.5, 7.6], [24.0, 8.4], [22, 9.8], [16, 10.4], [14.8, 9.4]]);   // thumbhole
        for (x = [56 : 3 : 70]) slab(STOCK_W + 1) polygon([[x, 8.0], [x + 1.6, 8.0], [x + 1.6, 9.2], [x, 9.2]]); // fore-end vents
    }
    slab(3.6) polygon([[-0.6, 2.2], [0.1, 2.3], [0.1, 12.8], [-0.6, 12.9]]);               // rubber butt pad
    slab(2.6) polygon([[5, 12.7], [15, 11.9], [15, 12.7], [5, 13.4]]);                      // adjustable cheek rest
    for (x = [7, 12.5]) slab(1.0) polygon([[x, 12.0], [x + 0.8, 12.0], [x + 0.8, 12.9], [x, 12.9]]);   // cheek posts
    slab(1.8) polygon([[24.6, 1.6], [28.4, 1.2], [28.4, 0.9], [24.6, 1.3]]);                // grip cap
}
module receiver() {
    rodx(29, 54, 3.0);
    rodx(54, 55.2, 3.4);                                    // barrel nut
    // bolt handle on the right side, angled down, with a round knob
    translate([33, -1.2, 11.2]) rotate([120, 0, 0]) cylinder(d = 0.8, h = 3.4);   // angled out and down
    translate([33, -4.1, 9.5]) sphere(d = 1.4);
    // rail
    difference() {
        translate([RAIL[0], -RAIL[3] / 2, RAIL[2]]) cube([RAIL[1] - RAIL[0], RAIL[3], 1.1]);
        for (x = [RAIL[0] + 0.9 : 1.2 : RAIL[1] - 0.6]) translate([x, -3, RAIL[2] + 0.55]) cube([0.5, 6, 1]);
    }
}
module barrel() {
    rodx(55.2, 96, 1.9);
    rodx(96, 100, 2.1);                                      // threaded muzzle (suppressor goes here)
}
module trigger_group() {
    slab(1.2) difference() {
        polygon([[29.8, 7.0], [34.4, 7.0], [34.4, 4.9], [30.4, 4.7]]);
        polygon([[30.6, 7.0], [33.6, 7.0], [33.6, 5.6], [31.0, 5.5]]);
    }
    slab(0.7) polygon([[31.6, 7.0], [32.2, 7.0], [32.0, 5.9], [31.6, 6.0]]);
}

module mag_well() {
    translate([TABR[0] - FIT, -TABR[2] / 2 - FIT, 6.8]) cube([TABR[1] - TABR[0] + 2 * FIT, TABR[2] + 2 * FIT, TABR[3] + 0.4 + FIT]);
    for (s = [-1, 1]) translate([(TABR[0] + TABR[1]) / 2, s * (TABR[2] / 2 + 0.15), 8.4]) scale([2.2, 0.8, 1.1]) sphere(d = 0.8, $fn = 12);
}
module rifle() { difference() { union() { stock(); receiver(); barrel(); trigger_group(); } mag_well(); } }

module magazine() {   // 10-round box mag, shown seated
    slab(1.9) polygon([[MAGB[0], 7.0], [MAGB[1], 7.0], [MAGB[1] - 0.3, 3.2], [MAGB[0] + 0.3, 3.2]]);
    slab(2.2) polygon([[MAGB[0] + 0.1, 3.2], [MAGB[1] - 0.1, 3.2], [MAGB[1] - 0.1, 2.6], [MAGB[0] + 0.1, 2.6]]);   // base plate
    slab(TABR[2]) polygon([[TABR[0], 6.9], [TABR[1], 6.9], [TABR[1], 7.0 + TABR[3] - 0.3], [TABR[1] - 0.3, 7.0 + TABR[3]],
                           [TABR[0] + 0.3, 7.0 + TABR[3]], [TABR[0], 7.0 + TABR[3] - 0.3]]);
    for (s = [-1, 1]) translate([(TABR[0] + TABR[1]) / 2, s * TABR[2] / 2, 8.4]) scale([2.0, BUMP / 0.4, 1]) sphere(d = 0.8, $fn = 12);
}

module suppressor() {   // standing up, bore at the bottom
    difference() {
        union() {
            cylinder(d = 3.8, h = 18);
            for (z = [3 : 2.5 : 15]) translate([0, 0, z]) cylinder(d = 4.0, h = 0.35);
            translate([0, 0, 17.7]) cylinder(d1 = 3.8, d2 = 3.0, h = 0.7);
        }
        translate([0, 0, -0.01]) cylinder(d = 2.1 + 0.22, h = 4.2);
        cylinder(d = 1.0, h = 40);
    }
}

// long-range scope: tube, big front lens, eyepiece, turrets, and two ring clamps for the rail
RING_FIT = 0.15;
module ring_clamp(x) {
    rw = RAIL[3]; h = 1.1 + RING_FIT + 0.8;
    translate([x, 0, 0]) {
        difference() {
            translate([0, -(rw / 2 + RING_FIT + 0.8), 0]) cube([2.2, rw + 2 * RING_FIT + 1.6, h]);
            translate([-1, -(rw / 2 + RING_FIT), -1]) cube([4.2, rw + 2 * RING_FIT, 1.1 + RING_FIT + 1]);
        }
        translate([0, -1.6, h - 0.01]) cube([2.2, 3.2, 2.0]);                    // ring riser
        translate([1.1, 0, h + 2.6]) rotate([0, 90, 0]) cylinder(d = 3.4, h = 2.2, center = true);   // ring around the tube
    }
}
module scope() {   // modelled with the rail top at z = 0
    h = 1.1 + RING_FIT + 0.8; zc = h + 2.6;
    ring_clamp(4); ring_clamp(15);
    translate([0, 0, 0]) {
        rodx(-1, 22, 2.5, zc);                                // main tube
        rodx(22, 24, 2.5, zc); translate([24, 0, zc]) rotate([0, 90, 0]) cylinder(d1 = 2.5, d2 = 4.4, h = 2);   // bell taper
        difference() { rodx(26, 30, 4.4, zc); rodx(29.6, 30.1, 3.6, zc); }   // objective + lens
        translate([-1, 0, zc]) rotate([0, -90, 0]) cylinder(d1 = 2.5, d2 = 3.4, h = 1.6);                       // eyepiece taper
        difference() { rodx(-6, -2.6, 3.4, zc); rodx(-6.1, -5.6, 2.6, zc); }   // eyepiece + lens
        translate([10.2, 0, zc]) cylinder(d = 1.8, h = 2.0);                 // elevation turret
        translate([10.2, 0, zc]) rotate([90, 0, 0]) cylinder(d = 1.8, h = 2.0);   // windage turret
        translate([10.2, 0, zc]) rotate([-90, 0, 0]) cylinder(d = 1.6, h = 1.8);  // parallax knob
    }
}

module kit() {
    // rifle lies on its LEFT side, bolt handle up
    translate([0, 0, 1.8]) rotate([-90, 0, 0]) rifle();
    for (i = [0, 1]) translate([i * 8, 22, 1.1]) rotate([-90, 0, 0]) translate([-MAGB[0] + 2, 0, -2.6]) magazine();
    translate([22, 27, 0]) suppressor();
    translate([32, 26, 2.65]) rotate([-90, 0, 0]) translate([6, 0, -(1.1 + RING_FIT + 0.8 + 2.6)]) scope();
}

module preview(dressed = true) {
    color([0.4, 0.41, 0.43]) rifle();
    color([0.28, 0.29, 0.31]) magazine();
    if (dressed) color([0.22, 0.23, 0.25]) {
        translate([96, 0, BORE_Z]) rotate([0, 90, 0]) suppressor();
        translate([RAIL[0] + 1, 0, RAIL[2]]) scope();
    }
}

if (part == "kit") kit();
if (part == "preview") preview(true);
if (part == "preview_plain") preview(false);
