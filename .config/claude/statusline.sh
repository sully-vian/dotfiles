#!/usr/bin/env sh

set -euo pipefail

INPUT="$(cat)"

SEP="·"
R="$(printf '\033[0m')"
B="$(printf '\033[1m')"
I="$(printf '\033[3m')"
U="$(printf '\033[4m')"

out=""

on_exit() {
    rc=$?
    if [ "$rc" -ne 0 ]; then
        printf "${B}statusline error (%s)$R" "$rc"
    fi
    exit 0
}

trap on_exit EXIT

MODEL="$(echo "$INPUT" | jq -r '.model.display_name // empty')"
[ -n "$MODEL" ] && out="$B$MODEL$R"

H5="$(echo "$INPUT" | jq -r '.rate_limits.five_hour.used_percentage // empty')"
[ -n "$H5" ] && out="$out $SEP h5 $U$H5%$R"

WK="$(echo "$INPUT" | jq -r '.rate_limits.seven_day.used_percentage // empty')"
[ -n "$WK" ] && out="$out $SEP wk $U$WK%$R"

CONFIG="$CLAUDE_CONFIG_DIR/.claude.json"
EMAIL="$(jq -r '.oauthAccount.emailAddress // empty' "$CONFIG")"
ORG="$(jq -r '.oauthAccount.organizationName // empty' "$CONFIG")"
[ -n "$EMAIL" ] && [ -n "$ORG" ] && out="$out $SEP $I$EMAIL$R ($ORG)"

printf "%s" "$out"
