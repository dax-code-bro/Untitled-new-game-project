// 1:12 M4 kit, full 3D (no flat sides). Print with TREE SUPPORTS on.
//   - gun (closed magazine socket)
//   - 2 x 30-round magazines with click bumps on the tab
//   - 1 x drum magazine (same tab)
//   - suppressor that pushes on over the flash hider
//   - holographic sight (rail clamp). The red dot and scope are in m4_attachments_1-12.scad
//
// parts: "kit" (print plate), "preview", "preview_drum"

use <m4_carbine_1-12.scad>
use <m4_attachments_1-12.scad>

part = "kit";
$fn = 40;

// numbers shared with m4_carbine_1-12.scad
X0 = 26; HG0 = X0 + 18.5; HG1 = HG0 + 19; FS = HG1 + 0.2; BORE_Z = 10;
TAB = [X0 + 11.6, X0 + 16.0, 2.2, 4.0];
BUMP = 0.3;    // click bumps on the mag tab (each side). Lower to 0.2 if it won't go in.

module slab(w) { rotate([90, 0, 0]) linear_extrude(height = w, center = true) children(); }
module rodx(x0, x1, d, y = 0, z = 0) { translate([x0, y, z]) rotate([0, 90, 0]) cylinder(d = d, h = x1 - x0); }

// ---------- magazine tab with click bumps (shared by every mag) ----------
module mag_tab() {
    slab(TAB[2]) polygon([[TAB[0], 3.3], [TAB[1], 3.3], [TAB[1], 3.4 + TAB[3] - 0.4], [TAB[1] - 0.4, 3.4 + TAB[3]],
                          [TAB[0] + 0.4, 3.4 + TAB[3]], [TAB[0], 3.4 + TAB[3] - 0.4]]);
    // two little domes, one on each side of the tab, near the top: they snap past the socket edge
    for (s = [-1, 1]) translate([(TAB[0] + TAB[1]) / 2, s * TAB[2] / 2, 3.4 + TAB[3] - 1.4])
        scale([2.2, BUMP / 0.5, 1]) sphere(d = 1.0, $fn = 16);
}

module mag30() {   // 30-round magazine
    slab(3.2) polygon([[X0 + 11.1, 3.4], [X0 + 16.5, 3.4], [X0 + 17.3, -3.0], [X0 + 18.5, -9.6], [X0 + 12.7, -10.8], [X0 + 11.7, -4.0]]);
    slab(3.6) polygon([[X0 + 12.5, -10.2], [X0 + 18.7, -9.0], [X0 + 18.5, -10.0], [X0 + 12.3, -11.4]]);
    for (i = [0 : 3]) slab(3.35) polygon([[X0 + 11.5 + i * 0.25, 1.6 - i * 3.2], [X0 + 16.6 + i * 0.4, 1.6 - i * 3.2],
                                          [X0 + 16.6 + i * 0.4, 1.0 - i * 3.2], [X0 + 11.5 + i * 0.25, 1.0 - i * 3.2]]);   // ribs
    mag_tab();
}

module drum_mag() {   // round drum magazine
    slab(3.2) polygon([[X0 + 11.1, 3.4], [X0 + 16.5, 3.4], [X0 + 16.8, -1.5], [X0 + 11.4, -1.5]]);   // neck
    translate([X0 + 14.2, 0, -6.6]) rotate([90, 0, 0]) {
        cylinder(d = 11.5, h = 4.6, center = true);
        for (s = [-1, 1]) translate([0, 0, s * 2.3]) cylinder(d = 3.0, h = 0.6, center = true);   // winding key / back cap
        for (s = [-1, 1]) translate([0, 0, s * 2.1]) difference() {                              // rim rings
            cylinder(d = 11.9, h = 0.4, center = true); cylinder(d = 10.4, h = 1, center = true);
        }
    }
    mag_tab();
}

// gun with two little dimples inside the socket: the tab bumps drop into them = "click"
module gun_kit() {
    difference() {
        gun();
        for (sd = [-1, 1]) translate([(TAB[0] + TAB[1]) / 2, sd * (TAB[2] / 2 + 0.2), 3.4 + TAB[3] - 1.4])
            scale([2.6, 0.9, 1.2]) sphere(d = 1.0, $fn = 16);
    }
}

// ---------- suppressor: slides over the flash hider ----------
SUP_BORE = 2.2 + 0.2;   // flash hider is 2.2 wide
module suppressor() {   // modelled standing up, bore at the bottom
    difference() {
        union() {
            cylinder(d = 3.6, h = 13);
            translate([0, 0, 12.6]) cylinder(d1 = 3.6, d2 = 3.0, h = 0.8);
            for (z = [3 : 2.2 : 11]) translate([0, 0, z]) cylinder(d = 3.8, h = 0.35);   // grip rings
        }
        translate([0, 0, -0.01]) cylinder(d = SUP_BORE, h = 4.4);       // fits over the flash hider
        cylinder(d = 1.0, h = 20);                                      // bore all the way through
    }
}

// ---------- holographic sight (top rail) ----------
module holo_sight() {
    FITc = 0.15; RH = 1.1; W = 0.8; rw = 3.4; L = 6;
    h = RH + FITc + W;
    difference() {
        translate([0, -(rw / 2 + FITc + W), 0]) cube([L, rw + 2 * FITc + 2 * W, h]);
        translate([-1, -(rw / 2 + FITc), -1]) cube([L + 2, rw + 2 * FITc, RH + FITc + 1]);
    }
    translate([0, -2.0, h - 0.01]) cube([L, 4.0, 1.4]);                       // base with control buttons
    difference() {                                                             // window hood
        translate([0.4, -2.1, h + 1.39]) cube([L - 0.8, 4.2, 3.6]);
        translate([-1, -1.5, h + 1.9]) cube([L + 2, 3.0, 2.6]);
    }
    for (x = [4.6, 5.3]) translate([x, -2.25, h + 0.6]) cube([0.4, 0.3, 0.5]);   // buttons
}

// ---------- print plate ----------
module kit() {
    // gun on its side (tree supports needed under the round parts)
    translate([0, 0, 3.3]) rotate([90, 0, 0]) gun_kit();
    // mags standing on their base plates, tab up (no supports needed)
    for (i = [0, 1]) translate([88 + i * 9, -14, 0]) rotate([0, -atan2(1.4, 6.2), 0]) translate([-(X0 + 12.3), 0, 11.4]) mag30();
    // drum lying on its round face
    translate([110, -10, 2.6]) rotate([90, 0, 0]) translate([-(X0 + 14.2), 0, 6.6]) drum_mag();
    // suppressor standing up, holo sight standing on its clamp
    translate([95, 6, 0]) suppressor();
    translate([102, 4, 0]) holo_sight();
}

module preview(mag = "30") {
    color([0.42, 0.43, 0.45]) gun_kit();
    color([0.3, 0.31, 0.33]) if (mag == "drum") drum_mag(); else mag30();
    color([0.25, 0.26, 0.28]) {
        translate([X0 + 3, 0, 12.2]) holo_sight();
        translate([FS + 14, 0, BORE_Z]) rotate([0, 90, 0]) suppressor();   // bore slides over the flash hider
    }
}

if (part == "kit") kit();
if (part == "preview") preview("30");
if (part == "preview_drum") preview("drum");
