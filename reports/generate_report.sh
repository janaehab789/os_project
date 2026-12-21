#!/bin/bash
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
STATE="$PROJECT_ROOT/data/current_state.json"
PRED="$PROJECT_ROOT/data/predictions.json"
PET="$PROJECT_ROOT/data/pet_status.json"
SECURITY="$PROJECT_ROOT/data/security_status.txt"
HISTORY="$PROJECT_ROOT/data/history.csv"
ALERTS="$PROJECT_ROOT/data/alerts.log"
OUT="$PROJECT_ROOT/reports/system_report.html"
mkdir -p "$PROJECT_ROOT/reports"

if [ ! -s "$STATE" ]; then
  echo "ERROR: No current system state. Start SENSES first."
  exit 1
fi

json_value() {
  awk -F'"' -v key="$2" '$2==key {v=$3; gsub(/[:, ]/,"",v); print v; exit}' "$1" 2>/dev/null
}
json_text() {
  awk -F'"' -v key="$2" '$2==key {print $4; exit}' "$1" 2>/dev/null
}
escape_html() {
  sed -e 's/\&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g' -e 's/"/\&quot;/g' -e "s/'/\&#39;/g"
}
cpu=$(json_value "$STATE" cpu_percent); ram=$(json_value "$STATE" ram_percent)
disk=$(json_value "$STATE" disk_percent); used=$(json_value "$STATE" ram_used_mb)
total=$(json_value "$STATE" ram_total_mb); stamp=$(json_text "$STATE" timestamp)
rx=$(json_value "$STATE" rx_bytes); tx=$(json_value "$STATE" tx_bytes)
mood=$(json_text "$PET" mood); message=$(json_text "$PET" message)
security=$(cat "$SECURITY" 2>/dev/null); [ -n "$security" ] || security="unknown"
generated=$(date '+%Y-%m-%d %H:%M:%S')

