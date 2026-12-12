# Packages — why each one is in pubspec.yaml

Checked on pub.dev in December 2026. "Points" are pub points out of 160. "Released" is the date of the exact version in `pubspec.lock`.

| Package | Version | Publisher | Released | Platforms | Points | Direct dependencies |
|---|---|---|---|---|---|---|
| http | 1.7.0 | dart.dev | 2026-12-10 | Android, iOS, Web, Windows, macOS, Linux | 160 | async, http_parser, meta, web |
| provider | 6.1.6 | dash-overflow.net | 2026-12-10 | Android, iOS, Web, Windows, macOS, Linux | 150 | flutter, nested, collection |
| shared_preferences | 2.5.6 | flutter.dev | 2026-10-05 | Android, iOS, Web, Windows, macOS, Linux | 160 | flutter + 6 platform packages |
| flutter_secure_storage | 11.2.0 | steenbakker.dev | 2026-09-16 | Android, iOS, Web, Windows, macOS, Linux | 160 | flutter, meta + 5 platform packages |
| path_provider | 2.1.6 | flutter.dev | 2026-06-15 | Android, iOS, Windows, macOS, Linux | 160 | flutter + 5 platform packages |
| url_launcher | 6.3.3 | flutter.dev | 2026-10-02 | Android, iOS, Web, Windows, macOS, Linux | 160 | flutter + 7 platform packages |
| image_picker | 1.2.4 | flutter.dev | 2026-10-06 | Android, iOS, Web, Windows, macOS, Linux | 160 | flutter + 7 platform packages |
| permission_handler | 13.1.1 | baseflow.com | 2026-12-07 | Android, iOS, Web, Windows | 160 | flutter, meta + 5 platform packages |
| package_info_plus | 10.2.2 | fluttercommunity.dev | 2026-10-01 | Android, iOS, Web, Windows, macOS, Linux | 150 | flutter, http, path, ffi, win32, web, clock, meta + 2 more |
| cupertino_icons | 1.0.9 | flutter.dev | 2026-03-25 | Android, iOS, Web, Windows, macOS, Linux | 160 | none |
| flutter_lints (dev) | 6.0.0 | flutter.dev | 2025-05-27 | all (analysis only) | 160 | lints |

## Verdicts (one sentence each)

- **http** — keep: the official Dart team client, 160 points, and the only package my `ApiClient` needs to talk to Open Library, MockAPI and dummyjson.
- **provider** — keep: a Flutter Favorite used by the course; 150 points is fine because it only misses points on documentation style, not on code.
- **shared_preferences** — keep: the Flutter team's standard key-value store for dark mode, the default filter and the photo path.
- **flutter_secure_storage** — keep: puts the login token in the iOS Keychain / Android Keystore instead of plain prefs; 160 points and updated in September 2026.
- **path_provider** — keep: gives the documents folder for the offline cache and the profile photo, so nothing user-visible lives in the temporary folder.
- **url_launcher** — keep: opens the Open Library page in the browser; I check the bool it returns.
- **image_picker** — keep: the Flutter team's camera picker for the profile photo.
- **permission_handler** — keep: lets me ask for the camera at the tap and handle "permanently denied"; it doesn't support Linux/macOS, which is fine because the app is Android/iOS.
- **package_info_plus** — keep: shows version and build number on the About screen; it pulls in the most dependencies, but they are all well-known and it's a Flutter Favorite.
- **cupertino_icons** — keep (could remove): added by `flutter create`, has no dependencies; the app uses Material icons, so it's a candidate to drop later.
- **flutter_lints** — keep: dev-only, the lint rules behind `flutter analyze` (plus `unawaited_futures` and `avoid_print` in `analysis_options.yaml`).
