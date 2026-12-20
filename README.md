# RAILX — Your Journey. Your Railway. Your RailX.

A native Android project built with Kotlin and Jetpack Compose. RailX uses a midnight-blue Liquid Glass design with Haze-backed background blur, a floating navigation bar, Room-backed saved trains, a railway provider abstraction, and a clearly labelled demonstration data source.

> **Important:** This is a source project / functional demo build, not a compiled APK. The current build environment had Java but no Android SDK or Gradle installation, and had no network access to download them. It has therefore not been compiled or device-tested in this environment.

## What is implemented

- Kotlin + Jetpack Compose application shell and Navigation Compose routes.
- Liquid Glass design system using the Haze Compose library. Android 12+ uses captured backdrop content; Android 10–11 falls back to translucent glass styling.
- Responsive dashboard, floating bottom navigation, light/dark appearance, and the available English/Hindi label switches.
- Search by train name/number, train-between-stations form, date picker, train detail screen, route timeline, sample timetable, and running-status screen.
- Clear source labels (`DEMO MODE · NOT LIVE` or `CONNECTED PROVIDER`). Demo route/station names are intentionally fictional.
- PNR 10-digit validation. Demo Mode does not send a PNR and does not invent a booking status. With a provider configured, the app can call the backend PNR contract.
- Room database for locally saved favourite trains.
- Share journey action and a Calendar reminder draft action.
- Retrofit interface and provider adapter for train search, trains between stations, running status, schedule and PNR enquiry.
- App icon, splash-screen setup, basic privacy/about information, and a small local unit-test suite.

## Not live / not yet implemented

These functions must not be represented as operational until a provider and the required product work are completed:

- Genuine current running status, confirmed GPS coordinates, live station boards, actual platform numbers, coach positions, seat inventory, fares, cancellations, diversions and rescheduling.
- A real map SDK with station geometry and a provider-supplied train coordinate stream. The current route diagram is explicitly schematic and is not a map.
- Automatic journey-delay / platform-change push notifications. The Profile switch stores a local preference; the Calendar action opens a reminder draft in the user's calendar app.
- Full Hindi localisation. The switch changes the currently translated labels only.
- User sign-in, cloud sync, ticket booking and payment.

Buttons for API-dependent enquiries show an explanation rather than presenting made-up railway information.

## Project structure

```text
RailX/
├── app/
│   ├── src/main/java/com/railx/app/
│   │   ├── data/                 # data source abstraction and repository
│   │   │   ├── local/            # Room entity, DAO, database
│   │   │   └── remote/           # Retrofit API contract and DTOs
│   │   ├── domain/               # UI-independent railway models + demo data
│   │   ├── ui/
│   │   │   ├── components/       # Liquid Glass / background components
│   │   │   ├── navigation/       # Navigation Compose host + floating tabs
│   │   │   ├── screens/          # Home, Live, Search, PNR, Profile, Train details
│   │   │   └── theme/            # light/dark colour schemes
│   │   └── MainActivity.kt
│   └── src/test/                 # local demo data tests
├── build.gradle.kts
├── settings.gradle.kts
└── gradle/wrapper/gradle-wrapper.properties
```

## Build in Android Studio

Requirements:

- Android Studio version supporting Android Gradle Plugin 8.13.2.
- JDK 17.
- Android SDK Platform 36 and Android SDK Build-Tools 36.0.0.
- Gradle 8.13.

1. Open the `RailX` folder in Android Studio.
2. Let Android Studio configure the Android SDK and download the declared dependencies.
3. The Gradle wrapper properties target Gradle 8.13. This source bundle does not contain `gradle-wrapper.jar` because Gradle was not installed in the build environment. If the IDE asks for it, install Gradle 8.13 and run `gradle wrapper --gradle-version 8.13` once from this project root.
4. Select the `app` run configuration and run on an Android 10+ emulator or device.
5. Build a debug APK with `gradle :app:assembleDebug` (or `./gradlew :app:assembleDebug` after generating the wrapper). The APK will be written to `app/build/outputs/apk/debug/`.
6. For a signed release, use **Build → Generate Signed Bundle / APK** in Android Studio.

## Railway data integration

### Current default

No railway provider is configured. `RAILWAY_API_BASE_URL` is empty by default, so the app selects `DemoRailwayDataSource`. All sample details are fictional, and demo PNR checks never leave the phone.

