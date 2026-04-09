# FLUX — 個人 AI 助理系統

以 **Claude Code + Obsidian** 為核心的個人生產力系統。每天早上輸入「開工」，AI 自動完成晨間啟動、任務規劃、目標追蹤。

---

## 系統架構

```
Claude Code（AI 引擎）
    ↕ 讀寫                    ↕ MCP
~/FLUX-Vault/             Google Calendar
    ├── daily/                Gmail
    ├── goals/
    ├── efforts/          抓取（無需 API key）
    ├── Atlas/                Reddit
    ├── inbox/                Hacker News
    └── content/
```

---

## 安裝

### 1. 安裝 Claude Code

**macOS / Linux**

```bash
curl -fsSL https://claude.ai/install.sh | bash
```

安裝完後重開終端機，輸入 `claude` 登入 Anthropic 帳號。

**Windows**

```powershell
winget install Git.Git
```

重開 PowerShell 後：

```powershell
irm https://claude.ai/install.ps1 | iex
$claudePath = "$env:USERPROFILE\.local\bin"
$currentPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if ($currentPath -notlike "*$claudePath*") {
  [Environment]::SetEnvironmentVariable("Path", "$currentPath;$claudePath", "User")
}
```

> **訂閱需求：** Claude Code 需要 Claude Pro（$20/月）或以上方案，免費帳號無法使用。

---

### 2. 安裝 Claude Desktop（選用）

Claude Desktop 提供 GUI 介面，內建 Code Tab 功能與 CLI 完全相同，適合不習慣終端機的用戶。

前往官方下載頁面下載對應平台版本：
- macOS：下載 `.dmg` 安裝
- Windows：下載 `.exe` 安裝

登入後點選左側 **Code** 分頁即可使用，效果與 CLI 一致。

---

### 3. Clone 這個 Repository

```bash
git clone <repo-url> ~/githubRepo/ai-assist
cd ~/githubRepo/ai-assist
```

Skills 位於 `.claude/skills/`，Claude Code 在此目錄下啟動時會自動載入。

---

### 4. 安裝 Obsidian

