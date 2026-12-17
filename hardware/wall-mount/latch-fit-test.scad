// Sliding latch fit samples for the Waveshare 4B. Dimensions are in mm.
// Print flat at 0.10 mm layer height to resolve the 0.5 and 0.7 mm tongues.

tongue_thicknesses = [0.4, 0.5, 0.6, 0.7, 0.8, 1.0];
tongue_width = 3.8;
tongue_length = 6;

grip_width = 10.5;
grip_length = 17;
grip_height = 2;
sample_spacing = 13;

module latch_sample(thickness) {
    half_width = tongue_width / 2;
    corner = 0.35;

    union() {
        difference() {
            translate([-grip_width / 2, 0, 0])
                cube([grip_width, grip_length, grip_height]);
            translate([0, grip_length / 2, grip_height - 0.45])
                linear_extrude(0.5)
                    text(str(thickness), size = 3.6, halign = "center", valign = "center");
        }

        linear_extrude(thickness)
            polygon([
                [-half_width, 0.1],
                [-half_width, -tongue_length + corner],
                [-half_width + corner, -tongue_length],
                [half_width - corner, -tongue_length],
                [half_width, -tongue_length + corner],
                [half_width, 0.1],
            ]);
    }
}

for (i = [0 : len(tongue_thicknesses) - 1])
    translate([i * sample_spacing, 0, 0])
        latch_sample(tongue_thicknesses[i]);
