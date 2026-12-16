#!/bin/bash
# shellcheck source=/dev/null
source "${BASE_DIR}/lib/pkg/_common.sh"

# Carrega as configurações
CONFIG_FILE="$(dirname "${BASH_SOURCE[0]}")/config.json"
load_config() {
  if ! command -v jq &> /dev/null; then
    prime_err "jq é necessário para o modo Neo. Instale com: prime install jq"
    return 1
  fi
  if [[ ! -f "$CONFIG_FILE" ]]; then
    prime_err "Arquivo de configuração do Neo não encontrado: $CONFIG_FILE"
    return 1
  fi
}

get_random_message() {
  local category="$1"
  jq -r ".messages.$category[$(( RANDOM % $(jq ".messages.$category | length" "$CONFIG_FILE") ))]" "$CONFIG_FILE"
}

matrix_rain() {
  local speed chars columns lines
  speed=$(jq -r '.effects.rain.speed' "$CONFIG_FILE")
  chars=$(jq -r '.effects.rain.chars' "$CONFIG_FILE")
  columns=$(tput cols)
  lines=$(tput lines)

  clear
  tput civis
  local interrupted=0
  trap 'tput cnorm; interrupted=1' INT TERM

  declare -a drops speeds
  local i x y
  for ((i=0; i<columns; i++)); do drops[i]=-1; speeds[i]=$(( (RANDOM % 3) + 1 )); done

  while true; do
    [[ "$interrupted" -eq 1 ]] && break
    tput cup 0 0
    for ((x=0; x<columns; x++)); do
      for ((y=0; y<lines; y++)); do
        if [ "$y" -eq "${drops[$x]}" ]; then
          echo -en "${CYBER_GREEN}${BOLD}$(tr -dc "$chars" < /dev/urandom | head -c1)${RESET}"
        elif [ "$y" -lt "${drops[$x]}" ] && [ "$y" -gt "$(( ${drops[$x]} - 10 ))" ]; then
          local intensity=$(( 7 - (${drops[$x]} - y) ))
          (( intensity < 2 )) && intensity=2
          echo -en "\033[38;5;${intensity}2m$(tr -dc "$chars" < /dev/urandom | head -c1)${RESET}"
        else
          echo -n " "
        fi
      done
      drops[x]=$(( ${drops[$x]} + ${speeds[$x]} ))
      if [ "${drops[$x]}" -gt "$lines" ]; then
        drops[x]=$(( (RANDOM % 20) - 20 ))
        speeds[x]=$(( (RANDOM % 3) + 1 ))
      fi
    done
    sleep "$speed"
  done
  tput cnorm
}

glitch_effect() {
  local text="$1" glitch_chars duration intensity glitched i j pos char
  glitch_chars=$(jq -r '.effects.glitch.chars' "$CONFIG_FILE")
  duration=$(jq -r '.effects.glitch.duration' "$CONFIG_FILE")
  intensity=$(jq -r '.effects.glitch.intensity' "$CONFIG_FILE")
  for ((i=0; i<intensity; i++)); do
    glitched=${text}
    for ((j=0; j<5; j++)); do
      pos=$((RANDOM % ${#text}))
      char=${glitch_chars:$((RANDOM % ${#glitch_chars})):1}
      glitched=${glitched:0:$pos}${char}${glitched:$((pos+1))}
    done
    echo -en "\r${CYBER_RED}${glitched}${RESET}"
    sleep "$duration"
  done
  echo -e "\r${CYBER_GREEN}${text}${RESET}"
}

show_random_ascii() {
  local art
  art=$(get_random_message "ascii_art")
  echo -e "${CYBER_GREEN}${art}${RESET}"
}

consult_oracle() {
  prime_info "O Oráculo diz:"
  sleep 1
  glitch_effect "$(get_random_message "quotes")"
}

show_neo_help() {
  prime_header "MATRIX MODE" "💊" "${CYBER_RED}"
  prime_usage "neo" "<comando>"
  echo
  prime_section "COMANDOS"
  jq -r '.commands | to_entries[] | "  \(.key): \(.value.description)"' "$CONFIG_FILE" 2>/dev/null \
    | while read -r line; do echo -e "  ${CYBER_GREEN}${line}${RESET}"; done
  prime_examples "neo rain" "neo truth" "neo oracle"
  echo
  prime_info "Saia da chuva com Ctrl+C."
}

run_neo_mode() {
  load_config || return 1
  case "${1:-}" in
    rain|digital-rain|code-rain)
      clear; glitch_effect "$(get_random_message "wake_up")"; sleep 1; matrix_rain ;;
    truth|reveal|enlighten)
      clear; show_random_ascii; sleep 1; glitch_effect "$(get_random_message "truth")" ;;
    train|practice|learn)
      clear; prime_info "$(get_random_message "training")"; sleep 1; glitch_effect "$(get_random_message "training")" ;;
    glitch|bug|error)
      clear; glitch_effect "$(get_random_message "errors")" ;;
    oracle|predict|fortune)
      clear; consult_oracle ;;
    --help|-h|"")
      show_neo_help ;;
    *)
      echo -e "${CYBER_GREEN}$(get_random_message "wake_up")${RESET}"
      sleep 1
      show_neo_help
      ;;
  esac
}
