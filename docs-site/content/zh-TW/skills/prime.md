---
title: /prime
description: 開始或恢復儲存庫工作，或以唯讀方式瞭解進度。適用於新對話、壓縮脈絡後或 /prime。
type: skill
sidebar:
  label: /prime
---

![／prime 技能示意圖](/diagrams/skills/prime.svg)

[開啟可編輯的 Excalidraw 原始檔](/diagrams/skills/prime.excalidraw)

若要回顧脈絡與設計理由，請閱讀 [Poteto](https://github.com/malinskibeniamin/skills/blob/main/shared/POTETO-NATIVE.md#orientation-and-explanation)。如果只是瞭解進度，請使用 [tstack 的唯讀流程](https://github.com/malinskibeniamin/skills/blob/main/shared/TSTACK.md#catch-up)；建議下一步，但只在使用者要求時恢復工作。

用法：`/prime` 或 `/prime <seed>`（交接資料、議題/PR/Jira、Git 參照、網址或任務）。
範例：`/prime #123`、`/prime /tmp/handoff.md`。

## 流程 [#flow]

1. 檢查儲存庫的目前狀態並確認起始資料；驗證前不要信任這些資料。不需要指令碼。
2. 只閱讀最有用的檔案：適用的 AGENTS/CLAUDE、詞彙表及其索引、ADR、起始資料中的參照、差異與相關測試或審查。
3. 回傳標題為 **Prime 簡報** 的啟動簡報：狀態、目標、規則、程式碼索引、風險、行動與後續閱讀材料。

使用 `/agent-watchdog` 查核其他執行階段的說法、`/plan-arbiter` 比較相互競爭的計畫、`/read-the-damn-docs` 確認當前的外部事實。不要向使用者顯示模式，也不要貼上完整檔案；摘要內容並附上路徑。
沒有起始資料時：差異 -> 檔案 -> 負責人 -> 文件。同一儲存庫、分支、HEAD 與起始資料已有最新的 `prime-current` 時可跳過重複工作，除非任務或 PR 已變更。請參閱 [REFERENCE.md](https://github.com/malinskibeniamin/skills/blob/main/prime/REFERENCE.md)。
