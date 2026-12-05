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

## License

[MIT](LICENSE)
