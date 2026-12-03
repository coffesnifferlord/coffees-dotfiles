#!/bin/bash
# Auto-heal for ZEB-THUNDER PRO: if profile is not A2DP (e.g. after wireplumber restart),
# reconnect to renegotiate A2DP and restore defaults. Safe to run anytime.
set -u
MAC="41:42:FF:F5:2B:58"
BT_CARD="bluez_card.41_42_FF_F5_2B_58"
A2DP_SINK="bluez_output.41_42_FF_F5_2B_58.1"
BUILTIN_SRC="alsa_input.pci-0000_00_1f.3.analog-stereo"

# wait up to 8s for wireplumber/pipewire to be ready
for i in $(seq 1 8); do
  if pactl info >/dev/null 2>&1 && pactl list cards >/dev/null 2>&1; then break; fi
  sleep 1
done

# Check current bluetooth profile; if already A2DP, just ensure defaults
CUR=$(pactl list cards 2>/dev/null | grep -A2 "bluez_card.41" | grep "Active Profile" | head -1 | awk '{print $NF}')
if [ "$CUR" = "a2dp-sink" ]; then
  pactl set-default-sink "$A2DP_SINK" >/dev/null 2>&1
  pactl set-default-source "$BUILTIN_SRC" >/dev/null 2>&1
  exit 0
fi

# Not in A2DP: try to set profile directly first (covers case where A2DP is available but not selected)
pactl set-card-profile "$BT_CARD" a2dp-sink >/dev/null 2>&1 && sleep 2
CUR=$(pactl list cards 2>/dev/null | grep -A2 "bluez_card.41" | grep "Active Profile" | head -1 | awk '{print $NF}')
if [ "$CUR" = "a2dp-sink" ]; then
  pactl set-default-sink "$A2DP_SINK" >/dev/null 2>&1
  pactl set-default-source "$BUILTIN_SRC" >/dev/null 2>&1
  exit 0
fi

# A2DP not available (only HFP) -> reconnect to force A2DP renegotiation
bluetoothctl disconnect "$MAC" >/dev/null 2>&1; sleep 2
bluetoothctl connect "$MAC" >/dev/null 2>&1; sleep 3
pactl set-card-profile "$BT_CARD" a2dp-sink >/dev/null 2>&1
pactl set-default-sink "$A2DP_SINK" >/dev/null 2>&1
pactl set-default-source "$BUILTIN_SRC" >/dev/null 2>&1
pactl set-sink-volume "$A2DP_SINK" 60% >/dev/null 2>&1
exit 0
