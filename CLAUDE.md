# 個人 AI 助理系統 — FLUX

## 系統概覽

這是一套以 **Claude Code + Obsidian** 為核心的個人 AI 助理系統，靈感來自 Molly Cantillon 的 Personal Panopticon 概念。

核心原則：
1. **可程式化的基礎設施** — 所有文件用 Markdown，存在本地，Claude 可直接讀寫
2. **數據驅動決策** — 數據集中、AI 分析、人做決策
3. **AI 自動化執行** — 做三次以上的事，一定要自動化

---

## 知識庫位置

**FLUX Vault（Obsidian 知識庫）：** `~/FLUX-Vault/`

```
~/FLUX-Vault/
├── daily/           ← 每日規劃與回顧（YYYY-MM-DD.md）
├── goals/           ← 目標追蹤（12 Week Year）
├── efforts/
│   ├── Areas/       ← 持續進行的領域（健康、寫作、財務...）
│   ├── Projects/    ← 有明確終點的專案
│   └── Works/       ← 完成的產出存檔
├── Atlas/
│   ├── Notes/       ← 知識卡片（Things/Statements/Questions）
│   ├── Maps/        ← MOC 索引（Maps of Content）
│   └── Sources/     ← 書、文章、課程筆記
├── inbox/           ← 快速捕捉（待分類）
├── content/         ← 內容創作草稿
├── templates/       ← Obsidian 模板
└── Calendar/
    └── Journal/     ← 日記與反思
```

---

## 可用的 Skills

| Skill | 觸發詞 | 功能 |
|-------|--------|------|
| `/daily` | 開工、早安、今天規劃 | 8 步驟早晨啟動 |
| `/meeting` | 開會準備、meeting prep、會議總結 | 會前 Playbook / 會後摘要 |
| `/wam` | WAM、週會、每週回顧 | 12 Week Year 週回顧 |
| `/content` | 寫文章、寫貼文、content | 內容創作 + 風格校稿 |
| `/capture` | 記錄、捕捉、inbox | 快速記錄 → 分類到 Vault |

---

## 每日流程

### 早上（~5 分鐘）
輸入「開工」→ `/daily` skill 自動執行 8 步驟

### 工作中
- 郵件：系統掃描 → 草稿已備好 → 你只需確認
- 會議前：輸入「開會準備 [會議名稱]」
- 想法湧現：輸入「記錄 [想法]」

### 每週一次（週一或週五）
輸入「WAM」→ `/wam` skill 執行週回顧

---

## 任務顏色系統

- 🟢 **綠色** — AI 建議行動，你確認就執行（退訂、歸檔）
- 🟡 **黃色** — AI 備好選項，你來選（回覆郵件哪個版本）
- 🔴 **紅色** — 你親自處理（重要客戶會議、關鍵決策）
- ⚪ **灰色** — 今天不用動（等回覆、下週 deadline）

---

## 知識卡片類型（LYT）

| 類型 | 問題 | 範例 |
|------|------|------|
| Things | 這是什麼？ | 概念、框架、工具說明 |
| Statements | 我怎麼想？ | 你的洞察、原則（最有價值）|
| Questions | 我好奇什麼？ | 待探索的問題 |
| Quotes | 別人怎麼說？ | 引言 |
| People | 這個人是誰？ | 人物筆記 |

---

## 目標系統：12 Week Year

- 一年太長 → 把 12 週當一整年來衝刺
- **盯 Lead（前置指標），不盯 Lag（結果指標）**
- 每週 WAM 回顧：完成率、阻礙、下週計畫
- 目標檔案位置：`~/FLUX-Vault/goals/`

---

## 重要提醒

- 讀寫 Vault 時使用絕對路徑 `~/FLUX-Vault/`
- Daily note 格式：`~/FLUX-Vault/daily/YYYY-MM-DD.md`
- 新知識卡片放入 `~/FLUX-Vault/Atlas/Notes/`，並更新對應 MOC
- Inbox 捕捉的內容每天 Daily 時清空分類