{
cat <<EOF
<!DOCTYPE html>
<html lang="en"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>SysPet | System Report</title>
<style>
:root{--bg:#090b12;--panel:#111521;--line:#293044;--text:#edf1f8;--muted:#929bad;--green:#35d38a;--cyan:#35c7e8;--violet:#a78bfa;--amber:#f5a94f;--red:#f06b78}
*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--text);font:14px Inter,Arial,sans-serif;padding:34px}.wrap{max-width:1100px;margin:auto}.top{display:flex;justify-content:space-between;align-items:flex-start;border-bottom:1px solid var(--line);padding-bottom:22px}.brand{color:var(--green);font-weight:800;font-size:22px}.muted{color:var(--muted);font-size:11px}.eyebrow{color:#8791a6;font-size:9px;letter-spacing:1.5px;font-weight:700}.top h1{font-size:28px;margin:18px 0 6px}.stamp{text-align:right;color:var(--muted);font-size:11px;line-height:1.8}.grid{display:grid;grid-template-columns:repeat(4,1fr);gap:13px;margin:22px 0}.card,.section{background:var(--panel);border:1px solid var(--line);border-radius:10px;padding:18px}.card span{color:var(--muted);font-size:10px;letter-spacing:1px}.card strong{display:block;font:500 27px 'Courier New',monospace;margin-top:13px}.card small{display:block;color:var(--muted);font-size:10px;margin-top:7px}.section{margin:15px 0}.section h2{font-size:16px;margin:0 0 14px}.two{display:grid;grid-template-columns:1fr 1fr;gap:14px}.status{display:inline-block;padding:6px 9px;border-radius:5px;background:#163629;color:var(--green);font:10px monospace}.status.alert{background:#3a1b25;color:var(--red)}.status.incomplete{background:#3a2c19;color:var(--amber)}table{width:100%;border-collapse:collapse;font-size:11px}th{text-align:left;color:#8993a8;font-weight:600}td,th{padding:10px 8px;border-bottom:1px solid #252b39}td{color:#c5ccda}tr:last-child td{border:0}.list{padding-left:18px;color:#c5ccda;font-size:11px;line-height:1.9}.empty{color:var(--muted);font-size:11px}.petline{display:flex;align-items:center;gap:15px}.petline img{width:105px;height:105px;object-fit:contain}.petline strong{font-size:16px;text-transform:capitalize}.petline p{color:var(--muted);font-size:11px;line-height:1.6}.footer{border-top:1px solid var(--line);padding-top:15px;margin-top:25px;color:var(--muted);font-size:10px}
@media(max-width:700px){body{padding:16px}.grid{grid-template-columns:repeat(2,1fr)}.two{grid-template-columns:1fr}.top{gap:15px;flex-direction:column}.stamp{text-align:left}}
</style></head><body><main class="wrap">
<header class="top"><div><div class="brand">◈ SysPet</div><div class="eyebrow">LINUX SYSTEM MONITOR</div><h1>System Performance Report</h1><div class="muted">Resource analysis, security and companion status</div></div><div class="stamp">GENERATED<br>$generated<br><br>LAST MEASUREMENT<br>${stamp:-Unavailable}</div></header>
<section class="grid">
<div class="card"><span>CPU USAGE</span><strong>${cpu:---}%</strong><small>Current processor utilization</small></div>
<div class="card"><span>MEMORY</span><strong>${ram:---}%</strong><small>${used:---} MB / ${total:---} MB</small></div>
<div class="card"><span>DISK USAGE</span><strong>${disk:---}%</strong><small>Root filesystem</small></div>
<div class="card"><span>NETWORK RX</span><strong>$(printf '%s' "${rx:-0}" | numfmt --to=iec 2>/dev/null || printf '%s' "${rx:---}")</strong><small>TX: ${tx:---} bytes · cumulative</small></div>
</section>
<div class="two">
<section class="section"><h2>BRAIN · 30-minute forecast</h2><table><tr><th>Resource</th><th>Forecast</th><th>Trend</th><th>Status</th></tr>
EOF
  if [ -s "$PRED" ]; then
    for resource in cpu ram disk; do
      forecast=$(awk -F'"' -v r="$resource" '$2==r {inside=1} inside && $2=="predicted_30m" {v=$4; exit} END{print v}' "$PRED")
      trend=$(awk -F'"' -v r="$resource" '$2==r {inside=1} inside && $2=="trend" {print $4; exit}' "$PRED")
      state=$(awk -F'"' -v r="$resource" '$2==r {inside=1} inside && $2=="predicted_status" {print $4; exit}' "$PRED")
      printf '<tr><td>%s</td><td>%s%%</td><td>%s</td><td>%s</td></tr>\n' "$resource" "${forecast:---}" "${trend:---}" "${state:---}"
    done
  else
    echo '<tr><td colspan="4" class="empty">Predictions are not available. Run BRAIN.</td></tr>'
  fi
cat <<EOF
</table></section>
<section class="section"><h2>PET · Squirrel status</h2><div class="petline"><img src="assets/squirrel-${mood:-happy}.png" alt="SysPet squirrel"><div><strong>${mood:-Unavailable}</strong><p>$(printf '%s' "${message:-No PET message available}" | escape_html)</p></div></div></section>
</div>
<section class="section"><h2>GUARD DOG · Security</h2><span class="status $( [ "$security" = "alert" ] && echo alert || { [ "$security" = "incomplete" ] && echo incomplete; } )">$(printf '%s' "$security" | tr '[:lower:]' '[:upper:]')</span><p class="muted">Security status from the latest GUARD DOG run.</p></section>
<div class="two"><section class="section"><h2>Recent alerts</h2>
EOF
  if [ -s "$ALERTS" ]; then
    echo '<ul class="list">'
    tail -n 10 "$ALERTS" | while IFS= read -r line; do printf '<li>%s</li>\n' "$(printf '%s' "$line" | escape_html)"; done
    echo '</ul>'
  else
    echo '<p class="empty">No alerts have been recorded.</p>'
  fi
cat <<EOF
</section><section class="section"><h2>Recent monitoring history</h2><table><tr><th>Timestamp</th><th>CPU</th><th>RAM</th><th>Disk</th></tr>
EOF
  if [ -s "$HISTORY" ]; then
    tail -n 10 "$HISTORY" | awk -F',' 'NR>1 && NF>=8 {printf "<tr><td>%s</td><td>%s%%</td><td>%s%%</td><td>%s%%</td></tr>\n",$1,$2,$3,$6}'
  else
    echo '<tr><td colspan="4" class="empty">No history available.</td></tr>'
  fi
cat <<EOF
</table></section></div>
<footer class="footer">SysPet · Linux system monitoring · Report generated by Bash</footer>
</main></body></html>
EOF
} > "$OUT"
echo "Report generated: $OUT"
