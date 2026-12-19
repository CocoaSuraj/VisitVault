# Visit Vault

An offline-first iOS app for field agents to log and sync shop visits, built with Swift, SwiftUI, and SwiftData.

## Run

Requires Xcode 27.3 or a version that supports the included project format, an installed iOS simulator runtime, and Python 3.

From the repository root, run

```sh
./scripts/run-simulator.sh
```

The script selects an available iPhone simulator, builds the app, and launches it. You can also open `VisitVault.xcodeproj` in Xcode, select an iPhone simulator, and press Run.

## Try it

1. Tap the blue **+** button at the bottom right, enter a shop name, choose an outcome, and save.
2. The home screen shows today's visit count and the saved visit cards.
3. The visit starts as Pending. The local endpoint deliberately fails the first attempt. The app retries and displays Synced after success.
4. Close and reopen the app to see that visits remain on the device.

## Structure

- `Models` contains the SwiftData visit model and its outcome and status values.
- `Services` contains local storage and the sync service. The endpoint protocol allows replacing the local stub.
- `ViewModels` owns form validation, loading, and sync actions.
- `Views` contains the two SwiftUI screens.
- `VisitVaultApp.swift` creates the shared dependencies.

Visits are saved before sync begins. Retry times and attempt counts are persisted. Sync runs while the app is active and resumes when it opens again. The local stub simulates upload success and failure without a server.

## Screenshots

| Visit list | Log visit | Empty state |
| --- | --- | --- |
| <img src="docs/screenshots/visit-list.png" width="220" alt="Today's visits"> | <img src="docs/screenshots/log-visit.png" width="220" alt="Log visit form"> | <img src="docs/screenshots/empty-state.png" width="220" alt="Empty visit list"> |

## App Demo

[Watch the Visit Vault demo](docs/visit-vault-demo.mp4) · [Download MP4](docs/visit-vault-demo.mp4?raw=1)

## Tests

In Xcode, select an iPhone simulator and run the `VisitSyncServiceTests` tests from the Test navigator. They cover a failed upload, the retry delay, and a successful retry using an in-memory store.

## Assignment progress

### Completed

- Two screens to log a visit and see today's visits.
- Shop name, outcome, and note fields with shop name validation.
- Local SwiftData storage that persists across app launches.
- Per-visit sync status, a local endpoint stub, and retry scheduling.
- A visit count, status cards, a floating log button, and an empty state.
- Optional sync tests covering failure, retry timing, and success. Both tests passed on an iPhone 17 simulator.


## What I would do next

Add a manual Retry button for visits that remain pending after repeated failures. Automatic retries would continue while the app is active.

Add editing and deletion for visits, including handling changes made before and after sync. Add an integration test that reopens the persistent store during a pending retry.

For production, use a server that accepts the visit UUID as an idempotency key and schedule background sync where iOS permits it.
