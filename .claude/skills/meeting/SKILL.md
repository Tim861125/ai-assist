---
name: meeting
description: 會議管理流程。當用戶說「開會準備」「meeting prep」「會議記錄」「meeting notes」「會議總結」「summarize meeting」「準備開會」「會前準備」時使用。包含三個階段：會前 Playbook、會後摘要、儲存記錄。
---

# 會議管理（Meeting）

三個使用階段，自動偵測用戶意圖：

## 階段一：會前 Playbook（Meeting Prep）

觸發詞：「開會準備」「meeting prep」「準備開會」＋會議名稱或對象

### 執行步驟

1. **提取背景資訊**
   - 從 `~/FLUX-Vault/efforts/Projects/` 找相關專案檔案
   - 從 `~/FLUX-Vault/Atlas/Notes/` 搜尋相關人物筆記
   - 從 `~/FLUX-Vault/daily/` 找過去提到此對象的記錄

2. **生成 Playbook**
   建立 `~/FLUX-Vault/efforts/Projects/meetings/YYYY-MM-DD-[對象].md`，格式如下：

```markdown
# 會議 Playbook：[會議名稱]
日期：YYYY-MM-DD HH:MM
參與者：[姓名 / 公司]

## 會議目標
- [ ] [具體要達成的事項 1]
- [ ] [具體要達成的事項 2]

## 背景與 Context
[從知識庫提取的相關背景]

## 過去互動記錄
[從筆記中找到的歷史互動]

## 要討論的問題
1. [問題 1]
2. [問題 2]

## 我方立場 / 底線
[如有需要]

## 會議記錄（待填）
### 討論摘要

### 決策事項
- [ ] 

### 行動項目
| 事項 | 負責人 | 截止日 |
|------|--------|--------|
|      |        |        |
```

3. **提醒用戶**
   - 「Playbook 已建立，開會時可直接在上面記錄。」
   - 若有相關郵件往來，提示檢查

---

## 階段二：會中記錄

觸發詞：「記錄會議」「meeting notes」（會議進行中）

- 接收用戶輸入的會議要點
- 即時整理成結構化格式追加到 Playbook 的「會議記錄」區塊

---

## 階段三：會後摘要（Meeting Summary）

觸發詞：「會議總結」「summarize meeting」「整理會議」

### 執行步驟

1. 讀取對應的 Playbook 檔案（或用戶提供的逐字稿）
2. 生成摘要，格式：

```markdown
## 會議摘要（AI 生成）
生成時間：YYYY-MM-DD HH:MM

### 三句話摘要
[最重要的三件事]

### 決策事項
- [決策 1]
- [決策 2]

### 行動項目
| 事項 | 負責人 | 截止日 | 優先級 |
|------|--------|--------|--------|
| [事項] | [人名] | [日期] | 🔴/🟡/🟢 |

### 下次跟進
[下次會議需要帶的 context]
```

3. 詢問用戶：「行動項目要加入本週 Work Items 嗎？」
4. 若確認，將行動項目寫入 `~/FLUX-Vault/goals/work-items.md`

## 注意事項
- Playbook 檔案路徑：`~/FLUX-Vault/efforts/Projects/meetings/`
- 找不到相關記錄時，直接說「沒有找到過去記錄，從空白開始」
- 人名筆記放在 `~/FLUX-Vault/Atlas/Notes/People/`
