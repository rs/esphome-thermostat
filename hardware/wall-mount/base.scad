// Wall base from the recovered Esphome Thermostat Fusion design. Units are mm.
// The PCB is centered on X/Y. Top is +Y and the wall-facing surface is at Z=0.

/* [Appearance] */
base_color = "black";

/* [Base] */
board_size = 80;
board_clearance = 1;
rim_wall = 2;
floor_thickness = 3.4;
cable_opening = 44;

/* [PCB headers] */
header_pocket_depth = 2.6;

/* [PCB locators] */
pcb_pins_enabled = true;
pcb_pin_diameter = 2.65;
pcb_pin_height = 1.4;

/* [Wall box] */
wall_screw_spacing = 60;
wall_slot_travel = 5;
wall_screw_clearance = 3.6;
wall_head_clearance = 7;
wall_head_recess = 2.3;

/* [Vented rim] */
vent_height = 2.4;
vents_per_side = 13;
vent_rib_width = 3;
vent_cap_depth = 0.6;
rim_chamfer = 1;
rim_seat_extension = 0.7;
lip_width = 0.65;
lip_height = 1;
lip_corner_radius = 1;

/* [Light sensor] */
light_opening_width = 8;
light_opening_height = 2.5;
light_opening_corner_radius = 0.5;

/* [Screen latch] */
// Distance from the mating rim to the underside of the tongue.
latch_depth = 2.6;
latch_tongue_thickness = 0.6;
latch_tongue_width = 3.8;

/* [Screen fit] */
screen_side_clearance = 0.16;
screen_guide_height = 1.75;

/* [Hidden] */
tab_spacing = 50;
spring_catch_spacing = 42;
display_recess = 81.9;
tab_gap_width = 12.4;
tab_gap_inset = 1.5;
eps = 0.01;
cavity_size = board_size + 2 * board_clearance;
outer_size = cavity_size + 2 * rim_wall;
vent_top = floor_thickness + vent_height;
rim_bevel_top = vent_top + rim_chamfer;
rim_top = rim_bevel_top + rim_seat_extension;
lip_opening = cavity_size - 2 * rim_chamfer;
vent_pitch = (board_size + vent_rib_width) / vents_per_side;
vent_width = vent_pitch - vent_rib_width;
latch_tongue_z = rim_top + latch_depth;
latch_tip_y = display_recess / 2 - 0.35;
spring_root_x = board_size / 2 - 0.45;
spring_taper_x = spring_root_x - 3.5;
spring_pad_x = tab_spacing / 2 - 1.25;
spring_width = 1.7;
spring_y = outer_size / 2 - 0.85;
spring_height = rim_top - 0.3;
pad_width = 4.7;
pad_inner_y = board_size / 2 - 1.85;
pad_outer_y = outer_size / 2 + 0.7;
pad_stop_travel = 1.45;

function tab_gap_start(end) =
    end * (tab_spacing / 2 - tab_gap_inset) - tab_gap_width / 2;

module square_prism(size, z, height) {
    translate([0, 0, z])
        linear_extrude(height)
            square(size, center = true);
}

// Join rectangular sections into one solid so adjacent profiles share vertices.
module rectangular_loft(sizes, heights, centers) {
    last = len(heights) - 1;
    corners = [[-1, -1], [1, -1], [1, 1], [-1, 1]];
    points = [for (i = [0 : last], corner = corners)
              let(center = centers[i])
              [center.x + corner.x * sizes[i].x / 2,
               center.y + corner.y * sizes[i].y / 2, heights[i]]];
    sides = [for (i = [0 : last - 1], j = [0 : 3])
             let(k = (j + 1) % 4)
             [4 * i + j, 4 * (i + 1) + j, 4 * (i + 1) + k, 4 * i + k]];
    polyhedron(points, concat([[0, 1, 2, 3]], sides,
                             [[4 * last + 3, 4 * last + 2, 4 * last + 1, 4 * last]]), convexity = 2);
}

