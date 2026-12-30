#!/bin/zsh
# PreToolUse hook for Bash: blocks `git commit` commands whose message mentions
# "claude" (case-insensitive). File paths such as claude/settings.json are
# allowed outside the message. Anything ambiguous (heredocs, -F, unparseable
# quoting) falls back to blocking on any mention in the command.
# Exit 2 sends the reason on stderr back to Claude and cancels the command.
input=$(cat)
cmd=$(printf '%s' "$input" | /opt/homebrew/bin/jq -r '.tool_input.command // empty')

printf '%s' "$cmd" | grep -Eq '(^|[;&|([:space:]])git[[:space:]]+commit([[:space:]]|$)' || exit 0
printf '%s' "$cmd" | grep -iq 'claude' || exit 0

# Exits 0 only if every mention of "claude" is a plain path outside the message.
only_paths='
import re, shlex, sys
cmd = sys.argv[1]
if "<<" in cmd:
    sys.exit(1)
lex = shlex.shlex(cmd, posix=True, punctuation_chars=True)
lex.whitespace_split = True
lex.commenters = ""
tokens = list(lex)
if any(re.match(r"-[a-zA-Z]*F|--fi", t) for t in tokens):
    sys.exit(1)
for prev, tok in zip([""] + tokens, tokens):
    if "claude" not in tok.lower():
        continue
    is_path = "/" in tok and re.fullmatch(r"[\w.~/][\w.~/-]*", tok)
    is_value = re.fullmatch(r"-[a-zA-Z]*m|--(m|t|au)[a-z]*", prev)
    if is_value or not is_path:
        sys.exit(1)
'
/usr/bin/python3 -I -c "$only_paths" "$cmd" 2>/dev/null && exit 0

echo "Blocked: git commit messages must not mention Claude. Remove the word from the commit message (including any Co-Authored-By line) and retry." >&2
exit 2
