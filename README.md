<p align="center"><img src="docs/logo.png" width="128" alt="Kün app icon: the runic letter 𐰚 inside a sun"></p>

<h1 align="center">Kün 𐰚𐰇𐰤</h1>

[Türkçe](README.tr.md)

A tiny macOS menu bar app that sets the brightness of every connected display. Nothing else.

*Kün* is Old Turkic for "sun, day".

<img src="docs/menu.png" width="280" alt="Kün menu with a brightness slider for a connected monitor">

- One slider per display, listed left to right as arranged on your desktop.
- Changes the monitor's real brightness setting (DDC/CI), not a dark overlay.
- The brightness keys on your keyboard work too. They change the external monitor your pointer is on, in 16 steps.
- Reads the current value each time you open the menu.
- No network access, no dependencies.
- In Turkish if your Mac's first language is Turkish, otherwise in English.

## Requirements

- A Mac with Apple Silicon
- macOS 14 or later

## Install

1. Download the zip from [Releases](../../releases/latest) and unzip it.
2. Move `Kün.app` to your Applications folder and open it.
3. macOS blocks the first launch, because the app is not notarized by Apple. Open **System Settings → Privacy & Security**, scroll down to **Security** and click **Open Anyway**. The button is available for about an hour after the blocked launch. See [Apple's instructions](https://support.apple.com/en-us/102445).

To start Kün at login, add it in **System Settings → General → Login Items**.

## Brightness keys

macOS does not let an app see the brightness keys without your permission. The menu works without it.

1. Click 𐰚𐰇𐰤 in the menu bar and choose **Settings…**.
2. Click **Allow…** and turn on Kün in **Input Monitoring**.
3. If the keys still do nothing, quit Kün and open it again.

Input Monitoring technically allows an app to see every key you press. Kün asks macOS only for media key events, reacts only to the two brightness keys and stores nothing. The code is in [BrightnessKeys.swift](Sources/BrightnessKeys.swift).

Since version 1.4 every release is signed with the same certificate, so macOS should keep this permission when you update. If you update from 1.3, or build Kün yourself, you have to give it again. If Kün is already in the list but the keys do not work, remove it with **−** and add it again.

In the same window you can choose what appears when you press a key: a thin bar in the corner (default), a classic square at the bottom, or only a number in the menu bar.

If your MacBook's lid is open, macOS may change the built-in display at the same time. This is not tested yet.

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

Tested so far on one setup: MacBook Pro (M4 Pro), macOS 26.7, ViewSonic VX3276 over HDMI, Logitech MX Keys. Reports for other setups are welcome in Issues.

## How it works

External monitors are controlled with DDC/CI commands through `IOAVService` in IOKit. Built-in and Apple displays use the `DisplayServices` framework. Apple documents neither, so a macOS update can break the app.

If you need more features, try [MonitorControl](https://github.com/MonitorControl/MonitorControl) or [BetterDisplay](https://github.com/waydabber/BetterDisplay).

## License

[MIT](LICENSE)
