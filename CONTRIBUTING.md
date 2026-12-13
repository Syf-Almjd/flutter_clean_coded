# Contributing

Thanks for helping. This file covers the basics.

## Setup

1. Install a Flutter SDK whose Dart version satisfies the constraint in `pubspec.yaml` (`>=3.5.0 <4.0.0`).
2. Fork the repository and clone your fork.
3. Make sure `packages/clean_arch_kit` is present. It is not committed yet (see "Limitations and known issues" in the README), and `flutter pub get` fails without it.
4. Run:

   ```shell
   flutter pub get
   dart run build_runner build --delete-conflicting-outputs   # only if you changed Freezed/json models
   ```

## Branch names

Branch from `main` and use a prefix:

- `feat/<short-description>` for new features
- `fix/<short-description>` for bug fixes
- `refactor/<short-description>` for refactors that do not change behaviour
- `docs/<short-description>` for documentation
- `test/<short-description>` for tests only
- `chore/<short-description>` for tooling, CI and dependencies

## Where code goes

Follow the existing layout (see the Architecture section of the README):

- New business capabilities go in `lib/features/<feature>/` with `data/`, `domain/` and `presentation/` subfolders as needed.
- Domain code should not import from `data/` or from Flutter UI.
- Register new dependencies in `lib/app/di/service_locator.dart`.
- Add new routes in `lib/app/router/app_router.dart` and a matching method on `NaviCubit`.

## Before opening a pull request

Run these locally and fix anything they report:

```shell
dart format lib
flutter analyze
flutter test
```

CI (`.github/workflows/ci.yml`) runs the same checks on every push and pull request.

## Pull request checklist

- [ ] The branch is up to date with `main`.
- [ ] `flutter analyze` reports no new issues.
- [ ] `flutter test` passes, and new logic has tests.
- [ ] Generated files (`*.freezed.dart`, `*.g.dart`) were regenerated if models changed.
- [ ] The README was updated if setup, structure or behaviour changed.
- [ ] No secrets were added to `.env` or anywhere else.

## Reporting issues

Use the bug report or feature request template when you open an issue.