module wall_slot(diameter, z, height, travel) {
    if (travel > 0)
        hull()
            for (end = [-1, 1])
                translate([0, end * travel / 2, z])
                    cylinder(h = height, d = diameter, $fn = 48);
    else
        translate([0, 0, z])
            cylinder(h = height, d = diameter, $fn = 48);
}

module wall_screw(x, travel) {
    translate([x, 0, 0]) {
        wall_slot(wall_screw_clearance, -eps, floor_thickness + 2 * eps, travel);
        wall_slot(wall_head_clearance, floor_thickness - wall_head_recess,
                  wall_head_recess + eps, travel);
    }
}

module header_pocket(center, size) {
    translate([center.x - size.x / 2, center.y - size.y / 2,
               floor_thickness - header_pocket_depth])
        cube([size.x, size.y, header_pocket_depth + eps]);
}

// Two lower 3 mm holes in the rev 1.2 drill file. The second locator has
// flats along X so the hole spacing can vary without binding the board.
module pcb_locators() {
    for (end = [-1, 1])
        translate([end * 35, -35, floor_thickness - eps])
            intersection() {
                union() {
                    straight = pcb_pin_height * 0.60;
                    cylinder(d = pcb_pin_diameter, h = straight + eps, $fn = 48);
                    translate([0, 0, straight])
                        cylinder(d1 = pcb_pin_diameter, d2 = 0.74 * pcb_pin_diameter,
                                 h = pcb_pin_height - straight + eps, $fn = 48);
                }
                if (end > 0) {
                    span = pcb_pin_diameter + 2 * eps;
                    along_x = pcb_pin_diameter * 0.72;
                    translate([-along_x / 2, -span / 2, -eps])
                        cube([along_x, span, pcb_pin_height + 3 * eps]);
                }
            }
}

module plate() {
    assert(header_pocket_depth > 0 && header_pocket_depth < floor_thickness,
           "Header pockets must leave a solid wall-side floor.");
    difference() {
        square_prism(outer_size, 0, floor_thickness);
        if (cable_opening > 0) {
            corner = min(5, cable_opening / 4);
            translate([0, 0, -eps])
                linear_extrude(floor_thickness + 2 * eps)
                    offset(r = corner, $fn = 48)
                        square(cable_opening - 2 * corner, center = true);
        }
        wall_screw(-wall_screw_spacing / 2, 0);
        wall_screw(wall_screw_spacing / 2, wall_slot_travel);

        // Rev 1.2 through-hole drill centers relative to the PCB center.
        // H2 is inside the default cable opening.
        header_pocket([-6.5, 27.5], [22, 6]);       // H1
        header_pocket([0, 10], [6.5, 4]);          // H2
        header_pocket([25.913, 28.062], [11.6, 6]); // H3
    }
}

module vent_slots(depth, top, light_sensor_side) {
    for (index = [0 : vents_per_side - 1]) {
        x = -board_size / 2 + index * vent_pitch;
        if (!light_sensor_side || x + vent_width <= -light_opening_width / 2
            || x >= light_opening_width / 2)
            translate([x, -outer_size / 2 - eps, floor_thickness - 2 * eps])
                cube([vent_width, depth + eps, top - floor_thickness + 2 * eps]);
    }
}

// Each slot has a ledge above it, except where a locking tab breaks the rim.
module side_vents(locking_side, light_sensor_side) {
    vent_slots(rim_wall + eps, vent_top, light_sensor_side);
    vent_slots(rim_wall - vent_cap_depth, rim_bevel_top + eps, light_sensor_side);
    if (locking_side) {
        for (end = [-1, 1]) {
            translate([tab_gap_start(end), -cavity_size / 2, vent_top])
                cube([tab_gap_width, cavity_size / 2, rim_top + lip_height - vent_top + eps]);
            intersection() {
                vent_slots(rim_wall + eps, rim_bevel_top + eps, light_sensor_side);
                translate([tab_gap_start(end), -outer_size / 2 - 2 * eps, vent_top - eps])
                    cube([tab_gap_width, rim_wall + 4 * eps, rim_chamfer + 3 * eps]);
            }
        }
    }
}

