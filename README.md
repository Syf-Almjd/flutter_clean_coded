<h1 align="center">Flutter Clean Coded</h1>

<p align="center">
  <b>A feature-first Clean Architecture starter for Flutter: BLoC/Cubit, GoRouter, GetIt DI, Dio, Freezed, localization and Firebase wiring, laid out for teams.</b>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-Dart%203.5%2B-02569B?logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Architecture-Clean%20%2B%20Feature--First-FF6F00" alt="Architecture">
  <img src="https://img.shields.io/badge/State-flutter__bloc-1389FD" alt="flutter_bloc">
  <a href="LICENSE"><img src="https://img.shields.io/github/license/Syf-Almjd/flutter_clean_coded" alt="License"></a>
  <img src="https://img.shields.io/github/last-commit/Syf-Almjd/flutter_clean_coded" alt="Last commit">
  <a href="https://github.com/Syf-Almjd/flutter_clean_coded/stargazers"><img src="https://img.shields.io/github/stars/Syf-Almjd/flutter_clean_coded?style=flat&logo=github" alt="Stars"></a>
</p>

---

## What it is

A reference project and starting template for building a Flutter app with a clear separation of concerns. Business capabilities live in self-contained `features/`, each split into `presentation`, `domain` and `data` layers, while app-wide wiring (router, DI, theme, localization) lives in `app/`, and reusable primitives in `core/` and `shared/`.

It is meant to be cloned and adapted: rename the app, plug in your own backend and Firebase project, and add features alongside the included `auth`, `splash` and `intro` examples.

