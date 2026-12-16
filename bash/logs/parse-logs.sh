#!/usr/bin/env bash

set -euo pipefail

LINES=10
ORDER="up"
DIR=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        -l|--lines)
            if [[ $# -lt 2 ]]; then
                echo "Error: Option $1 requires an argument." >&2
                exit 1
            fi
            LINES="$2"
            shift 2
            ;;
        --lines=*)
            LINES="${1#*=}"
            shift
            ;;
        -o|--order)
            if [[ $# -lt 2 ]]; then
                echo "Error: Option $1 requires an argument." >&2
                exit 1
            fi
            ORDER="$2"
            shift 2
            ;;
        --order=*)
            ORDER="${1#*=}"
            shift
            ;;
        -*)
            echo "Error: Unknown option $1" >&2
            exit 1
            ;;
        *)
            if [[ -z "$DIR" ]]; then
                DIR="$1"
            else
                echo "Error: Unexpected positional argument $1" >&2
                exit 1
            fi
            shift
            ;;
    esac
done

if [[ -z "$DIR" ]]; then
    echo "Error: Logs directory is required." >&2
    exit 1
fi

if [[ ! -d "$DIR" ]]; then
    echo "Error: Directory '$DIR' does not exist." >&2
    exit 1
fi

if ! [[ "$LINES" =~ ^[0-9]+$ ]]; then
    echo "Error: --lines must be a non-negative integer." >&2
    exit 1
fi

if [[ "$ORDER" != "up" && "$ORDER" != "down" ]]; then
    echo "Error: --order must be 'up' or 'down'." >&2
    exit 1
fi

if [[ "$LINES" -eq 0 ]]; then
    exit 0
fi

find "$DIR" -type f -name "*.log" -exec cat {} + 2>/dev/null \
    | LC_ALL=C grep -E '^\[ (INFO|DEBUG|WARNING|ERROR) \][[:space:]]+[0-9]{2}:[0-9]{2}:[0-9]{4}[[:space:]]+(0|[1-9][0-9]*)([[:space:]]+[A-Za-z_]*)?$' \
    | LC_ALL=C awk '{print $5 "\t" $0}' \
    | LC_ALL=C sort -k1,1nr \
    | cut -f2- \
    | if [[ "$ORDER" == "up" ]]; then
        head -n "$LINES"
    else
        tail -n "$LINES"
    fi || true
