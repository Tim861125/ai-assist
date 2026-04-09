# MCP 設定指南

`/daily` skill 需要以下 MCP 伺服器才能取得 Google Calendar 和 Gmail 資料。

---

## Google Calendar MCP

### 安裝

```bash
npm install -g @anthropic-ai/mcp-server-google-calendar
```

### OAuth 設定

1. 前往 [Google Cloud Console](https://console.cloud.google.com/)
2. 建立新專案（或使用現有專案）
3. 啟用 **Google Calendar API**
4. 建立 OAuth 2.0 憑證（類型選「桌面應用程式」）
5. 下載 `credentials.json`，存到 `~/.config/flux/google-credentials.json`

### Claude Code 設定

在 `~/.claude/settings.json` 的 `mcpServers` 中加入：

```json
{
  "mcpServers": {
    "google-calendar": {
      "command": "npx",
      "args": ["-y", "@anthropic-ai/mcp-server-google-calendar"],
      "env": {
        "GOOGLE_CREDENTIALS_FILE": "/home/你的用戶名/.config/flux/google-credentials.json",
        "GOOGLE_TOKEN_FILE": "/home/你的用戶名/.config/flux/google-calendar-token.json"
      }
    }
  }
}
```

首次執行時會在瀏覽器開啟 Google 授權頁面，授權後 token 自動儲存。

---

## Gmail MCP

### 安裝

```bash
npm install -g @anthropic-ai/mcp-server-gmail
```

### OAuth 設定

使用與 Google Calendar **相同的 OAuth 憑證**，但需額外啟用 **Gmail API**：

1. 在 Google Cloud Console 啟用 **Gmail API**
2. 同一組 `credentials.json` 可同時使用

### Claude Code 設定

```json
{
  "mcpServers": {
    "gmail": {
      "command": "npx",
      "args": ["-y", "@anthropic-ai/mcp-server-gmail"],
      "env": {
        "GOOGLE_CREDENTIALS_FILE": "/home/你的用戶名/.config/flux/google-credentials.json",
        "GOOGLE_TOKEN_FILE": "/home/你的用戶名/.config/flux/gmail-token.json"
      }
    }
  }
}
```

---

## 完整 settings.json 範例

編輯 `~/.claude/settings.json`：

```json
{
  "mcpServers": {
    "google-calendar": {
      "command": "npx",
      "args": ["-y", "@anthropic-ai/mcp-server-google-calendar"],
      "env": {
        "GOOGLE_CREDENTIALS_FILE": "/home/tim/.config/flux/google-credentials.json",
        "GOOGLE_TOKEN_FILE": "/home/tim/.config/flux/google-calendar-token.json"
      }
    },
    "gmail": {
      "command": "npx",
      "args": ["-y", "@anthropic-ai/mcp-server-gmail"],
      "env": {
        "GOOGLE_CREDENTIALS_FILE": "/home/tim/.config/flux/google-credentials.json",
        "GOOGLE_TOKEN_FILE": "/home/tim/.config/flux/gmail-token.json"
      }
    }
  }
}
```

---

## 驗證是否設定成功

重新啟動 Claude Code 後，輸入：

```
你有辦法讀取我今天的 Google Calendar 行程嗎？
```

若 MCP 設定正確，Claude 會列出今天的行程。

---

## 沒有設定 MCP 也能用嗎？

可以。`/daily` skill 設計了降級機制：
- 若 Google Calendar MCP 未連線 → 略過步驟 5，手動行程請記在 `~/FLUX-Vault/Calendar/`
- 若 Gmail MCP 未連線 → 略過步驟 6，提示用戶手動查看郵件
- Reddit/HN 腳本不需要任何 API key，直接可用

未設定 MCP 時，`/daily` 仍可完成步驟 1-4 和 7-8（約 80% 功能）。
