export PATH="$HOME/.local/bin:$PATH"

# Hermes Agent function for Obsidian vault (using Grok 3)
hermes-vault() {
  local vault_path="/Users/tar/Library/Mobile Documents/iCloud~md~obsidian/Documents/TARGON"
  local api_key="${XAI_API_KEY:?set XAI_API_KEY in ~/.zshrc.local}"

  if [ -z "$1" ]; then
    echo "Usage: hermes-vault \"your query here\""
    return 1
  fi

  cd "$vault_path" && \
  ~/.hermes/hermes-agent/venv/bin/python \
  ~/.hermes/hermes-agent/run_agent.py \
  --query "$1" \
  --model "grok-3" \
  --base_url "https://api.x.ai/v1" \
  --api_key "$api_key" \
  --max_turns 5
}

# Source local secrets if present (gitignored)
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"
