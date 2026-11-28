# Changelog

All notable changes to Feather are documented here. Format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/); this project uses
[Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.3.0]

### Added

- Tabs in the sidebar can be reordered by dragging

## [0.2.0]

### Added

- Settings is now tabbed: Appearance, Keyboard Shortcuts, Snapshots (alphabetical sidebar)
- Keyboard shortcuts for New Tab, Close Tab, Rename Tab, Open Snapshot, Snapshot Window, and
  Settings are reassignable, with conflict detection and an unbind button — changes apply
  immediately, no restart needed
- The UI font (used in Settings and the sidebar's tab names) is configurable via the system Font
  Panel, independent of the terminal's own font — also applies immediately
- Snapshot storage location is configurable from Settings, and automatic hourly snapshots can be
  turned off

### Removed

- The old snapshot-store migration script, which no longer applied

### Fixed

- A tab's Settings content could render with no clickable area under it, due to an Auto Layout
  ambiguity that resolved its height to zero

## [0.1.0]

Initial tagged release.
