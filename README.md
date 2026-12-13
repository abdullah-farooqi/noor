# Nūr (نور)

A gentle prayer companion: prayer times, adhan, an Islamic (Hijri) calendar,
Jumu'ah, Qibla, and a calm way to make up missed prayers. Built with Flutter,
Android first.

[![CI](https://github.com/abdullah-farooqi/noor/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/abdullah-farooqi/noor/actions/workflows/ci.yml)
![Flutter 3.32](https://img.shields.io/badge/Flutter-3.32-02569B?logo=flutter&logoColor=white)
![Android 6+](https://img.shields.io/badge/Android-6%2B-3DDC84?logo=android&logoColor=white)

<p>
  <img src="docs/screenshots/home.png" width="16%" alt="Home screen with the next prayer countdown" />
  <img src="docs/screenshots/home-dark.png" width="16%" alt="Home screen in dark mode" />
  <img src="docs/screenshots/calendar.png" width="16%" alt="Hijri month calendar with fasting days marked" />
  <img src="docs/screenshots/adhan.png" width="16%" alt="Adhan screen with a Stop button" />
  <img src="docs/screenshots/qibla.png" width="16%" alt="Qibla compass" />
  <img src="docs/screenshots/qaza.png" width="16%" alt="Qaza ledger" />
</p>

<sub>Screens are rendered from the app's widgets with sample data.</sub>

## Features

- **Prayer times** for your city, with a choice of calculation method and Asr
  school. Computed on the device when the network is unavailable.
- **Adhan alarm** for the prayers you choose, with Stop and snooze. It uses your
  alarm sound or a recording you pick.
- **Islamic calendar**: Umm al-Qura Hijri months with Gregorian dates, computed
  on the device, with a sighting adjustment of up to two days. It lists Ramadan,
  both Eids, Arafah, Ashura, the Tashriq days, White Days, recommended and
  forbidden fasting days, and upcoming events. Observances that only some Muslims
  keep are labelled.
- **Jumu'ah**: Friday's Dhuhr is named Jumu'ah, with your mosque's time, a
  reminder an hour before, a Friday sunnah checklist and an optional Surah
  al-Kahf reminder. Can be turned off.
- **Prayer log** of prayed, qaza and missed, with a weekly summary and optional
  streaks.
- **Qaza ledger** that hands you a few make-up prayers a day, in a list or a
  calendar.
- **Qibla** as a compass or a map.
- **Prayer Gate** (optional, Android): a reminder during an open prayer window,
  including over apps you choose.
- **Qamar**, an animated moon that encourages without guilt.
- Light and dark themes. Email, Google or guest sign-in.

## Privacy

Prayer history and settings are stored on the device. There is no cloud sync and
no analytics. Signing in with a different account on the same phone deletes the
previous history. The app contacts these services:

| Service | What it receives |
| --- | --- |
| [Aladhan](https://aladhan.com/prayer-times-api) | City and country, for prayer times |
| Firebase Authentication and App Check | Account email, device attestation |
| [OpenStreetMap](https://www.openstreetmap.org/copyright) | Requests for the map tiles you view |
| The phone's geocoder | City or position, to convert between them |

## Project status

| Area | State |
| --- | --- |
| Android | Builds and passes tests. Not yet verified on a physical device. |
| iOS | Background tasks are wired but the app has not been built for iOS. |
| Play Store | Not published. See the [release checklist](docs/play-store.md). |

## Getting started

You need [Flutter 3.32](https://docs.flutter.dev/get-started/install), JDK 17 or
21, and the Android SDK.

```sh
git clone https://github.com/abdullah-farooqi/noor.git
cd noor
flutter pub get
```

Firebase configuration is not stored in the repository. To use your own project:

```sh
flutterfire configure
```

Sign-in also needs your web client ID in
`lib/core/constants/google_auth_config.dart` and your signing fingerprints in the
Firebase console.

To run the checks or build without a Firebase project, use the placeholders
(sign-in will not work with them):

```sh
cp tool/firebase_options.example.dart lib/firebase_options.dart
cp tool/google-services.example.json android/app/google-services.json
```

Then run it:

```sh
flutter run
```

## Checks

```sh
dart format lib test
flutter analyze
flutter test
```

CI runs the same three, then builds the Android debug APK. On Linux the database
tests load the system SQLite library (`libsqlite3.so.0`).

After changing database tables or injectable classes:

```sh
dart run build_runner build --delete-conflicting-outputs
```

## Architecture

Feature folders, each split into `data`, `domain` and `presentation` where it
needs them.

```text
lib/
  core/        theme, database (Drift), routing, dependency injection, widgets
  features/
    auth/  onboarding/  dashboard/  qaza/  qibla/
    notifications/  prayer_gate/  settings/  background/
android/app/src/main/kotlin/   Prayer Gate service and alarms
test/          unit, bloc, widget and database upgrade tests
```

Built with flutter_bloc, Drift (SQLite), go_router, get_it with injectable,
flutter_local_notifications and workmanager.

## Contributing

Read [CONTRIBUTING.md](CONTRIBUTING.md) for the branch, commit and pull request
workflow. Report security problems as described in [SECURITY.md](SECURITY.md).

## License

No license has been chosen yet, so all rights are reserved. The bundled Rubik,
Inter and Amiri fonts are under the
[SIL Open Font License](assets/fonts/OFL.txt).
