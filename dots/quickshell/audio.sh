#!/usr/bin/env bash

get_audio_info() {
  volume=$(amixer get Master 2>/dev/null | grep -o '[0-9]*%' | head -1 | tr -d '%')
  mute_status=$(amixer get Master 2>/dev/null | grep -o '\[on\]\|\[off\]' | head -1)

  volume=${volume:-50}
  mute_status=${mute_status:-"[on]"}

  if [ "$mute_status" = "[off]" ]; then
    muted_bool="true"
  else
    muted_bool="false"
  fi

  echo "{\"volume\": $volume, \"muted\": $muted_bool}"
}

while true; do
  get_audio_info
  sleep 2
done
