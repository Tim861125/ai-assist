#!/usr/bin/env bash
# FLUX 新機器設定腳本
# 用法：bash setup.sh

set -e
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

ok()   { echo -e "${GREEN}✅ $1${NC}"; }
warn() { echo -e "${YELLOW}⚠️  $1${NC}"; }
info() { echo -e "   $1"; }

echo ""
echo "════════════════════════════════════"
echo "  FLUX 個人 AI 助理系統 — 初始設定"
echo "════════════════════════════════════"
echo ""

# ── 1. 檢查 Claude Code ──────────────────────────────
echo "【1/5】檢查 Claude Code..."
if command -v claude &>/dev/null; then
  ok "Claude Code 已安裝（$(claude --version 2>/dev/null || echo '版本未知')）"
else
  warn "Claude Code 未安裝"
  info "macOS / Linux："
  info "  curl -fsSL https://claude.ai/install.sh | bash"
  info "Windows（PowerShell）："
  info "  irm https://claude.ai/install.ps1 | iex"
  echo ""
  read -p "安裝完後按 Enter 繼續，或 Ctrl+C 中止..."
fi

# ── 2. 檢查 Python 3 ─────────────────────────────────
echo ""
echo "【2/5】檢查 Python 3..."
if command -v python3 &>/dev/null; then
  ok "Python 3 已安裝（$(python3 --version)）"
else
  warn "Python 3 未安裝，Reddit / HN 抓取功能將無法使用"
  info "macOS：brew install python3"
  info "Linux：sudo apt install python3"
  info "Windows：https://www.python.org/downloads/"
fi

# ── 3. 建立 FLUX Vault 目錄結構 ──────────────────────
echo ""
echo "【3/5】建立 FLUX Vault..."
VAULT="$HOME/FLUX-Vault"

if [ -d "$VAULT" ]; then
  ok "FLUX Vault 已存在（$VAULT）"
  warn "如果這是舊機器同步過來的，跳過即可"
else
  mkdir -p \
    "$VAULT/daily" \
    "$VAULT/goals" \
    "$VAULT/inbox" \
    "$VAULT/content" \
    "$VAULT/efforts/Areas" \
    "$VAULT/efforts/Projects/meetings" \
    "$VAULT/efforts/Works" \
    "$VAULT/Atlas/Notes/People" \
    "$VAULT/Atlas/Maps" \
    "$VAULT/Atlas/Sources" \
    "$VAULT/Calendar/Journal" \
    "$VAULT/templates" \
    "$VAULT/.obsidian"

  # 複製模板和起始文件（從 repo 複製）
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  if [ -d "$SCRIPT_DIR/vault-defaults" ]; then
    cp -r "$SCRIPT_DIR/vault-defaults/." "$VAULT/"
    ok "FLUX Vault 建立完成，已套用預設內容"
  else
    ok "FLUX Vault 目錄結構建立完成（$VAULT）"
    warn "記得填入你的目標：$VAULT/goals/12wk-current.md"
  fi
fi

# ── 4. 建立憑證目錄 ───────────────────────────────────
echo ""
echo "【4/5】建立 Google 憑證目錄..."
mkdir -p "$HOME/.config/flux"
chmod 700 "$HOME/.config/flux"
ok "憑證目錄已建立（~/.config/flux/，權限 700）"

if [ ! -f "$HOME/.config/flux/google-credentials.json" ]; then
  warn "尚未設定 Google OAuth 憑證（Calendar / Gmail 功能將略過）"
  info "設定方式見：.claude/skills/daily/references/mcp-setup.md"
else
  ok "Google 憑證已存在"
fi

# ── 5. 檢查 MCP 設定 ──────────────────────────────────
echo ""
echo "【5/5】檢查 MCP 設定..."
SETTINGS="$HOME/.claude/settings.json"
if [ -f "$SETTINGS" ] && grep -q "mcpServers" "$SETTINGS" 2>/dev/null; then
  ok "MCP 伺服器已設定（~/.claude/settings.json）"
else
  warn "MCP 伺服器尚未設定（Google Calendar / Gmail 功能將略過）"
  info "在 ~/.claude/settings.json 加入 mcpServers 區塊"
  info "範本見 README.md 安裝步驟 5c"
fi

# ── 完成 ──────────────────────────────────────────────
echo ""
echo "════════════════════════════════════"
echo "  設定完成！"
echo "════════════════════════════════════"
echo ""
echo "下一步："
echo "  1. 用 Obsidian 開啟 ~/FLUX-Vault/ 作為 Vault"
echo "  2. 填入你的目標：~/FLUX-Vault/goals/12wk-current.md"
echo "  3. 進入此目錄啟動 Claude Code："
echo "       cd ~/githubRepo/ai-assist && claude"
echo "  4. 輸入「開工」試試看"
echo ""
echo "  （可選）設定 Google Calendar / Gmail："
echo "       見 .claude/skills/daily/references/mcp-setup.md"
echo ""
