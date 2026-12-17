# Printable thermostat wall mount

`base.scad` keeps the recovered Fusion design's stepped vents and chamfered lip.
The floor has a rounded **44 × 44 mm** central cable opening with material
around both wall screws and the PCB header pockets. The base body is
**86 × 86 × 10.7 mm**, with a 3.4 mm floor and an 80 mm nominal PCB footprint.
Edit the parameters at the top of the file or in the OpenSCAD Customizer.

## Screen latch

The two fixed hooks go at the top and face the 50 mm catch row on the H1 and
H3 side. The two integral spring clips go at the bottom and face the 42 mm
catch row on the light-sensor side of the
[Waveshare 4B display](https://docs.waveshare.com/ESP32-S3-Touch-LCD-4B/Resources-And-Documents#2-hardware-resources).
The tongues are **0.6 mm thick** and the default engagement depth is
**2.6 mm from the mating rim**. Adjust `latch_depth` if a different depth
from the engagement test fits the screen better.

The lower clips have reinforced roots and flat retaining shoulders.
Tapered side guides extend **1.75 mm** into the display recess and leave
**0.16 mm** nominal clearance on each side. Adjust `screen_side_clearance`
for printer and screen tolerances.

Hang the top edge of the screen on both fixed hooks, with the bottom edge
tilted away from the wall. Swing the bottom inward to engage the spring
clips. Press the two bottom pads up toward the center if needed, then
release them and check that both clips engage and the screen sits flat.

To remove the screen, support it and press the two pads up. Swing the bottom
edge away from the wall, then lift the screen off the fixed hooks.

## Light sensor

The rim has a centered **8 × 2.5 mm notch** on the side opposite the H1 and H3
pockets. It mirrors the Waveshare screen's notch at the mating edge and clears
the rev 1.2 PCB's VEML7700. The central vent on this side is omitted to keep the
light opening aligned with the notch in the screen.

## PCB clearance

The PCB-facing surface has **2.6 mm deep pockets** for the rev 1.2 PCB's H1
and H3 header pins and solder joints, leaving 0.8 mm of material at the
bottom of each pocket. H2 sits over the central cable opening at its default
size. Check that the PCB seats flat with the actual soldered headers.

Two tapered locating pins seat in the lower **3 mm** mounting holes of the
rev 1.2 PCB. The right pin has flats to accommodate variation in hole
spacing. Set `pcb_pins_enabled=false` for boards without these holes.

## Wall box

The two screws share a horizontal axis and have a nominal **60 mm screw
spacing**. The left hole is round. The right slot runs vertically and
provides **±2.5 mm travel** for leveling. The spacing matches the
[Legrand Batibox 080041 model](https://www.legrand.fr/pro/catalogue/boite-monoposte-batibox-pour-cloisons-seches-1-poste-ou-2-modules-profondeur-40mm).
Use the mounting screws intended for the wall box and check that their heads
sit below the inside face of the plate before fitting the PCB. The default
holes have 3.6 mm shaft clearance and a 7 mm wide, 2.3 mm deep head recess.
Use a wall box dedicated to the thermostat's 24 V DC wiring.

## Print

From the repository root, export the single-piece base.

```sh
openscad -o thermostat-base.stl hardware/wall-mount/base.scad
```

Slice the base with the wall side down. Use 0.10 mm layers and a variable-width
wall generator for the small latch features. The two springs print in the
plane of the layers.
