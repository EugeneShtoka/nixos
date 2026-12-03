#!/usr/bin/env zsh

function gemini-cli-wrapper() {
    PROMPT="$1"
    KEY=$(secret-tool lookup provider gemini key-pair secret)
    GEMINI_API_KEY="$KEY" gemini -p "$PROMPT"
}
