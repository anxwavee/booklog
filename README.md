# BookLog — a Flutter REST client

A reading diary for students who like Letterboxd but for books: search any book on Open Library, then log it with a status, a star rating and a short review.

| ![list](docs/list.png) | ![offline](docs/offline.png) |
|---|---|

## Run it

```
flutter pub get
flutter run --dart-define=USE_FAKES=true            # no network needed
flutter run --dart-define-from-file=env/prod.json   # real Open Library + MockAPI
```

Demo login for the real mode: `emilys` / `emilyspass` (dummyjson). In fake mode any username and password work.

Release APK (arm64): see **Releases** → v1.0.1 — install on any Android phone.

## Architecture (five lines)

- `features/<name>/` — `models/`, `data/` (repository + Http/Fake), `state/` (ChangeNotifier), `ui/` per feature: books, diary, auth, settings, about
- `core/api/` — ApiClient: Uri.https, 10 s timeout, sealed ApiException (6 types), token added only here
- repositories behind interfaces; fakes for tests and demo mode; `main.dart` is the only place that picks Http or Fake
- storage: shared_preferences (settings), flutter_secure_storage (token), JSON file in the documents folder (offline cache)
- `flutter test`: 42 tests — models, error mapping, repositories, controllers, validators, one widget test per list

## Code quality

```
$ flutter analyze
Analyzing booklog...
No issues found! (ran in 1.8s)

$ dart format .
Formatted 87 files (0 changed) in 0.11 seconds.

$ flutter test
00:06 +42: All tests passed!
```

`./tool/check_layers.sh` prints nothing: only `core/api/*` and `*_repository.dart` import `package:http`.

## APIs

- Catalogue: [Open Library](https://openlibrary.org/developers/api) — search and work details (read-only)
- Collection: MockAPI — my diary entries with full create / read / update / delete
- Login: dummyjson `/auth/login`
- Postman requests: `postman/BookLog.postman_collection.json`, screenshots in `docs/`

## Team

| Area | Who |
|---|---|
| Everything (solo lab) | Anel Bakhtygereyeva |

Details in [TEAM.md](TEAM.md).

## Decisions

1. Book search uses Open Library's own query with a limit of 20 and only the fields the list shows, so the app never downloads everything.
2. All network failures are one sealed `ApiException`, and every screen message is an exhaustive switch, so a new error type can't be forgotten.
3. The login token is only sent to MockAPI; Open Library and dummyjson never receive it.
4. The last good search is saved as a JSON file in the documents folder, so it survives a restart and works offline with a banner.
5. Open Library sometimes returns a redirect record for merged books, and the repository follows it once to the real book.
6. A wrong field type in a response becomes `BadResponseException` with the resource and field name (e.g. `work.title`), not a crash.
7. A diary entry disappears from the list only after the server confirms the delete, never just because I swiped.
8. You can only rate a book marked "Read"; the rule is a plain function with its own test.
9. Each book page gets its own controller that is disposed when you leave, so a late answer is ignored instead of crashing.
10. Settings are loaded before `runApp`, so the app never flashes the wrong theme.

## Pre-release checklist

[TODO: the fourteen boxes, ticked with proof, before v1.0.1]
