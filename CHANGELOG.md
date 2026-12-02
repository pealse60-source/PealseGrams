## 1.0.0-rc12

- Added a one-command Telegram-capable APK pipeline that builds official TDLib Java/JNI runtime, runs JVM tests, assembles the debug APK and verifies the final package.
- Added ELF64/ABI validation for `arm64-v8a` and `x86_64` before and after APK packaging.
- Added fail-closed patching of upstream TDLib/OpenSSL Android build helpers to build only the configured 64-bit ABIs; the TDLib native target uses Android API 26.
- Added tests for those upstream build-script adaptations and ignored generated JNI/Java runtime outputs in Git.
- Split source/Compose validation from the Telegram-capable APK workflow; the source-only job no longer publishes a misleading APK without TDLib.
- Added explicit Android coroutines dependency and bumped app versionCode to 24.
- APK is still not included in this source archive; the GitHub Actions build must complete successfully to produce it.

## 1.0.0-rc11

- Added a checksum-pinned Gradle 8.9 bootstrap launcher for Linux/macOS/WSL and Windows.
- Updated UI and TDLib APK workflows to use the project launcher and cache Gradle downloads.
- Added Ninja to native CI prerequisites and made the TDLib pipeline verify the complete arm64-v8a/x86_64 Java/JNI runtime set.
- Restricted packaged native ABI filters to arm64-v8a and x86_64.
- Bumped app version to `1.0.0-rc11` / versionCode `23`.
- No binary TDLib files or APK are included; the official native build still runs in CI and requires a successful workflow.

# Changelog

## 1.0.0-rc10

- Added multi-select for messages in a conversation: long-press to select, tap to add/remove while selection mode is active.
- Added selected-message count, visual selection state, bulk copy, and a one-tap clear-selection action.
- Preserved RC9 composer safeguards and RC8 chat filtering/sorting.
- Source validation and ZIP integrity checks are recorded in the RC10 validation report; Android compilation/device testing remain separate gates.

## 1.0.0-rc10
- Added a Telegram-length-aware composer: input is capped at 4,096 characters, grows to five lines, and shows a counter near the limit.
- Kept the prior chat filters/sorting and bumped versionCode to 21.
- Added chat-list filters for unread, muted, and pinned chats.
- Added name/recent sorting while keeping pinned chats at the top.
- Made the filter row horizontally scrollable for narrow screens.
- Preserved existing TDLib ordering by default only through the recent sort fallback; chat timestamps are display strings, so this is a UI convenience sort.
- Updated release version metadata.


## 1.0.0-rc7 — profile, chat controls and forwarding UX
- Added a Telegram account profile loaded from TDLib `GetMe`: account ID, display name, username, phone visibility, Premium/verified flags and bot status.
- Added per-chat pin/unpin using TDLib `ToggleChatIsPinned` for both main and archive lists.
- Added per-chat mute/unmute controls using `SetChatNotificationSettings`; mute is set for one year and can be manually lifted earlier.
- Replaced numeric chat-ID entry in message forwarding with a searchable picker built from loaded chats.
- Added a chat-information dialog with pin/mute actions and copy-text/reply actions in the message context menu.
- Added text replies with a cancellable composer preview and TDLib `InputMessageReplyToMessage` payloads; message bubbles display the reply target ID.
- Connected the new-message floating action button to the contacts tab and removed the non-functional camera shortcut.
- Removed the fabricated unread badge from bottom navigation and made the header avatar open the profile tab.
- Fixed archive/main-list cache projections, added profile and chat-list projection tests, chat-feature contract checks, and bumped app version to `1.0.0-rc7` / versionCode `19`.
- Verified all 13 pure JVM test methods locally with a lightweight JUnit-compatible shim; the official Gradle/JUnit task remains a CI check.


## 1.0.0-rc6 — media storage management and inline video playback
- Added inline playback for downloaded video, video-note and animation media in conversations using Android's native VideoView and MediaController.
- Added a storage summary for PealseGram-owned outgoing attachments and temporary voice recordings.
- Added safe cleanup rules: outgoing attachments older than 7 days and temporary voice recordings older than 24 hours can be removed from Media settings.
- Cleanup only targets UUID-prefixed files created by the attachment picker and `voice-*.ogg` recordings. TDLib database/download storage is never touched.
- Added JVM tests for managed-file accounting, expiry thresholds and preservation of unrelated/recent files.
- Updated release artifacts and project validation to version `1.0.0-rc6` / versionCode `18`.


## 1.0.0-rc5 — media contract tests and release checks
- Added pure JVM media payload validation for OGG voice notes and WEBP/PNG stickers.
- Added unit tests for valid media files, unsupported extensions and voice-note duration limits.
- Both GitHub Actions build paths now run the media unit tests before packaging.
- Source validation now checks the new media implementation and latest version metadata.
- Updated app version to `1.0.0-rc5` / versionCode `17`.

## 1.0.0-rc4 — voice notes and sticker media
- Added microphone permission flow and in-app voice recording on Android 10+ using mono Opus/OGG.
- Added send/cancel controls and a five-minute recording limit.
- Added TDLib `InputMessageVoiceNote` sending.
- Added playback controls for downloaded voice notes and audio files.
- Added WEBP/PNG sticker file sending through TDLib `InputMessageSticker`.
- Added local sticker image previews and optional voice-note auto-download under the audio setting.

## 1.0.0-rc3 — CI reliability and TDLib import hardening
- Added a source validation script covering required files, shell syntax, Android manifest parsing and TDLib import tooling.
- Added a repeatable TDLib importer smoke test using disposable fixture files; it checks Java/JNI layout, companion libraries, provenance and checksums without pretending to test native loading.
- Fixed TDLib re-imports so obsolete ABI folders and stale native binaries are removed before a new runtime is copied in.
- Updated the official TDLib builder to accept branches, tags or commit refs and to reuse an already-installed Android SDK/NDK when supplied.
- Updated the release workflow to install native prerequisites and the documented Android platform/CMake components before building TDLib.
- Separated the UI-only debug APK from the Telegram-capable candidate APK and documented the difference explicitly.

## 1.0.0-rc2 — release automation and TDLib runtime gate
- Added release CI workflow for building official TDLib Java/JNI artifacts and packaging them with the app.
- Added checksums and runtime provenance metadata.
- Added persisted accent palette and global text-scale settings.
- Disabled cleartext traffic and kept Android app backups disabled.

## Earlier milestones
- 0.9.0 — media/file foundation.
- 0.8.0 — archive navigation and message actions.
- 0.7.0 — contacts search and private-chat opening.
- 0.6.0 and earlier — chat, authorization, TDLib adapter and app foundation.
