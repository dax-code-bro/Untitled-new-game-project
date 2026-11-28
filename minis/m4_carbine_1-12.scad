// 1:12 scale M4-style carbine v2 - solid display model for 6-inch action figures.
// About 80 mm long, stock extended, mid-length handguard. Non-functional, no moving parts.
// The magazine is a separate piece: its top tab plugs into a socket in the gun.
// The gun prints as two mirror halves lying flat (cut face down), glued together.
//
// ONE-PIECE option ("onepiece"): flat-back version, no glue. The right side (ejection port side)
// keeps all the detail; the left side is flat and sits on the bed. The magazine is flat-back too.
//
// parts: "assembled", "plate" (two glued halves + mag), "onepiece" (single print + mag), "onepiece_view"

part = "onepiece";
$fn = 32;

BORE_Z = 10;   // barrel line height
FIT = 0.2;     // gap around the magazine tab, per side (raise to 0.25 if it's too tight)

module slab(w) { rotate([90, 0, 0]) linear_extrude(height = w, center = true) children(); }
module rod(x0, x1, d, z = BORE_Z) { translate([x0, 0, z]) rotate([0, 90, 0]) cylinder(d = d, h = x1 - x0); }

// ---------- buttstock (extended) ----------
module stock() {
    slab(5) polygon([[0, 3.2], [0.8, 2.8], [0.8, 12.2], [0, 12.0]]);                         // butt pad
    slab(4.4) polygon([[0.8, 2.8], [3, 3.0], [9, 6.6], [13, 8.4], [13, 11.6], [0.8, 12.2]]);
    slab(4.8) polygon([[1.5, 11.6], [11.5, 11.0], [11.5, 12.2], [1.5, 12.6]]);              // cheek rest
    slab(1.6) polygon([[9.5, 8.4], [13, 8.4], [13, 7.6], [10.5, 7.6]]);                      // adjustment lever
}
module buffer_tube() { rod(10, 27, 2.7); rod(25.5, 27, 3.2); }

// ---------- receiver ----------
X0 = 26;   // where the receiver starts
module lower() {
    slab(4.4) polygon([[X0, 9], [X0 + 0.5, 5.6], [X0 + 2, 4.6], [X0 + 16.5, 4.6], [X0 + 17.5, 6.2], [X0 + 18, 9]]);
    slab(4.8) polygon([[X0 + 10.9, 4.6], [X0 + 16.6, 4.6], [X0 + 16.9, 3.4], [X0 + 10.7, 3.4]]);   // mag well flare
}
module upper() {
    slab(4.4) polygon([[X0, 8.6], [X0 + 18.5, 8.6], [X0 + 18.5, 12.2], [X0, 12.2]]);
    translate([X0 + 9, -2.4, 10.2]) cube([5, 0.4, 1.6]);                                     // ejection port cover
    translate([X0 + 14.5, -2.6, 11.0]) rotate([0, 90, 0]) cylinder(d = 1.4, h = 2);         // forward assist
    slab(3.0) polygon([[X0 - 1.4, 11.0], [X0, 11.0], [X0, 12.0], [X0 - 1.4, 12.0]]);         // charging handle
}
module rail(x0, x1, z, w = 3.4) {
    difference() {
        slab(w) polygon([[x0, z], [x1, z], [x1, z + 1.1], [x0, z + 1.1]]);
        for (x = [x0 + 0.9 : 1.2 : x1 - 0.6]) translate([x, -w, z + 0.55]) cube([0.5, 2 * w, 1]);
    }
}

// ---------- front end (mid-length) ----------
HG0 = X0 + 18.5; HG1 = HG0 + 19;      // handguard start / end
module handguard() {
    difference() {
        rod(HG0, HG1, 5.2);
        for (x = [HG0 + 1.5 : 1.3 : HG1 - 1.4]) translate([x, 0, BORE_Z]) rotate([0, 90, 0]) difference() {
            cylinder(d = 6, h = 0.55); cylinder(d = 4.7, h = 0.55);
        }
    }
    rod(HG0, HG0 + 1.1, 5.8);   // delta ring
    rod(HG1 - 0.8, HG1, 5.4);   // handguard cap
}
FS = HG1 + 0.2;                  // front sight position
module front_sight() {
    rod(FS, FS + 1.6, 2.6);
    slab(1.6) polygon([[FS + 0.2, 11.0], [FS + 1.4, 11.0], [FS + 1.2, 15.6], [FS + 0.4, 15.6]]);
    slab(1.0) polygon([[FS + 0.4, 9.0], [FS + 1.2, 9.0], [FS + 1.2, 7.3], [FS + 0.4, 7.3]]);   // bayonet lug
}
module barrel() { rod(HG1, FS + 14, 1.7); rod(FS + 14, FS + 18, 2.2); }
module rear_sight() { slab(2.2) polygon([[X0 + 15, 13.3], [X0 + 17.2, 13.3], [X0 + 17, 14.8], [X0 + 15.4, 14.8]]); }

