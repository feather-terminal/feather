# Changelog

All notable changes to Feather are documented here. Format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/); this project uses
[Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added

- A window snapshot is now taken when `/clear` is typed into Claude or Codex, not just `/exit`,
  since `/clear` ends the current agent session and starts a new one in the same process.

### Removed

- The startup cleanup of the `tab_content_snapshots` directory left over by versions prior to
  0.4.0, which no longer applies.

## [0.4.0]

### Changed

- Snapshots no longer capture a tab's terminal transcript — only which agent (Claude/Codex) was
  running, in which directory, under what tab name. Restoring a plain shell tab recreates its
  name and working directory; restoring an agent tab still resumes/forks the session.
- "Open Snapshot" now offers two views: Restore Window (as before, minus scrollback, plus an
  Agent column) and Restore Session — a flat list of every agent session, deduped by session id,
  most-recently-active first.

### Fixed

- Closing a tab, quitting, or otherwise terminating Feather could leave the shell — and anything
  it was running in the foreground, like a `claude` session — running in the background
  indefinitely, orphaned to launchd.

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
