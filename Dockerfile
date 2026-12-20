# syntax=docker/dockerfile:1
# Toolchain for checking and building Nūr. The app itself runs on a phone.
#
#   docker build --target check .                  format, analyze, test
#   docker build --target apk -o build/docker .    debug APK in build/docker/
#   add --build-arg MODE=release for the smaller, faster one to hand out
#
# The source is copied in, not mounted, so the host checkout is never written to.
# Keep the Flutter version the same as in .github/workflows/ci.yml.
FROM ghcr.io/cirruslabs/flutter:3.32.2@sha256:88415f5f8ce8087ccf6733b1952281b2f9e373b3c21d7498cfed719cfb9b7b81 AS source
# The image stops at Android 35; android/app/build.gradle.kts needs these.
RUN sdkmanager "platforms;android-36" "ndk;27.0.12077973"
WORKDIR /app
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get
COPY . .
# Without your own Firebase files the placeholders are used and sign-in fails.
RUN [ -f lib/firebase_options.dart ] \
      || cp tool/firebase_options.example.dart lib/firebase_options.dart; \
    [ -f android/app/google-services.json ] \
      || cp tool/google-services.example.json android/app/google-services.json

FROM source AS check
RUN dart format --output=none --set-exit-if-changed lib test \
    && flutter analyze \
    && flutter test

FROM source AS build
ARG MODE=debug
# Cached so one debug key is reused and a new APK installs over the last one.
RUN --mount=type=cache,target=/root/.gradle \
    --mount=type=cache,target=/root/.android \
    flutter build apk --$MODE

FROM scratch AS apk
COPY --from=build /app/build/app/outputs/flutter-apk/app-*.apk /