module grip() { slab(3.8) polygon([[X0 + 2, 4.8], [X0 + 6.6, 4.8], [X0 + 4.6, -3.6], [X0 + 3.6, -4.4], [X0 + 0.4, -4.0]]); }
module trigger_guard() {
    slab(1.4) difference() {
        polygon([[X0 + 6.2, 4.8], [X0 + 10.6, 4.8], [X0 + 10.6, 2.6], [X0 + 6.2, 2.6]]);
        polygon([[X0 + 7.0, 4.8], [X0 + 9.8, 4.8], [X0 + 9.8, 3.4], [X0 + 7.0, 3.4]]);
    }
    slab(0.8) polygon([[X0 + 7.8, 4.8], [X0 + 8.5, 4.8], [X0 + 8.3, 3.6], [X0 + 7.7, 3.8]]);
}

// ---------- removable magazine ----------
// Body sits just under the mag well. A tab on top (4.6 long, 2.2 wide, 4 tall) plugs into the gun.
TAB = [X0 + 11.6, X0 + 16.0, 2.2, 4.0];   // x0, x1, width, height above the well
module magazine() {
    slab(3.2) polygon([[X0 + 11.1, 3.4], [X0 + 16.5, 3.4], [X0 + 17.3, -3.0], [X0 + 18.5, -9.6], [X0 + 12.7, -10.8], [X0 + 11.7, -4.0]]);
    slab(3.6) polygon([[X0 + 12.5, -10.2], [X0 + 18.7, -9.0], [X0 + 18.5, -10.0], [X0 + 12.3, -11.4]]);  // base plate
    slab(TAB[2]) polygon([[TAB[0], 3.3], [TAB[1], 3.3], [TAB[1], 3.4 + TAB[3] - 0.4], [TAB[1] - 0.4, 3.4 + TAB[3]],
                          [TAB[0] + 0.4, 3.4 + TAB[3]], [TAB[0], 3.4 + TAB[3] - 0.4]]);                    // tab, chamfered top
}
module mag_socket() {
    translate([TAB[0] - FIT, -TAB[2] / 2 - FIT, 3.0]) cube([TAB[1] - TAB[0] + 2 * FIT, TAB[2] + 2 * FIT, TAB[3] + 0.4 + FIT + 0.4]);
}

module gun_body() {
    stock(); buffer_tube(); lower(); upper();
    rail(X0 + 0.4, X0 + 18.2, 12.2); rail(HG0 + 1.1, HG1 - 1.0, 12.6, 2.2);
    handguard(); front_sight(); barrel(); rear_sight(); grip(); trigger_guard();
}
module gun() { difference() { gun_body(); mag_socket(); } }

// ---------- one-piece flat-back version ----------
// Take the right half (y <= 0), flip it so the cut face is at y = 0, and stretch it to full thickness.
module gun_flat() {
    difference() {
        scale([1, 2, 1]) mirror([0, 1, 0]) intersection() { gun_body(); translate([-10, -20, -30]) cube([120, 20, 60]); }
        // magazine socket, open on the flat back so the flat-back magazine's tab slides in from below
        translate([TAB[0] - FIT, -1, 3.0]) cube([TAB[1] - TAB[0] + 2 * FIT, 1 + TAB[2] + FIT, TAB[3] + 0.4 + FIT + 0.4]);
    }
}
module slab0(w) { translate([0, w, 0]) rotate([90, 0, 0]) linear_extrude(height = w) children(); }   // y from 0 to w
module magazine_flat() {
    slab0(3.2) polygon([[X0 + 11.1, 3.4], [X0 + 16.5, 3.4], [X0 + 17.3, -3.0], [X0 + 18.5, -9.6], [X0 + 12.7, -10.8], [X0 + 11.7, -4.0]]);
    slab0(3.6) polygon([[X0 + 12.5, -10.2], [X0 + 18.7, -9.0], [X0 + 18.5, -10.0], [X0 + 12.3, -11.4]]);
    slab0(TAB[2]) polygon([[TAB[0], 3.3], [TAB[1], 3.3], [TAB[1], 3.4 + TAB[3] - 0.4], [TAB[1] - 0.4, 3.4 + TAB[3]],
                           [TAB[0] + 0.4, 3.4 + TAB[3]], [TAB[0], 3.4 + TAB[3] - 0.4]]);
}
module onepiece() {   // both lie with the flat back on the bed
    rotate([90, 0, 0]) gun_flat();                          // flat back (y = 0) lands on the bed
    translate([0, 25, 0]) rotate([90, 0, 0]) magazine_flat();
}

// ---------- print layout ----------
module half(side) {   // side = 1 keeps the left half, -1 the right half; cut face ends up on the bed
    rotate([side > 0 ? 90 : -90, 0, 0])
        intersection() { gun(); translate([-10, side > 0 ? 0 : -20, -30]) cube([120, 20, 60]); }
}
// magazine prints standing on its base plate (tilted so the base is flat), tab pointing up
MAG_TILT = atan2(1.4, 6.2);
module magazine_upright() {
    rotate([0, -MAG_TILT, 0]) translate([-(X0 + 12.3), 0, 11.4]) magazine();
}
module plate() {
    half(1);
    translate([0, 30, 0]) mirror([0, 1, 0]) half(-1);
    translate([95, 15, 0]) magazine_upright();
}

if (part == "assembled") { gun(); color("dimgray") magazine(); }
if (part == "gun") gun();
if (part == "plate") plate();
if (part == "onepiece") onepiece();
if (part == "onepiece_view") { gun_flat(); color("dimgray") magazine_flat(); }
