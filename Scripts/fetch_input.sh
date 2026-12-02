#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$ROOT"

usage() {
    echo "usage: $0 [day 1-25]" >&2
}

DAY="${1:-}"
if [[ -z "$DAY" ]]; then
    if [[ "$(TZ=America/New_York date +%m)" != "12" ]]; then
        echo "error: no day given and it is not December in the puzzle timezone" >&2
        usage
        exit 2
    fi
    DAY="$((10#$(TZ=America/New_York date +%d)))"
fi

if ! [[ "$DAY" =~ ^[0-9]+$ ]]; then
    echo "error: day must be an integer from 1 to 25, got '$DAY'" >&2
    exit 2
fi

DAY="$((10#$DAY))"
if (( DAY < 1 || DAY > 25 )); then
    echo "error: day must be an integer from 1 to 25, got '$DAY'" >&2
    exit 2
fi

printf -v NN '%02d' "$DAY"

INPUT="Inputs/day${NN}.txt"
SAMPLE="Inputs/day${NN}.sample.txt"
PUZZLE="Puzzles/day${NN}.html"

SKIP_INPUT=0
if [[ -s "$INPUT" ]]; then
    echo "exists: $INPUT (not overwritten)"
    SKIP_INPUT=1
fi

env_session="${AOC_SESSION:-}"
env_user_agent="${AOC_USER_AGENT:-}"

if [[ -f .env ]]; then
    set -a
    # shellcheck disable=SC1091
    . ./.env
    set +a
fi

# Explicit environment variables win over empty values in .env.
if [[ -n "$env_session" ]]; then
    AOC_SESSION="$env_session"
fi
if [[ -n "$env_user_agent" ]]; then
    AOC_USER_AGENT="$env_user_agent"
fi

SESSION="${AOC_SESSION:-}"
SESSION="${SESSION#session=}"
if [[ -z "$SESSION" ]]; then
    echo "error: AOC_SESSION is not set." >&2
    echo "  copy .env.example to .env and paste the 'session' cookie from adventofcode.com" >&2
    exit 1
fi

USER_AGENT="${AOC_USER_AGENT:-}"
if [[ -z "$USER_AGENT" ]]; then
    remote="$(git config --get remote.origin.url 2>/dev/null || true)"
    case "$remote" in
        git@github.com:*) USER_AGENT="github.com/${remote#git@github.com:}" ;;
        https://github.com/*) USER_AGENT="github.com/${remote#https://github.com/}" ;;
        *) USER_AGENT="github.com/local/AdventOfCode2026" ;;
    esac
    USER_AGENT="${USER_AGENT%.git}"
fi

mkdir -p Inputs Puzzles

TMP_INPUT="$(mktemp "${TMPDIR:-/tmp}/aoc-input.XXXXXX")"
TMP_PUZZLE="$(mktemp "${TMPDIR:-/tmp}/aoc-puzzle.XXXXXX")"
TMP_SAMPLE="$(mktemp "${TMPDIR:-/tmp}/aoc-sample.XXXXXX")"
trap 'rm -f "$TMP_INPUT" "$TMP_PUZZLE" "$TMP_SAMPLE"' EXIT

if (( SKIP_INPUT == 0 )); then
    echo "fetching day $DAY input..."
    HTTP_CODE="$(
        curl --silent --show-error --location \
            --connect-timeout 10 --max-time 60 \
            --user-agent "$USER_AGENT" \
            --cookie "session=$SESSION" \
            --output "$TMP_INPUT" \
            --write-out '%{http_code}' \
            "https://adventofcode.com/2026/day/${DAY}/input" || true
    )"

    case "$HTTP_CODE" in
        200) ;;
        404)
            echo "error: day $DAY is not available yet (HTTP 404)" >&2
            exit 1
            ;;
        400 | 401 | 403)
            echo "error: the session cookie was rejected (HTTP $HTTP_CODE)." >&2
            echo "  log in to adventofcode.com again and update AOC_SESSION in .env" >&2
            exit 1
            ;;
        000 | "")
            echo "error: could not reach adventofcode.com (network or TLS failure)" >&2
            exit 1
            ;;
        *)
            echo "error: input request failed (HTTP $HTTP_CODE)" >&2
            exit 1
            ;;
    esac

    if [[ ! -s "$TMP_INPUT" ]]; then
        echo "error: the input response was empty" >&2
        exit 1
    fi

    PREFIX="$(head -c 512 "$TMP_INPUT")"
    if grep -qiE '<!doctype html|<html|please log in' <<< "$PREFIX"; then
        echo "error: received the login page instead of input." >&2
        echo "  log in to adventofcode.com again and update AOC_SESSION in .env" >&2
        exit 1
    fi

    mv "$TMP_INPUT" "$INPUT"
    echo "saved: $INPUT"
fi

if [[ -s "$PUZZLE" ]]; then
    echo "exists: $PUZZLE (not overwritten)"
else
    echo "fetching day $DAY puzzle page..."
    PUZZLE_CODE="$(
        curl --silent --show-error --location \
            --connect-timeout 10 --max-time 60 \
            --user-agent "$USER_AGENT" \
            --cookie "session=$SESSION" \
            --output "$TMP_PUZZLE" \
            --write-out '%{http_code}' \
            "https://adventofcode.com/2026/day/${DAY}" || true
    )"

    if [[ "$PUZZLE_CODE" == "200" && -s "$TMP_PUZZLE" ]]; then
        mv "$TMP_PUZZLE" "$PUZZLE"
        echo "saved: $PUZZLE"
    else
        echo "warning: could not save the puzzle page (HTTP $PUZZLE_CODE)" >&2
    fi
fi

if [[ -s "$SAMPLE" ]]; then
    echo "exists: $SAMPLE (not overwritten)"
elif [[ -s "$PUZZLE" ]]; then
    if python3 "$SCRIPT_DIR/extract_sample.py" "$PUZZLE" > "$TMP_SAMPLE"; then
        if [[ -s "$TMP_SAMPLE" ]]; then
            mv "$TMP_SAMPLE" "$SAMPLE"
            echo "saved: $SAMPLE (first sample block)"
        else
            echo "warning: no sample input found in $PUZZLE; add $SAMPLE manually" >&2
        fi
    else
        echo "warning: could not extract a sample from $PUZZLE; add $SAMPLE manually" >&2
    fi
else
    echo "warning: no puzzle page available, so $SAMPLE was not extracted" >&2
fi
