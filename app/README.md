# App Intents Factory

SwiftUI app exposing native Swift App Intents to Shortcuts, Siri and the Action Button.

## Build

```sh
cd app
xcodegen generate
xcodebuild -project AppIntentsFactory.xcodeproj -scheme AppIntentsFactory \
  -destination 'id=<device-udid>' -allowProvisioningUpdates build
xcrun devicectl device install app --device <device-udid> <path to AppIntentsFactory.app>
```

Team 8558CXPT9G (Personal Team). Simulator: `-destination 'generic/platform=iOS Simulator'`.

## TestFlight

Pushes to `main` that touch `app/**` run `.github/workflows/deploy-ios.yml`, which archives and uploads to TestFlight via the platform repo's `ios-testflight.yml`. It needs:

- The Apple Development 1Password Environment (`b5zkkwxuutlttwbrv5xhgojye4`), shared across apps, holding `DEVELOPMENT_TEAM`, `ASC_KEY_ID`, `ASC_ISSUER_ID` and `ASC_KEY_P8` (App Store Connect API key, Admin role). The App Intents Factory Environment (`d2ddxa6xgvqrxvux52jwkxgamy`) holds only project-specific variables.
- A 1Password service account scoped to both Environments, stored as repository secret `OP_SERVICE_ACCOUNT_TOKEN`.
- Repository variable `OP_ENVIRONMENT_IDS` = `b5zkkwxuutlttwbrv5xhgojye4 d2ddxa6xgvqrxvux52jwkxgamy` (shared first, project last).
- An App Store Connect app record for `dev.willsawyerrrr.app-intents-factory`.

Locally, run commands with the mounted Environment files loaded: `~/willsawyerrrr.dev/platform/main/scripts/load-env ~/willsawyerrrr.dev/.env.apple ~/willsawyerrrr.dev/app-intents-factory/.env -- <cmd>`.

The build number is the workflow run number; the marketing version is `MARKETING_VERSION` in `project.yml`.

## Telemetry

`Sources/Telemetry/` is a verbatim copy of platform's [Swift telemetry template](https://github.com/willsawyerrrr/platform/tree/main/templates/swift) (excluded from SwiftFormat; change it there). The app bootstraps it in `FactoryApp.init` (namespace `app-intents-factory`, service `ios`) and exports logs and traces to the telemetry relay, `https://telemetry.willsawyerrrr.dev`, which forwards them to Grafana Cloud. MetricKit crash, hang, CPU, disk-write and slow-launch diagnostics arrive as log records (`event.name` `app.crash`, `app.hang`, …) with unsymbolicated stack traces, usually at the next launch. An empty `TelemetryEndpoint` Info.plist key disables export.

Every intent wraps its work in `traced` (`Sources/Intents/IntentTelemetry.swift`): a span named after the intent, an `Intent succeeded` or `Intent failed` log, and a flush before returning, since intents run in the background and the process may be suspended right after. Parameter values are never logged.

View in Grafana Cloud → Explore: Loki `{service_namespace="app-intents-factory"}` for logs, Tempo for traces.

The **Services → app-intents-factory / ios** dashboard (request rate, errors, latency, logs and MetricKit diagnostics) lives in the repo's `grafana/`, platform's [`grafana-service`](https://github.com/willsawyerrrr/platform/blob/main/docs/terraform.md) module with `kind = "native"`. CI's `grafana` job plans it on pull requests and applies it on merge (HCP Terraform workspace `app-intents-factory-grafana`).

## Intents

- `Hello World`: name in, greeting out.

## On-device checklist

- [ ] `Hello World` appears in Shortcuts under the app.
- [ ] Result feeds a following `Show Result` or `Set Variable` action.
- [ ] Phrase works in Siri: `Say hello in App Intents Factory`.
- [ ] Bind the intent to the Action Button; runs while locked.

## How to add an intent

1. Add `Sources/Intents/<Name>Intent.swift` with an `AppIntent`; return `ReturnsValue` and `ProvidesDialog` where useful, and wrap the work in `perform()` in `traced { … }`.
2. Add an `AppShortcut` to `Sources/Intents/AppShortcuts.swift` for Siri and Action Button use.
3. Add any usage strings under `info.properties` in `project.yml`.
4. `xcodegen generate`, then build and install with the commands above.
