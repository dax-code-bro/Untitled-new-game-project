// 1:12 1911 pistol kit, full 3D. Print in 0.08 mm layer mode with TREE SUPPORTS on.
// Each pistol: removable magazine (slides up into the grip and clicks), push-on suppressor
// (fits over a short threaded-barrel stub), and a mini red-dot optic that clamps over the slide.
//
// parts: "kit" (2 pistols, 4 mags, 2 suppressors, 2 optics), "preview", "preview_plain"

part = "kit";
$fn = 32;

SLIDE_W = 2.0;    // slide thickness
FRAME_W = 2.2;
GRIP_W = 2.7;     // with grip panels
BORE_Z = 10.3;    // barrel line
GRIP_ANGLE = 18;  // grip leans back like the real one
MAG = [2.4, 1.2, 9.4];   // magazine: front-back, thickness, height (without base pad)
MFIT = 0.12;             // gap around the magazine, per side

module slab(w) { rotate([90, 0, 0]) linear_extrude(height = w, center = true) children(); }
module rodx(x0, x1, d, z = BORE_Z) { translate([x0, 0, z]) rotate([0, 90, 0]) cylinder(d = d, h = x1 - x0); }

// grip frame of reference: origin at the bottom-back corner of the grip, leaning back by GRIP_ANGLE
GRIP_ORIGIN = [1.0, 0, 0];
module in_grip() { translate(GRIP_ORIGIN) rotate([0, GRIP_ANGLE, 0]) children(); }

module slide() {
    difference() {
        slab(SLIDE_W) polygon([[-0.2, 9.4], [17.3, 9.4], [17.5, 9.8], [17.5, 11.2], [17.1, 11.5], [0.2, 11.5], [-0.2, 11.1]]);
        // rear cocking serrations (cut into both sides)
        for (x = [0.8 : 0.55 : 3.4]) for (s = [-1, 1]) translate([x, s * SLIDE_W / 2, 10.45]) cube([0.25, 0.3, 1.6], center = true);
        // ejection port (right side)
        translate([7.2, -SLIDE_W / 2 - 0.1, 10.6]) cube([3.2, 0.35, 0.7]);
    }
    slab(0.9) polygon([[0.9, 11.5], [2.0, 11.5], [2.0, 12.0], [1.1, 12.0]]);     // rear sight
    slab(0.6) polygon([[16.0, 11.5], [16.7, 11.5], [16.6, 11.95], [16.2, 11.95]]); // front sight
    rodx(17.3, 17.8, 1.6);                                                      // barrel bushing
    rodx(17.8, 19.4, 1.1);                                                      // threaded barrel stub (suppressor goes here)
}

module frame() {
    slab(FRAME_W) polygon([[-0.9, 9.4], [15.4, 9.4], [15.4, 8.6], [9.4, 8.6], [8.2, 8.0], [1.6, 8.6], [-0.6, 8.9]]);   // frame + dust cover
    slab(1.2) polygon([[-1.4, 9.0], [0.6, 8.6], [0.6, 9.2], [-1.0, 9.5]]);                                          // beavertail
    slab(1.0) polygon([[-0.7, 9.4], [0.2, 9.4], [0.3, 10.7], [-0.4, 10.9]]);                                        // hammer
    // trigger guard (a loop) and trigger
    slab(1.0) difference() {
        polygon([[7.9, 8.6], [11.6, 8.6], [11.6, 6.2], [10.8, 5.9], [7.4, 6.4]]);
        polygon([[8.4, 8.6], [10.9, 8.6], [10.9, 6.8], [8.1, 6.9]]);
    }
    slab(0.7) polygon([[8.7, 8.6], [9.3, 8.6], [9.1, 7.2], [8.7, 7.2]]);
    slab(0.8) polygon([[3.6, 8.8], [5.2, 8.8], [5.2, 9.2], [3.6, 9.2]]);                                           // slide stop
}

module grip_shape() {   // in grip coordinates: x = front-back, z = up the grip
    hull() {
        translate([0, -GRIP_W / 2, 0]) cube([3.4, GRIP_W, 0.4]);
        translate([0.2, -GRIP_W / 2, 8.6]) cube([3.6, GRIP_W, 0.4]);
    }
}
module grip() {
    difference() {
        in_grip() difference() {
            grip_shape();
            // diamond checkering pattern on the grip panels (shallow, both sides)
            for (i = [0 : 3], j = [0 : 5], s = [-1, 1]) translate([0.7 + i * 0.75, s * GRIP_W / 2, 1.3 + j * 1.15])
                rotate([0, 45, 0]) cube([0.35, 0.3, 0.35], center = true);
        }
        mag_well();
    }
    in_grip() translate([-0.15, -FRAME_W / 2, 0]) cube([0.4, FRAME_W, 8.8]);   // backstrap
}

