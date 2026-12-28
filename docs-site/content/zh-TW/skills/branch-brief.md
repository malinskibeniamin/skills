---
description: 在撰寫程式碼前，起草並審訂以儲存庫事實為基礎的 BRANCH.md 契約。
related:
  - /skills/development-lifecycle
  - /skills/tdd
  - /skills/review
search:
  boost: 1
  keywords:
    - branch brief
sidebar:
  label: /branch-brief
title: /branch-brief
type: skill
---
![「/branch-brief」技能的圖表](/diagrams/skills/branch-brief.svg)

[開啟可編輯的 Excalidraw 原始檔](/diagrams/skills/branch-brief.excalidraw)

以一份人類能在幾秒內掃讀並審訂、以儲存庫為基礎的 `BRANCH.md` 契約，取代冗長的前置問答。辨識勝過回憶：先呈現套件目前既有的事實，再提出具體的「是/否」選項，而不是提出開放式問題。

改編自 Sebastian McKenzie 在 `sebmck/react`（`sebmck/one-update-path`）中的 `BRANCH.md` 工作流程。載入 [TEMPLATE.md](https://github.com/malinskibeniamin/skills/blob/main/branch-brief/TEMPLATE.md) 以取得完整的章節結構與篇幅伸縮規則。

## 1. 靜默套件偵察 [#1-silent-package-recon]

吸收使用者的提示、限制條件與底線。在提問之前，先直接檢查目標套件：

- 核心歸屬檔案、呼叫端、公開匯出與共用狀態擁有者。
- 現有測試、型別檢查、程式碼檢查、建置與效能基準腳本（以及已知的既有失敗項）。
- 使用者可能未記在腦中的隱藏耦合或不變量。

明確區分觀察到的儲存庫事實（`file:line` 與實際命令輸出）與推論出的提議。絕不捏造量測數據、基準結果或已敲定的人類決策。

## 2. 起草 `BRANCH.md` [#2-draft-branch-md]

參考 [TEMPLATE.md](https://github.com/malinskibeniamin/skills/blob/main/branch-brief/TEMPLATE.md)，在工作樹根目錄以簡潔直白的語言撰寫 `BRANCH.md`。依任務規模調整長度（一般功能分支約 40 行；多 PR 長期路線使用完整表格），刪去不適用的章節。

在草稿中清楚區分三個層次：

1. **套件既有事實（已觀察）：** 具體檔案、呼叫端、狀態擁有者與目前測試／檢查基準，在人類做決定前補齊認知盲區。
2. **提議契約（`[proposed: yes/no]`）：** 判定標準（「以什麼為準」）、目標、不在範圍內事項、嚴格優先順序、關鍵不變量，以及 2–4 個附帶一行理由的二元權衡。
3. **如實記錄狀態與驗證：** 可直接執行的精確命令、尚未執行指標標註 `Not measured yet`，以及已知的既有失敗項。

### 追蹤模式 [#tracking-mode]

- **預設（一般功能 PR）：** 將 `BRANCH.md` 加入 `.git/info/exclude`（透過 `git rev-parse --git-path info/exclude` 解析，確保相容連結工作樹），避免契約檔意外合入 `main`。
- **`--track`（長期實驗分支）：** 讓 Git 追蹤 `BRANCH.md`，並與程式碼變更在同一提交中同步更新。

## 3. 審訂關卡 [#3-redline-gate]

呈現精簡草稿（或 `BRANCH.md` 摘要），並附上簡短的 **請審訂（是/否）** 清單，僅涵蓋關鍵的 `[proposed]` 項目。在重大提議決策未確認前，不要修改正式環境程式碼。

若使用者給出推進訊號（「go」、「看起來不錯」、「全部同意」），則鎖定所有待定提議並開始執行。

## 4. 鎖定並持續維護 [#4-lock-and-maintain]

立即套用使用者的審訂意見：

- 將已確認或修改後的選擇移入 `## Decisions`（`Decision | Why`），並移除 `[proposed]` 標記。
- 執行期間，每當實際情況改變就更新 `BRANCH.md`：
  - `## Status`：記錄真實數據，並標註 `Measured on latest code? (Yes / No)`。
  - `## Dead ends`：記錄失敗方案與原因／數據，防止恢復的工作階段與子代理重複踩坑。
  - `## Known gaps`：如實記錄尚未驗證的瀏覽器、環境或邊界情境。

只要存在 `BRANCH.md`，工作階段啟動與脈絡壓縮後的掛鉤會自動將後續回合與工作樹重新錨定回該檔案。

## 5. 乾淨交付 [#5-ship-cleanly]

透過 `/commit-push-pr` 或 `/pr` 建立或更新 PR 時，直接從 `BRANCH.md` 擷取 `Goal`、`Decisions`、`Status`、`Known gaps` 與 `Verify` 寫入 PR 說明。除非明確使用 `--track`，否則不要將 `BRANCH.md` 帶入合併差異。
