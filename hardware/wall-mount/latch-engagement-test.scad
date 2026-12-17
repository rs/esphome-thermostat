// Bench test for the Waveshare 4B rear catches. Use a 0.10 mm layer height.
// Lay the screen face down. Seat the labeled guide on the rear rim with its
// two locating feet just inside the rim, straddling a catch. Flip the slider
// so its printed top faces the guide. Move it toward the rim to engage.

test_depths = [2.5, 2.6, 2.7];  // Rim face to near face of tongue.
tongue_thickness = 0.6;
tongue_width = 3.8;
guide_width = 12;
seat_thickness = 1.5;
track_width = 4.2;
track_length = 7;
tongue_length = 9.65;  // 0.35 mm short of the inner rim at the stop.
grip_length = 12;
grip_width = 10;

module label(value, y, z) {
    translate([0, y, z])
        linear_extrude(0.45)
            text(str(value), size = 2.8, halign = "center", valign = "center");
}

module latch_guide(depth) {
    track_floor = seat_thickness + depth;
    track_edge = track_width / 2;
    rail_width = 1.15;
    overlap = 0.02;
    union() {
        difference() {
            translate([-guide_width / 2, -10, 0])
                cube([guide_width, 14.5, seat_thickness]);
            label(depth, 2.25, seat_thickness - 0.35);
        }
        translate([-track_edge - rail_width, -10, seat_thickness - overlap])
            cube([track_width + 2 * rail_width, track_length, depth + overlap]);
        for (x = [-track_edge - rail_width, track_edge])
            translate([x, -10, track_floor - overlap])
                cube([rail_width, track_length, 0.30 + overlap]);
        for (x = [-5.5, 4])
            translate([x, -1.65, seat_thickness - overlap])
                cube([1.5, 1.5, 0.9 + overlap]);
    }
}

module latch_slider() {
    half_width = tongue_width / 2;
    corner = 0.35;
    union() {
        difference() {
            translate([-grip_width / 2, -grip_length, 0])
                cube([grip_width, grip_length, 2]);
            label(tongue_thickness, -grip_length / 2, 1.65);
        }
        linear_extrude(tongue_thickness)
            polygon([
                [-half_width, -0.1],
                [half_width, -0.1],
                [half_width, tongue_length - corner],
                [half_width - corner, tongue_length],
                [-half_width + corner, tongue_length],
                [-half_width, tongue_length - corner],
            ]);
    }
}

for (i = [0 : len(test_depths) - 1])
    translate([15 * i, 0, 0]) latch_guide(test_depths[i]);
translate([45, 0, 0]) latch_slider();
