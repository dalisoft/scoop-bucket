# dalisoft/scoop-bucket

A [Scoop](https://scoop.sh) bucket for Windows.

## Install

```powershell
scoop bucket add dalisoft https://github.com/dalisoft/scoop-bucket
scoop install dalisoft/kap-gpui
```

| App | What it is |
| --- | --- |
| `kap-gpui` | [Kap GPUI](https://github.com/dalisoft/kap-gpui), a screen recorder. For Windows 10 or later, x86-64. |

## Update and remove

Quit Kap from its tray icon first.

| To | Run |
| --- | --- |
| Update Kap | `scoop update` and then `scoop update kap-gpui` |
| Remove Kap | `scoop uninstall kap-gpui` |

Removing Kap keeps your settings and your recordings.

## CI

Everything runs on CircleCI (`.circleci/config.yml`):

- Each push checks the manifests and their downloads.
- Every hour, `scripts/update.sh` looks for a new release of Kap GPUI and puts it
  on a branch. A Windows computer then installs it with Scoop as a test, and
  `main` moves to it, without a PR.
