#!/usr/bin/env bash
set -euo pipefail

# Shared by the Quickshell and Eww bars. Weather data is from Open-Meteo.
# https://open-meteo.com/en/licence
city_file="${XDG_CONFIG_HOME:-$HOME/.config}/eww/weather_city"
cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/bar-weather"
cache_file="$cache_dir/open-meteo.json"
cache_duration=600

request() {
  curl --silent --fail --connect-timeout 4 --max-time 10 --get "$@"
}

weather_error() {
  jq -cn --arg condition "$1" \
    '{icon: "", temp: "--", feels_like: "--", humidity: "--", wind: "--", $condition, error: true}'
}

weather_condition() {
  local code=$1 is_day=$2 icon condition
  local clear=" " partly_cloudy=" " fog=" " rain=" " thunderstorm=" "
  if [[ $is_day == 0 ]]; then
    clear=" " partly_cloudy=" " fog=" " rain=" " thunderstorm=" "
  fi

  # WMO weather codes used by Open-Meteo.
  case "$code" in
    0) icon=$clear; condition="Clear sky" ;;
    1) icon=$partly_cloudy; condition="Mainly clear" ;;
    2) icon=$partly_cloudy; condition="Partly cloudy" ;;
    3) icon=" "; condition="Overcast" ;;
    45|48) icon=$fog; condition="Fog" ;;
    51|53|55) icon=$rain; condition="Drizzle" ;;
    56|57) icon=$rain; condition="Freezing drizzle" ;;
    61|63|65) icon=$rain; condition="Rain" ;;
    66|67) icon=$rain; condition="Freezing rain" ;;
    71|73|75|77) icon="󰒷"; condition="Snow" ;;
    80|81|82) icon=$rain; condition="Rain showers" ;;
    85|86) icon="󰒷"; condition="Snow showers" ;;
    95|97) icon=$thunderstorm; condition="Thunderstorms" ;;
    96|99) icon=$thunderstorm; condition="Thunderstorms with hail" ;;
    *) icon=""; condition="Unknown conditions" ;;
  esac
  printf '%s\t%s\n' "$icon" "$condition"
}

save_cache() {
  local file
  mkdir -p "$cache_dir" && file=$(mktemp "$cache_dir/.open-meteo.XXXXXX") || return 1
  if jq -cn --arg query "$query" --argjson latitude "$latitude" --argjson longitude "$longitude" \
      --argjson fetched_at "$(date +%s)" --argjson weather "$weather" \
      '{$query, $latitude, $longitude, $fetched_at, $weather}' > "$file" &&
      mv -f -- "$file" "$cache_file"; then
    return 0
  fi
  rm -f -- "$file"
  return 1
}

if [[ ${1:-} != "" && ${1:-} != refresh ]]; then
  echo "Usage: $0 [refresh]" >&2
  exit 2
fi

query=
if [[ -r $city_file ]]; then
  read -r query < "$city_file" || true
  query=${query%$'\r'}
fi
query=${query:-Toronto,CA}

cached=$(jq -ce --arg query "$query" \
  'select(.query == $query and ([.latitude, .longitude, .fetched_at] | all(type == "number")) and .weather.error == false)' \
  "$cache_file" 2>/dev/null) || cached=
if [[ -n $cached && ${1:-} != refresh ]] &&
    weather=$(jq -ce --argjson now "$(date +%s)" --argjson duration "$cache_duration" \
      'select((.fetched_at <= $now) and ($now - .fetched_at < $duration))
      | .weather | select(.forecast | type == "object")' <<< "$cached"); then
  printf '%s\n' "$weather"
  exit 0
fi

if [[ -n $cached ]]; then
  coordinates=$(jq -r '[.latitude, .longitude] | @tsv' <<< "$cached")
else
  search=()
  name=$query
  # Keep OpenWeather's final country code, including city,state,country inputs.
  if [[ $query =~ ^(.+),[[:space:]]*([A-Za-z]{2})$ ]]; then
    name=${BASH_REMATCH[1]}
    search+=(--data-urlencode "countryCode=${BASH_REMATCH[2]^^}")
  fi
  if ! locations=$(request "https://geocoding-api.open-meteo.com/v1/search" \
      --data-urlencode "name=$name" --data-urlencode "count=1" "${search[@]}"); then
    weather_error "Open-Meteo location lookup unavailable"
    exit 0
  fi
  if ! coordinates=$(jq -er '.results[0] | [.latitude, .longitude] | select(all(type == "number")) | @tsv' \
      <<< "$locations" 2>/dev/null); then
    weather_error "Weather location not found"
    exit 0
  fi
fi
IFS=$'\t' read -r latitude longitude <<< "$coordinates"

if ! forecast=$(request "https://api.open-meteo.com/v1/forecast" \
    --data-urlencode "latitude=$latitude" --data-urlencode "longitude=$longitude" \
    --data-urlencode "current=temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code,is_day" \
    --data-urlencode "daily=temperature_2m_min,temperature_2m_max,precipitation_probability_max" \
    --data-urlencode "forecast_days=2" --data-urlencode "timezone=auto" \
    --data-urlencode "temperature_unit=celsius" --data-urlencode "wind_speed_unit=kmh"); then
  weather_error "Open-Meteo weather unavailable"
  exit 0
fi
if ! current=$(jq -er '.current
    | [.temperature_2m, .apparent_temperature, .relative_humidity_2m, .wind_speed_10m, .weather_code, .is_day]
    | select(all(type == "number"))
    | [ (.[0] | trunc), (.[1] | trunc), (.[2] | round), (.[3] | round), .[4], .[5] ]
    | @tsv' <<< "$forecast" 2>/dev/null); then
  weather_error "Open-Meteo returned incomplete weather data"
  exit 0
fi
IFS=$'\t' read -r temp feels_like humidity wind code is_day <<< "$current"
IFS=$'\t' read -r icon condition <<< "$(weather_condition "$code" "$is_day")"
weather=$(jq -c --arg icon "$icon" --arg condition "$condition" \
  --arg temp "$temp" --arg feels_like "$feels_like" --arg humidity "$humidity" --arg wind "$wind" '
  def daily_number($i):
    if type == "array" and (.[$i] | type == "number") then .[$i] | round else null end;
  def day($i): {
    low: (.temperature_2m_min | daily_number($i)),
    high: (.temperature_2m_max | daily_number($i)),
    precipitation: (.precipitation_probability_max | daily_number($i))
  };
  {$icon, $temp, $feels_like, $humidity, $wind, $condition, error: false,
   forecast: (((.daily | objects) // {}) | {today: day(0), tomorrow: day(1)})}
' <<< "$forecast")
save_cache 2>/dev/null || true
printf '%s\n' "$weather"
