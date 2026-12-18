---
title: /prime
description: 在新對話中、壓縮脈絡後或執行 /prime 時熟悉儲存庫。查看對話串進度時使用 catch-up。
type: skill
sidebar:
  label: /prime
---

![／prime 技能示意圖](/diagrams/skills/prime.svg)

[開啟可編輯的 Excalidraw 原始檔](/diagrams/skills/prime.excalidraw)

閱讀 [Poteto](https://github.com/malinskibeniamin/skills/blob/main/shared/POTETO-NATIVE.md#orientation-and-explanation)。若是既有的對話串，載入 [catch-up](https://github.com/malinskibeniamin/skills/blob/main/tstack-skills/catch-up/SKILL.md)。使用者只問進度時，回答後就停止。恢復工作時，沿用已查證的資訊，維持原本的範圍。

用法：`/prime` 或 `/prime <seed>`（交接資料、議題/PR/Jira、Git 參照、網址或任務）。
範例：`/prime #123`、`/prime /tmp/handoff.md`。

## 流程 [#flow]

1. 查證儲存庫和未經確認的起始資料。不需要指令碼。
2. 只閱讀最有用的檔案：適用的 AGENTS/CLAUDE、詞彙表及其索引、ADR、起始資料中的參照、差異與相關測試或審查。
3. 回傳標題為 **Prime 簡報** 的啟動簡報：狀態、目標、規則、程式碼索引、風險、行動與後續閱讀材料。

使用 `/agent-watchdog` 查核其他執行階段的說法、`/plan-arbiter` 比較相互競爭的計畫、`/read-the-damn-docs` 確認當前的外部事實。不要向使用者顯示模式，也不要貼上完整檔案；摘要內容並附上路徑。
沒有起始資料時：差異 -> 檔案 -> 負責人 -> 文件。同一儲存庫、分支、HEAD 與起始資料已有最新的 `prime-current` 時可跳過重複工作，除非任務或 PR 已變更。請參閱 [REFERENCE.md](https://github.com/malinskibeniamin/skills/blob/main/prime/REFERENCE.md)。
