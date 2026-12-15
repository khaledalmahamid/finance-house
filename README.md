# Finance House

Finance House is a Flutter technical-assessment application for managing UAE mobile beneficiaries and making wallet top-ups.

## Prerequisites

- Flutter SDK with Dart 3.14 or newer.
- An available Android emulator, iOS Simulator, or physical device.

## Setup and run

From a clean checkout:

```bash
flutter pub get
flutter run --dart-define-from-file=env/example.json
```

To target a specific device:

```bash
flutter devices
flutter run -d <device-id> --dart-define-from-file=env/example.json
```

The tracked `env/example.json` is sufficient for local assessment runs and enables the mock API. For local development overrides, copy it to `env/development.json`; development and production override files are ignored by Git.

## Tests

```bash
flutter test --dart-define-from-file=env/example.json
```

Formatting and static analysis can be run with:

```bash
dart format lib test
flutter analyze
```

## Implemented features

- Wallet balance, verification status, monthly usage, and reset date.
- Beneficiary list, add, remove, capacity handling, and UAE phone validation.
- Top-up amount selection, fee calculation, validation, and result states.
- Paginated transaction history with month grouping and successful, failed, and pending statuses.
- Shared landing navigation across Home, Beneficiaries, and History.
- Loading, empty, error, cached-data, offline, pending, and refresh states.

## Architecture

The project follows feature-first Clean Architecture:

```text
lib/
├── core/
│   ├── base/       # Shared data-source, repository, and use-case contracts
│   ├── config/     # Compile-time environment configuration
│   ├── di/         # Central GetIt registrations by responsibility/feature
│   ├── enums/      # Shared presentation state enums
│   ├── error/      # Exceptions and failures
│   ├── models/     # Shared models, including paginated API results
│   ├── network/    # Dio, API client, connectivity, and mock adapter
│   ├── storage/    # SharedPreferences wrapper
│   ├── theme/      # Central light theme
│   ├── utils/      # Validation and responsive utilities
│   │   └── extensions/ # Shared formatting and status presentation extensions
│   └── widgets/    # Reusable application widgets
├── features/
│   ├── landing/
│   ├── wallet/
│   ├── beneficiaries/
│   └── top_up/
└── main.dart
test/               # Unit, BLoC, widget, and mock-flow tests
assets/fonts/       # Bundled IBM Plex Sans font
env/example.json    # Tracked development/test configuration
```

Each feature is split into data, domain, and presentation layers. BLoCs/Cubits receive use cases through constructor injection, and dependencies are registered centrally with GetIt.
Feature-specific presentation components live under each feature's `presentation/widgets/` directory.

## Main technologies

- Flutter and Dart
- `flutter_bloc` / `bloc` for state management
- `dio` and `http_mock_adapter` for HTTP and mock HTTP flows
- `dartz` for `Either<Failure, T>` results
- `get_it` for dependency injection
- `go_router` for navigation
- `shared_preferences` for read-only local snapshots
- `connectivity_plus` for live connectivity status
- `equatable` for value equality
- `intl` for date formatting

## Environment configuration

Configuration is read with `String.fromEnvironment` and `bool.fromEnvironment`:

```json
{
  "ENVIRONMENT": "development",
  "API_BASE_URL": "https://mock.financehouse.local",
  "ENABLE_MOCK_API": true
}
```

Run with another configuration file using:

```bash
flutter run --dart-define-from-file=path/to/config.json
```

No credentials or API keys are required. A production backend URL is intentionally not included; a deployment environment must provide it with `API_BASE_URL` and keep `ENABLE_MOCK_API` disabled.

## Financial rules

- Money is stored as integer fils and displayed as AED with two decimal places.
- Supported top-up amounts are AED 5, 10, 20, 30, 50, 75, and 100.
- The transaction fee is AED 3.
- The overall monthly limit is AED 3,000.
- The per-beneficiary monthly limit is AED 1,000 for verified users and AED 500 for unverified users.
- A maximum of five active beneficiaries is allowed.
- Nicknames are required and limited to 20 characters.
- UAE mobile numbers must be valid and active phone numbers must not be duplicated.
- A top-up requires sufficient wallet balance for both the amount and fee.
- Monthly usage follows UAE calendar-month boundaries; historical transactions remain available after a reset.

## Mock API and offline behavior

When enabled, `MockApi` attaches to the existing Dio instance and provides a small delayed HTTP API for health, wallet, beneficiary, top-up-option, and top-up operations. Its mutable state is the source of truth for the demonstration flow, including successful, failed, and pending outcomes.

Successful top-ups deduct amount plus fee from the wallet, increase beneficiary and overall usage by the top-up amount, and add a transaction. Failed and pending outcomes do not confirm a wallet deduction; pending outcomes remain visible in history.

Transaction history requests use `page` and `limit` query parameters with a default page size of 20. Pages are ordered newest first, merged by transaction ID, and rendered lazily. Pagination failures preserve already loaded transactions.

Read operations fetch remote data first and may fall back to locally cached snapshots for network and timeout failures. Cached financial data is never treated as an authoritative balance for mutations. Add, remove, and top-up operations require a live connection. Connectivity changes update the offline UI without restarting the application, and data refreshes when connectivity returns.

## Verification fixtures

Verification is assumed to be supplied by the surrounding application; KYC and verification workflows are intentionally outside this assessment. The default `env/example.json` run uses the verified mock fixture, which exposes an AED 1,000 per-beneficiary monthly limit. The total monthly limit remains AED 3,000.

The unverified fixture can be exercised in focused tests by constructing `MockApi(dio, userType: MockUserType.unverified)`. It returns `is_verified: false` and an AED 500 per-beneficiary limit through the same HTTP, model, and domain flow. Restore the default `MockApi(dio)` fixture for the standard demonstration run.

## Assumptions and limitations

- The application is an assessment prototype using an in-process HTTP mock rather than a real backend.
- Local storage is a simple SharedPreferences snapshot cache, not secure storage or a database.
- Authentication, authorization, real payment processing, retries, and production observability are outside the assessment scope.
- The default fixture represents a verified user and a successful mock top-up outcome.
