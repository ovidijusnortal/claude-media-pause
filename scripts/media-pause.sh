#!/bin/bash
# Pause system media playback (via media-control) when Claude Code needs attention.
# Usage: media-pause.sh [--if-unfocused] [--after SECONDS] [--cancel]
#   --if-unfocused  skip the pause when the app hosting this session is frontmost
#   --after N       arm a cancellable timer: pause only if the token file is
#                   untouched after N seconds
#   --cancel        invalidate any pending timer (wire to UserPromptSubmit)

[ "$(uname)" = "Darwin" ] || exit 0

PATH=/usr/bin:/bin:/opt/homebrew/bin:/usr/local/bin
TOKEN="${TMPDIR:-/tmp}/claude-idle-pause-token-$(id -u)"

if_unfocused=false
delay=0
while [ $# -gt 0 ]; do
  case "$1" in
    --if-unfocused) if_unfocused=true ;;
    --after) delay=$2; shift ;;
    --cancel) echo cancelled > "$TOKEN"; exit 0 ;;
  esac
  shift
done

command -v media-control >/dev/null 2>&1 || exit 0
command -v jq >/dev/null 2>&1 || exit 0

host_app_focused() {
  front_pid=$(lsappinfo info -only pid "$(lsappinfo front)" 2>/dev/null | grep -o '[0-9]\{1,\}')
  [ -n "$front_pid" ] || return 1
  p=$$
  while [ -n "$p" ] && [ "$p" -gt 1 ]; do
    [ "$p" = "$front_pid" ] && return 0
    p=$(ps -o ppid= -p "$p" 2>/dev/null | tr -d ' ')
  done
  return 1
}

if [ "$delay" -gt 0 ]; then
  T="$(date +%s)-$$"
  echo "$T" > "$TOKEN"
  sleep "$delay"
  [ "$(cat "$TOKEN" 2>/dev/null)" = "$T" ] || exit 0
fi

if $if_unfocused && host_app_focused; then
  exit 0
fi

media-control get 2>/dev/null | jq -e '.playing == true' >/dev/null 2>&1 \
  && media-control pause 2>/dev/null
exit 0
