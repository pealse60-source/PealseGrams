# PealseGram — project status / handoff

Last code milestone: **1.0.0-rc12 — single-command Telegram APK build pipeline and ELF verification**.

## Product decisions
- Current app versionName `1.0.0-rc12`, versionCode `24`.
- Kotlin + Jetpack Compose + Material 3.
- Visual baseline: supplied Telegram Android screenshot; avoid an unrelated redesign.
- One TDLib client owned by `PealseGramApplication`; UI observes the `TelegramClient` domain interface.
- TDLib account/session data and secrets stay app-private.
- Demo chats are preview-only and are not represented as a live Telegram connection.

## RC4 functional media changes
- Microphone permission is requested only when the user taps the microphone control.
- Android 10+ recording uses `MediaRecorder` OGG/Opus, mono, 16 kHz, with a five-minute cap and cancel/send controls.
- Voice-note files are sent via TDLib `InputMessageVoiceNote`.
- Downloaded voice notes/audio files have local playback controls.
- WEBP/PNG sticker files can be sent with TDLib `InputMessageSticker`; downloaded sticker files show an image preview.
- Voice notes can use the existing audio auto-download preference.

## RC5 quality / automation changes
- Added `TelegramMediaValidator`, a pure Kotlin validator shared by the adapter and local JVM tests.
- Added five JVM tests for voice-note and sticker file validation.
- The Actions build workflows run `:app:testDebugUnitTest` before their compile/package stage.
- `scripts/validate-project.sh` now checks media source/test files and RC7 version metadata.

## RC7 account and chat-management changes
- Added `TelegramUserProfile` and a StateFlow populated by TDLib `GetMe`.
- Profile tab displays account ID, display name, available username and phone, Premium/verified flags and bot status. It does not expose API credentials or encryption keys.
- Chat row menu can pin/unpin in the active main/archive list using `ToggleChatIsPinned`.
- Chat row menu can mute/unmute notifications using `SetChatNotificationSettings`; mute override is one year and can be lifted early.
- Forwarding uses a searchable destination picker from the loaded main chat list instead of a manually entered numeric chat ID.
- Conversation header opens a chat-information dialog with pin/mute actions; message context menu can copy text.
- New-message FAB opens Contacts; fake unread badge removed; header avatar opens Profile.
- Updated the chat cache to refresh both main and archived lists after chat position/pin/archive changes. This closes a prior stale/empty archived-list gap.
- Added profile and archive/main-list projection tests plus a chat-feature contract script.

## RC6 media storage and playback changes
- Downloaded video, video-note and animation files now expose an inline Android VideoView with native playback controls.
- Media settings show the size/count of PealseGram-managed outgoing attachments and temporary voice recordings.
- Cleanup removes only outgoing attachment files named with the app's UUID prefix after 7 days and temporary `voice-*.ogg` cache recordings after 24 hours.
- TDLib's private database/download directory is deliberately excluded from app cleanup. The Media settings screen warns users not to clean while media is waiting for upload/retry.
- Added JVM tests covering managed-file accounting, expiry thresholds and preservation of unrelated/recent files.

## Existing feature foundations
- Chat list, contacts search, private-chat opening, archive navigation and message actions (0.7–0.8).
- Media picker, sending photo/video/audio/document, file download progress, photo preview and auto-download preferences (0.9).
- Appearance preferences and CI preparation (1.0.0-rc1/rc2).
- TDLib integration is reflection-based and requires matching official Java bindings + JNI libraries.

## Validation / release gate
- Local shell syntax, Android manifest parsing, TDLib import fixture tests, media and chat-feature contract checks, and archive integrity are checked in this workspace.
- All 13 pure JVM test methods across model, media storage and media validation test sources were executed locally using a lightweight JUnit-compatible shim; run the real Gradle/JUnit task in GitHub Actions before release.
- The pure `TelegramMediaValidator` and `MediaStorageCleaner` have JVM unit tests in source. The storage-cleaner source and its three test methods were also compiled/executed in a local harness with a lightweight JUnit API shim; the actual Gradle/JUnit task has not been run because Gradle and the Android SDK are unavailable here. GitHub Actions now runs them.
- Full Android Gradle compile has not been run in this environment. Java is present; outbound downloads, Android SDK/NDK and a preinstalled Gradle are not available. The project includes a checksum-pinned Gradle bootstrap launcher and CI-native TDLib source build.
- Official TDLib native build, Telegram login, upload/download, actual Opus recording/playback and physical-device validation have not been performed.
- GitHub Actions workflows have not been executed from the user's repository.
- Do not call this a production 1.0.0 release until CI build, TDLib runtime integration, login/session restoration, messaging/media tests and install test pass.

## Next major work
1. Run the UI/debug workflow from GitHub and resolve any real Kotlin/Gradle compile errors.
2. Run the with-TDLib workflow using a fixed official TDLib commit and resolve any native build issues.
3. Install on an Android phone and validate microphone permission, voice recording, audio playback, sticker upload, authorization, session restore, offline/reconnect and process restart.
4. Add sticker-pack browser/search, voice waveform rendering, chat folders/topics and reactions; validate RC6 inline video playback and RC7 chat actions on multiple Android devices.
5. Add protected signing and produce a release APK/AAB only after device validation.


## RC10 scope
- Added UI-level filters for unread, muted, and pinned chats, plus name/recent sort selection.
- Filters are local projections over the loaded chat cache; they do not change Telegram server state.
- Android/Gradle build and on-device behavior still require verification.


## RC12 APK-pipeline scope
- Added `gradlew` and `gradlew.bat` bootstrap launchers. They download the pinned Gradle 8.9 binary distribution and verify its official SHA-256. The workflow still generates the standard upstream Wrapper JAR and scripts from the checksum-verified Gradle distribution in CI; the archive itself contains the bootstrap launcher because this workspace cannot download the Gradle distribution.
- Added a Windows PowerShell bootstrap helper and a static checksum/configuration validator. Added a single-command build script that builds TDLib, verifies Java/JNI checksums and ELF architecture, runs unit tests, assembles the debug APK and checks the final APK ZIP contents.
- Separated source/Compose validation (which does not publish an APK without TDLib) from the one-click Telegram-capable APK workflow. The latter generates the standard Gradle Wrapper, builds the official TDLib runtime, tests, assembles, verifies and uploads the APK artifact.
- Added `ninja-build` to native CI prerequisites because the official TDLib Android build invokes CMake with the Ninja generator.
- Restricted packaged native ABIs to `arm64-v8a` and `x86_64`; runtime verification checks ELF64 endianness and the architecture-specific machine field for each `libtdjni.so`, and the final APK verifier checks that both libraries are packaged.
- Added a fail-closed adapter for the current upstream `build-openssl.sh` and `build-tdlib.sh` scripts: it constrains native ABI loops, sets TDLib min API 26, and tests for upstream script drift. Existing native/Java outputs are cleaned before a fresh TDLib revision is built.
- TDLib Java bindings and native `.so` files are still generated during the with-TDLib workflow from one official TDLib checkout; they are not fabricated or embedded as placeholders.


## RC12 validation status
- Static validator, shell syntax checks, TDLib import fixtures, media/chat feature contracts and Gradle bootstrap checksum configuration run locally. TDLib fixture libraries carry only minimal ELF headers and are explicitly not usable runtime libraries.
- The current execution environment has no DNS access, no Android SDK/NDK and no Gradle distribution cache. Therefore the official TDLib native build, Android Gradle tasks, APK assembly, Telegram login and device checks could not be run here.
- The intended final artifact is produced only after the GitHub Actions workflow completes successfully; no APK is included in this source archive.
