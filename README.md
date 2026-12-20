<p align="center"><img src="docs/logo.png" width="128" alt="Kün app icon: the runic letter 𐰚 inside a sun"></p>

<h1 align="center">Kün 𐰚𐰇𐰤</h1>

[Türkçe](README.tr.md)

A tiny macOS menu bar app that sets the brightness of every connected display. Nothing else.

*Kün* is Old Turkic for "sun, day".

<img src="docs/menu.png" width="280" alt="Kün menu with a brightness slider for a connected monitor">

- One slider per display, listed left to right as arranged on your desktop.
- Changes the monitor's real brightness setting (DDC/CI), not a dark overlay.
- Reads the current value each time you open the menu.
- No settings, no network access, no dependencies. The menu is in Turkish.

## Requirements

- A Mac with Apple Silicon
- macOS 14 or later

## Install

1. Download the zip from [Releases](../../releases/latest) and unzip it.
2. Move `Kün.app` to your Applications folder and open it.
3. macOS blocks the first launch, because the app is not notarized by Apple. Open **System Settings → Privacy & Security**, scroll down to **Security** and click **Open Anyway**. The button is available for about an hour after the blocked launch. See [Apple's instructions](https://support.apple.com/en-us/102445).

To start Kün at login, add it in **System Settings → General → Login Items**.

## Build from source

You need Apple's Command Line Tools (`xcode-select --install`).

```sh
git clone https://github.com/devmisterio/kun.git
cd kun
./build.sh
open build/Kün.app
```

`./build.sh zip` also creates the release zip.

## Will it work with my display?

| Display | Works? |
| --- | --- |
| External monitor with DDC/CI over HDMI, USB-C or DisplayPort | Yes. Some monitors have DDC/CI turned off in their own menu. |
| MacBook's built-in display | Should work, not tested yet |
| Monitor on a DisplayLink dock or adapter | No |
| TV | Usually not |
| Built-in HDMI port of M1 and entry-level M2 Macs | Probably not. Use USB-C. |

A display that cannot be controlled is still listed, with a short message instead of a slider.

Tested so far on one setup: MacBook Pro (M4 Pro), macOS 26.7, ViewSonic VX3276 over HDMI. Reports for other setups are welcome in Issues.

## How it works

External monitors are controlled with DDC/CI commands through `IOAVService` in IOKit. Built-in and Apple displays use the `DisplayServices` framework. Apple documents neither, so a macOS update can break the app.

If you need more features, try [MonitorControl](https://github.com/MonitorControl/MonitorControl) or [BetterDisplay](https://github.com/waydabber/BetterDisplay).

## License

[MIT](LICENSE)
