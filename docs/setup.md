# Thermostat setup

The [wall thermostat](../README.md) runs ESPHome and controls one existing
Home Assistant climate entity, such as `climate.living_room`. Home Assistant
handles the heating and cooling equipment. The display reads the room
temperature from the entity's `current_temperature` attribute and the target
from `temperature`.

## Hardware

- **Display** – The [Waveshare ESP32-S3-Touch-LCD-4B](https://www.waveshare.com/wiki/ESP32-S3-Touch-LCD-4B)
  provides the touchscreen, Wi-Fi, microphone, and side buttons.
- **Base PCB** – [Revision 1.2](../hardware/pcb/) includes a mirrored display
  header and LM66100 display power protection. Open the
  [editable EasyEDA Pro project](../hardware/pcb/base_pcb.eprj) or
  [portable export](../hardware/pcb/base_pcb.epro). The directory also contains
  Gerbers, a bill of materials, and component placement files.
- **Wall mount** – The [printing and fitting guide](../hardware/wall-mount/)
  covers the OpenSCAD model, latch tests, STL export, and screen installation.

Review the [board validation notes](../hardware/pcb/validation.txt) before
ordering or powering the PCB. They cover USB port selection, assembly checks,
and the bench tests still needed for revision 1.2.

## Configure ESPHome

Import [`thermostat.yaml`](../thermostat.yaml) as an ESPHome package.
It supplies the board configuration, LVGL interface, climate controls, and
voice assistant. Keep the API, Wi-Fi, and over-the-air update settings in
your own device configuration.

Create `my-thermostat.yaml` and replace `climate.living_room` with your entity ID.

```yaml
substitutions:
  climate_entity: climate.living_room
  name: living-room-thermostat
  friendly_name: Living Room Thermostat
  base_light_sensor: none
  base_thermometer: none
packages:
  thermostat: github://rs/esphome-thermostat/thermostat.yaml@main

api:
  encryption:
    key: !secret api_encryption_key

ota:
  - platform: esphome

wifi:
  ssid: !secret wifi_ssid
  password: !secret wifi_password
  fast_connect: true
  ap:
    ssid: "${friendly_name} Fallback"
    password: !secret fallback_ap_password

captive_portal:
```

Supply these values in your local `secrets.yaml`.

```yaml
api_encryption_key: ...
wifi_ssid: ...
wifi_password: ...
fallback_ap_password: ...
```

Validate, compile, and upload the firmware.

```sh
esphome config my-thermostat.yaml
esphome compile my-thermostat.yaml
esphome upload my-thermostat.yaml
```

## Connect to Home Assistant

Add the thermostat through the ESPHome integration. In the integration entry
for this device, **allow the device to perform Home Assistant actions**.
Without this permission, the display can show changes from Home Assistant
but cannot send adjustments back.

Try changing the target at the wall and check that your dashboard updates.
Then change it from Home Assistant and check the display. The firmware calls
`climate.set_temperature`, `climate.set_hvac_mode`, and `climate.set_fan_mode`
through `homeassistant.service`.

## Temperature and fan controls

Override these values under `substitutions` in your device configuration.

| Setting | Default | What it controls |
| --- | --- | --- |
| `climate_entity` | `climate.living_room` | Home Assistant entity to read and control |
| `thermostat_min_tenths` / `thermostat_max_tenths` | `180` / `320` | Dial range in tenths of a degree, initially 18–32 °C |
| `thermostat_step_tenths` | `5` | Dial increment in tenths of a degree |
| `fan_mode_1` through `fan_mode_5` | `auto`, `low`, `medium`, `high`, `on` | Initial fan mode values |

The side buttons always adjust the target in 0.5 °C steps. The fan menu
becomes available when Home Assistant reports `fan_modes` and shows up to
eight options.

## Voice responses

Say “Okay Nabu” or “Hey Jarvis” to start Assist. Use the **Microphone**
switch in Home Assistant to turn wake word detection on or off.

Set **Voice Response Output** in Home Assistant to choose where replies play.

- **On-board speaker** plays responses on the thermostat.
- **Home Assistant media player** sends responses to the entity in
  **Voice Response Media Player**. Enter the full entity ID of an existing
  player, such as `media_player.living_room`. The thermostat sends the
  text-to-speech URL to `media_player.play_media` as `music`.

With an external player, wake word detection resumes as soon as the thermostat
hands off the URL. If it hears another wake word during playback, it calls
`media_player.media_stop` before starting the next request.

**Volume** always adjusts the on-board speaker. When you select an external
player, the thermostat also sends that volume to `media_player.volume_set`
whenever the slider changes and before each reply.

## Optional sensors

Leave `base_light_sensor` and `base_thermometer` set to `none` for any
sensors you haven't fitted.

### Ambient light

Set `base_light_sensor` to `present` for the VEML7700. The display adjusts
its brightness to room lighting. A sudden change in light can wake the
dimmed display.

| Setting | Default | What it controls |
| --- | --- | --- |
| `screen_brightness` / `screen_dim_brightness` | `0.90` / `0.35` | Active brightness limit and idle brightness |
| `light_sensor_min_brightness` | `0.45` | Lowest active brightness with automatic adjustment |
| `light_sensor_low_lux` / `light_sensor_high_lux` | `2.0` / `300.0` | Ambient light range for brightness adjustment |
| `light_sensor_presence_delta_lux` | `35.0` | Minimum absolute change to wake the display |
| `light_sensor_presence_delta_ratio` | `0.35` | Minimum relative change to wake the display |
| `light_sensor_presence_ignore_after_screen_ms` | `3000` | Time to ignore light changes after a screen state change, in milliseconds |
| `base_light_sensor_internal` | `true` | Set to `false` to share light readings with Home Assistant |
| `base_light_sensor_id` / `base_light_sensor_name` | `base_ambient_light` / `Base Ambient Light` | ESPHome ID and entity name |

### Temperature and humidity

Set `base_thermometer` to `present` for the SHT45. Home Assistant receives
**Base Temperature** and **Base Humidity** as separate readings. To use the
local temperature on the dial, configure the climate entity in Home Assistant
to use **Base Temperature** as its room temperature source.

| Setting | Default | What it controls |
| --- | --- | --- |
| `base_thermometer_id` | `base_thermometer` | ESPHome ID for the SHT45 |
| `base_temperature_sensor_id` / `base_temperature_sensor_name` | `base_temperature` / `Base Temperature` | Temperature sensor ID and name |
| `base_humidity_sensor_id` / `base_humidity_sensor_name` | `base_humidity` / `Base Humidity` | Humidity sensor ID and name |

## Firmware layout

[`thermostat.yaml`](../thermostat.yaml) defines substitutions and imports
each module through its `module.yaml` entry point.

| Module | Contents |
| --- | --- |
| [Board](../modules/board/) | Platform, buses, display, touch, audio, and physical buttons |
| [Base](../modules/base/) | Optional PCB sensors |
| [Screen](../modules/screen/) | Timeout, brightness, and wake behavior |
| [Climate](../modules/climate/) | Home Assistant state, actions, and display updates |
| [Voice](../modules/voice/) | Wake words and Assist responses |
| [Controls](../modules/controls/) | Microphone and volume controls in Home Assistant |
| [UI](../modules/ui/) | Fonts, LVGL pages, widgets, and voice overlay |

The C++ lambda files live beside the YAML that includes them. Each starts
with `|-` because ESPHome parses `!include` targets as YAML. The remaining
lines form the lambda body.