前往 [obsidian.md](https://obsidian.md) 下載安裝（免費）。

開啟 Obsidian 後選擇「Open folder as vault」，指向：

```
~/FLUX-Vault/
```

---

### 5. 設定 Google Calendar 和 Gmail（選用但建議）

這是讓「開工」能自動拉取行程和郵件的關鍵步驟。

#### 5a. 建立 Google OAuth 憑證

1. 前往 [Google Cloud Console](https://console.cloud.google.com/)
2. 建立新專案（例如命名「FLUX」）
3. 左側選單 → **API 和服務** → **已啟用的 API 和服務** → **啟用 API**
   - 搜尋並啟用 **Google Calendar API**
   - 搜尋並啟用 **Gmail API**
4. 左側選單 → **憑證** → **建立憑證** → **OAuth 用戶端 ID**
   - 應用程式類型：**桌面應用程式**
   - 下載 JSON 憑證
5. 將下載的檔案存為：

```bash
mkdir -p ~/.config/flux
mv ~/Downloads/client_secret_*.json ~/.config/flux/google-credentials.json
chmod 600 ~/.config/flux/google-credentials.json
```

#### 5b. 安裝 MCP 伺服器

```bash
npm install -g @anthropic-ai/mcp-server-google-calendar
npm install -g @anthropic-ai/mcp-server-gmail
```

#### 5c. 設定 Claude Code

編輯 `~/.claude/settings.json`，加入 `mcpServers`：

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

> **注意：** 將 `/home/tim/` 換成你實際的 home 路徑。

重新啟動 Claude Code，首次使用時瀏覽器會自動開啟 Google 授權頁面。

---

### 6. 設定目標（首次使用）

編輯 `~/FLUX-Vault/goals/12wk-current.md`，填入你的三大目標：

```markdown
### 目標 1：[你的目標名稱]
為什麼重要：...
Lead 指標：每週 [具體行動] X 次
本週 Work Items：
- [ ] [第一個具體任務]
```

---

## 如何使用

### 啟動 Claude Code

每次使用前，先進入專案目錄啟動 Claude Code：

```bash
cd ~/githubRepo/ai-assist
claude
```

或使用 Claude Desktop：開啟 App → 點選左側 **Code** 分頁 → 切換到 `~/githubRepo/ai-assist` 目錄。

---

### 每天早上：說「開工」

```
你：開工
```

Claude 自動執行 8 步驟晨間啟動（約 3 分鐘）：

| 步驟 | 動作 | 需要 |
|------|------|------|
| 1 | 確認日期與 12WY 週數 | — |
| 2 | 回顧昨天完成與未完成 | FLUX Vault |
| 3 | 查本週目標進度 | FLUX Vault |
| 4 | 同步專案狀態 | FLUX Vault |
| 5 | 拉今日 Google Calendar 行程 | MCP（選用）|
| 6 | 掃描 Gmail 未讀郵件 | MCP（選用）|
| 7 | 抓取 Reddit + HN 熱門內容 | 網路 |
| 8 | 輸出彩色任務清單 + 互動決策 | — |

**輸出範例：**

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
📅 2026-04-09（週四）— 12WY 第 1 週
本週進度：2/5 完成（40%）🔴，還剩 1 天
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

昨日回顧：
✅ 完成：寫完本週第 1 篇文章、聯繫客戶 A
↩️ 待轉移：產品功能更新（未完成）

今日行程：
• 14:00 客戶 B 報價討論（60 分鐘）← 有外部參與者

──────────────────────────────

🟢 立即執行（確認即可）
  1. [電商週報] 廣告信 — 幫你退訂？
  2. [過期任務] 三月份發票整理 — 幫你歸檔？

🟡 需要你決定
  1. 客戶 A 詢問合作細節 — 回覆方向：
     A. 先確認預算範圍
     B. 直接提供完整方案
  2. 今日內容靈感：
     A. HN：Git 指令最佳實踐（1934 分）
     B. Reddit：一人公司 $10K MRR 經驗

🔴 親自處理
  1. 14:00 客戶 B 報價討論 — 輸入「開會準備 客戶B」取得 Playbook
  2. ↩️ 產品功能更新（昨日未完成）

⚪ 今天不動
  1. 等客戶 C 回覆提案（deadline：04/15）
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

**接著的互動流程（5 分鐘清完）：**

```
Claude：先來處理綠色——

1. [電商週報] 幫你退訂？(y/n)
你：y
Claude：✅ 已退訂。

2. [三月份發票] 幫你歸檔？(y/n)
你：y
Claude：✅ 已移至 Works/2026-03/。

Claude：黃色任務——客戶 A 回覆，你選哪個？A 還是 B？
你：A
Claude：✅ 草稿已存入 Gmail 草稿匣。

Claude：今天先從哪個開始？
你：先準備下午的客戶會議
Claude：好，輸入「開會準備 客戶B」我來整理背景資料。
```

---

### 工作中

#### 會議管理

**會前（開會前 10 分鐘）：**

```
你：開會準備 客戶B報價討論
```

Claude 從 Vault 找相關記錄，生成 Playbook：
- 這次要談什麼、會議目標
- 對方公司背景、過去互動記錄
- 建議帶進去的問題

**會後（開完會）：**

```
你：會議總結
```

貼入或口述重點，Claude 整理成：
- 三句話摘要
- 決策事項
- 行動項目表格（含負責人和截止日）

詢問：「行動項目要加入本週 Work Items 嗎？」

---

#### 郵件處理

有郵件需要回覆時（無需開 Gmail）：

```
你：幫我回這封信：[貼上郵件內容或描述情況]
```

Claude 根據郵件內容草擬 2 種回覆方向，你選一個，它幫你完善並儲存。

---

#### 快速記錄想法

任何時候想到什麼，直接說：

```
你：記錄 下午開會時想到的：用 Jobs-to-be-Done 框架重新定義我們的定價
```

Claude 自動存入 `~/FLUX-Vault/inbox/`，不用分類，Daily 時一起清。

想深入討論：

```
你：幫我查 JTBD 框架跟傳統用戶分群的差異是什麼
```

Claude 分析、補充資料、來回討論，最後整理成知識卡片存入 Atlas。

---

#### 內容創作

**不知道寫什麼：**

```
你：今天寫什麼好
```

Claude 從 inbox 和 Atlas 的最新 Statements 整理靈感清單，含建議平台和切入角度。

**有主題，要生成草稿：**

```
你：寫一篇 blog，主題是 JTBD 框架怎麼用在定價
```

Claude 先到知識庫找相關筆記 → 確認格式和長度 → 生成草稿，存入 `content/`。

**已有草稿，要校稿：**

```
你：幫我校稿這篇文章：[貼上內容]
```

Claude 依序檢查：開頭鉤子、結構、冗詞、語氣一致性、結尾行動。

---

### 每週一次：WAM（15 分鐘）

建議每週五或週一執行：

```
你：WAM
```

Claude 自動：
1. 讀取本週所有 daily note，計算完成率
2. 分析未完成原因（找規律，不是批評）
3. 比較最近 3 週趨勢
4. 提出 2-3 個具體建議
5. 規劃下週 Work Items

**輸出範例：**

```
本週回顧（W1）：
完成率：4/5（80%）🟡

✅ 完成：文章 2 篇、客戶聯繫 3 人、社群貼文 1 篇、產品更新
❌ 未完成：客戶提案（拖到下週）

洞察：
1. 內容產出達標，但都在週四週五趕完——建議週二就開始
2. 客戶提案連續兩週 carry-over，可能是範本需要優化

建議下週 Work Items：
□ 提案範本重寫 — 對應目標：客戶開發
□ 文章草稿週二前完成第一版
□ 產品 v1.2 功能確認
□ 聯繫 3 個潛在客戶

確認這份清單嗎？（或告訴我要調整的地方）
```

---

### 可用指令速查

| 說這個 | 功能 |
|--------|------|
| `開工` / `早安` | 8 步驟晨間啟動 |
| `WAM` / `週會` | 週回顧，計算完成率，規劃下週 |
| `開會準備 [會議名]` | 生成會議 Playbook |
| `會議總結` | 整理會議記錄與行動項目 |
| `寫文章` / `寫貼文` | 從知識庫找素材，生成草稿 |
| `今天寫什麼` | 顯示今日內容靈感清單 |
| `校稿 [內容]` | 檢查文章結構、語氣、冗詞 |
| `記錄 [想法]` | 快速存入 inbox |
| `幫我查 [說法]` | AI 核實 + 討論，存成知識卡片 |
| `清 inbox` | 整理 inbox，批次分類到對應資料夾 |

---

### 自訂 Reddit 追蹤版面

編輯 `.claude/skills/daily/scripts/fetch-reddit.py` 中的 `SUBREDDITS` 清單：

```python
SUBREDDITS = [
    "programming",
    "MachineLearning",
    "entrepreneur",
    # 加入你感興趣的版面，例如：
    # "taiwan", "personalfinance", "buildinpublic"
]
```

---

### 任務顏色系統

| 顏色 | 意思 | 你要做的事 |
|------|------|-----------|
| 🟢 綠色 | AI 已擬好行動 | 說 y/n，Claude 直接執行 |
| 🟡 黃色 | AI 備好選項 | 選一個，Claude 幫你完成 |
| 🔴 紅色 | 需要你主導 | 親自處理，Claude 只備料 |
| ⚪ 灰色 | 今天不動 | 等待中，無需處理 |

---

## 知識庫說明（Obsidian Vault）

### 資料夾結構

```
~/FLUX-Vault/
├── daily/              每日 note（YYYY-MM-DD.md）
├── goals/
│   ├── 12wk-current.md 當前 12 週目標
│   └── work-items.md   本週任務清單
├── efforts/
│   ├── Areas/          持續進行的領域（健康、寫作…）
│   ├── Projects/       有截止日的專案
│   └── Works/          完成存檔
├── Atlas/
│   ├── Maps/           MOC 知識地圖
│   ├── Notes/          知識卡片
│   └── Sources/        書籍、文章筆記
├── inbox/              快速捕捉暫存
├── content/            內容草稿
├── templates/          Obsidian 模板
└── Calendar/Journal/   日記
```

### 知識卡片類型（LYT）

| 類型 | 說明 | 最重要 |
|------|------|--------|
| **Statements** | 你自己的洞察和觀點 | ⭐ 最有價值 |
| Things | 概念、工具、框架說明 | |
| Questions | 待探索的問題 | |
| Quotes | 值得記住的引言 | |
| People | 人物筆記 | |

---

## 目標管理：12 Week Year

**核心概念：** 把 12 週當一整年衝刺，創造緊迫感。

**關鍵原則：盯 Lead（你能控制的行動），不盯 Lag（結果）**

- 每天 `開工` → 看到本週進度
- 每週 `WAM` → AI 算分 + 找規律 + 規劃下週
- 12 週結束 → 回顧，重新設定下一輪

**完成率評分：**
- 🟢 ≥ 85% — 達標
- 🟡 65–84% — 警戒，找原因
- 🔴 < 65% — 需調整策略

---

## 工具比較

| 情境 | 推薦 |
|------|------|
| 第一次設定、複雜任務 | Claude Code CLI 或 Desktop Code Tab |
| 每天日常使用 | CLI（終端機輸入觸發詞）|
| 在 Obsidian 裡整理筆記 | Obsidian 直接編輯，Claude 負責讀寫 |
| 行動裝置快速記錄 | 直接新增 `.md` 到 inbox（iCloud 同步）|

---

## 費用

| 項目 | 費用 |
|------|------|
| Claude Pro 訂閱 | $20 USD/月（一般用量夠用）|
| Obsidian | 免費 |
| 合計 | ~$20 USD/月 |

> 重度使用可升 Claude Max $100/月，一般個人用戶 Pro 方案足夠。

---

## 目錄說明

```
ai-assist/
├── CLAUDE.md                          系統說明（Claude 啟動時自動讀取）
├── README.md                          本文件
└── .claude/
    └── skills/
        ├── daily/
        │   ├── SKILL.md               晨間啟動 skill（8 步驟）
        │   ├── scripts/
        │   │   ├── fetch-hn.py        Hacker News 抓取腳本
        │   │   └── fetch-reddit.py    Reddit 抓取腳本（可自訂版面）
        │   └── references/
        │       └── mcp-setup.md       Google MCP 詳細設定指南
        ├── meeting/SKILL.md           會議管理 skill
        ├── wam/SKILL.md               週回顧 skill
        ├── content/SKILL.md           內容創作 skill
        └── capture/SKILL.md           快速捕捉 skill
```

## 換新機器 / 多台電腦使用

### 哪些東西在 GitHub repo 裡（可以直接 clone）

```
ai-assist/
├── CLAUDE.md              ✅ 系統 prompt
├── README.md              ✅ 說明文件
├── TECHNICAL.md           ✅ 技術文件
├── setup.sh               ✅ 新機器設定腳本
└── .claude/skills/        ✅ 所有 Skills 和腳本
    ├── daily/
    ├── meeting/
    ├── wam/
    ├── content/
    └── capture/
```

### 哪些東西不在 repo 裡（需要另外處理）

| 項目 | 路徑 | 怎麼處理 |
|------|------|---------|
| **你的 Vault 資料** | `~/FLUX-Vault/` | 見下方「Vault 同步」|
| **Google OAuth token** | `~/.config/flux/` | 需要在新機器重新授權 |
| **MCP 設定** | `~/.claude/settings.json` | 需要在新機器手動加入 |
| **Claude Code 本身** | `~/.local/bin/claude` | 需要重新安裝 |

> `settings.local.json` 已加入 `.gitignore`，不會被 commit。

---

### 在新機器上的設定步驟

**Step 1：Clone repo**

```bash
git clone <你的 GitHub repo URL> ~/githubRepo/ai-assist
cd ~/githubRepo/ai-assist
```

**Step 2：執行設定腳本**

```bash
bash setup.sh
```

腳本會自動：
- 檢查 Claude Code 是否已安裝
- 檢查 Python 3 是否已安裝
- 建立 `~/FLUX-Vault/` 目錄結構
- 建立 `~/.config/flux/` 憑證目錄

**Step 3：恢復 Vault 資料**（見下方）

**Step 4：重新設定 Google MCP**（選用）

在新機器的 `~/.claude/settings.json` 加入 MCP 設定（見 README 安裝步驟 5c）。
把 `google-credentials.json` 複製到新機器的 `~/.config/flux/`，重啟 Claude Code 後重新走一次瀏覽器授權流程。

---

### Vault 同步（個人資料）

`~/FLUX-Vault/` 是你的知識庫，不在 repo 裡。有幾種同步方式：

**方案 A：iCloud Drive（macOS / iOS，最簡單）**

把 Vault 移入 iCloud：
```bash
mv ~/FLUX-Vault ~/Library/Mobile\ Documents/com~apple~CloudDocs/FLUX-Vault
ln -s ~/Library/Mobile\ Documents/com~apple~CloudDocs/FLUX-Vault ~/FLUX-Vault
```

新機器登入同一個 Apple ID，等 iCloud 同步完成，Vault 就會自動出現。

**方案 B：獨立 Git repo（跨平台，含版本歷史）**

```bash
cd ~/FLUX-Vault
git init
git add .
git commit -m "init vault"
# 推到私有 repo（建議用 private repo，因為是個人資料）
git remote add origin <你的私有 repo URL>
git push -u origin main
```

新機器：
```bash
git clone <私有 repo URL> ~/FLUX-Vault
```

之後每次同步：
```bash
cd ~/FLUX-Vault && git pull && git add . && git commit -m "sync" && git push
```

**方案 C：Syncthing（P2P 同步，完全本地）**

安裝 Syncthing 後，把 `~/FLUX-Vault/` 加入同步目錄，新機器安裝 Syncthing 後配對即可。無需雲端服務。

---

### 沒有 MCP 也可以用嗎？

可以。MCP 是**選用**的，缺少時 skill 會自動降級：

| 功能 | 沒有 MCP 時 |
|------|------------|
| Google Calendar | 略過步驟 5，行程手動記在 Vault |
| Gmail | 略過步驟 6，郵件自己處理 |
| Reddit / HN | 直接用腳本抓，不需要任何 API key |

**沒有 MCP 仍可使用約 80% 的功能。**
