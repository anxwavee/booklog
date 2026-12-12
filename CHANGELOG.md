# Changelog

All notable changes to BookLog. Versions match the GitHub Releases.

## [1.0.0] - 2026-12-13

### Added
- Login with dummyjson; the token is kept in secure storage and the app opens signed in after a restart.
- Book search on Open Library through its own search, with debounce, pull to refresh and a grid on wide screens.
- Book page with cover, description, subjects, editions and a link to Open Library.
- Offline mode: the last search is saved and shown with an "Offline" banner when there is no internet.
- Reading diary on MockAPI: log a book with status, star rating (half stars), date, review and "liked"; edit and delete with confirmation.
- Filter the diary by status, count badge on the Diary tab, "X read" counter.
- Settings: dark mode, default filter, profile photo from the camera, sign out.
- About screen with version, build mode, environment and host.
- Fake mode (`--dart-define=USE_FAKES=true`) that runs the whole app without network.
