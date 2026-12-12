# A planted crash and its stack trace (R38)

## What I planted

In `lib/features/books/models/book_summary.dart`, line 20, I replaced the safe read

```dart
editionCount: json.readIntOrNull('edition_count'),
```

with a cast that is wrong on purpose:

```dart
editionCount: (json['edition_count'] as double?)?.toInt(),
```

Open Library sends `edition_count` as a whole number (`"edition_count": 120`), so in Dart it arrives as an `int`, and `as double?` fails.

## The symptom

Real mode (`--dart-define-from-file=env/dev.json`), log in, search "dune": the list never appears and the spinner keeps going. The console shows:

```
[ERROR:flutter/runtime/dart_vm_initializer.cc(40)] Unhandled Exception: type 'int' is not a subtype of type 'double?' in type cast
#0      new BookSummary.fromJson (package:booklog/features/books/models/book_summary.dart:20:44)
#1      new BookSearchPage.fromJson (package:booklog/features/books/models/book_search_page.dart:11:29)
#2      HttpBookRepository.search.<anonymous closure> (package:booklog/features/books/data/http_book_repository.dart:30:30)
#3      parseJson (package:booklog/core/api/json_guard.dart:15:17)
#4      HttpBookRepository.search (package:booklog/features/books/data/http_book_repository.dart:28:20)
<asynchronous suspension>
#5      BookSearchController.load (package:booklog/features/books/state/book_search_controller.dart:63:22)
<asynchronous suspension>
```

## Reading it

- **Message:** `type 'int' is not a subtype of type 'double?' in type cast` — something was cast with `as double?`, but the value was an `int`.
- **First frame in my own code:** `#0 book_summary.dart:20:44` — line 20, column 44 is the `as double?` cast inside `BookSummary.fromJson`. That's where the bug is.
- **The path (read from the bottom up):**
  1. `#5` `BookSearchController.load` asks the repository to search (state layer).
  2. `#4` `HttpBookRepository.search` gets the JSON from Open Library (data layer).
  3. `#3` `parseJson` runs the model's `fromJson`. It turns a `FormatException` into a `BadResponseException`, but a `TypeError` from a cast is not a `FormatException`, so it goes straight through.
  4. `#2` → `#1` `BookSearchPage.fromJson` parses each item of `docs`.
  5. `#0` `BookSummary.fromJson` crashes on `edition_count`.
- **Why the spinner keeps going:** the error is not an `ApiException`, so the controller's `on ApiException catch` doesn't catch it, `load()` stops before setting `isLoading = false`, and the error ends up as "Unhandled Exception".

## The fix

Go back to `json.readIntOrNull('edition_count')`. It reads the value as `num` and converts it with `toInt()` (R14), so `120` and `120.0` both work. A real wrong type throws `FormatException('edition_count')`, which `parseJson` turns into `BadResponseException('search.edition_count')`, and the screen shows "The server sent data the app cannot read." with Retry instead of a stuck spinner.

The habit: never use `as` on JSON values inside `fromJson`; always go through the typed readers in `core/api/json_read.dart`.
