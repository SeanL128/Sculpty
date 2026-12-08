<div align="center">

<img src="docs/banner.svg" alt="Sculpty" width="440" />

**An iOS fitness tracker that logs workouts, food, water and body measurements in one app, with a one-time unlock instead of a subscription.**

![version](https://img.shields.io/badge/version-2.0.0-blue?style=flat-square) ![license](https://img.shields.io/badge/license-MIT-blue?style=flat-square)

[Learn more →](https://seanlindsay.dev/sculpty) · [Install](#quick-start) · [Roadmap](#roadmap)

</div>

## Why

I made Sculpty because I was tired of existing fitness apps, since almost all of them have annoying paywalls and subscriptions, and the ones that don't are severely lacking in functionality. It started as a project that only I would use, then slowly grew into something that I could polish up and release for others to benefit from, and it is now live on the [App Store](https://apps.apple.com/us/app/sculpty-fitness-tracker/id6746368050).

## Features

- **Workout templates and live logging**: build workouts from a shared exercise library, then log each set as you go, with the active workout shown as a Live Activity.
- **Food logging with search and barcode scanning**: look up foods through FatSecret or scan a barcode with the camera, while the API credentials stay on a Cloudflare Worker proxy (`fatsecret-worker.js`) and never ship in the app.
- **Water and body measurements**: log daily water and measurements like weight on the same home dashboard as your workouts and calories.
- **Stats**: charts of your progress for workouts, calories, water and measurements.
- **Widgets**: Home Screen widgets for calories and water, fed from the app through a shared App Group.
- **iCloud backups and settings sync**: backups saved as `.sculptydata` files in iCloud Drive, settings synced across devices, and export or import of all your data.

## Quick start

```sh
git clone https://github.com/SeanL128/Sculpty.git
open Sculpty/Sculpty.xcodeproj
```

Then pick your team under Signing & Capabilities and run the `Sculpty` scheme. Requires macOS with Xcode 16 or later, an iOS 17.0+ device or simulator, and an Apple developer team that can register the App Group and iCloud container.

## Roadmap

- [x] v1.0 released on the App Store (August 2025)
- [x] Food search and barcode scanning through a FatSecret proxy
- [x] Home Screen widgets and a workout Live Activity
- [x] iCloud backups and settings sync
- [x] v2.0 with water tracking and unstructured workouts (July 2026)

## License

[MIT](LICENSE)

---

<div align="center">

Built by Sean Lindsay · [seanlindsay.dev](https://seanlindsay.dev)

</div>
