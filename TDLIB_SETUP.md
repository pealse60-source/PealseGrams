# TDLib runtime setup for PealseGram 1.0.0-rc12

## Current integration status

`TdLibClientAdapter` is now implemented against the official `org.drinkless.tdlib.Client` / `org.drinkless.tdlib.TdApi` Java API. The project intentionally loads these generated classes at runtime through reflection. This keeps the app source buildable before the generated bindings are added, but does **not** replace the Java bindings or native runtime.

The repository does not include third-party/prebuilt TDLib binaries. The project now includes scripts to build and import official artifacts from a single TDLib checkout. The official TDLib Android example describes the supported build process and output locations: https://github.com/tdlib/td/tree/master/example/android

### Automated official build (recommended)

Run from the PealseGram project root in Bash on Linux, macOS, or WSL:

```bash
./scripts/build-tdlib-android.sh
```

The helper fetches the selected official TDLib ref, safely patches the exact upstream OpenSSL and TDLib ABI loops, plus the TDLib Android-platform setting, to the configured ABI list/API level, runs the upstream environment check, builds OpenSSL and TDLib, then imports the Java API and native libraries from the same checkout. The patch fails closed if the upstream helper layout changes; TDLib's own build script is called with its documented five arguments. If `ANDROID_SDK_ROOT` or `ANDROID_HOME` points to an SDK with the selected NDK installed, it reuses that toolchain; otherwise it runs the upstream SDK downloader. It writes the exact TDLib Git commit to `app/tdlib-runtime/BUILD_INFO.txt`. See `scripts/README.md` for branch/tag selection and the import-only workflow.

The single Telegram APK workflow installs Android platform 34/35, NDK 27.2.12479018, CMake 3.22.1 and Ninja, then reuses that SDK for the TDLib build. It verifies both arm64-v8a and x86_64 native JNI libraries, including ELF machine identifiers, before APK assembly. This is a native C++ build and can take substantial time and memory. The upstream example expects common build tools, a C++ compiler, JDK, PHP, Perl and `gperf`; it documents Android SDK / NDK and CMake requirements. On Windows, use a Bash environment such as WSL. The current workspace cannot execute the native build because it has no outbound DNS/network access or Android SDK/NDK; although CMake is installed, that alone is not enough to compile TDLib for Android. The build remains automated in GitHub Actions and must be run there.

## Required files

The app resolves TDLib classes by their official fully qualified names at runtime. The included `app/proguard-rules.pro` keeps those generated bindings intact if release shrinking is enabled. Keep the Java API and native libraries from exactly the same TDLib revision.

The runtime expects:

- Java classes `org.drinkless.tdlib.Client` and `org.drinkless.tdlib.TdApi`.
- Matching native library `libtdjni.so` for every ABI you package.
- Any additional shared `.so` dependencies produced by the same build (for example the shared C++ runtime, if your build uses it).

Supported integration layouts:

### Option A — generated Java source

Copy the generated `org/drinkless/tdlib` Java source directory into:

`app/src/main/java/org/drinkless/tdlib/`

Android Gradle will compile the generated sources with the app.

### Option B — generated JAR

Compile the generated Java bindings and place the JAR in:

`app/libs/tdlib.jar`

`app/build.gradle.kts` already includes `*.jar` files from `app/libs`.

### Native libraries

Copy the matching Android native library files into the corresponding ABI folders, for example:

```text
app/src/main/jniLibs/
├── arm64-v8a/
│   ├── libtdjni.so
│   └── <other matching shared dependencies, if any>
├── armeabi-v7a/
│   ├── libtdjni.so
│   └── <other matching shared dependencies, if any>
└── x86_64/
    ├── libtdjni.so
    └── <other matching shared dependencies, if any>
```

Only include ABIs for which you have a complete, matching set of native libraries. For a first phone test, `arm64-v8a` is normally the relevant ABI; for an emulator, use the ABI of that emulator image.

## Integration flow in this app

1. The user enters their own Telegram API ID and API Hash in the account screen. These are stored encrypted locally.
2. The app creates or retrieves a random 256-bit TDLib database key and stores it encrypted through Android Keystore-backed storage.
3. `PealseGramApplication` owns one `TdLibClientAdapter` for the process lifetime.
4. The adapter loads `Client` and `TdApi`, creates the TDLib client and processes asynchronous update callbacks.
5. On `AuthorizationStateWaitTdlibParameters`, it sends `SetTdlibParameters` with app-private database/file directories and the raw 32-byte key.
6. Authorization updates drive the UI through phone, code, email, two-step password, registration and ready states.
7. On ready, the adapter loads the Main chat list. Chat changes are received through TDLib updates; the app sorts chats using their Main-list positions.
8. Chat history is requested with `GetChatHistory`; text send requests use `SendMessage`.
9. Saved proxy settings are restored as soon as TDLib accepts proxy commands, which can be before phone/code authorization; this allows proxy use for the login connection itself.
10. Important UI operations await their TDLib callback, surface TDLib errors and time out after 30 seconds. The callback-backed bridge does not change TDLib's asynchronous execution model.
11. Phone/email verification can request a replacement code only where TDLib's current authorization state permits it and, for phone codes, after the server-specified cooldown.

TDLib is asynchronous. A request being sent is not the same as a successful server operation; errors arrive through result callbacks. The app forwards those errors through `TelegramEvent.OperationFailed`.

## Important verification checklist

After adding the runtime in Android Studio:

- Confirm that the Java bindings and `libtdjni.so` are from the same TDLib revision.
- Confirm that `Client` loads without `UnsatisfiedLinkError` on each packaged ABI.
- Check the `SetTdlibParameters` result and ensure the database key is accepted.
- Test phone, code, email-code (when Telegram requests it), two-step password and logout states.
- Confirm Main chat-list updates and archived-chat exclusion.
- Confirm message history, new message updates, edit/send-result updates and delete updates.
- Test text sending and each proxy type on a network where the chosen proxy is reachable.
- Test app restart and confirm that the TDLib session is restored from its encrypted local database.

No real-device or server verification has been performed in the current workspace. The next milestone is runtime installation and validation on an Android development machine.


## Single-command build

Run `bash scripts/build-telegram-apk.sh` on a configured Linux/WSL/macOS toolchain or use the GitHub Actions workflow **PealseGram build Telegram APK (official TDLib)**. It builds the official Java/JNI runtime, configures the upstream helpers for arm64-v8a and x86_64 at Android API 26, checks ELF ABI identifiers and checksums, runs JVM tests, assembles the debug APK, and verifies that the native libraries are packaged into the APK.
