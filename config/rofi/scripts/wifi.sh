#!/usr/bin/env bash
# wifi.sh — Wi-Fi menu: current connection on top, networks with coloured signal, band,
# strength and lock; asks for a password when the network needs one.

theme='
window      { width: 620px; }
mainbox     { children: [ inputbar, message, listview ]; }
listview    { lines: 10; }
message     { padding: 10px 14px; border-radius: 10px; background-color: #181825; }
textbox     { markup: true; }
mode-switcher { enabled: false; }'
notify() { notify-send -a wifi -u low -i network-wireless -h string:x-dunst-stack-tag:wifi "$@"; }
esc() { sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'; }

wlan=$(nmcli -t -f DEVICE,TYPE device | awk -F: '$2=="wifi"{print $1; exit}')

while true; do
  # ── header: what we are connected to right now ──
  state=$(nmcli -t -f WIFI radio)
  cur=$(nmcli -t -f ACTIVE,SIGNAL,FREQ,SSID device wifi 2>/dev/null | awk -F: '$1=="yes"{print; exit}')
  if [ "$state" != "enabled" ]; then
    mesg="<span color='#f38ba8'>󰤭  Wi-Fi is off</span>"
  elif [ -n "$cur" ]; then
    sig=$(cut -d: -f2 <<<"$cur"); freq=$(cut -d: -f3 <<<"$cur" | tr -dc 0-9); ssid=$(cut -d: -f4- <<<"$cur" | esc)
    band=$([ "${freq:-0}" -ge 4900 ] && echo 5 GHz || echo 2.4 GHz)
    ip=$(nmcli -g IP4.ADDRESS device show "$wlan" 2>/dev/null | head -1 | cut -d/ -f1)
    mesg="<span color='#a6e3a1'><b>󰤨  $ssid</b></span>   <span color='#a6adc8'>$sig%  ·  $band${ip:+  ·  $ip}</span>"
  else
    mesg="<span color='#f9e2af'>󰖪  Not connected</span>   <span color='#6c7086'>pick a network below</span>"
  fi

  # ── networks: IN-USE:SIGNAL:SECURITY:FREQ:SSID  (':' inside SSIDs is escaped by nmcli) ──
  rows=$(nmcli -t -e yes -f IN-USE,SIGNAL,SECURITY,FREQ,SSID device wifi list 2>/dev/null |
    sed 's/\\:/\x1f/g' | awk -F: '$5!="" && !seen[$5]++' | sort -s -t: -k1,1r)   # connected one first
  ssids=$(printf '%s\n' "$rows" | cut -d: -f5- | sed 's/\x1f/:/g')
  secs=$(printf '%s\n' "$rows" | cut -d: -f3)
  labels=$(printf '%s\n' "$rows" | sed 's/\x1f/:/g' | awk -F: '
    function esc(t) { gsub(/&/, "\\&amp;", t); gsub(/</, "\\&lt;", t); gsub(/>/, "\\&gt;", t); return t }
    NF {
      ssid = $5; for (i = 6; i <= NF; i++) ssid = ssid ":" $i
      s = $2 + 0
      if      (s > 75) { ic = "󰤨"; c = "#a6e3a1" }
      else if (s > 50) { ic = "󰤥"; c = "#a6e3a1" }
      else if (s > 30) { ic = "󰤢"; c = "#f9e2af" }
      else             { ic = "󰤟"; c = "#f38ba8" }
      f = $4; gsub(/[^0-9]/, "", f); band = (f + 0 >= 4900) ? " 5G" : "2.4G"
      lock = ($3 == "" || $3 == "--") ? " " : "󰌾"
      name = (length(ssid) > 26) ? substr(ssid, 1, 25) "…" : ssid
      pad = sprintf("%-26s", name)
      tag = ($1 == "*") ? "  <span color=\"#a6e3a1\"><b>󰄬 connected</b></span>" : ""
      printf "<span color=\"%s\">%s</span>   %s  <span color=\"#6c7086\">%s  %3d%%  %s</span>%s\n", c, ic, esc(pad), band, s, lock, tag
    }')

  if [ "$state" = "enabled" ]; then toggle="<span color='#f38ba8'>󰤭</span>   Turn Wi-Fi off"
  else toggle="<span color='#a6e3a1'>󰖩</span>   Turn Wi-Fi on"; fi

  idx=$(printf '%s\n' "<span color='#89b4fa'>󰑐</span>   Rescan networks" "$toggle" \
          "<span color='#a6adc8'>󰒓</span>   Network settings" "$labels" |
    rofi -dmenu -i -markup-rows -format i -no-custom -p "󰖩  Wi-Fi" -mesg "$mesg" -theme-str "$theme")
  [ -z "$idx" ] && exit 0

  case "$idx" in
    0) notify "󰑐  Scanning…"; nmcli device wifi rescan 2>/dev/null; sleep 3; continue ;;
    1) if [ "$state" = "enabled" ]; then nmcli radio wifi off; notify "󰤭  Wi-Fi off"
       else nmcli radio wifi on; notify "󰖩  Wi-Fi on"; sleep 3; continue; fi; exit 0 ;;
    2) nm-connection-editor & exit 0 ;;
  esac
  break
done

n=$((idx - 2))
ssid=$(printf '%s\n' "$ssids" | sed -n "${n}p")
security=$(printf '%s\n' "$secs" | sed -n "${n}p")
[ -z "$ssid" ] && exit 0

# known network → just bring it up
if nmcli -g NAME connection show | grep -Fxq "$ssid"; then
  notify "󰤥  Connecting to $ssid…"
  if nmcli connection up id "$ssid" >/dev/null 2>&1; then notify "󰤨  Connected to $ssid"
  else notify -u critical "Could not connect to $ssid" "Try again, or forget it in Network settings"; fi
  exit 0
fi

# new network → ask for the password if it is secured
if [ -n "$security" ] && [ "$security" != "--" ]; then
  safe=$(printf '%s' "$ssid" | esc)
  pass=$(rofi -dmenu -password -p "󰌆  Password" \
    -mesg "<span color='#cba6f7'><b>󰌾  $safe</b></span>   <span color='#6c7086'>$security</span>" \
    -theme-str 'window { width: 520px; } listview { enabled: false; } mainbox { children: [ message, inputbar ]; } message { padding: 10px 14px; border-radius: 10px; background-color: #181825; } textbox { markup: true; } mode-switcher { enabled: false; }')
  [ -z "$pass" ] && exit 0
  notify "󰤥  Connecting to $ssid…"
  out=$(nmcli device wifi connect "$ssid" password "$pass" 2>&1)
else
  notify "󰤥  Connecting to $ssid…"
  out=$(nmcli device wifi connect "$ssid" 2>&1)
fi

if [ $? -eq 0 ]; then
  notify "󰤨  Connected to $ssid"
else
  # don't keep a half-made profile with a wrong password around
  nmcli connection delete id "$ssid" >/dev/null 2>&1
  case "$out" in
    *[Ss]ecrets*|*password*) notify -u critical "Wrong password for $ssid" "Open the Wi-Fi menu and try again" ;;
    *) notify -u critical "Could not connect to $ssid" "$out" ;;
  esac
fi