### Provider access

CRIS describes NTES as the National Train Enquiry System for current train-running information, train schedules, cancellations/diversions and expected arrivals/departures. IRCTC publishes a Train Information Enquiry Scheme for approved third-party providers. A production app must obtain the relevant approval / contract and follow the provider's conditions; RailX does not scrape NTES or circumvent access restrictions.

Official references:

- CRIS NTES: https://cris.org.in/loadpage?page=proNTES
- IRCTC Train Information Enquiry Scheme: https://contents.irctc.co.in/en/TIES_Policy.pdf
- Official NTES portal: https://enquiry.indianrail.gov.in/ntes/

### Configure the RailX backend adapter

The Android client expects an HTTPS backend implementing this JSON contract. Implement the adapter on a server you control, and have that server call the authorised railway provider. Do not embed a provider secret/API key inside the APK.

Set the backend base URL in the project's ignored `local.properties` file:

```properties
sdk.dir=/absolute/path/to/Android/Sdk
RAILWAY_API_BASE_URL=https://your-domain.example/
```

The Retrofit contract currently expects:

| Method | Endpoint | Expected response |
|---|---|---|
| GET | `v1/trains?q={query}` | Array of `TrainDto` |
| GET | `v1/trains/between?from={from}&to={to}&date={yyyy-MM-dd}` | Array of `TrainDto` |
| GET | `v1/trains/{number}/status` | `TrainStatusDto` |
| GET | `v1/trains/{number}/schedule` | Array of `TrainStopDto` |
| GET | `v1/pnr/{pnr}` | `PnrDto` |

Field definitions are in `app/src/main/java/com/railx/app/data/remote/RailwayApi.kt`. The backend must validate requests, authenticate to its upstream provider, enforce rate limits, and return explicit source/update/estimated-position metadata. Never transform an estimated location into a GPS claim. Never manufacture a PNR, inventory, platform or timetable response.

## Design notes

Haze provides backdrop-style visual effects rather than simply blurring the glass card's own text. It captures the source content behind the surfaces on supported Android releases and provides a translucent fallback on older Android versions. Blur is intentionally moderate and limited to a small number of large surfaces to help maintain performance on mid-range phones.

## Test

Run the local unit tests with:

```bash
gradle :app:testDebugUnitTest
```

The tests validate the synthetic sample data and ensure the sample train/status carry explicit demo markers. They do not validate a live railway provider or certify production readiness.


## Development continuation — reliability pass

The follow-up pass adds bounded network timeouts to the Retrofit client (12s connect/write, 20s read, 30s overall), fixes the PNR screen's missing Compose `size` import, and tightens Demo Mode station-pair matching. The demo route is now returned only for its own fictional origin/destination pair; unrelated station codes return no result instead of being shown a misleading sample train. A unit test covers this behaviour.

The project still needs a real Gradle wrapper JAR generated in an Android Studio / Gradle-equipped environment, then a full compile, emulator run, and provider integration test.

## Build an APK from your phone using Codemagic

This repository includes `codemagic.yaml` for a cloud debug build.

1. Extract the ZIP on your phone, then upload the **contents of the `RailX` folder** to a new GitHub repository (the `codemagic.yaml` file must be at the repository root).
2. Open https://codemagic.io/ in your browser and sign in with GitHub.
3. Add the `RailX` repository as an application.
4. Choose the workflow `railx-android-debug` (or let Codemagic detect `codemagic.yaml`).
5. Start the build. The workflow creates the official Gradle 8.13 wrapper, runs unit tests, and builds the debug APK.
6. When the build finishes, open its Artifacts section and download the APK under `app/build/outputs/apk/debug/`.
7. Download the APK to your Android phone and install it. Android may ask you to allow installs from your browser or file manager.

Notes:
- This workflow builds a **debug/demo APK**, not a signed Play Store release.
- The project needs Android SDK platform 36 and a Java 17 environment. If the Codemagic image does not have the required Android SDK platform installed, add an SDK installation step in the workflow or select an Android-ready Codemagic build image.
- Railway live data is not enabled by this workflow. Add an authorised provider endpoint and credentials through secure environment variables before expecting live train or PNR results.
- The repository's `gradlew` is a bootstrap script; the workflow generates the official Gradle wrapper JAR before invoking it.