> **Status: starter template, work in progress.** See [Known limitations](#known-limitations) before trying to build it.

## Features

- Feature-first modules with a Clean Architecture split (presentation / domain / data) - the `auth` feature is a full worked example (entities, repository interface and implementation, use case, remote data source, Freezed/JSON models, Cubit, pages).
- **State management**: `flutter_bloc` Cubits plus a global `AppBlocObserver`.
- **Routing**: `go_router` with a central route table (`/`, `/loading`, `/intro`, `/auth`, `/email-verification`, `/forgot-password`, `/change-password`, `/app`) and a `NaviCubit` wrapper that exposes type-safe navigation methods and a hybrid GoRouter/Navigator pop.
- **Dependency injection**: `get_it` service locator (`ServiceLocator.init()`), with startup modules for Firebase, config, notifications and exception handling.
- **Localization**: `LocaleCubit` persisting an `AppLocale` (English, Chinese, Italian dictionaries) and a `context.translate("...")` extension that rebuilds the app when the language changes.
- **Networking**: `Dio` client with bearer-token headers and `pretty_dio_logger` in debug builds.
- **Storage**: `shared_preferences` and `flutter_secure_storage` wrappers behind interfaces.
- **UI extras**: onboarding (`introduction_screen`, Lottie/GIF animations), QR code generator, PDF, date pickers, in-app webview, connectivity handling, `device_preview` in non-release builds.
- **Tooling**: Freezed + `json_serializable` code generation, `awesome_notifications`, `talker_flutter` logging, Shorebird helper script.

## Architecture

```mermaid
flowchart TD
    subgraph App["app/ (wiring)"]
        Router["router (GoRouter)"]
        DI["di (GetIt + setup modules)"]
        Theme["theme"]
        L10n["l10n (LocaleCubit)"]
    end

    subgraph Feature["features/<name>"]
        Pres["presentation: pages, widgets, Cubit"]
        Dom["domain: entities, use cases, repository interfaces"]
        Data["data: models, data sources, repository impl"]
        Pres --> Dom
        Data --> Dom
    end

    Core["core/ (constants, enums, extensions, network)"]
    Shared["shared/ (widgets, storage services, navigation, models)"]

    App --> Feature
    Feature --> Core
    Feature --> Shared
    Data -->|"Dio / Firebase"| Backend[("Remote backend")]
```

Dependencies point inward: `presentation` and `data` both depend on `domain`; `domain` knows nothing about Flutter widgets or HTTP.

Login flow through the layers:

```mermaid
sequenceDiagram
    participant UI as Auth page
    participant C as UserAuthPageCubit
    participant UC as LoginUseCase
    participant R as AuthRepository (impl)
    participant DS as AuthRemoteSource (Dio)
    UI->>C: submit credentials
    C->>UC: call(LoginParams)
    UC->>R: login(email, password)
    R->>DS: remote login request
    DS-->>R: response / error
    R-->>UC: ApiResult
    UC-->>C: ApiResult
    C-->>UI: emit state
```

### Project structure

```text
lib/
├── main.dart
├── app/                  # app.dart, bootstrap.dart, di/, l10n/, observers/, router/, theme/
├── core/                 # constants/, enums/, extensions/, network/ (api client, error handling)
├── shared/               # models/, navigation/ (NaviCubit), services/ (local, remote, firebase), widgets/, utils/
└── features/
    ├── app_shell/        # module router after login
    ├── auth/             # data/ domain/ presentation/ (worked example)
    ├── intro/            # onboarding
    ├── notifications/    # notification use case
    └── splash/
```

## Tech stack

| Concern | Library |
| --- | --- |
| Framework | Flutter / Dart (SDK `>=3.5.0 <4.0.0`) |
| State | `flutter_bloc`, `equatable` |
| Routing | `go_router` |
| DI | `get_it` |
| Networking | `dio`, `pretty_dio_logger`, `internet_connection_checker_plus` |
| Models / codegen | `freezed`, `json_serializable`, `build_runner` |
| Storage | `shared_preferences`, `flutter_secure_storage` |
| Security | `dart_secure` (author's package) |
| Logging | `talker_flutter` |
| Notifications | `awesome_notifications` |
| UI | `lottie`, `animate_do`, `fl_chart`, `flutter_svg`, `cached_network_image`, `toastification` |

## Getting started

Prerequisites: Flutter SDK with Dart `>=3.5.0`, an IDE, and (for Firebase features) your own Firebase project.

```bash
git clone https://github.com/Syf-Almjd/flutter_clean_coded.git
cd flutter_clean_coded
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

### Configuration

- **Environment**: the app loads a `.env` file (`API_URL`, `API_KEY`, `APP_ENV`). Replace the values with your own; never commit real secrets.
- **Firebase**: `lib/shared/services/remote/firebase/firebase_options.dart` contains client configuration for the original author's Firebase project. `Firebase.initializeApp` is currently commented out in `lib/app/di/setup/app_firebase_setup.dart`; to use Firebase, supply your own project (for example with `flutterfire configure`), replace this file and re-enable the call.
- **App name and icons**: see [`init.txt`](init.txt) for the project-setup checklist (rename, icons via `flutter_launcher_icons`, Firebase, Shorebird).

## Known limitations

- `pubspec.yaml` declares `clean_arch_kit` as a local path dependency (`packages/clean_arch_kit`), and the code imports it (`ApiResult`, `UseCase`, `BaseRepository`, `LocalStorage`, `AppLogger`). That package directory is **not included in this repository**, so `flutter pub get` will not resolve until you provide it.
- `pubspec.yaml` also lists `shorebird.yaml` as an asset; it is generated by `shorebird init` and is not committed.
- There is no `test/` directory yet.

## Roadmap

- Vendor or replace the `clean_arch_kit` dependency so the template builds out of the box.
- Add unit tests for the use cases and Cubits of the `auth` feature.
- Add example features beyond authentication.

## Contributing

Issues and pull requests are welcome. Please keep changes within the existing layer boundaries (presentation / domain / data) and run `flutter analyze` before opening a PR.

## License

MIT. See [LICENSE](LICENSE).

## Author

**Saif Almajd** - full-stack, Flutter and AI engineer.
[GitHub](https://github.com/Syf-Almjd) | [LinkedIn](https://www.linkedin.com/in/saif-almajd/)
