# Play Store release checklist

Written 2026-12-13. Play rules change often. Check each one in Play Console
before submitting.

## Blockers you must clear

1. **Application ID.** `com.example.noor` is rejected by Play. Pick the final ID
   before the first upload, because it can never change afterwards. Change
   `applicationId` in `android/app/build.gradle.kts`, register the new ID in
   Firebase, and download a new `google-services.json`.
2. **Upload key.** Release builds are signed with the debug key until
   `android/key.properties` exists. See below.
3. **Web account deletion page.** Play requires a web link where someone can ask
   for account deletion without installing the app. The in-app button
   (Settings, Delete account) covers only the in-app half. Host a page that
   names Nūr and gives a contact address.
4. **Privacy policy URL.** Host the draft below at a public URL.
5. **Real device test.** Alarms, full-screen adhan, Prayer Gate and boot
   rescheduling have not been run on a phone.

## Upload key

Create it once and back it up somewhere safe.

```sh
keytool -genkeypair -v -keystore ~/noor-upload.jks -keyalg RSA \
  -keysize 2048 -validity 10000 -alias upload
```

Then create `android/key.properties` (already ignored by git):

```properties
storeFile=/absolute/path/to/noor-upload.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

Add the SHA-1 and SHA-256 of both the upload key and Play's app signing key to
Firebase. Google sign-in and App Check fail without them.

Build the bundle with a JDK 17 or 21:

```sh
flutter build appbundle --release
```

## Store listing

**Name:** Nūr: Prayer Companion

**Short description (80 characters max):**
Prayer times, adhan, Hijri calendar, Jumu'ah reminders and Qibla. No ads.

**Full description:**

Nūr helps you keep your five daily prayers without guilt.

- Prayer times for your city, with your calculation method and Asr school
- Adhan alarm for the prayers you choose, with a Stop button and your own sound
- Islamic (Hijri) calendar with Ramadan, Eid, Ashura, Arafah and fasting days
- Jumu'ah time, reminder and Friday sunnah checklist
- Qibla compass and map
- A simple log of prayed, qaza and missed
- A qaza ledger that helps you make up prayers at your own pace
- Optional streaks, reminders and Prayer Gate
- Light and dark themes

No ads. No behaviour tracking. Your prayer history stays on your phone.

**Screenshots (phone, at least 2):** home, Islamic calendar, adhan screen, Qibla map, qaza ledger,
settings, home in dark mode.

**Graphics:** 512 x 512 icon, 1024 x 500 feature graphic.

## Privacy policy (draft)

Replace the bracketed parts before publishing.

> **Nūr privacy policy**
>
> Publisher: [your name]. Contact: [contact email].
>
> **What stays on your phone.** Your prayer log, qaza list and settings are
> stored only on this device. We keep no copy. Android's own device backup may
> include app data if you have it turned on.
>
> **Accounts.** If you create an account, Google Firebase Authentication stores
> your email address and, with Google sign-in, your name. Guest mode needs no
> account.
>
> **Services the app contacts.**
> - Aladhan (api.aladhan.com) receives your city and country to return prayer
>   times.
> - Your phone's geocoding service turns your city into a position, and your
>   position into a city name.
> - OpenStreetMap receives requests for map tiles of the area you view in the
>   Qibla map.
> - Firebase App Check uses Google Play Integrity to confirm the app is genuine.
>
> **Location** is used to find your city, the Qibla direction and prayer times
> when you are offline.
>
> **App usage access** is optional, used only by Prayer Gate, and never leaves
> your phone.
>
> **No ads, analytics or selling of data.**
>
> **Deleting your data.** Settings, Delete account removes your account and the
> data on your phone. Uninstalling also removes the data on your phone. To
> delete an account without the app, visit [deletion page URL].

Android backup is on unless the manifest says otherwise. To make "stays on this
device" strictly true, set `android:allowBackup="false"`, at the cost of losing
history when someone changes phones.

## Data safety form

| Data | Collected | Why | Notes |
| --- | --- | --- | --- |
| Email, name | Yes | Account | Firebase Authentication, deletable |
| Approximate and precise location | Check the form's definition | App function | City goes to Aladhan, position to the geocoder, viewed map area to OpenStreetMap |
| App activity, analytics | No | | |
| Data encrypted in transit | Yes | | All calls use HTTPS |

## Permission declarations

| Permission | Reason to give |
| --- | --- |
| `USE_EXACT_ALARM` | Prayer times are alarms set to the minute. Play limits this to alarm and calendar apps. If rejected, remove it and keep `SCHEDULE_EXACT_ALARM`. |
| `USE_FULL_SCREEN_INTENT` | The adhan alarm shows its Stop screen over the lock screen. |
| `FOREGROUND_SERVICE_SPECIAL_USE` | Prayer Gate watches for the open prayer window and shows its reminder. A screen recording is usually requested. |
| `PACKAGE_USAGE_STATS` | Prayer Gate knows which app is in front. Optional. |
| `SYSTEM_ALERT_WINDOW` | Prayer Gate shows its reminder over other apps. Optional. |
| `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` | Alarms must fire on time. Play rejects this for many apps, so be ready to remove it. |

## Before each release

- Raise `version` in `pubspec.yaml`. The number after `+` must go up.
- `flutter analyze` and `flutter test`.
- Upload to internal testing first and check Google sign-in there.
