# Validation report — 1.0.0-rc12

## Passed in this workspace
- RC6 ZIP extracted and project tree inspected before RC10 feature work.
- `bash -n` passes for every script in `scripts/`.
- `AndroidManifest.xml` parses as valid XML.
- `scripts/validate-project.sh` passes, including required-file and version checks.
- TDLib import fixture smoke test passes: Java binding layout, arm64 JNI placement, companion `.so` copy, SHA-256 verification, provenance recording and stale-ABI cleanup. It does not prove a native library can load.
- Media feature contract script passes: voice recorder OGG/Opus declarations, TDLib voice/sticker send paths, interface method, manifest permission and JVM test source presence.
- `TelegramMediaValidator.kt` compiles independently with the installed Kotlin compiler; a small runtime harness passed valid voice-note/sticker checks and rejected a duration above five minutes.
- ZIP packaging integrity is checked after the RC10 archive is created.
- All 13 pure JVM test methods across profile, chat-list projection, media storage cleanup and media payload validation were compiled and executed locally with a lightweight JUnit-compatible shim. This is a useful logic check, but it is not the real Gradle/JUnit runner.

## Not performed / still unverified
- The local lightweight shim does not replace running the real Gradle/JUnit task. The actual `:app:testDebugUnitTest` task was not run because Gradle is unavailable.
- Full Android Gradle compile: not run; this workspace has Java/Kotlin compiler but no Gradle executable, Gradle Wrapper, Android SDK or Android NDK.
- Official TDLib native build: not performed; it requires Android SDK/NDK, CMake and native compiler dependencies.
- APK creation, installation, TDLib native loading, Telegram login, server operations and physical-device tests: not performed.
- Microphone recording, device Opus encoder availability, playback on actual received Telegram files and sticker uploads are not verified on hardware.
- GitHub Actions workflows have been updated but have not been run from the user's repository.

## Important interpretation
- The source/Compose workflow compiles the debug variant without TDLib but no longer uploads that APK. Telegram account operations require the with-TDLib candidate.
- The with-TDLib workflow aims to build a Telegram-capable debug candidate after the official Java/JNI runtime is created and imported. A successful workflow still does not replace physical-device testing.
- The with-TDLib candidate is configured as a debug-signed APK; no production signing configuration is provided. The source-only workflow does not publish an APK artifact.


## RC10 implementation checks
- Version metadata is versionName `1.0.0-rc10`, versionCode `21`.
- The profile model is a pure Kotlin data class; its display-name tests are included in the Gradle unit-test source set.
- TDLib adapter source includes `GetMe`, `ToggleChatIsPinned`, and `SetChatNotificationSettings` request paths. The current public TDLib documentation was checked for the field names and request parameters.
- Chat-list UI callbacks are wired to these adapter functions; forwarding UI chooses from loaded chats instead of accepting arbitrary numeric IDs.
- The RC10 contract script checks the interface/adapter/UI wiring, including `InputMessageReplyToMessage` reply flow, and passed. Source-level contract checks do not prove successful requests against a live TDLib runtime.
- Full Android Gradle compile, JUnit task execution, live Telegram requests and device UI tests have not been performed in this workspace.

## RC6 implementation checks
- Media storage cleaner is a pure Kotlin component; its source and three test methods compile, and all three assertions passed in the local harness.
- Android storage wrapper and Compose UI are source-reviewed, but not compiled against Android/Compose dependencies in this environment.
- Inline `VideoView` playback requires an Android build and device validation; it has not been run on a phone here.
- The app does not include a built APK in this source archive.

## RC10 validation addendum
- `scripts/validate-project.sh` passed, including TDLib import fixture checks, media/chat source contracts, and the new filter/sort contract.
- Added three JVM test source cases for unread/muted/pinned filtering and name sort; Gradle/JUnit execution was not available in this environment.
- Full Android build and device validation remain pending.

## RC10 multi-select implementation checks
- Added message selection state scoped to the open chat.
- Long-press selects a message; taps toggle selection while selection mode is active.
- Selection toolbar displays count, bulk-copies selected text, and clears selection.
- Static contract checks and source scripts are run in the current environment; no Gradle wrapper/system Gradle is available, so Android compilation and device testing are not claimed.


## RC11 build-toolchain checks
- Added a pinned Gradle 8.9 bootstrap launcher and matching Windows PowerShell helper. The Gradle distribution SHA-256 is sourced from the official Gradle release checksum list.
- Added static checks for the launcher configuration and both target Android ABIs.
- Added the missing `ninja-build` OS package to the GitHub native build workflow.
- TDLib output is generated from official source and verified after import; no native `.so` binaries were produced in this workspace because the environment lacks network access and Android SDK/NDK/CMake.
- The source archive contains bootstrap launchers; the GitHub workflows generate the standard upstream Gradle Wrapper JAR/scripts from the verified Gradle distribution before building.
- The GitHub Actions workflows have not been executed from the user's repository. Therefore no APK or live TDLib runtime is claimed.


## RC12 pipeline checks
- `scripts/verify-tdlib-runtime.sh` now checks that generated native libraries are ELF64 little-endian and that the `e_machine` field matches arm64-v8a (AArch64) or x86_64; checksum manifest and provenance remain required.
- Import fixtures now contain minimal ELF header fixtures to exercise architecture parsing. They are test fixtures only and cannot be loaded by Android.
- Added `scripts/build-telegram-apk.sh` to coordinate the official TDLib source build, runtime verification, Gradle/JUnit tests, APK assembly, final APK ZIP/ELF verification, and checksum/provenance output.
- Updated GitHub Actions so only the with-TDLib workflow publishes the Telegram-capable APK artifact. The source-only workflow is compile/test-only and does not upload an APK.
- Static validation and ZIP integrity are tested locally. DNS is unavailable in this container and Android SDK/NDK are absent, so the real Gradle build, official TDLib build, APK assembly and device tests remain unexecuted.
