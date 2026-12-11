---
title: /setup-routines
description: 設定 Claude Code 常規任務，用於 PR 審查、程式碼庫健康狀況、議題分類及文件偏移檢查。
type: skill
sidebar:
  label: /setup-routines
---
![「/setup-routines」技能示意圖](/diagrams/skills/setup-routines.svg)

[開啟可編輯的 Excalidraw 原始檔](/diagrams/skills/setup-routines.excalidraw)

僅在使用者明確要求設定 pstack、Benny 或 webhook，或處理相關問題分流時，閱讀 [Poteto 適配指南](https://github.com/malinskibeniamin/skills/blob/main/shared/POTETO-NATIVE.md#setup-and-automation)。

若使用者明確要求在 T3 Code 中建立持久自動化，請建議 [/t3-workflows](https://github.com/malinskibeniamin/skills/blob/main/t3code-skills/t3-workflows/SKILL.md)，並停止設定 Claude 常規任務。一次性排程與既有的 PR 監控仍沿用各自原本的機制。撰寫工作流程並不等於獲准啟用。

設定 [Claude Code 常規任務](https://claude.ai/code/routines)：由排程、GitHub 事件或 API 觸發的雲端工作階段。**規範執行方式：** 鉤子和 CLAUDE.md 負責規範，提示詞負責定義任務。使用 `/agent-watchdog` 檢查輸出；僅在使用者要求時使用 `/visual-recap`。

## 範本 [#templates]

| 範本 | 觸發條件 | 結果 |
|---|---|---|
| [pr-review](https://github.com/malinskibeniamin/skills/blob/main/setup-routines/routines/pr-review.md) | `pull_request.opened` | 審查與行內留言 |
| [pr-feedback-resolve](https://github.com/malinskibeniamin/skills/blob/main/setup-routines/routines/pr-feedback-resolve.md) | `pull_request.review_submitted` | 修正、回覆並解決討論串 |
| [issue-triage](https://github.com/malinskibeniamin/skills/blob/main/setup-routines/routines/issue-triage.md) | `issues.opened` | 分類、加上標籤並調查 |
| [weekly-health](https://github.com/malinskibeniamin/skills/blob/main/setup-routines/routines/weekly-health.md) | 每週 | 開立健康報告議題 |
| [docs-drift](https://github.com/malinskibeniamin/skills/blob/main/setup-routines/routines/docs-drift.md) | 每週 | 為過時文件建立 PR 或議題 |

## 設定 [#setup]

1. **前置條件：** 可存取 Claude Code 網頁版、已透過 `/web-setup` 連接 GitHub，且方案符合資格。
2. **選擇：** 鉤子 → pr-review；處理回饋 → pr-feedback-resolve；議題分流 → issue-triage；品質閘門 → weekly-health；參考文件 → docs-drift。
3. **網頁版：** 到[常規任務頁面](https://claude.ai/code/routines)建立並命名任務，貼上 `routines/*.md`、填入 `OWNER` 與 `REPO`，選擇儲存庫及環境，設定事件、排程或 API 觸發條件，移除不使用的連接器後儲存。
4. **CLI 僅支援排程：** `/schedule daily codebase health check at 9am`。GitHub 和 API 觸發條件在網頁版設定。
5. **自訂：** 調整專案檢查、標籤、範圍及連接器操作。保持提示詞穩定，讓儲存庫規範持續演進。範例與 API 設定請參閱 [REFERENCE.md](https://github.com/malinskibeniamin/skills/blob/main/setup-routines/REFERENCE.md)。
6. **手動試跑一次：** 在網頁版選擇 **Run now** 或執行 `/schedule run`。跟進傳回的工作階段、檢查輸出並減少偏差。參考文件也涵蓋規範執行、觸發條件和疑難排解。

常規任務必須能在筆記型電腦關機後繼續運作，並通過與互動式工作相同的 PostToolUse/Stop 閘門。
