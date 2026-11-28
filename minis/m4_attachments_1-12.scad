// Clip-on rail attachments for the 1:12 M4 model. Each one slides onto a rail from the end and
// holds by friction. All three print standing on their clamp, open side down, no supports.
//
// parts: "plate" (all three), "red_dot", "scope", "flashlight",
//        "preview_reddot", "preview_scope" (shown on the one-piece gun)

use <m4_carbine_1-12.scad>

part = "plate";
$fn = 32;

FIT = 0.15;          // gap per side around the rail (raise to 0.2 if too tight)
RAIL_H = 1.1;        // rail height
WALL = 0.8;          // clamp wall thickness
RAIL_TOP = 3.4;      // receiver rail width
RAIL_FRONT = 2.2;    // handguard rail width

function clamp_h() = RAIL_H + FIT + WALL;   // clamp total height (channel + roof)

// U-shaped clamp, open at the bottom, centred on y = 0, from x = 0 to L
module clamp(L, rw) {
    difference() {
        translate([0, -(rw / 2 + FIT + WALL), 0]) cube([L, rw + 2 * FIT + 2 * WALL, clamp_h()]);
        translate([-1, -(rw / 2 + FIT), -1]) cube([L + 2, rw + 2 * FIT, RAIL_H + FIT + 1]);
        // small lead-in chamfers on the ends so it starts sliding on easily
        for (x = [0, L]) translate([x, 0, 0]) rotate([0, 0, 45]) cube([0.8, 0.8, 2 * RAIL_H], center = true);
    }
}
module rodx(x0, x1, d, y = 0, z = 0) { translate([x0, y, z]) rotate([0, 90, 0]) cylinder(d = d, h = x1 - x0); }

// ---------- 1. red dot sight ----------
module red_dot() {
    h = clamp_h();
    clamp(5, RAIL_TOP);
    translate([0.6, -1.3, h - 0.01]) cube([3.8, 2.6, 1.4]);              // riser
    difference() {
        rodx(-0.1, 5.1, 4.2, 0, h + 3.3);                                // sight tube
        rodx(-0.2, 0.4, 3.0, 0, h + 3.3); rodx(4.6, 5.2, 3.0, 0, h + 3.3);   // lenses
    }
    translate([2.5, 0, h + 5.2]) cylinder(d = 1.3, h = 0.9);             // adjustment turret (top)
    translate([2.5, -2.0, h + 3.3]) rotate([90, 0, 0]) cylinder(d = 1.3, h = 0.7);   // turret (side)
}

// ---------- 2. short combat scope (prism style) ----------
module scope() {
    h = clamp_h();
    clamp(8, RAIL_TOP);
    translate([-2, -2.0, h - 0.01]) cube([12, 4.0, 1.0]);                 // mount base
    hull() {                                                              // prism body
        translate([0.4, -1.9, h + 0.9]) cube([7.2, 3.8, 2.4]);
        translate([1.2, -1.3, h + 0.9]) cube([5.6, 2.6, 3.6]);
    }
    difference() { rodx(7.4, 10, 4.0, 0, h + 2.9); rodx(9.5, 10.1, 3.0, 0, h + 2.9); }   // objective
    difference() { rodx(-2, 0.6, 3.4, 0, h + 2.6); rodx(-2.1, -1.5, 2.4, 0, h + 2.6); }  // eyepiece
    translate([3.6, 0, h + 4.4]) cylinder(d = 1.6, h = 1.0);             // elevation turret
    translate([3.6, -1.8, h + 2.4]) rotate([90, 0, 0]) cylinder(d = 1.6, h = 0.9);   // windage turret
    translate([5.8, -0.4, h + 4.4]) cube([1.2, 0.8, 0.6]);               // backup sight bump
}

// ---------- 3. flashlight (front handguard rail) ----------
module flashlight() {
    clamp(4, RAIL_FRONT);
    // arm out to the side, then the light body resting level with the clamp bottom
    translate([0.4, RAIL_FRONT / 2 + FIT + WALL - 0.01, 0]) cube([3.2, 1.6, clamp_h()]);
    difference() {
        union() {
            rodx(-1.5, 5.6, 2.4, 3.9, 1.4);                              // body
            rodx(5.6, 6.8, 2.8, 3.9, 1.4);                               // head
            rodx(-2.0, -1.5, 1.6, 3.9, 1.4);                             // tail switch
        }
        rodx(6.4, 6.9, 2.0, 3.9, 1.4);                                   // lens
        translate([-3, 0, -5]) cube([12, 10, 5]);                         // flat bottom so it sits on the bed
    }
}

module plate() {
    translate([0, 0, 0]) red_dot();
    translate([12, 0, 0]) scope();
    translate([30, -3, 0]) flashlight();
}

// ---------- previews on the one-piece gun (needs the gun file's numbers) ----------
X0 = 26; HG0 = X0 + 18.5;
module on_gun(top_attachment) {
    color([0.42, 0.43, 0.45]) gun_flat();
    color([0.3, 0.31, 0.33]) magazine_flat();
    color([0.25, 0.26, 0.28]) {
        translate([X0 + 3, 1.7, 12.2]) if (top_attachment == "red_dot") red_dot(); else scope();
        translate([HG0 + 5, 1.1, 12.6]) flashlight();
    }
}

if (part == "plate") plate();
if (part == "red_dot") red_dot();
if (part == "scope") scope();
if (part == "flashlight") flashlight();
if (part == "preview_reddot") on_gun("red_dot");
if (part == "preview_scope") on_gun("scope");
