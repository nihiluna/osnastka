#!/usr/bin/env bash
set -euo pipefail

TASK=""
DIR=""
TOP=10
YEAR=""
MIN_CITATIONS=""


while [[ $# -gt 0 ]]; do
  case "$1" in
    --task)
      TASK="${2:-}"
      shift 2
      ;;
    --dir)
      DIR="${2:-}"
      shift 2
      ;;
    --top)
      TOP="${2:-}"
      shift 2
      ;;
    --year)
      YEAR="${2:-}"
      shift 2
      ;;
    --min-citations)
      MIN_CITATIONS="${2:-}"
      shift 2
      ;;
    *)
      echo "Ошибка: неизвестный параметр '$1'" >&2
      exit 1
      ;;
  esac
done


if [[ -z "$TASK" || -z "$DIR" ]]; then
  echo "Использование: $0 --task <basic|authors|keywords> --dir <path> [опции]" >&2
  exit 1
fi

if [[ ! -d "$DIR" ]]; then
  echo "Ошибка: директория '$DIR' не существует" >&2
  exit 1
fi

# Функция чтения всех CSV без заголовков и пустых строк (использует find + xargs + awk)
read_csv_rows() {
  find "$DIR" -type f -name "*.csv" -print0 | xargs -0 -r awk 'FNR > 1 && NF > 0 { print }'
}

case "$TASK" in
  basic)

    csv_count=$(find "$DIR" -type f -name "*.csv" | wc -l | awk '{print $1}')
    echo "Files: $csv_count"

    if [[ "$csv_count" -eq 0 ]]; then
      echo "Publications: 0"
      echo "Journals: - "
      exit 0
    fi

    unique_pubs=$(read_csv_rows | cut -d',' -f1 | sort -u | wc -l | awk '{print $1}')
    echo "Publications: $unique_pubs"

    echo "Journals:"
    read_csv_rows | cut -d',' -f5 | sort -u | awk '{print "   - " $0}'
    ;;

  authors)

    echo "Authors (publications):"
    read_csv_rows | cut -d',' -f1,2 | sort -u | cut -d',' -f2 | sort | uniq -c | sort -nr | head -n "$TOP" | awk '{printf "   %d. %s %d\n", NR, $2, $1}'

    echo ""
    echo "Authors (citations):"
    read_csv_rows | cut -d',' -f1,2,4 | sort -u \
      | awk -F',' '{sum[$2]+=$3} END {for (a in sum) print sum[a], a}' | sort -nr | head -n "$TOP" | awk '{printf "   %d. %s %d\n", NR, $2, $1}'

    echo ""
    echo "Years:"
    read_csv_rows | cut -d',' -f1,3 | sort -u | cut -d',' -f2 | sort | uniq -c | awk '{printf "   %s: %d\n", $2, $1}'
    ;;

  keywords)
    echo "Year=${YEAR:-все}, citations=${MIN_CITATIONS:-0}"

    # Фильтрация в 1 строку awk (передаем параметры через -v)
    filtered_data=$(read_csv_rows | awk -F',' -v y="$YEAR" -v mc="$MIN_CITATIONS" '(y == "" || $3 == y) && (mc == "" || $4 + 0 >= mc + 0) { print }')

    if [[ -z "$filtered_data" ]]; then
      echo "Nothing here"
      exit 0
    fi

    echo ""
    echo "Records:"
    echo "$filtered_data" | cut -d',' -f2- | awk '{printf "   %d. %s\n", NR, $0}'
    echo ""
    echo "Keywords:"
    echo "$filtered_data" | cut -d',' -f1,6 | sort -u | cut -d',' -f2 | sort | uniq -c | sort -nr | head -n 3 | awk '{printf "   %d. %s %d \n", NR, $2, $1}'

    echo ""
    echo "Journals:"
    echo "$filtered_data" | cut -d',' -f1,5 | sort -u | cut -d',' -f2 | sort | uniq -c | sort -nr | head -n 3 | awk '{printf "   %d. %s %d  \n", NR, $2, $1}'
    ;;

  *)
    echo "Error: '$TASK'. Доступны: basic, authors, keywords" >&2
    exit 1
    ;;
esac
