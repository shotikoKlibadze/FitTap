#!/bin/bash
# PreToolUse (Bash): branch-aware commit guard.
# - On a protected branch (main/master), or when the branch can't be read: escalate `git commit`
#   to a permission prompt — the user's "yes" IS the explicit approval.
# - On any other (feature) branch: commits pass; that is the team workflow (one branch per ticket).
# Rule source: CLAUDE.md §6 "Branches and commits".
PROTECTED_BRANCHES='^(main|master)$'

input=$(cat)
cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // empty')
cwd=$(printf '%s' "$input" | jq -r '.cwd // empty')

printf '%s' "$cmd" | grep -Eq '(^|[;&|[:space:]])git([[:space:]]+-[^[:space:]]+([[:space:]]+[^-[:space:]][^[:space:]]*)?)*[[:space:]]+commit([[:space:]]|$)' || exit 0

# `git -C <dir> commit` → read the branch there; otherwise the command's working directory.
dir=$(printf '%s' "$cmd" | sed -nE 's/.*git[[:space:]]+-C[[:space:]]+("([^"]+)"|([^[:space:]]+)).*/\2\3/p' | head -1)
[[ -z "$dir" ]] && dir="${cwd:-${CLAUDE_PROJECT_DIR:-.}}"
[[ "$dir" != /* && -n "$cwd" ]] && dir="$cwd/$dir"
branch=$(git -C "$dir" symbolic-ref --short -q HEAD 2>/dev/null)

# Switching branches in the same command (`git checkout -b x && git commit`) is judged by the
# branch at hook time, so it fails safe on main.
if [[ -n "$branch" ]] && ! [[ "$branch" =~ $PROTECTED_BRANCHES ]]; then
  exit 0
fi

jq -n --arg b "${branch:-unknown (detached HEAD?)}" '{hookSpecificOutput: {
  hookEventName: "PreToolUse",
  permissionDecision: "ask",
  permissionDecisionReason: ("Project rule: no commits on " + $b + " — work on a ticket branch. Approve only if you explicitly asked for this commit.")
}}'
exit 0
