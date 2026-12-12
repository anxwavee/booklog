# TEAM.md — BookLog

I'm doing this lab alone, so I'm the owner of everything and I review my own pull requests.
[TODO: write here what the teacher said about the pair rules (R2/R3) for solo students.]

## What's in the project

I own and review all of these parts:

| Part of the app | What it does |
|---|---|
| `lib/core/api` | ApiClient, errors, reading JSON |
| `lib/core/storage` | token storage, offline cache |
| `lib/core/widgets`, `lib/core/app` | loading/error/empty views, navigation |
| `lib/features/books` | searching books on Open Library |
| `lib/features/diary` | my reading diary on MockAPI |
| `lib/features/auth` | login and the token |
| `lib/features/settings`, `lib/features/about` | settings, profile photo, app info |
| `test/` | all the tests |
| Release | signing, APK, GitHub Releases |

## Where the data comes from

- Books: Open Library — `https://openlibrary.org/search.json` and `https://openlibrary.org/works/{id}.json`
- My diary: MockAPI — `https://6b1d29127373e3cd83ecf86e.mockapi.io/api/v1/entries`
- Login: dummyjson — `https://dummyjson.com/auth/login` (demo account `emilys` / `emilyspass`)

## How I work

- Every change goes on its own branch called `feature/<something>`.
- Nothing goes into `main` without a pull request.
- In each PR I leave a short comment on what I checked (analyze, tests, layer script).
- Commit messages say what actually changed, like "add offline cache for book search" — no "fix" or "final".

## Commits

[TODO: paste the output of `git shortlog -sn` here on defence day.]

## Decisions I made

1. Book search goes through Open Library's own search with a limit of 20, so the app never downloads everything.
2. The login token is only sent to MockAPI. Open Library and dummyjson never see it.
3. All network errors are one sealed class, so if I add a new error the app won't compile until every screen handles it.
4. The last search results are saved in the app's documents folder (not temp), so they're still there after a restart and work offline.
5. Open Library sometimes returns a "redirect" for merged books — the app follows it once to the real book.
6. A diary entry disappears from the list only after the server says it's deleted, not right when I swipe.
7. You can only rate a book if it's marked as "Read" — the rule is a simple function with its own test.
8. Each book page has its own controller that's thrown away when you leave, so a late answer can't crash anything.
