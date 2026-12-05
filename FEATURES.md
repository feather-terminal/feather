# Features

Multiple tabs, listed in a sidebar.
Clicking a tab switches to that tab.
Feather opens with no tabs, showing an empty sidebar and an empty terminal area.
Cmd+T opens a new tab, starting in the current tab's directory, or in the home directory when there is no tab.
Quitting with no tabs open asks nothing, and no snapshot is written while the window holds no tabs.
Tabs have a default name that can be modified by double clicking the name or using the hotkey Cmd+$.
Enter confirms a new name, Escape reverts it.
Tabs have an X icon to close them.
Cmd+W closes the current tab.
Closing a tab shows a popup where the user can Cancel or hit Escape to keep the tab, and click Confirm or hit Return to close it.
Closing the window shows the same popup, naming the number of tabs.
Closing a tab switches to the one before it, or to the one after it when it was the first.
Closing the last tab leaves the window open with no tabs.
A tab shows a blue dot, left of its X, when a command finishes, a running program goes quiet, or the terminal rings the bell while you are looking elsewhere.
The dot disappears as soon as you focus that tab.
The same events post a macOS notification.
Clicking the notification brings Feather forward and switches to that tab.
Only commands running longer than one poll of the terminals, every 10 seconds, count as finished.
A running program counts as quiet after 15 seconds without output, and only if it produced output since you last looked at the tab.
Programs that send a desktop notification themselves, through OSC 9 or OSC 777, are passed straight through.
The tab sidebar can be resized.
The window can be resized.
The window opens filling the screen, leaving the menu bar and the Dock visible.
The terminal uses light mode.
Each tab runs the login shell from $SHELL.
Each tab keeps 2000 lines of scrollback; older output is dropped.
The app has a feather icon.
The app is registered in /Applications, so Spotlight finds it.
Feather snapshots its work to `~/feather_sessions` so nothing is lost: the whole window and every tab on quit, once an hour, and before any tab closes.
Cmd+S asks to snapshot the window right away, naming the number of tabs, and writes nothing when cancelled or when no tab is open.
Typing `/exit` or `/clear` into Claude or Codex snapshots the window first, before the command reaches the agent: both end the agent's current session, and `/clear` immediately starts a new one in the same process.
A snapshot writes new terminal history only when the tab changed since the last one; anything sent to or received from the shell counts as a change.
A tab snapshot records when its tab was last active, which is the last time anything was sent to or received from its shell.
A tab snapshot carries its tab's name, working directory and Claude or Codex session; a content snapshot holds the terminal history alone, as plain text, with trailing blanks trimmed from every line.
A tab is only closed once its snapshot has been written and read back from disk; if that fails the tab stays open and Feather says why.
Cmd+O opens the snapshot browser: window snapshots newest first on the left with their tab count, the tabs of the selected one on the right with their snapshot and last-active times.
Restore Tab appends one tab, Restore All appends every tab of that window, both keeping their names, their directories and their terminal history, and both closing the browser.
A restored tab keeps its identity unless that tab is already open, in which case the restored copy becomes a tab of its own.
A restored tab that was running Claude Code resumes the session with `--fork-session`. A Codex tab starts `codex fork --no-daemon` with its saved session ID. Both preserve the original conversation and say the session is gone when its transcript no longer exists.
A tab keeps snapshotting the last session of the same agent that has a transcript while a restored fork starts; starting an agent without otherwise changing the terminal history still records it.
Codex detection reads metadata from transcripts opened by the tab's shell descendants. Launch Codex with `--no-daemon` so its session belongs to the tab; restored tabs use this mode automatically. An explicit local fork keeps its parent session until the new transcript exists. Shared-server sessions are not guessed from directory or start time, and ambiguous matches are skipped. `CODEX_HOME` inherited by Feather is respected; otherwise Codex history is read from `~/.codex`. Snapshots that did not capture a session ID can restore terminal history only.
Snapshots older than 30 days are deleted at launch, along with the tab and content snapshots nothing references any more.
Nothing is configurable at runtime; font, colours and sizes live in `Sources/Feather/Theme.swift`, and intervals, retention and the snapshot folder in `Sources/FeatherCore/Tuning.swift`.
