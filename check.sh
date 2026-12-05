#!/usr/bin/env bash
# Vérifie les URL publiques de urls.txt (code HTTP) et l'expiration TLS de chaque hôte.
# Sortie : rapport.md ; code de retour 1 si au moins un contrôle échoue.
set -uo pipefail
TLS_MIN_DAYS="${TLS_MIN_DAYS:-14}"
fail=0; report=rapport.md; : > "$report"
seen=" "
while read -r url want; do
  [[ -z "${url:-}" || "$url" == \#* ]] && continue
  got=$(curl -s -o /dev/null -w '%{http_code}' --max-time 20 --retry 2 --retry-delay 10 --retry-all-errors "$url" || true)
  if [[ "$got" == "$want" ]]; then echo "- OK $url ($got)" >> "$report"
  else echo "- **ÉCHEC** $url : attendu $want, obtenu ${got:-aucune réponse}" >> "$report"; fail=1; fi
  host=$(sed -E 's#^https://([^/:]+).*#\1#' <<<"$url")
  [[ "$seen" == *" $host "* ]] && continue; seen="$seen$host "
  end=$(timeout 20 openssl s_client -connect "$host:443" -servername "$host" </dev/null 2>/dev/null | openssl x509 -noout -enddate 2>/dev/null | cut -d= -f2)
  if [[ -z "$end" ]]; then echo "- **ÉCHEC** TLS $host : certificat illisible" >> "$report"; fail=1; continue; fi
  exp=$(date -u -d "$end" +%s 2>/dev/null || date -u -j -f "%b %e %T %Y %Z" "$end" +%s)
  days=$(( (exp - $(date +%s)) / 86400 ))
  if (( days < TLS_MIN_DAYS )); then echo "- **ÉCHEC** TLS $host : expire dans $days jours ($end)" >> "$report"; fail=1
  else echo "- OK TLS $host : $days jours" >> "$report"; fi
done < "${1:-urls.txt}"
cat "$report"
exit "$fail"