// Open at the mating edge, opposite the H1/H3 pockets. The notch mirrors
// the centered cutout in the Waveshare drawing (DWG dated 2026-01-15).
module light_sensor_notch() {
    radius = light_opening_corner_radius;
    wall_depth = (outer_size - lip_opening) / 2;
    translate([0, -lip_opening / 2 + eps, rim_top - light_opening_height])
        rotate([90, 0, 0])
            linear_extrude(wall_depth + 2 * eps)
                translate([-light_opening_width / 2 + radius, radius])
                    offset(r = radius, $fn = 32)
                        square([light_opening_width - 2 * radius,
                                light_opening_height + lip_height + eps]);
}

module rim() {
    cavity = [cavity_size, cavity_size];
    opening = [lip_opening, lip_opening];
    difference() {
        union() {
            square_prism(outer_size, floor_thickness - eps, rim_top - floor_thickness + eps);
            translate([0, 0, rim_top - eps])
                linear_extrude(lip_height + eps)
                    offset(r = lip_corner_radius, $fn = 32)
                        square(lip_opening + 2 * lip_width - 2 * lip_corner_radius,
                               center = true);
        }
        rectangular_loft([cavity, cavity, opening, opening],
                         [floor_thickness - 2 * eps, vent_top, rim_bevel_top,
                          rim_top + lip_height + eps],
                         [[0, 0], [0, 0], [0, 0], [0, 0]]);

        for (angle = [0 : 90 : 270])
            rotate([0, 0, angle])
                side_vents(locking_side = angle % 180 == 0, light_sensor_side = angle == 0);
        light_sensor_notch();
        // Keep the seat flat where the screen lowers onto the spring clips.
        translate([-outer_size / 2 - eps, -outer_size / 2 - eps, rim_top])
            cube([outer_size + 2 * eps, (outer_size - lip_opening) / 2 + eps,
                  lip_height + eps]);
    }
}

// Small, tapered lands engage the display recess deeper along the sides.
module screen_guides() {
    inside = lip_opening / 2 - eps;
    outside = display_recess / 2 - screen_side_clearance;
    for (end = [-1, 1])
        scale([end, 1, 1])
            for (y = [-18, 18])
                rectangular_loft([[outside - inside, 10], [outside - inside, 10],
                                  [outside - inside - 0.32, 9.2]],
                                 [rim_top - eps, rim_top + screen_guide_height - 0.38,
                                  rim_top + screen_guide_height],
                                 [[(inside + outside) / 2, y], [(inside + outside) / 2, y],
                                  [(inside + outside - 0.32) / 2, y]]);
}

// The upper hooks fit the PCB edge notches and support the screen.
module fixed_hook() {
    nose = latch_tip_y - board_size / 2 - 0.25;
    tongue = latch_tongue_z - floor_thickness;
    levels = [
        // [Z, width, inner edge, outer edge]
        [-eps, 9.2, -3.3, -0.35],
        [1.85, 9.2, -3.3, -0.35],
        [tongue - 0.75, latch_tongue_width, -2.9, -1.05],
        [tongue - 0.16, latch_tongue_width, -2.9, -0.40],
        [tongue, latch_tongue_width, -2.9, -0.25],
        [tongue + 0.6 * latch_tongue_thickness, latch_tongue_width, -2.9, nose],
        [tongue + latch_tongue_thickness, latch_tongue_width, -2.9, nose],
    ];
    rectangular_loft(
        [for (level = levels) [level[1], level[3] - level[2]]],
        [for (level = levels) level[0]],
        [for (level = levels) [0, (level[2] + level[3]) / 2]]
    );
}

