# Wall Thermostat for Home Assistant

Turn up the heat as you walk past, or say “Hey Jarvis, set the living room
to 22 degrees.” This DIY thermostat puts a 4-inch touchscreen and two
physical buttons on the wall so anyone can adjust the temperature without
opening an app.

<p>
  <img src="docs/images/thermostat-on-wall.webp" width="52%" alt="Wall-mounted thermostat in heating mode, set to 22 °C with the room at 19.5 °C">
  <img src="docs/images/thermostat-cooling-detail.webp" width="46.2%" alt="Side view of the thermostat in cooling mode, showing the two buttons and vented mount">
</p>

Changes at the wall show up on your Home Assistant dashboard. When an
automation turns the heat down overnight, the display follows.

- **Drag the white dot** to set the temperature. The bright orange or blue arc
  shows the gap between the room temperature and your target.
- **Press a side button** to wake the screen and adjust the target by 0.5 °C.
- **Switch modes and fan speeds** from the same screen, using the options
  your system supports.
- **Use Assist hands-free** with “Okay Nabu” or “Hey Jarvis.” Hear replies
  on the thermostat or a speaker in the room.

## Build your own

![Exploded render of the printed wall mount, base PCB, and touchscreen display](docs/images/thermostat-exploded.webp)

The [3D-printed wall mount](hardware/wall-mount/) holds the [base PCB](hardware/pcb/).
The [Waveshare ESP32-S3-Touch-LCD-4B](https://www.waveshare.com/wiki/ESP32-S3-Touch-LCD-4B)
clips onto the front. Optional sensors adjust the screen brightness and
report room temperature and humidity to Home Assistant.

**[Follow the setup guide](docs/setup.md)** to install ESPHome and connect
the thermostat to an existing Home Assistant climate entity.

## License

[MIT](LICENSE) © 2026 Olivier Poitrey
