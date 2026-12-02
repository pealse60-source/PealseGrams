# PealseGram

Android Telegram-client project based on Kotlin, Jetpack Compose, MVVM and the official TDLib runtime.

## Current milestone
**1.0.0-rc12 — one-command Telegram APK pipeline and native package verification.** Includes the earlier chat/archive/contact flows, media transfer foundations, voice-note recording/playback, WEBP/PNG sticker file sending, inline playback for downloaded video media, safe cleanup for app-owned temporary files, account-profile display, per-chat pin/mute controls, chat details, message-text copying, text replies with a cancellable composer preview and a searchable chat selector for forwarding. The composer enforces Telegram’s 4,096-character message limit and shows a counter near the limit. In real chats, long-press a message to enter selection mode, tap to add/remove messages, then copy selected text together or clear the selection. The app deliberately leaves TDLib-managed data untouched.

> This is a source-code release candidate, not a verified production release. No APK or prebuilt TDLib binaries are included in this source archive. The one-click GitHub Actions workflow builds official TDLib Java/JNI libraries from source, verifies that the packaged APK contains the correct 64-bit ELF libraries, runs tests and assembles a debug candidate. The workflow still must complete successfully in your GitHub repository; local Android compilation and device tests have not been performed here.

## Build options
- Open the project root in Android Studio (AGP 8.7.3, Kotlin 2.0.21, JDK 17; Android SDK 35). A plain `:app:assembleDebug` builds the UI shell only when the TDLib runtime is absent; it is not the Telegram-capable APK. For the complete candidate build, use `bash scripts/build-telegram-apk.sh` after installing the Android SDK/NDK and native build prerequisites, or run the one-click GitHub Actions workflow.
- The **PealseGram source and Compose validation (no TDLib runtime)** workflow is a compile/test check only; it deliberately does not publish an APK without TDLib.
- The **PealseGram build Telegram APK (official TDLib)** workflow runs as one build: official TDLib Java/JNI generation, runtime ELF/checksum verification, JVM tests, Android APK assembly and APK package verification.
- See `docs/BUILD_FROM_GITHUB.md` for exact GitHub Actions steps and local build command. The TDLib candidate workflow builds matching official Java/JNI artifacts for `arm64-v8a` and `x86_64`; the libraries are generated in CI, not committed as opaque binaries.
- See `docs/MEDIA_FEATURES.md`, `docs/MEDIA_STORAGE.md` and `docs/CHAT_FEATURES.md` for feature behavior and known limits.

## Start here
- `PROJECT_STATUS.md` — current state and remaining roadmap.
- `TDLIB_SETUP.md` — official TDLib runtime build/import requirements.
- `VALIDATION_REPORT.md` — checks actually performed and limitations.
