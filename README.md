# Flutter Clean Coded

A Flutter starter template that organises an app by feature, with each feature split into data, domain and presentation layers.

> **Status: work in progress, does not build from a fresh clone.** `pubspec.yaml` depends on a local package at `packages/clean_arch_kit`, and that folder is not in this repository (it has never been committed). `flutter pub get` therefore fails. See [Limitations and known issues](#limitations-and-known-issues).

## What problem it solves

Starting a Flutter app usually means wiring the same things again: dependency injection, routing, theming, localisation, local storage, an HTTP client, logging and a first auth flow. This repository collects that wiring in one place, laid out as `app/`, `core/`, `shared/` and `features/`, so a new app can start from a known structure rather than from `flutter create`.

## Features

### Implemented

What the code in `lib/` does today:

- **Feature-first layout.** Code is grouped under `lib/features/<feature>/`. The `auth` feature has all three layers (`data/`, `domain/`, `presentation/`); the other features currently have only a `presentation/` layer (`splash`, `intro`, `app_shell`) or only a `domain/` layer (`notifications`).
- **Dependency injection with `get_it`.** `lib/app/di/service_locator.dart` registers `SharedPreferences`, `FlutterSecureStorage`, storage wrappers, a `Dio` instance, and the auth module (`AuthRemoteSource`, `AuthRepository`, `LoginUseCase`).
- **Startup sequence.** `AppBootstrap.bootstrap()` in `lib/app/bootstrap.dart` runs DI, a Firebase hook (currently a no-op), the BLoC observer, Awesome Notifications setup, `.env` loading plus portrait-only orientation, and a custom `ErrorWidget.builder`.
- **Routing with `go_router`.** `lib/app/router/app_router.dart` defines routes for `/`, `/loading`, `/intro`, `/auth`, `/email-verification`, `/forgot-password`, `/change-password` and `/app`, with a "Page not found" error page and a `TalkerRouteObserver`.
- **Navigation cubit.** `NaviCubit` (`lib/shared/navigation/`) wraps the routes in named methods such as `navigateToIntro` and `navigateToChangePassword(email:, isAnon:)`, and emits `NaviState` values (`PagePushed`, `PagePopped`, ...). Its `pop` method falls back to `Navigator.pop` when the router cannot pop.
- **Runtime language switching.** `LocaleCubit` holds an `AppLocale` (English, Chinese, Italian) and saves it to local storage. `context.translate(key)` looks the key up in a map in `lib/app/l10n/languages/`, ignoring case, and falls back to the key itself. English is the key text, so it has no map of its own.
- **State management with `flutter_bloc`.** Cubits for navigation, locale and the auth page mode (`UserAuthPageCubit`). An `AppBlocObserver` logs BLoC lifecycle events in debug builds.
- **Screens:** splash, intro/onboarding (`introduction_screen`), login and signup forms, email verification, forgot password, change password, and an `/app` shell that is a three-page `PageView` placeholder.
- **Local notifications.** A basic Awesome Notifications channel plus a welcome notification helper.
- **Storage wrappers.** `LocalStorageDatabase` (SharedPreferences) and `SecureStorageDatabase` (flutter_secure_storage), with JSON helpers for maps and lists.
- **Freezed / json_serializable model.** `LoginModelRequest`, with its generated `.freezed.dart` and `.g.dart` files committed.

### Planned / experimental

These are present only as stubs, mock code or commented-out code:

- **Real login call.** `AuthRemoteSourceImpl.login` waits one second and returns the string `'mock-jwt-token'`. The real Dio call is in a comment. The Login button in `LoginScreen` goes straight to `/app` and does not call `LoginUseCase`.
- **Firebase.** `AppFirebaseSetup.init()` is empty (the `Firebase.initializeApp` and Crashlytics code is commented out). `firebase_core` is not in `pubspec.yaml`, but `firebase_options.dart` imports it and holds placeholder values.
- **Push notifications (FCM).** Commented out in `app_notifications_setup.dart`.
- **`ApiClient` HTTP helpers.** In `lib/core/network/api_client.dart` the `get`, `post`, `put` and `delete` functions are declared *inside* `addInterceptors()`, so nothing outside that method can call them.
- **User status.** `UserUsecase.getUserStatus()` is marked as a dummy implementation and always yields `UserStatusType.newUser`.
- **Main app content.** The `/app` shell shows three coloured placeholder pages.
- **Shorebird code push.** `init.txt` and `shorebird.sh` contain setup notes, but `pubspec.yaml` lists a `shorebird.yaml` asset that is not in the repository.

## Screenshots

There are no screenshots in the repository. The only images are app assets (for example `assets/images/app_logo.png`).

## Architecture

The diagram follows the imports in `lib/`. Solid arrows are imports or calls that exist in the code; dotted arrows are dependencies that are registered or planned but not called from the UI yet.

```mermaid
flowchart TD
    main["main.dart"] --> boot["app/bootstrap.dart<br/>AppBootstrap"]
    boot --> di["app/di/service_locator.dart<br/>GetIt"]
    boot --> setup["app/di/setup/*<br/>config, exception, firebase stub, notifications"]
    main --> appw["app/app.dart<br/>MyApp + MaterialApp.router"]
    appw --> router["app/router/app_router.dart<br/>GoRouter"]
    appw --> locale["app/l10n/LocaleCubit"]

    subgraph auth["features/auth"]
        direction TB
        subgraph pres["presentation"]
            pages["pages + widgets<br/>Authentication, Login, Signup,<br/>EmailVerification, Forgot/ChangePassword"]
            cubit["UserAuthPageCubit"]
        end
        subgraph dom["domain"]
            entity["entities/UserEntity"]
            repoIf["repositories/AuthRepository<br/>(interface)"]
            uc["usecases/LoginUseCase"]
            uuc["usecases/UserUsecase"]
        end
        subgraph data["data"]
            repoImpl["repositories/AuthRepositoryImpl"]
            ds["datasources/AuthRemoteSourceImpl<br/>(returns mock token)"]
            models["models/*<br/>UserModel, LoginModelRequest, ..."]
        end
        pages --> cubit
        uc --> repoIf
        repoImpl -- implements --> repoIf
        repoImpl --> ds
        uuc --> models
    end

    router --> pages
    di --> repoImpl
    di --> ds
    di --> uc
    pages -.->|not wired yet| uc

    subgraph shared["shared/"]
        navi["navigation/NaviCubit"]
        storage["services/local<br/>LocalStorageDatabase, SecureStorageDatabase"]
        widgets["widgets/*"]
    end

    subgraph core["core/"]
        net["network/api_client.dart, network_constants.dart"]
        consts["constants, enums, extensions"]
    end

    pages --> navi
    navi --> router
    uuc --> storage
    di --> storage
    net --> uuc

    kit[["clean_arch_kit (local package, missing)<br/>BaseRepository, UseCase, ApiResult,<br/>safeApiCall, BaseCubit, LocalStorage,<br/>SecureStorage, AppLogger"]]
    repoIf --> kit
    uc --> kit
    repoImpl --> kit
    cubit --> kit
    storage --> kit
```

### Layers inside a feature (as in `features/auth`)

| Layer | Folder | What is there now |
| --- | --- | --- |
| Presentation | `presentation/pages`, `presentation/widgets`, `presentation/cubit` | Screens and forms, plus `UserAuthPageCubit`, which switches between the landing, login and signup views. |
| Domain | `domain/entities`, `domain/repositories`, `domain/usecases` | `UserEntity` (plain Dart), the `AuthRepository` interface (`login`, `logout` returning `ApiResult`), `LoginUseCase`, and `UserUsecase`. |
| Data | `data/datasources`, `data/models`, `data/repositories` | `AuthRemoteSource` + `AuthRemoteSourceImpl` (Dio, mocked), `AuthRepositoryImpl` (wraps calls in `safeApiCall`), and the request/user models. |

Where the code does not follow the layer rules yet:

- `domain/usecases/user_usecase.dart` imports `data/models/user_model.dart` and the shared local-storage service. A strict clean-architecture domain layer would depend on neither.
- `core/network/api_client.dart` imports `UserUsecase` from the auth feature, so `core/` depends on a feature.

### Top-level folders

- `app/` wires the app together: bootstrap, DI, router, theme, localisation and the BLoC observer.
- `core/` holds constants, enums, extensions and networking.
- `shared/` holds code reused across features: navigation cubit, storage services, response models and common widgets.
- `features/` holds the feature modules.

## Tech stack

Versions are the constraints in `pubspec.yaml`.

| Purpose | Package |
| --- | --- |
| Dart SDK | `>=3.5.0 <4.0.0` |
| State management | `flutter_bloc ^9.1.1`, `equatable ^2.0.7` |
| Routing | `go_router ^14.3.0` |
| Dependency injection | `get_it ^8.0.3` |
| Networking | `dio ^5.8.0+1`, `pretty_dio_logger ^1.4.0`, `internet_connection_checker_plus ^2.7.2` |
| Storage | `shared_preferences ^2.5.3`, `flutter_secure_storage ^9.2.4` |
| Config | `flutter_dotenv ^5.2.1` |
| Notifications | `awesome_notifications ^0.10.1` |
| Logging | `talker_flutter ^4.0.0` |
| Models / codegen | `freezed_annotation ^2.4.4`, `json_annotation ^4.9.0`, `freezed ^2.5.7`, `json_serializable ^6.8.0`, `build_runner ^2.4.15` |
| UI | `introduction_screen`, `lottie`, `animate_do`, `toastification`, `loading_animation_widget`, `fl_chart`, `flutter_svg`, `cached_network_image`, `syncfusion_flutter_datepicker`, `qr_flutter`, `flutter_inappwebview`, `ionicons` |
| Dev tooling | `device_preview ^1.2.0`, `flutter_launcher_icons ^0.12.0`, `flutter_lints ^6.0.0`, `lint ^2.8.0` |
| Local package | `clean_arch_kit` (path `packages/clean_arch_kit`, not committed) |

Platform folders exist for Android, iOS, web, macOS, Linux and Windows. None of them has been verified to build, because dependency resolution fails first.

## Getting started

### Prerequisites

- A Flutter SDK whose Dart version satisfies `>=3.5.0 <4.0.0`.
- The `clean_arch_kit` package at `packages/clean_arch_kit`. **This is not in the repository.** Until it is added, the steps below stop at `flutter pub get`.

### Install and run

```shell
git clone https://github.com/Syf-Almjd/flutter_clean_coded.git
cd flutter_clean_coded

# Requires packages/clean_arch_kit to be present (see Known issues)
flutter pub get

# Regenerate Freezed / json_serializable code after changing models
dart run build_runner build --delete-conflicting-outputs

flutter run
```

Runtime configuration is read from `.env` (bundled as an asset and loaded in `AppConfigSetup`). The committed file only holds placeholders:

```dotenv
API_URL=https://api.example.com
API_KEY=your_api_key_here
APP_ENV=development
```

`API_URL` becomes `AppNetworkConstants.baseApiUrl`.

### Analyze and test

```shell
flutter analyze
flutter test
```

There is no `test/` directory yet, so `flutter test` has nothing to run (see [Testing](#testing)).

## Project structure

```text
lib/
├── main.dart                       # AppBootstrap.init() then runApp(DevicePreview(MyApp))
├── app/
│   ├── app.dart                    # MyApp: MultiBlocProvider + MaterialApp.router
│   ├── bootstrap.dart              # Startup sequence and global BlocProviders
│   ├── di/
│   │   ├── service_locator.dart    # GetIt registrations
│   │   └── setup/                  # config, exception, firebase (stub), notifications
│   ├── l10n/                       # app_localizations.dart, locale_cubit.dart, languages/
│   ├── observers/                  # app_bloc_observer.dart
│   ├── router/                     # app_router.dart (GoRouter)
│   └── theme/                      # colors, fonts, text styles, theme
├── core/
│   ├── constants/                  # assets, constants, lists, strings
│   ├── enums/                      # app_enums.dart
│   ├── extensions/                 # app_extensions.dart
│   └── network/                    # api_client.dart, network_constants.dart, exception/
├── shared/
│   ├── models/                     # image_model.dart
│   ├── navigation/                 # navi_cubit.dart, navi_state.dart
│   ├── services/                   # local/ (prefs, secure storage), remote/ (response models, firebase)
│   ├── utils/                      # globals.dart, local_constants.dart
│   └── widgets/                    # common components, error view, webview, date pickers, QR, ...
└── features/
    ├── app_shell/presentation/     # /app placeholder PageView
    ├── auth/
    │   ├── data/                   # datasources, models, repositories
    │   ├── domain/                 # entities, repositories, usecases
    │   └── presentation/           # cubit, pages, widgets
    ├── intro/presentation/         # onboarding
    ├── notifications/domain/       # toggle helpers
    └── splash/presentation/        # splash and loading screens
```

Other files at the root:

- `init.txt`: the author's setup notes (new project, Firebase, release signing, iOS build, Shorebird).
- `ToDo.txt`: a short checklist for starting a new project from this template.
- `shorebird.sh`: Shorebird release commands.
- `.env`: placeholder runtime configuration.

## Security considerations

What the code does today:

- `SecureStorageDatabase` wraps `flutter_secure_storage` for sensitive values, and DI registers it as `SecureStorage`.
- `printC` (in `widgets_builder.dart`) only prints when `!kReleaseMode`. HTTP logging in `ApiClient.addInterceptors` is also turned on only outside release mode.
- API settings come from `.env` rather than being hard-coded. The committed `.env` holds placeholders only.

Things to watch:

- `.env` is listed as a Flutter asset, so every value in it ends up inside the built app. Do not put real secrets in it.
- `UserUsecase.getUserToken()` reads the auth token from `SharedPreferences` (the plain local-storage service), not from secure storage.
- `.env` is tracked in git. If you put real values in it, add it to `.gitignore` first.
- `init.txt` suggests building release APKs with `--obfuscate --split-debug-info`. This is advice, not something the build is set up to do.

## Testing

There are no automated tests at the moment: the repository has no `test/` directory. No tests were added here because the project's dependencies cannot be resolved without `packages/clean_arch_kit`, so no test could compile or run.

A CI workflow is included (`.github/workflows/ci.yml`). It runs `flutter pub get`, `flutter analyze` and `flutter test` when `packages/clean_arch_kit` is present. While the package is missing, it reports a warning and skips those steps instead of failing.

Once the dependency is fixed, good first test targets are:

- `getLocaleText` in `app/l10n/app_localizations.dart` (case-insensitive lookup, fallback to the key);
- `LoginUseCase` and `AuthRepositoryImpl`, using a fake `AuthRemoteSource`;
- `LocaleCubit.changeLocale` with an in-memory `LocalStorage`.

## Limitations and known issues

1. **Missing local package.** `clean_arch_kit` (path `packages/clean_arch_kit`) is not in the repository, so `flutter pub get`, `flutter analyze`, `flutter test` and `flutter run` all fail on a fresh clone. Nine files in `lib/` import it.
2. **Imports with no matching dependency.** `firebase_core` (imported in `firebase_options.dart`), `path_provider` (imported in `widgets_builder.dart`) and `intl` are imported but are not direct dependencies in `pubspec.yaml`.
3. **Missing assets.** `pubspec.yaml` declares the `poppins` font family from `assets/font/Poppins-*.ttf`, but `assets/font/` only has NotoSans files. It also lists `shorebird.yaml`, which does not exist. Expect asset errors at build time.
4. **Android Firebase plugin without config.** `android/app/build.gradle` applies `com.google.gms.google-services`, but `google-services.json` is not committed.
5. **Unreachable HTTP helpers.** The `get`, `post`, `put` and `delete` functions in `ApiClient` are nested inside `addInterceptors()`, so nothing else can call them.
6. **DI type mismatch (not verified at runtime).** `service_locator.dart` registers the storage wrappers as the interfaces `LocalStorage` and `SecureStorage`. `local_storage_service.dart` looks them up as the concrete types `getIt<LocalStorageDatabase>()` and `getIt<SecureStorageDatabase>()`. GetIt matches on the registered type, so these lookups (used by `UserUsecase`) would probably throw.
7. **Mocked auth.** Login returns a fixed mock token, and the Login button does not call `LoginUseCase`.
8. **Leftover strings from other projects.** The translation maps and enums include strings and values from other apps (for example "LKE Group", "Booking Details", `FeedbackType.property`).
9. **No tests and no `analysis_options.yaml`.** `flutter_lints` and `lint` are dev dependencies, but no `analysis_options.yaml` turns either rule set on.
10. **No license file.** No `LICENSE` file has been committed, so default copyright applies.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Bug reports and feature requests use the templates in `.github/ISSUE_TEMPLATE/`.

## License

This repository has no license file yet. Until the owner adds one, all rights are reserved by default.

---

Maintained by [Saif Almajd](https://github.com/Syf-Almjd). You can also [sponsor on GitHub](https://github.com/sponsors/Syf-Almjd).
