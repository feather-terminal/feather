# Feather

A minimal macOS terminal: a sidebar of tabs, and nothing else. Terminal emulation comes from
[SwiftTerm](https://github.com/migueldeicaza/SwiftTerm); Feather is the window around it.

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

## Checks

`bash scripts/test.sh` is the local gate: architecture rules
([ast-grep](https://ast-grep.github.io/)), lint ([SwiftLint](https://realm.github.io/SwiftLint/)),
and the test suite. Pass a filter through to run a subset, e.g. `bash scripts/test.sh AttentionTests`.

`bash scripts/check-unused-symbols.sh` is the dead-code gate, run as a separate CI job because it
needs a full indexed build of its own. It fails if the package declares anything the package never
uses — unreferenced types, functions and properties, declarations that are `public` where internal
would do, and unused imports. Public counts: nothing outside this repository links against these
modules, so an unused `public` symbol is as dead as any other.

## Commit messages

Commits follow [Conventional Commits](https://www.conventionalcommits.org/): `type: summary`, e.g.
`feat: add tab reordering` or `fix: stop snapshot writes racing on quit`. Common types are `feat`,
`fix`, `docs`, `refactor`, `test`, `build`, `ci`, and `chore`. [`commitlint.yml`](.github/workflows/commitlint.yml)
checks every commit on a pull request against this with [commitlint](https://commitlint.js.org/).

## License

[MIT](LICENSE)
