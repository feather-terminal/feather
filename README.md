# Feather

A minimal macOS terminal: a sidebar of tabs, and nothing else. Terminal emulation comes from
[SwiftTerm](https://github.com/migueldeicaza/SwiftTerm); Feather is the window around it.

Nothing is configurable at runtime by design — font, colours and sizes live in
`Sources/Feather/Theme.swift`, and are changed by editing that file and rebuilding.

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
