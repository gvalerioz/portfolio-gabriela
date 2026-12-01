#!/usr/bin/env bash
erro=0

for arquivo in $(find . -name "*.html" -not -path "./node_modules/*"); do
  for url in $(grep -oE '(href|src)="[^"]*"' "$arquivo" | sed -E 's/^(href|src)="//; s/"$//'); do
    case "$url" in
      \#*|mailto:*|tel:*|"") continue ;;
      http*)
        code=$(curl -s -o /dev/null -L -A "Mozilla/5.0" --max-time 15 -w "%{http_code}" "$url")
        if [ "$code" -ge 400 ] || [ "$code" -eq 000 ]; then
          echo "::error::URL inválida ($code): $url em $arquivo"
          erro=1
        fi ;;
      *)
        caminho="$(dirname "$arquivo")/$url"
        if [ ! -e "$caminho" ]; then
          echo "::error::Caminho inválido: $url em $arquivo"
          erro=1
        fi ;;
    esac
  done
done

exit $erro