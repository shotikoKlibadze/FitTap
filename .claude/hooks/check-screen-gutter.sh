#!/bin/bash
# PostToolUse (Edit|Write): a scroll view's horizontal content margin is the screen gutter, and the gutter is one value.
# Flags a literal .contentMargins(.horizontal, N…) where N isn't the gutter; named constants (an inset, `gutter`) pass.
# Exit 2 sends stderr back to Claude so it fixes the file. Rule source: .claude/skills/screen-layout.
GUTTER=16
f=$(jq -r '.tool_response.filePath // .tool_input.file_path // empty')
[[ "$f" == *.swift && -f "$f" ]] || exit 0

bad=$(grep -nE "\.contentMargins\(\.horizontal, *[0-9.]+" "$f" \
  | grep -vE "\.contentMargins\(\.horizontal, *${GUTTER}([^0-9.]|$)" | cut -d: -f1)

if [[ -n "$bad" ]]; then
  echo "Gutter rule violated in $f at line(s): $(echo $bad | tr ' ' ',')." >&2
  echo "Scrolling screens use .contentMargins(.horizontal, ${GUTTER}, for: .scrollContent); the scroll view adds no margin of its own, and nothing pads the content on top (see the screen-layout skill)." >&2
  exit 2
fi
exit 0
