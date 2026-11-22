# Feather

A minimal macOS terminal: a sidebar of tabs, and nothing else. Terminal emulation comes from
[SwiftTerm](https://github.com/migueldeicaza/SwiftTerm); Feather is the window around it.

Almost nothing is configurable at runtime by design — font, colours and sizes live in
`Sources/Feather/Theme.swift`, and are changed by editing that file and rebuilding. The one
exception is where session snapshots are stored: `Feather` menu → `Settings…` (⌘,) lets you point
it somewhere other than `~/feather_sessions`, which takes effect the next time Feather starts.

## Install

```bash
brew install --cask feather-terminal/feather/feather
```

Or grab `Feather-vX.Y.Z.zip` from the [latest release](https://github.com/feather-terminal/feather/releases/latest),
unzip it, and drag `Feather.app` into `/Applications`. It isn't notarized, so the first launch needs
a right-click → Open to clear Gatekeeper.

## Build and run

```bash
bash scripts/build-app.sh --open
```

This produces `Feather.app` next to the sources. Xcode is not required — Command Line Tools and
Swift 6 are enough.

`--install` copies the bundle to `/Applications` so Spotlight finds it.

See [FEATURES.md](FEATURES.md) for what it does.

## Versioning and releases

Feather uses [Semantic Versioning](https://semver.org/). There's no version to bump in a file — the
app's version is read from git itself at build time:

- `CFBundleShortVersionString` is the nearest `vX.Y.Z` tag (or `X.Y.Z-N-gHASH` for a dev build N
  commits past it).
- `CFBundleVersion` is the total commit count — a plain integer that only ever goes up, regardless
  of tags, per Apple's guidance for that field.

To cut a release: update [CHANGELOG.md](CHANGELOG.md), merge to `main`, then tag it and push the
tag —

```bash
git tag v0.2.0
git push origin v0.2.0
```

Pushing a `v*` tag runs [`release.yml`](.github/workflows/release.yml), which builds the app, zips
it, and publishes it as a GitHub Release. [`ci.yml`](.github/workflows/ci.yml) runs the test suite
on every pull request and push to `main`.

## Commit messages

Commits follow [Conventional Commits](https://www.conventionalcommits.org/): `type: summary`, e.g.
`feat: add tab reordering` or `fix: stop snapshot writes racing on quit`. Common types are `feat`,
`fix`, `docs`, `refactor`, `test`, `build`, `ci`, and `chore`. [`commitlint.yml`](.github/workflows/commitlint.yml)
checks every commit on a pull request against this with [commitlint](https://commitlint.js.org/).
