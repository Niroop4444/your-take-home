# Field Visits

Android and iOS Flutter app. Developed with Flutter 3.35.6 and Dart 3.9.2. Use a Gradle-compatible JDK such as 17 or 21. Java 25 fails with the included Gradle wrapper.

Run `flutter pub get` and `flutter run`. Default demo mode uses a local Dio interceptor. A network interface must be available to trigger it, but it only writes a receipt in SQLite. Online describes interface availability and does not guarantee server reachability.

## Exercise real HTTP on an Android emulator

1. Run `dart run tool/server.dart` on the development computer.
2. In another terminal run `flutter run --dart-define=API_URL=http://10.0.2.2:8080`. Debug Android permits HTTP to the emulator host and loopback.
3. Disable Wi-Fi and mobile data. Submit a visit and reopen the app. Check that it remains pending.
4. Reconnect and open http://127.0.0.1:8080/visits on the host. Check that each new visit appears once. The test server stores visits in memory and resets on restart.
5. Stop the server and submit another visit while connected. Restart the server and tap Sync now to retry.

Use synthetic data. Use separate app installs for separate endpoints. Previously acknowledged visits are not uploaded again when switching endpoints.

## Storage and delivery

SQLite commits a UUID and pending status before the dashboard refreshes. Local calendar boundaries define today. Failed visits count toward Total and have a separate row badge. Sync scans pending and failed rows across all dates, oldest first. Startup, resume, saves, network changes, manual sync and a one-minute foreground timer trigger delivery. The OS may suspend the app. Relaunch or resume continues the queue.

PUT /visits/{id} carries id, shop, notes, outcome (successful, uninterested, closed or followUp), and time (Unix milliseconds). The API must deduplicate by id and acknowledge durable writes with 200, 201 or 204. A crash between acknowledgement and the SQLite update can cause replay. A transport failure, rate limit or server outage stops the current pass. Failed visits remain retryable.

## Verification and deployment

Run `flutter analyze` and `flutter test`. Tests use SQLite via FFI. Before distribution configure a durable HTTPS backend, authentication, application identifiers and signing. Neither mock authenticates agents. Local data is scoped to the installation and retained until app data is cleared. No agent switching or OS background worker is configured.

## MVVM structure

- `lib/main.dart` starts Flutter and Riverpod.
- `lib/app/` contains the application theme, database initialization and provider wiring.
- `lib/domain/models/` defines Visit, Outcome and Status.
- `lib/data/` separates local SQLite access, remote Dio requests, sync queue processing and the shared visit repository.
- `lib/ui/dashboard/` groups the dashboard view, its view model and reusable visit tile.
- `lib/ui/add_visit/` groups the form view and its view model.

Views handle layout, input, navigation and messages. The add-visit view model validates and submits through the repository. A local commit updates the repository version, which refreshes the dashboard query independently of connectivity. The dashboard view model exposes counts, loading state and sync actions. The repository owns connectivity monitoring and queue scheduling across both screens.
