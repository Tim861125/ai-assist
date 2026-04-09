# FLUX 技術文件

## 目錄

1. [系統架構](#1-系統架構)
2. [Claude Code 運作原理](#2-claude-code-運作原理)
3. [Agent Skills 機制](#3-agent-skills-機制)
4. [MCP（Model Context Protocol）](#4-mcpmodel-context-protocol)
5. [Obsidian Vault 作為資料層](#5-obsidian-vault-作為資料層)
6. [資料流](#6-資料流)
7. [腳本系統（Reddit / HN）](#7-腳本系統reddit--hn)
8. [安全性設計](#8-安全性設計)

---

## 1. 系統架構

```
┌─────────────────────────────────────────────────────────┐
│                       使用者介面                          │
│              Claude Code CLI / Desktop Code Tab           │
└────────────────────────┬────────────────────────────────┘
                         │ 自然語言輸入
                         ▼
┌─────────────────────────────────────────────────────────┐
│                    Claude Code 核心                       │
│                                                          │
│  ┌─────────────────┐   ┌──────────────────────────────┐ │
│  │   CLAUDE.md      │   │       Agent Skills           │ │
│  │  （系統 prompt） │──▶│  daily / meeting / wam /     │ │
│  └─────────────────┘   │  content / capture           │ │
│                         └──────────────┬─────────────┘ │
└────────────────────────────────────────┼────────────────┘
                                         │
              ┌──────────────────────────┼────────────────────┐
              │                          │                     │
              ▼                          ▼                     ▼
┌─────────────────────┐   ┌──────────────────────┐  ┌───────────────────┐
│    本地檔案系統       │   │    MCP 伺服器          │  │   外部腳本         │
│   ~/FLUX-Vault/     │   │  Google Calendar MCP  │  │  fetch-hn.py      │
│   （Markdown 檔案）  │   │  Gmail MCP            │  │  fetch-reddit.py  │
└─────────────────────┘   └──────────────────────┘  └───────────────────┘
         │                          │
         ▼                          ▼
┌─────────────────────┐   ┌──────────────────────┐
│      Obsidian        │   │     Google 服務       │
│  （視覺化瀏覽編輯）   │   │  Calendar / Gmail    │
└─────────────────────┘   └──────────────────────┘
```

### 核心元件職責

| 元件 | 職責 | 技術形式 |
|------|------|---------|
| Claude Code | LLM 推理引擎，讀寫本地檔案，執行命令 | CLI 工具（Node.js）|
| CLAUDE.md | 系統級 prompt，每次啟動自動載入 | Markdown 文件 |
| Agent Skills | 封裝工作流的指令集，按需載入 | 資料夾 + SKILL.md |
| FLUX Vault | 結構化知識庫，純 Markdown 存放 | 本地目錄（~/.md 檔案）|
| MCP 伺服器 | 連接外部服務的標準化介面 | 子程序（stdio 通訊）|
| 腳本 | 無需 LLM 的確定性資料抓取 | Python 3 |

---

## 2. Claude Code 運作原理

### 2.1 與一般 AI 助理的差異

一般網頁版 AI（ChatGPT、Claude.ai）運作在沙盒中，只能處理對話視窗內的文字。

Claude Code 以 **CLI 程序**身分運行，擁有與終端機相同的系統權限：

```
網頁版 Claude：
  使用者 ──對話──▶ 瀏覽器沙盒 ──▶ 回答文字

Claude Code：
  使用者 ──對話──▶ Claude Code 程序
                        │
                        ├── 讀取 ~/FLUX-Vault/*.md
                        ├── 寫入 ~/FLUX-Vault/daily/2026-04-09.md
                        ├── 執行 python3 scripts/fetch-hn.py
                        ├── 呼叫 MCP 工具（Google Calendar）
                        └── 回答 + 執行結果
```

### 2.2 Agent Loop（代理循環）

Claude Code 採用 **ReAct 架構**（Reasoning + Acting）：

```
使用者輸入「開工」
       │
       ▼
┌─────────────────────────────────┐
│           Agent Loop             │
│                                  │
│  1. Think：判斷要執行哪個 skill  │◀─────┐
│  2. Act：呼叫工具或執行命令      │      │
│  3. Observe：取得工具回傳結果    │──────┘
│  4. 重複直到任務完成             │
└─────────────────────────────────┘
       │
       ▼
   輸出結果給使用者
```

一次「開工」指令實際觸發約 15-25 次工具呼叫（讀檔、寫檔、執行腳本、MCP 查詢）。

### 2.3 Context Window 管理

Claude 的上下文視窗（Claude Sonnet：200K tokens）在一次對話中共享以下內容：

```
Context Window（200K tokens）
├── 系統 prompt（CLAUDE.md）            ~500 tokens
├── 已啟用 Skills 的 description        ~100 tokens × N skills
├── 被觸發 Skill 的完整 SKILL.md        ~1,000-3,000 tokens
├── MCP 工具描述                         ~2,000-5,000 tokens
├── 對話歷史                             累積增長
└── 工具呼叫結果（讀取的檔案內容等）     最大消耗項
```

Skill 的三層架構正是為了緩解這個問題（見第 3 節）。

---

## 3. Agent Skills 機制

### 3.1 什麼是 Agent Skills

Agent Skills 是 Anthropic 於 2025 年底推出的**開放標準**，讓 AI 工作流可被封裝、版本控制、跨工具複用。

支援的工具：Claude Code、Cursor、VS Code Copilot、Gemini CLI、OpenAI Codex、JetBrains Junie 等 30+ 工具。

### 3.2 Skill 目錄結構

```
.claude/skills/<skill-name>/
├── SKILL.md          必要。封面（YAML）+ 指令（Markdown）
├── scripts/          選用。可執行的腳本，直接呼叫不佔 context
├── references/       選用。參考文件，按需載入
└── assets/           選用。模板、範例
```

### 3.3 SKILL.md 結構解析

```markdown
---
name: daily                        ← Skill 識別名稱
description: 每日工作規劃流程。      ← 觸發判斷依據（關鍵！）
  當用戶說「開工」「早安」時使用。
---

# 每日規劃                          ← 以下是 Skill 的實際指令內容

## 執行步驟
...
```

YAML 封面（`---` 之間的部分）是**封面層**，始終載入到 context 中。
Markdown 內容（`---` 之後）是**指令層**，只有 Skill 被觸發時才載入。

### 3.4 三層漸進式載入（Progressive Disclosure）

```
Layer 1：封面（永遠載入，每個 Skill ~100 tokens）
  └── name + description
  └── Claude 讀這層判斷要不要觸發此 Skill

Layer 2：指令（被觸發時載入，建議 < 500 行）
  └── SKILL.md 的 Markdown 內容
  └── 工作流步驟、決策邏輯、輸出格式

Layer 3：附件（按需查閱，無大小限制）
  └── scripts/     → 執行腳本，不載入 context，直接 subprocess 呼叫
  └── references/  → 按需查閱，不預載
  └── assets/      → 模板，需要時才讀取
```

**效果：** 掛載 17 個 Skills，說「開工」→ 只有 daily Skill 完整載入，其他 16 個只佔封面的 ~1,600 tokens。

### 3.5 Skill 觸發機制

Claude 使用 **語意理解**（而非關鍵字比對）判斷是否觸發 Skill：

```
使用者：「早安，今天想先把事情理一下」
Claude 內部判斷：
  - 比對所有 Skills 的 description
  - "早安" 符合 daily Skill 的觸發詞
  - 語意：整理今天的事情 = 每日規劃
  → 觸發 daily Skill
```

**description 寫法對觸發率的影響：**

| 寫法 | 觸發率（測試數據）|
|------|-----------------|
| `幫助處理日常工作。` | ~20%（太模糊）|
| `每日工作規劃。當用戶說「規劃今天」時使用。` | ~70% |
| `每日工作規劃。當用戶說「開工」「早安」「規劃今天」「daily planning」「今日規劃」時使用。` | ~95% |

結論：description 列出越多觸發情境（中英文），觸發越準確。

---

## 4. MCP（Model Context Protocol）

### 4.1 MCP 是什麼

MCP 是 Anthropic 於 2024 年 11 月發布的**開放標準協議**，定義 AI 如何安全地連接外部工具和資料來源。

類比：
- HTTP 定義瀏覽器如何與 Web 伺服器通訊
- MCP 定義 AI 如何與工具伺服器通訊

### 4.2 MCP 架構

```
Claude Code（MCP Client）
       │
       │  JSON-RPC over stdio
       │
       ▼
MCP Server（子程序）
  例如：google-calendar MCP server
       │
       │  OAuth 2.0 / API Key
       │
       ▼
外部服務（Google Calendar API）
```

MCP Server 以**子程序**方式啟動，Claude Code 透過 **stdio（標準輸入/輸出）** 與其通訊，使用 **JSON-RPC 2.0** 協議。

### 4.3 MCP 通訊流程

```
1. Claude Code 啟動時，依 settings.json 啟動各 MCP Server 子程序

2. Claude 判斷需要 Google Calendar 資料時：
   Claude ──JSON-RPC──▶ google-calendar MCP Server
   {"method": "tools/call", "params": {"name": "list_events", ...}}

3. MCP Server 用 OAuth token 呼叫 Google API：
   MCP Server ──HTTPS──▶ https://www.googleapis.com/calendar/v3/...

4. 結果回傳：
   Google API ──▶ MCP Server ──JSON-RPC──▶ Claude Code

5. Claude 將行程資料整合進回應中
```

### 4.4 Google OAuth 2.0 授權流程

```
首次使用：
  Claude Code 執行「開工」
       │
       ▼
  MCP Server 發現沒有 token
       │
       ▼
  開啟瀏覽器 → Google 授權頁面
       │
  使用者登入並同意授權
       │
       ▼
  Google 發放 access_token + refresh_token
       │
       ▼
  MCP Server 將 token 存入 ~/.config/flux/google-calendar-token.json

後續使用：
  MCP Server 讀取 token → 直接呼叫 API（自動 refresh）
```

Token 存放位置：
```
~/.config/flux/
├── google-credentials.json    OAuth App 憑證（從 Google Cloud Console 下載）
├── google-calendar-token.json 授權 token（自動產生）
└── gmail-token.json           授權 token（自動產生）
```

### 4.5 MCP vs Skills 職責分工

```
問題                   解決方案
─────────────────────  ───────────────
能不能讀 Calendar？  →  MCP（連接工具）
讀到後要怎麼處理？   →  Skills（定義工作流）

能不能收 Gmail？     →  MCP（連接工具）
信件要怎麼分類？     →  Skills（封裝判斷邏輯）
```

---

## 5. Obsidian Vault 作為資料層

### 5.1 為什麼選擇 Obsidian + Markdown

| 需求 | Notion | Obsidian |
|------|--------|----------|
| Claude Code 可直接讀寫 | ✗（需 API）| ✅（本地 .md 檔案）|
| 離線可用 | ✗ | ✅ |
| 純文字，AI 友好 | ✗（HTML/JSON）| ✅（Markdown）|
| 跨平台同步 | 雲端（有延遲）| iCloud / Syncthing（你控制）|
| 版本控制 | ✗ | ✅（Git 或 iCloud 版本）|

核心邏輯：**Claude Code 把 Vault 當成資料庫**。所有讀取、寫入、搜尋都是直接的 filesystem 操作。

### 5.2 Vault 資料架構（ACE + LYT）

```
~/FLUX-Vault/
│
├── Atlas/（知道什麼）
│   ├── Notes/        知識卡片，每則一個 .md，有 frontmatter
│   ├── Maps/         MOC（Maps of Content），知識地圖索引
│   └── Sources/      原始素材（書摘、文章筆記）
│
├── Calendar/（經歷了什麼）
│   └── Journal/      日記，按日期
│
├── Efforts/（在做什麼）
│   ├── Areas/        持續領域（健康、財務、寫作）
│   ├── Projects/     有截止日的專案
│   └── Works/        已完成存檔
│
├── daily/            每日規劃 note，Claude Code 的主要讀寫目標
├── goals/            12 Week Year 目標和 Work Items
├── inbox/            快速捕捉暫存
└── content/          內容草稿
```

### 5.3 知識卡片 Frontmatter 結構

每則 Atlas/Notes 下的筆記都有標準化 frontmatter，讓 Claude 能高效定位和連結：

```yaml
---
up:
  - "[[AI MOC]]"          # 屬於哪個 MOC（向上連結）
collection: Statements    # 筆記類型：Things/Statements/Questions/Quotes/People
related:
  - "[[Claude Code]]"     # 橫向連結
says: "一句話核心觀點"     # 機器可讀的摘要，Claude 搜尋時快速篩選
created: 2026-04-09
source: ""                # 原始來源
---
```

**Claude 的語意搜尋實作：**
Claude Code 實際上是讀取所有 .md 檔案，在 context window 中做文字比對和語意理解，而非向量搜尋。`says` 欄位讓每則筆記的核心觀點可被快速掃描，減少需要完整讀取的檔案數量。

### 5.4 Daily Note 作為系統日誌

每日 note 是整個系統的**時間軸錨點**：

```
~/FLUX-Vault/daily/2026-04-09.md
├── 今日任務清單（彩色分類）
├── 今日行程
├── 本週進度快照
├── 綠色任務執行記錄（Claude 做了什麼）
├── 黃色任務決策記錄（你選了什麼）
└── 明日 carry-over 清單
```

WAM（週回顧）時，Claude 讀取本週所有 daily note，彙整完成率和模式分析。

---

## 6. 資料流

### 6.1 「開工」完整資料流

```
使用者輸入：「開工」
                │
                ▼
    Claude 觸發 daily Skill
                │
    ┌───────────┴────────────────────────────┐
    │           並行資料收集                   │
    ├──▶ 讀取 ~/FLUX-Vault/daily/昨天.md      │
    ├──▶ 讀取 ~/FLUX-Vault/goals/             │
    ├──▶ 讀取 ~/FLUX-Vault/efforts/Projects/  │
    ├──▶ MCP 呼叫 Google Calendar             │
    ├──▶ MCP 呼叫 Gmail                       │
    └──▶ 執行 fetch-hn.py + fetch-reddit.py  │
                │
                ▼
    Claude 整合所有資料，推理分類
    （決定每項任務的顏色）
                │
                ▼
    寫入 ~/FLUX-Vault/daily/今天.md
    （建立 daily note）
                │
                ▼
    輸出彩色任務清單給使用者
                │
                ▼
    互動決策迴圈（使用者逐一確認）
                │
          ┌─────┴──────┐
     🟢 y │             │ 🟡 選 A
          ▼             ▼
    Claude 執行    存草稿到 Gmail /
    （退訂/歸檔）   更新 Vault
```

### 6.2 跨工具資料流（會議場景）

```
事件：客戶會議

[會前]
  輸入「開會準備 客戶A」
       │
       ├── 讀 efforts/Projects/客戶A/ 找專案背景
       ├── 讀 Atlas/Notes/People/客戶A.md 找人物記錄
       ├── MCP 讀 Gmail 找過去信件往來
       └── 生成 Playbook → 存入 efforts/Projects/meetings/2026-04-09-客戶A.md

[會中]
  即時輸入要點
       └── Claude 追加到 Playbook 的「會議記錄」區塊

[會後]
  輸入「會議總結」
       │
       ├── 讀取 Playbook
       ├── 生成摘要 + 行動項目
       └── 詢問「行動項目排入本週？」
              └── 是 → 寫入 goals/work-items.md

[隔天早上]
  「開工」讀取 work-items.md
       └── 昨天承諾的事項出現在今日清單
```

一件事從發生到追蹤，全程無需手動搬移任何資料。

---

## 7. 腳本系統（Reddit / HN）

### 7.1 設計原則

腳本系統採用**確定性抓取**，不經過 LLM 推理：

```
LLM 路徑（慢、貴、不確定）：
  Claude 呼叫 WebFetch → 解析 HTML → 提取資訊

腳本路徑（快、免費、確定）：
  python3 fetch-hn.py → 呼叫公開 JSON API → 結構化輸出
```

### 7.2 Hacker News API

HN 使用 Firebase Realtime Database 公開 API，完全免費，無需認證：

```
取得 Top Story ID 清單：
GET https://hacker-news.firebaseio.com/v0/topstories.json
→ [47687273, 47691730, 47686549, ...]  （最多 500 個 ID）

取得單篇 Story 詳情：
GET https://hacker-news.firebaseio.com/v0/item/{id}.json
→ {"id": 47687273, "title": "...", "score": 1934, "url": "...", ...}
```

`fetch-hn.py` 取前 30 個 ID，篩選 `score >= 100`，輸出前 10 篇。

### 7.3 Reddit API

Reddit 提供公開的 JSON 端點，在 URL 後加 `.json` 即可取得結構化資料：

```
GET https://www.reddit.com/r/{subreddit}/top.json?limit=25&t=day
→ {"data": {"children": [{"data": {"title": "...", "score": 573, ...}}, ...]}}
```

注意事項：
- 需要設定 `User-Agent` header，否則 Reddit 會拒絕請求（429）
- 不需要 OAuth（只讀公開內容）
- 頻率限制：每分鐘約 60 次請求，腳本設計上每個 subreddit 只發 1 次請求

### 7.4 腳本與 Claude 的整合方式

Claude Code 執行腳本的方式：

```python
# Claude 在 Agent Loop 中執行：
result = subprocess.run(
    ["python3", ".claude/skills/daily/scripts/fetch-hn.py"],
    capture_output=True, text=True
)
# stdout 的輸出作為 tool_result 回傳給 LLM
```

腳本輸出是純文字，Claude 讀取後做語意過濾（哪些跟用戶興趣相關）和分類（適合 Blog / 社群 / 忽略）。

---

## 8. 安全性設計

### 8.1 Claude Code 的權限模型

Claude Code 執行在**使用者權限**下，和終端機相同。它能做的事和你在 Terminal 能做的事完全一樣。

這意味著：
- ✅ 可以讀寫 `~/FLUX-Vault/` 下的所有檔案
- ✅ 可以執行 Python 腳本
- ✅ 可以呼叫 MCP 伺服器（有你的 Google 授權）
- ⚠️ 理論上可以讀寫電腦上的任何檔案

Claude Code 的安全機制：
1. **確認提示**：執行有副作用的操作（寫入、刪除、執行命令）前，預設會先顯示給使用者確認
2. **allowlist**：`.claude/settings.local.json` 的 `permissions.allow` 可預先授權特定操作，避免每次確認
3. **CLAUDE.md 限制**：可在 CLAUDE.md 中明確限制 Claude 的操作範圍

### 8.2 OAuth 憑證安全

```
~/.config/flux/           目錄權限：700（只有你可讀）
├── google-credentials.json  OAuth App 憑證，不要 commit 到 Git
├── google-calendar-token.json  存取 token，自動 refresh
└── gmail-token.json

.gitignore 應包含：
  *.json（或更精確的路徑）
  .env
```

Google OAuth token 的 scope（授權範圍）：
- Calendar：`https://www.googleapis.com/auth/calendar.readonly`（只讀，不會修改你的行程）
- Gmail：`https://www.googleapis.com/auth/gmail.readonly`（只讀郵件）+ `https://www.googleapis.com/auth/gmail.compose`（儲存草稿，不自動發送）

### 8.3 Reddit / HN 抓取

- 兩個腳本皆只使用公開 API，無需帳號或 API key
- 無寫入操作，不會對外部服務留下任何足跡
- 設置合理的 `timeout=10`，避免因網路問題卡住整個流程

---

## 附錄：技術選型決策記錄

| 決策 | 選擇 | 理由 |
|------|------|------|
| AI 引擎 | Claude Code（非 n8n / Make / Zapier）| 自然語言驅動，無需 GUI 設定，直接存取本地檔案 |
| 知識庫 | Obsidian（非 Notion）| 本地 .md 檔案，Claude 可直接讀寫，不受 API 限制 |
| 筆記架構 | LYT + ACE（非 PARA / Zettelkasten）| MOC 提供 AI 可快速定位的入口；ACE 分離知識/時間/行動三種思考模式 |
| 目標系統 | 12 Week Year（非 OKR / GTD）| 12 週的時間壓力足夠製造緊迫感，AI 每週算分自動保持追蹤 |
| 外部整合 | MCP（非直接 API 呼叫）| 標準化協議，OAuth 由 MCP Server 管理，Claude 不直接接觸憑證 |
| 資料抓取 | Python 腳本（非 LLM WebFetch）| 確定性輸出，0 API 成本，速度快 10 倍 |
| 同步方案 | iCloud / Syncthing（非 Git）| Markdown 檔案小，原生支援衝突解決，行動端直接可存取 |
