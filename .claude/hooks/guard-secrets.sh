#!/bin/bash
# Keeps API keys out of Claude's context: a key is typed by the user into one git-ignored
# file and never passes through chat or a tool call.
#
#   UserPromptSubmit, argument "prompt":
#     a message containing a key-shaped string is blocked before the model sees it.
#   PreToolUse (Read|Edit|Write|MultiEdit|Grep|Bash|<settings tool>), no argument:
#     1. a tool input containing a key-shaped string is denied;
#     2. reading or writing the secrets file is denied (the user edits it by hand);
#     3. the tool that prints resolved build settings is denied (they include the key).
#
# A guard against accidents, not against a determined bypass.

# --- Project settings: swap these for another project ---
KEY_PATTERN='sk-ant-[A-Za-z0-9_-]{16,}'
SECRET_FILE='Config/Secrets\.xcconfig'
SECRET_FILE_NAME='Config/Secrets.xcconfig'
SETTINGS_TOOL='mcp__xcode__GetTargetBuildSettings'
# Shell commands that may name the secrets file: they show whether it exists, never its text.
HARMLESS='^(git (check-ignore|status|ls-files)|ls|test)( [^;&|<>]*)?$'
# ---

input=$(cat)

if [[ "${1:-}" == prompt ]]; then
  jq -r '.prompt // empty' <<<"$input" | grep -Eq -- "$KEY_PATTERN" || exit 0
  jq -n --arg r "This message contains an API key, so it was not sent. Put the key in $SECRET_FILE_NAME yourself and send the message without it. If the key was already shared anywhere, revoke it and create a new one." \
    '{decision: "block", reason: $r}'
  exit 0
fi

deny() {
  jq -n --arg r "$1" '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "deny", permissionDecisionReason: $r}}'
  exit 0
}

tool=$(jq -r '.tool_name' <<<"$input")
payload=$(jq -c '.tool_input' <<<"$input")

grep -Eq -- "$KEY_PATTERN" <<<"$payload" \
  && deny "The tool input contains an API key. Keys never pass through Claude: the user types the key into $SECRET_FILE_NAME."

[[ "$tool" == "$SETTINGS_TOOL" ]] \
  && deny "Resolved build settings include the API key from $SECRET_FILE_NAME. Ask the user for the one setting you need instead."

if [[ "$tool" == Bash ]]; then
  cmd=$(jq -r '.tool_input.command // empty' <<<"$input")
  grep -Eq -- "$SECRET_FILE" <<<"$cmd" || exit 0
  grep -Eq -- "$HARMLESS" <<<"$cmd" && exit 0
else
  jq -r '.tool_input | .file_path // .path // empty' <<<"$input" | grep -Eq -- "$SECRET_FILE" || exit 0
fi
deny "$SECRET_FILE_NAME holds the API key. Claude neither reads nor writes it; the user edits it by hand."
