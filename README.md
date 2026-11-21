# Feather

A minimal macOS terminal: a sidebar of tabs, and nothing else. Terminal emulation comes from
[SwiftTerm](https://github.com/migueldeicaza/SwiftTerm); Feather is the window around it.

Nothing is configurable at runtime by design — font, colours and sizes live in
`Sources/Feather/Theme.swift`, and are changed by editing that file and rebuilding.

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

## Migrating an old snapshot store

Snapshots written before terminal history moved to plain text still load as they are. To convert
them in place — metadata onto the tab snapshot, history into a `.txt` — quit Feather and run:

```bash
swift scripts/migrate-snapshots.swift --apply
```

It is a dry run without `--apply`, backs `~/feather_sessions` up first unless told `--no-backup`,
and can be rerun.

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
