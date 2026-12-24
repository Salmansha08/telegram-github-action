# Changelog

## 1.0.1 - 2026-12-25

### Security

- Fixed a command injection when sending photos or documents. Input values, including the photo caption, were passed through `eval`, so a commit message containing `$(...)` could run commands in the action's container. `v1.0.0` is affected.

### Fixed

- Photo captions can contain spaces, line breaks and special characters.
- Photos can be sent with the default message.
- File names can contain spaces, quotes, `;` and `,`.
- README examples point to `v1.0.1`. The `main` branch they used does not exist.

### Changed

- Paths in `photo` and `document` are used literally. A leading `$GITHUB_WORKSPACE/` still works, but other shell variables, `$(...)` and extra quotes are no longer interpreted.
- This repository's own notification workflow runs on pushes to `master` instead of `main`.

## 1.0.0 - 2026-01-01

First release, rewritten from appleboy/telegram-action as a shell script using `curl` and `jq`, with support for forum topics.
