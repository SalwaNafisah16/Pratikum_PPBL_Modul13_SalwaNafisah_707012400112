# SiPustaka Mobile - Modul 13

Flutter app built from the Modul 13 practice pattern and the SiPustaka API described in the Modul 11 and Modul 12 reports.

## Run

1. Start the SiPustaka Laravel API on port `8001` and confirm `GET /api/books` works.
2. `lib/config/api_config.dart` is configured for Android Emulator (`10.0.2.2:8001`). For a physical phone, change `host` to the laptop IPv4 address and keep the phone on the same network.
3. From this directory run `flutter pub get`, then `flutter run`.

Android internet permission and cleartext HTTP are enabled for local Laravel development in `android/app/src/main/AndroidManifest.xml`.

## Implemented

- SQLite tables for `session`, `settings`, `books`, `loans`, and sync metadata.
- Login, registration, logout, cached session recovery, and Bearer token requests.
- Public book catalog and detail, authenticated book create/update/delete, and JPG/JPEG/PNG cover upload capped at 2 MB.
- Authenticated loan list, borrowing, return status update, and own-loan deletion.
- Cache-first reads, refresh from API when online, refresh after connectivity returns, last book sync time, and saved light/dark preference.
- Laravel error messages are shown in SnackBars, including 401, 403, 404, 409, and 422.

## API contract assumed

The app follows the report's routes: `POST /auth/register`, `POST /auth/login`, `POST /auth/logout`, public `GET /books` and `GET /books/{id}`, protected CRUD `/books`, public `GET /books/{id}/cover`, and protected CRUD `/loans`. Login should return `access_token` and `user`. If the Laravel project uses different response wrappers, adjust `ApiService` parsing.

