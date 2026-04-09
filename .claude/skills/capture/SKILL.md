---
name: capture
description: 快速捕捉想法與資訊。當用戶說「記錄」「捕捉」「capture」「筆記」「note」「記一下」「先記著」「inbox」「丟進來」「幫我查」「核實」時使用。將想法快速存入 Vault 的 inbox，並提供即時 AI 分析。
---

# 快速捕捉（Capture）

不用分類，不用整理，不用打開 App。直接丟進來。

## 核心原則

**速度第一，整理留到 Daily。**

捕捉的內容自動存入 `~/FLUX-Vault/inbox/`，每天 Daily 規劃時一起清空分類。

---

## 捕捉模式

### 模式 A：純記錄

觸發：「記錄 [內容]」「先記著 [內容]」「note: [內容]」

1. 建立 `~/FLUX-Vault/inbox/YYYY-MM-DD-HHmm-[簡短標題].md`

```markdown
---
created: YYYY-MM-DD HH:MM
type: capture
tags: [待分類]
---

[用戶輸入的內容]
```

2. 回覆：「✅ 已記錄。Daily 時會提醒你分類。」

---

### 模式 B：查核 + 記錄

觸發：「幫我查 [說法]」「核實 [內容]」「這個說法對嗎？[內容]」

1. 分析用戶提供的說法/資訊
2. 快速核實或補充：
   - 是否有明顯錯誤？
   - 有什麼重要 context？
   - 可延伸的思考方向？
3. 與用戶來回討論幾輪
4. 將結論存入 inbox（標記為 Statement 類型）：

```markdown
---
created: YYYY-MM-DD HH:MM
type: capture
note-type: Statement
tags: [待分類]
---

**原始想法：** [用戶輸入]

**核實結果：** [AI 分析]

**我的觀點：** [討論後的洞察]

**可延伸：** [後續可探索的問題]
```

---

### 模式 C：Inbox 清空（每日 Daily 中觸發）

觸發：Daily 流程步驟 6，或用戶說「清 inbox」「整理 inbox」

1. 讀取所有 `~/FLUX-Vault/inbox/` 中的未處理筆記
2. 對每則筆記建議分類：

```
Inbox 待處理（X 則）：

1. [筆記標題]（YYYY-MM-DD）
   內容摘要：[一句話]
   建議：→ Atlas/Notes/[類型] / → 直接刪除 / → efforts/Projects/[專案]
   
2. [筆記標題]
   ...
```

3. 用戶確認後批次移動檔案
4. 對值得深化的筆記，補充 frontmatter：

```yaml
---
up:
  - "[[相關 MOC]]"
collection: Things  # 或 Statements/Questions/Quotes/People
related:
  - "[[相關筆記]]"
says: "一句話核心觀點"
---
```

---

## 知識卡片 Frontmatter 標準

每則移入 Atlas/Notes 的筆記都應有：

| 欄位 | 說明 | 範例 |
|------|------|------|
| `up` | 屬於哪個 MOC | `[[AI MOC]]` |
| `collection` | 筆記類型 | `Things` / `Statements` |
| `related` | 相關筆記 | `[[Claude Code]]` |
| `says` | 一句話核心 | `"長尾關鍵字轉換率更高"` |
| `created` | 建立日期 | `2026-04-09` |

---

## 注意事項
- inbox 是暫存區，不是永久存放地
- 每個想法平均停在 inbox 不超過 3 天
- Statements（個人洞察）最有價值，優先深化
