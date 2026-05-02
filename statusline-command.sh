#!/bin/bash
input=$(cat)
model=$(echo "$input" | jq -r '.model.display_name // empty')
effort=$(echo "$input" | jq -r '.effort.level // empty')
dir=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // empty')
dir_name=$(basename "$dir")
branch=$(git --no-optional-locks -C "$dir" symbolic-ref --short HEAD 2>/dev/null || true)
ctx=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
total_input=$(echo "$input" | jq -r '.context_window.current_usage.input_tokens // 0')
total_output=$(echo "$input" | jq -r '.context_window.current_usage.output_tokens // 0')
total_tokens=$((total_input + total_output))
total_k=$(( (total_tokens + 500) / 1000 ))

GRAY=$'\033[90m'
MODEL=$'\033[96m'
EFFORT=$'\033[93m'
FOLDER=$'\033[92m'
BRANCH=$'\033[95m'
CTX=$'\033[91m'
RESET=$'\033[0m'

output=""

if [ -n "$model" ] || [ -n "$effort" ]; then
    output+="${GRAY}[${RESET}"
    if [ -n "$model" ]; then
        output+="${MODEL}${model}${RESET}"
        [ -n "$effort" ] && output+="${GRAY} . ${RESET}${EFFORT}${effort}${RESET}"
    else
        output+="${EFFORT}${effort}${RESET}"
    fi
    output+="${GRAY}] >> ${RESET}"
fi

if [ -n "$dir_name" ]; then
    output+="${FOLDER}${dir_name}${RESET}"
fi

if [ -n "$branch" ]; then
    [ -n "$dir_name" ] && output+="${GRAY} | ${RESET}"
    output+="${BRANCH}${branch}${RESET}"
fi

if [ -n "$ctx" ]; then
    [ -n "$dir_name" ] || [ -n "$branch" ] && output+="${GRAY} | ${RESET}"
    output+="${GRAY}(${CTX}${total_k}k${GRAY}, ${CTX}$(printf '%.0f' "$ctx")%${GRAY})${RESET}"
fi

printf '%b\n' "$output"