// ---------- removable magazine ----------
MAG_X = 0.6;   // where the magazine sits inside the grip (front-back)
module mag_well() {
    in_grip() translate([MAG_X - MFIT, -MAG[1] / 2 - MFIT, -1]) cube([MAG[0] + 2 * MFIT, MAG[1] + 2 * MFIT, MAG[2] + 1 + MFIT]);
    // little dimple at the back of the well: the magazine's bump clicks into it
    in_grip() translate([MAG_X - MFIT, 0, 5.0]) scale([0.5, 1.4, 1.2]) sphere(d = 0.7, $fn = 12);
}
module magazine() {   // in grip coordinates, sitting fully inserted
    in_grip() {
        translate([MAG_X, -MAG[1] / 2, 0]) cube([MAG[0], MAG[1], MAG[2]]);
        translate([MAG_X - 0.15, -(MAG[1] + 0.3) / 2, -0.55]) cube([MAG[0] + 0.3, MAG[1] + 0.3, 0.55]);   // base pad
        translate([MAG_X, 0, 5.0]) scale([0.45, 1.2, 1.0]) sphere(d = 0.6, $fn = 12);                       // click bump
        // witness holes on the side (cosmetic)
        for (z = [2.2, 4.0, 5.8]) translate([MAG_X + 1.6, -MAG[1] / 2 - 0.01, z]) rotate([-90, 0, 0]) cylinder(d = 0.45, h = 0.2);
    }
}

module pistol() { difference() { union() { slide(); frame(); grip(); } mag_well(); } }   // well cut through grip AND frame

// ---------- suppressor (pushes onto the barrel stub) ----------
module suppressor() {   // modelled standing up, bore at the bottom
    difference() {
        union() {
            cylinder(d = 2.6, h = 9);
            for (z = [2 : 1.6 : 7.6]) translate([0, 0, z]) cylinder(d = 2.8, h = 0.25);
            translate([0, 0, 8.8]) cylinder(d1 = 2.6, d2 = 2.1, h = 0.5);
        }
        translate([0, 0, -0.01]) cylinder(d = 1.1 + 0.25, h = 1.8);   // fits over the 1.1 mm stub
        cylinder(d = 0.7, h = 20);
    }
}

// ---------- mini red-dot optic (clamps over the slide) ----------
module optic() {   // modelled with the slide-top at z = 0, clamp hanging down both sides
    fit = 0.1; wall = 0.45; L = 3.0;
    inner = SLIDE_W + 2 * fit;
    difference() {
        translate([0, -inner / 2 - wall, -0.7]) cube([L, inner + 2 * wall, 0.7 + 0.45]);
        translate([-1, -inner / 2, -1]) cube([L + 2, inner, 1.0]);
    }
    difference() {
        hull() {
            translate([0, -1.25, 0.44]) cube([L, 2.5, 0.5]);
            translate([0.3, -1.0, 1.9]) cube([L - 0.9, 2.0, 0.3]);
        }
        translate([-1, -0.6, 0.9]) cube([L + 2, 1.2, 0.9]);   // window
    }
    translate([1.2, 1.1, 1.0]) cube([0.6, 0.3, 0.4]);         // brightness button
}

// ---------- print plate ----------
// pistols lie on their side; mags lie flat; suppressors and optics stand up
module kit() {
    for (i = [0, 1]) translate([0, i * 16, GRIP_W / 2]) rotate([90, 0, 0]) translate([1.5, 0, 0]) pistol();
    for (i = [0 : 3]) translate([25 + i * 5, 2, MAG[1] / 2 + 0.15]) rotate([90, 0, 0]) rotate([0, -GRIP_ANGLE, 0])
        translate(-GRIP_ORIGIN) translate([0, 0, 0.55]) magazine();
    for (i = [0, 1]) translate([27 + i * 5, 22, 0]) suppressor();
    for (i = [0, 1]) translate([38 + i * 5, 21, 0.7]) optic();
}

module preview(dressed = true) {
    color([0.4, 0.41, 0.43]) pistol();
    color([0.28, 0.29, 0.31]) magazine();
    if (dressed) color([0.22, 0.23, 0.25]) {
        translate([17.8, 0, BORE_Z]) rotate([0, 90, 0]) suppressor();
        translate([3.6, 0, 11.5]) optic();
    }
}

if (part == "kit") kit();
if (part == "preview") preview(true);
if (part == "preview_plain") preview(false);
