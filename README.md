# claude-media-pause

Claude Code plugin for macOS: automatically pauses whatever is playing on your Mac
(Spotify, Apple Music, browser YouTube, VLC — anything owning the system Now Playing
widget) when Claude Code needs your attention and you're not looking at it.

## Behavior

| Event | What happens |
|---|---|
| Permission prompt or notification | Pauses instantly — but only if the app hosting the session (terminal or Claude desktop app) is **not** the frontmost window |
| A turn finishes (Claude waits for your next prompt) | Pauses after **60 seconds** with no new prompt from you, and only if the window is still unfocused at that moment |
| You submit a prompt | Any pending idle-pause timer is cancelled |

It only ever pauses active playback — it never starts or resumes media.

## Requirements

- macOS 15.4+ (uses [`media-control`](https://github.com/ungive/media-control), which
  works around Apple's MediaRemote lockdown)
- `brew install media-control`
- `jq` (preinstalled on recent macOS; otherwise `brew install jq`)

The hooks silently no-op on other platforms or when `media-control` is missing.

## Install

```
/plugin marketplace add <owner>/claude-media-pause
/plugin install media-pause@claude-media-pause
```

## Tuning

The idle delay is the `--after 60` argument in `hooks/hooks.json`. Remove
`--if-unfocused` from any entry if you want it to pause even while you're looking
at the window.

## How focus detection works

The hook walks its own parent-process chain and checks whether the frontmost
application's PID (via `lsappinfo`) is an ancestor. This makes it host-agnostic:
it works the same whether the session runs in the Claude desktop app, iTerm2,
Terminal, or an IDE terminal. Focus is per-app, not per-window.