// Cut all the way through the floor so the beam can print directly on the bed
// and flex parallel to the layers. The wider pocket clears the pad and gives
// it an inward stop within the PCB's edge notch.
module spring_clearance() {
    outer = outer_size / 2;
    inner = board_size / 2 + 0.03;
    pocket_start = spring_pad_x - pad_width / 2 - 0.85;
    pocket_end = spring_pad_x + pad_width / 2 + 1.25;
    pocket_y = pad_inner_y - pad_stop_travel;
    height = rim_top + lip_height + 2 * eps;
    // Round the inner end of the slot where it meets the spring root.
    fillet = 1.25;
    translate([pocket_start, inner, -eps])
        linear_extrude(height)
            union() {
                square([spring_root_x - pocket_start - fillet, outer - inner + eps]);
                translate([spring_root_x - pocket_start - fillet, fillet])
                    square([fillet, outer - inner + eps - fillet]);
                translate([spring_root_x - pocket_start - fillet, fillet])
                    circle(r = fillet, $fn = 40);
            }
    translate([pocket_start, pocket_y, -eps])
        cube([pocket_end - pocket_start, inner - pocket_y + eps, height]);
}

module spring_arm() {
    // The widened root blends into the bottom corner of the rim.
    linear_extrude(spring_height)
        union() {
            hull() {
                translate([spring_root_x + 0.1, spring_y - 0.60])
                    circle(r = spring_width / 2 + 0.60, $fn = 40);
                translate([spring_taper_x, spring_y])
                    circle(d = spring_width, $fn = 32);
            }
            translate([spring_pad_x, spring_y - spring_width / 2])
                square([spring_taper_x - spring_pad_x, spring_width]);
            translate([spring_pad_x - pad_width / 2 + 0.45, pad_inner_y + 0.45])
                offset(r = 0.45, $fn = 24)
                    square([pad_width - 0.9, pad_outer_y - pad_inner_y - 0.9]);
        }
}

module spring_tongue() {
    // Keep the bevel on the entry face. A flat shoulder resists pull-off
    // without driving the clip inward. The wider stem bears on the catch.
    nose = latch_tip_y + 0.07;
    bearing = nose - 0.73;
    stem_inner = pad_inner_y - 0.58;
    // Offset the head to the 42 mm screen catch row above the PCB notch.
    head_x = spring_catch_spacing / 2;
    levels = [
        // [Z, width, inner edge, outer edge, X center]
        [vent_top + 0.4 - eps, pad_width - 0.4, pad_inner_y + 0.06, 40.1, spring_pad_x],
        [rim_top + 0.45, latch_tongue_width + 0.2, pad_inner_y - 0.35, bearing - 0.1,
            (spring_pad_x + head_x) / 2],
        [latch_tongue_z - 0.45, latch_tongue_width + 0.2, stem_inner, bearing, head_x],
        [latch_tongue_z - eps, latch_tongue_width, stem_inner, bearing, head_x],
        [latch_tongue_z, latch_tongue_width, stem_inner, nose, head_x],
        [latch_tongue_z + 0.60 * latch_tongue_thickness,
            latch_tongue_width, stem_inner, nose, head_x],
        [latch_tongue_z + latch_tongue_thickness,
            latch_tongue_width, stem_inner, nose - 0.28, head_x],
    ];
    rectangular_loft(
        [for (level = levels) [level[1], level[3] - level[2]]],
        [for (level = levels) level[0]],
        [for (level = levels) [level[4], (level[2] + level[3]) / 2]]
    );
}

module base() {
    union() {
        difference() {
            union() {
                plate();
                rim();
            }
            mirror([0, 1, 0]) {
                spring_clearance();
                mirror([1, 0, 0]) spring_clearance();
            }
        }
        mirror([0, 1, 0]) {
            spring_arm();
            spring_tongue();
            mirror([1, 0, 0]) {
                spring_arm();
                spring_tongue();
            }
        }
        for (end = [-1, 1])
            translate([end * tab_spacing / 2, board_size / 2, floor_thickness])
                fixed_hook();
        screen_guides();
        if (pcb_pins_enabled)
            pcb_locators();
    }
}

color(base_color) base();
