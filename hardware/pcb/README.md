# Thermostat base PCB · Revision 1.2

This 80 × 80 mm board fits between the [wall mount](../wall-mount/) and the
[thermostat display](../../README.md). It powers the display from **24 V DC**
and adds room sensors and an I²C extension port.

![Component side of the PCB with arrows pointing to the buck converter and I²C port at the top and the light and temperature/humidity sensors at the bottom](base-pcb.webp)

## What’s on the board

| Part | What it does |
| --- | --- |
| **H2 · Power input** | Pin 1 takes +24 V DC and pin 2 is ground. Never connect 24 V AC. |
| **U2 · Buck converter** | The LMR36510 steps 24 V down to 5 V. U4 prevents current from flowing back from the display into the converter. |
| **H1 · Display header** | Connects power and I²C to the display. The mirrored footprint lets the two boards face each other. |
| **H3 · I²C extension** | Connects additional 3.3 V I²C devices. Pins 1–4 are 3.3 V, GND, SCL and SDA, from left to right as shown. |
| **LED1 · Light sensor** | ESPHome uses the VEML7700 reading to adjust screen brightness. A sudden change in light can wake the screen. |
| **U1 · Temperature and humidity sensor** | The SHT45 reports room temperature and relative humidity to Home Assistant as separate entities. |

Both sensors are included in the assembly files. Follow the
[ESPHome setup guide](../../docs/setup.md#optional-sensors) to enable them.

## Order from JLCPCB

Revision 1.2 has passed local design checks. It still needs manufacturer
review and bench testing. Read the [validation notes](validation.txt)
before ordering. Plan to [buy H1 separately](#buy-and-solder-h1-separately).

On GitHub, open each linked file and select **Download raw file**.

1. **Upload the board.** Open [JLCPCB’s quote page](https://cart.jlcpcb.com/)
   and upload the [Gerber ZIP](thermostat_rev1.2_gerbers.zip) intact.
   Check for an **80 × 80 mm**, **2-layer FR-4** board with **1.6 mm**
   thickness and **1 oz** copper. Choose your quantity. For bare boards,
   leave assembly off and proceed to checkout.
2. **Select assembly.** Turn on **PCB Assembly**, select **Top** and choose
   the assembly quantity. Review the outline, corner holes and center cable
   slot in the preview.
3. **Upload the parts and positions.** Use the [bill of materials (BOM)](jlcpcb/thermostat_bom.csv)
   and the [component placement list (CPL)](jlcpcb/thermostat_cpl.csv).
   Select **Process BOM & CPL**. The files leave H1 for hand soldering
   and omit the three test pads (TP1–TP3).
4. **Review the matches.** Expect **15 distinct parts and 21 placements**
   per board. Check the LCSC numbers against the BOM and resolve any missing
   parts. Confirm that the quote includes the two right-angle headers,
   H2 (`C492410`) and H3 (`C492412`).
5. **Check placement before checkout.** Compare the preview with the render
   above. H1 should be empty, both right-angle headers should point toward
   the sensor edge, and the light sensor window should face out through the
   [mount notch](../wall-mount/#light-sensor). Resolve any rotation or
   alignment issues before adding the order to your cart.

See [JLCPCB’s illustrated assembly guide](https://jlcpcb.com/help/article/how-do-i-place-a-pcba-order)
for the ordering screens.

## Buy and solder H1 separately

JLCPCB doesn’t offer the **H1 double-row display header** for this build.
Buy one per board. Search for either of these terms.

- `FG-PZ2.0-2-10P` (LCSC `C42416889`)
- `2.0 mm pitch 2x10 20 pin straight male through-hole pin header`

Check for **2.00 mm** spacing both along and between the rows. The specified
part has 4 mm mating pins, a 2 mm plastic spacer and 3 mm solder tails.
The common 2.54 mm version won’t fit.

Fit H1 on the component side with the longer pins facing the display.
Check the fit with power disconnected, then solder the short tails on the
back. Follow the [first power-up checks](validation.txt) before mounting it.

## Design files

Open the [EasyEDA Pro project](base_pcb.eprj) or its
[portable export](base_pcb.epro). The original [BOM](thermostat_rev1.2_bom.csv)
and [placement export](thermostat_rev1.2_placement.csv) include H1.
