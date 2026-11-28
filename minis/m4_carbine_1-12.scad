// 1:12 scale M4-style carbine - solid display model for 6-inch action figures.
// About 70 mm long. Non-functional: one solid piece of plastic, no moving parts.
// Prints as two mirror halves lying flat (cut face down), then glue them together.
//
// parts: "assembled" (preview), "halves" (print file: both halves side by side)

part = "halves";
$fn = 32;

BORE_Z = 10;   // height of the barrel line

// ---------- side-profile pieces: 2D shape in X (length) / Z (height), given a width ----------
module slab(w) { rotate([90, 0, 0]) linear_extrude(height = w, center = true) children(); }
module rod(x0, x1, d, z = BORE_Z) { translate([x0, 0, z]) rotate([0, 90, 0]) cylinder(d = d, h = x1 - x0); }

module stock() {   // collapsible buttstock
    slab(5) polygon([[0, 2.8], [0.8, 2.4], [0.8, 12.2], [0, 12.0], [0, 2.8]]);              // butt pad
    slab(4.6) polygon([[0.8, 2.4], [3, 2.6], [9.5, 6.4], [14, 8.2], [14, 11.6], [0.8, 12.2]]);
    slab(4.8) polygon([[1.5, 11.6], [12.5, 11.0], [12.5, 12.2], [1.5, 12.6]]);            // cheek rest
}
module buffer_tube() { rod(11, 23, 2.7); rod(21.5, 23, 3.2); }                            // tube + castle nut

module lower() {
    slab(4.4) polygon([[22, 9], [22.5, 5.6], [24, 4.6], [38.5, 4.6], [39.5, 6.2], [40, 9]]);
    // magazine well flare
    slab(4.8) polygon([[30.2, 4.6], [36.6, 4.6], [36.9, 3.4], [30.0, 3.4]]);
}
module upper() {
    slab(4.4) polygon([[22, 8.6], [40.5, 8.6], [40.5, 12.2], [22, 12.2]]);
    // ejection port cover (right side) and forward assist bump
    translate([31, -2.4, 10.2]) cube([5, 0.4, 1.6]);
    translate([36.5, -2.6, 11.0]) rotate([0, 90, 0]) cylinder(d = 1.4, h = 2);
    // charging handle at the back
    slab(3.0) polygon([[20.6, 11.0], [22, 11.0], [22, 12.0], [20.6, 12.0]]);
}
module rail(x0, x1, z, w = 3.4) {   // Picatinny rail with slots
    difference() {
        slab(w) polygon([[x0, z], [x1, z], [x1, z + 1.1], [x0, z + 1.1]]);
        for (x = [x0 + 0.9 : 1.2 : x1 - 0.6]) translate([x, -w, z + 0.55]) cube([0.5, 2 * w, 1]);
    }
}
module handguard() {   // round ribbed handguard
    difference() {
        rod(40.5, 54, 5.2);
        for (x = [42 : 1.3 : 52.6]) translate([x, 0, BORE_Z]) rotate([0, 90, 0]) difference() {
            cylinder(d = 6, h = 0.55); cylinder(d = 4.7, h = 0.55);
        }
    }
    rod(40.5, 41.6, 5.8);   // delta ring
    rod(53.4, 54.2, 5.4);   // handguard cap
}
module front_sight() {
    rod(54.2, 55.8, 2.6);                                                                   // sight base on barrel
    slab(1.6) polygon([[54.4, 11.0], [55.6, 11.0], [55.4, 15.6], [54.6, 15.6]]);           // A-frame post
    slab(1.0) polygon([[54.6, 9.0], [55.4, 9.0], [55.4, 7.3], [54.6, 7.3]]);               // bayonet lug
}
module barrel() { rod(54, 66, 1.7); rod(66, 70, 2.2); }                                     // barrel + flash hider
module rear_sight() { slab(2.2) polygon([[37.0, 13.3], [39.2, 13.3], [39.0, 14.8], [37.4, 14.8]]); }

module grip() {
    slab(3.8) polygon([[25.0, 4.8], [29.6, 4.8], [27.6, -3.6], [26.6, -4.4], [23.4, -4.0]]);
}
module trigger_guard() {
    slab(1.4) difference() {
        polygon([[29.4, 4.8], [34.2, 4.8], [34.2, 2.6], [29.4, 2.6]]);
        polygon([[30.2, 4.8], [33.4, 4.8], [33.4, 3.4], [30.2, 3.4]]);
    }
    slab(0.8) polygon([[31.2, 4.8], [31.9, 4.8], [31.7, 3.6], [31.1, 3.8]]);               // trigger
}
module magazine() {   // curved 30-round style magazine
    slab(3.2) polygon([[30.4, 3.6], [36.4, 3.6], [37.4, -3.0], [38.6, -9.6], [32.6, -10.8], [31.4, -4.0]]);
    slab(3.6) polygon([[32.4, -10.2], [38.8, -9.0], [38.6, -10.0], [32.2, -11.4]]);        // base plate
}

module m4() {
    union() {
        stock(); buffer_tube(); lower(); upper();
        rail(22.4, 40.2, 12.2); rail(41.6, 52.8, 12.6, 2.2);   // receiver rail + short handguard rail
        handguard(); front_sight(); barrel(); rear_sight();
        grip(); trigger_guard(); magazine();
    }
}

// ---------- print layout: two halves, cut face down ----------
module half(side) {   // side = 1 keeps the left half, -1 the right half
    rotate([side > 0 ? 90 : -90, 0, 0])   // cut face ends up flat on the bed
        intersection() { m4(); translate([-10, side > 0 ? 0 : -20, -30]) cube([100, 20, 60]); }
}
module halves() {
    translate([0, 0, 0]) half(1);
    translate([0, 30, 0]) mirror([0, 1, 0]) half(-1);
}

if (part == "assembled") m4();
if (part == "halves") halves();
