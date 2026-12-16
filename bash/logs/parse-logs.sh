#!/usr/bin/env bash
LINES=10
ORDER="up"
DIR=""


while [[ $# -gt 0 ]]; do
    case "$1" in
        -l|--lines)
            LINES="$2"
            shift 2
            ;;
        --lines=*)
            LINES="${1#*=}"
            shift
            ;;
        -o|--order)
            ORDER="$2"
            shift 2
            ;;
        --order=*)
            ORDER="${1#*=}"
            shift
            ;;
        -*)
            echo "Неизвестная опция: $1" >&2
            exit 1
            ;;
        *)
            DIR="$1"
            shift
            ;;
    esac
done


if [[ -z "$DIR" || ! -d "$DIR" ]]; then
    echo "Ошибка: директория не указана или не существует." >&2
    exit 1
fi


if [[ "$ORDER" != "up" && "$ORDER" != "down" ]]; then
    echo "Ошибка: параметр --order должен быть 'up' или 'down'." >&2
    exit 1
fi


REGEX='^\[ (INFO|DEBUG|WARNING|ERROR) \][[:space:]][0-9]{2}:[0-9]{2}:[0-9]{4}[[:space:]](0|[1-9][0-9]*)[[:space:]][a-zA-Z_]*$'

FILTERED_LOGS=$(
    find "$DIR" -type f -name "*.log" -exec cat {} + 2>/dev/null \
    | grep -E "$REGEX" \
    | sort -k3,3nr
)


if [[ -z "$FILTERED_LOGS" ]]; then
    exit 0
fi

if [[ "$ORDER" == "up" ]]; then
    echo "$FILTERED_LOGS" | head -n "$LINES"
else
    echo "$FILTERED_LOGS" | tail -n "$LINES"
fi
