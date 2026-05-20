#!/bin/bash

# Get the folder where this script lives
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
MCP_SERVER_DIR="$SCRIPT_DIR/mcp-server"
MCP_BINARY="$MCP_SERVER_DIR/build/index.js"
CLAUDE_CONFIG="$HOME/Library/Application Support/Claude/claude_desktop_config.json"

clear
echo "============================================"
echo "   Coach Jordan — MCP Installer"
echo "============================================"
echo ""

# ── Check Node.js ────────────────────────────────
if ! command -v node &> /dev/null; then
    echo "✗ Node.js is not installed."
    echo ""
    echo "  Please download and install it from:"
    echo "  https://nodejs.org"
    echo ""
    echo "  Then double-click this installer again."
    echo ""
    read -p "Press Enter to close..."
    exit 1
fi
echo "✓ Node.js $(node --version)"

# ── Check Claude Desktop ─────────────────────────
if [ ! -d "/Applications/Claude.app" ]; then
    echo "✗ Claude Desktop is not installed."
    echo ""
    echo "  Please download it from:"
    echo "  https://claude.ai/download"
    echo ""
    echo "  Then double-click this installer again."
    echo ""
    read -p "Press Enter to close..."
    exit 1
fi
echo "✓ Claude Desktop found"

# ── Build the MCP server ─────────────────────────
echo ""
echo "Building MCP server (this may take a moment)..."
echo ""

cd "$MCP_SERVER_DIR" || { echo "✗ Could not find mcp-server folder."; read -p "Press Enter to close..."; exit 1; }

npm install --silent 2>/dev/null
npm run build 2>/dev/null

if [ ! -f "$MCP_BINARY" ]; then
    echo "✗ Build failed."
    echo ""
    echo "  Try running these commands in Terminal manually:"
    echo "  cd \"$MCP_SERVER_DIR\""
    echo "  npm install"
    echo "  npm run build"
    echo ""
    read -p "Press Enter to close..."
    exit 1
fi
echo "✓ MCP server built"

# ── Update Claude Desktop config ─────────────────
echo ""
echo "Updating Claude Desktop configuration..."

mkdir -p "$HOME/Library/Application Support/Claude"

python3 - "$CLAUDE_CONFIG" "$MCP_BINARY" << 'PYTHON'
import sys, json, os

config_path = sys.argv[1]
mcp_binary  = sys.argv[2]

if os.path.exists(config_path):
    with open(config_path, 'r') as f:
        try:
            config = json.load(f)
        except json.JSONDecodeError:
            config = {}
else:
    config = {}

if 'mcpServers' not in config:
    config['mcpServers'] = {}

config['mcpServers']['coach-jordan'] = {
    'command': 'node',
    'args': [mcp_binary]
}

with open(config_path, 'w') as f:
    json.dump(config, f, indent=2)
PYTHON

if [ $? -ne 0 ]; then
    echo "✗ Could not update Claude Desktop configuration."
    echo ""
    read -p "Press Enter to close..."
    exit 1
fi
echo "✓ Claude Desktop configured"

# ── Done ─────────────────────────────────────────
echo ""
echo "============================================"
echo "   Installation complete!"
echo "============================================"
echo ""
echo "What to do next:"
echo ""
echo "  1. Quit and relaunch Claude Desktop"
echo ""
echo "  2. Create a new Project in Claude Desktop"
echo ""
echo "  3. Paste this as the project system prompt:"
echo ""
echo "     You are Coach Jordan. Your coaching materials"
echo "     are available via the file tools. At the start"
echo "     of each session read identity.md and rules.md"
echo "     to orient yourself, then load other files only"
echo "     as the conversation requires them."
echo ""
read -p "Press Enter to close..."
