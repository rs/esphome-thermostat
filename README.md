# Wall Thermostat for Home Assistant

This DIY thermostat puts your Home Assistant heating and cooling controls
on the wall, with a 4-inch touchscreen, two physical buttons, and hands-free
voice control through Assist.

<p>
  <img src="docs/images/thermostat-on-wall.webp" width="52%" alt="Wall-mounted thermostat in heating mode, set to 22 °C with the room at 19.5 °C">
  <img src="docs/images/thermostat-cooling-detail.webp" width="46.2%" alt="Side view of the thermostat in cooling mode, showing the two buttons and vented mount">
</p>

## Key features

- A **ready-to-use ESPHome package** bundles the display, controls, sensors,
  and voice assistant in a single [`thermostat.yaml`](thermostat.yaml) import.
- The **LVGL interface** recreates the look and feel of Home Assistant’s
  thermostat card. Temperature, mode, and fan settings stay in sync with
  your climate entity.
- The base PCB accepts **24 V DC input only**.
- An optional **temperature and humidity sensor** exposes the thermostat’s
  own room readings to Home Assistant as two separate entities.
- An optional **ambient light sensor** adjusts screen brightness and uses
  sudden changes in light to infer presence and wake the display.

## Build your own

![Exploded render of the printed wall mount, base PCB, and touchscreen display](docs/images/thermostat-exploded.webp)

The [3D-printed wall mount](hardware/wall-mount/) holds the [base PCB](hardware/pcb/).
The [Waveshare ESP32-S3-Touch-LCD-4B](https://www.waveshare.com/wiki/ESP32-S3-Touch-LCD-4B)
clips onto the front.

**[Follow the setup guide](docs/setup.md)** to install ESPHome and connect
the thermostat to an existing Home Assistant climate entity.

## License

[MIT](LICENSE) © 2026 Olivier Poitrey
