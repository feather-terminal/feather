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
modules, so an unused `public` symbol is as dead as any other. The compiler cannot see any of this,
since it type-checks a module without knowing who calls it, so the check indexes the whole package
with Periphery instead — expect a couple of minutes, and a rebuild afterwards, because the
index-store flags differ from a plain build.

Its settings are in [`.periphery.yml`](.periphery.yml). `strict: true` makes any finding fail the
run, and `retain_public: false` is what reports unused `public` declarations — Periphery's default,
but the whole point of the gate hangs on it. Three `retain_*` flags suppress findings where a symbol
is genuinely live and merely invisible to static analysis:

- `retain_objc_annotated` — AppKit calls `@objc` members through the Objective-C runtime
  (`#selector` targets, `NSFontManager`'s `changeFont:`, responder-chain actions), so the annotation
  is itself evidence that something off-index calls it.
- `retain_assign_only_properties` — a property that is only written can still be load-bearing:
  `AppDelegate` holds its event monitor and signal source purely to keep them alive, and synthesized
  `Equatable`/`Codable` conformances read stored properties without leaving a reference in the index.
- `retain_unused_protocol_func_params` — a protocol names its parameters for every conformance at
  once, so an individual conformance ignoring one (`CodexSessionReading`'s `workingDirectory`) is
  normal.

## Comments

Comments are a sign that a name is missing, so the configuration and tooling files carry none, and
`python3 scripts/check_comment_policy.py` enforces that:

- **YAML** may carry only the version a pinned action SHA stands for, as
  `uses: owner/repo@<sha> # v1.2.3`. Dependabot rewrites those in step with the SHA it bumps, so
  they cannot drift. The pattern also requires the pin, so a comment on an unpinned ref fails.
- **Python** may carry no comments at all. Explanation belongs in a function or variable name.
- **Shell** may carry nothing but a leading `#!` shebang.

A `#` inside a `run: |` block, a quoted string, a heredoc body, or a `${VAR#prefix}` expansion is
data rather than commentary, and is left alone. Prose that no identifier can carry — why a tool was
chosen, what a setting trades off — belongs in this README or in the commit that introduced it.

## Commit messages

Commits follow [Conventional Commits](https://www.conventionalcommits.org/): `type: summary`, e.g.
`feat: add tab reordering` or `fix: stop snapshot writes racing on quit`. Common types are `feat`,
`fix`, `docs`, `refactor`, `test`, `build`, `ci`, and `chore`. [`commitlint.yml`](.github/workflows/commitlint.yml)
checks every commit on a pull request against this with [commitlint](https://commitlint.js.org/).

## License

[MIT](LICENSE)
