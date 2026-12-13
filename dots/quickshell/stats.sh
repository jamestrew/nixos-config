#!/usr/bin/env bash
# Sample cumulative CPU ticks over a second. Exclude guest ticks (already in user/nice).
export LC_ALL=C
while read -r _ user nice system idle wait irq softirq steal _ < /proc/stat; do
  total=$((user + nice + system + idle + wait + irq + softirq + steal))
  busy=$((total - idle - wait))
  if ((total > previous && previous > 0)); then
    awk -v busy="$((busy - last))" -v total="$((total - previous))" '
      /^MemTotal:/ { mem = $2 }
      /^MemAvailable:/ {
        printf "{\"cpu\":%.1f,\"ram\":%.1f}\n", 100*busy/total, 100*(1-$2/mem)
      }' /proc/meminfo
  fi
  previous=$total last=$busy
  sleep 1
done
