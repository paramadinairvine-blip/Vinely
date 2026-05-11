# Vinely

Personal finance tracker untuk Indonesia — Android-only, local-first, no signup.

Vinely adalah aplikasi pencatatan keuangan pribadi yang fokus pada **friksi-nol**, **no-guilt**, dan **privacy-first**. Dibangun pakai Flutter dengan database encrypted (SQLCipher AES-256), OCR struk on-device (ML Kit), dan tanpa server cloud terpusat. Codename project: `Money_Manager`.

## Prerequisites

- **Flutter SDK** stable channel — verify dengan `flutter --version` (target 3.41+)
- **Android SDK** dengan platform 34+ dan cmdline-tools
- **JDK 17** (Microsoft OpenJDK direkomendasikan via winget)
- **Android device fisik** atau **AVD emulator** (Pixel 6 API 34+ disarankan)

Run `flutter doctor` — pastikan Flutter, Android toolchain, dan Connected device hijau. Visual Studio bisa di-skip (proyek ini Android-only).

## Setup (≤30 menit dari clean machine)

```bash
# 1. Clone repo
git clone <repo-url>
cd vinely

# 2. Install dependencies
flutter pub get

# 3. Run code generation (Riverpod + Drift)
dart run build_runner build --delete-conflicting-outputs

# 4. Verify analyze clean
flutter analyze

# 5. Run smoke test
flutter test
```

## Run

```bash
# List available devices
flutter devices

# Launch on default device
flutter run

# Launch on specific device
flutter run -d <device-id>
```

## Test

```bash
# Run all tests
flutter test

# With coverage
flutter test --coverage
```

## Build

```bash
# Debug APK
flutter build apk --debug

# Release APK (signing config harus di-setup dulu)
flutter build apk --release

# App Bundle untuk Play Store
flutter build appbundle --release
```

## Project Structure

```
lib/
├── main.dart                # Entry point — ProviderScope + VinelyApp
├── app/                     # Routing, theme, root widgets
├── features/                # Feature-first vertical slices (data/domain/presentation)
├── shared/                  # Reusable widgets/components/extensions across ≥2 features
├── data/                    # Cross-feature infrastructure (database, encryption)
├── core/                    # Pure Dart utilities (Result<T>, Money, Logger, errors)
└── platform/                # Android-specific platform wrappers
```

Detail lengkap convention & rules ada di [`_bmad-output/project-context.md`](../_bmad-output/project-context.md). PRD lengkap di [`_bmad-output/planning-artifacts/prd.md`](../_bmad-output/planning-artifacts/prd.md). Architecture & ADR di [`_bmad-output/planning-artifacts/architecture.md`](../_bmad-output/planning-artifacts/architecture.md).

## Code Generation Workflow

Setelah edit `@riverpod` annotation atau Drift schema:

```bash
# One-shot
dart run build_runner build --delete-conflicting-outputs

# Watch mode (dev aktif)
dart run build_runner watch
```

Generated `*.g.dart` files **di-commit** ke git (Flutter convention).

## Status

**Phase:** MVP — Story 1.1 (Project Setup & Smoke Test). See `_bmad-output/implementation-artifacts/sprint-status.yaml` untuk roadmap penuh (41 stories di 8 epics).
