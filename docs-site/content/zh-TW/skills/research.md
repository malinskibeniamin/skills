---
description: 儲存附有第一手來源引文的報告、API 資料、閱讀筆記或設計決策紀錄。
related:
  - /skills/development-lifecycle
  - /skills/tdd
  - /skills/review
search:
  boost: 1
  keywords:
    - research
sidebar:
  label: /research
title: /research
type: skill
---
![「/research」技能示意圖](/diagrams/skills/research.svg)

[開啟可編輯的 Excalidraw 原始檔](/diagrams/skills/research.excalidraw)

若要在實作前研究介面模式，請改用 [/ui-research](https://github.com/malinskibeniamin/skills/blob/main/ui-research/SKILL.md)。

為獲授權的研究代理程式提供全新情境及來源、任務指標，不要複製協調者的對話。

還原脈絡、解釋行為或設計理由時，請閱讀 [Poteto 適配指南](https://github.com/malinskibeniamin/skills/blob/main/shared/POTETO-NATIVE.md#orientation-and-explanation)。

預設直接在目前工作流程中進行研究。只有明確委派或使用 `/swarm` 時，才會啟用背景作業。

1. 將每項論述追溯至**第一手資料**：官方文件、原始碼、規格、第一方 API。
2. 撰寫一份 Markdown 報告。為每項論述標註來源，列出未能查證的部分與查找過的位置。
3. 遵循儲存庫慣例：把調查資料留在暫存筆記中，只有足以支援決策的研究結果才會存入 `docs/`。

## 分流 [#routing]

- 立即取得 API／版本相關事實 -> 直接在目前工作流程中使用 `/read-the-damn-docs`，不產生文件。
- 需要了解程式碼或設計為何存在 -> 閱讀 [DESIGN-RATIONALE.md](https://github.com/malinskibeniamin/skills/blob/main/research/DESIGN-RATIONALE.md)；追溯
  原始碼歷史與決策證據，不臆測意圖。
- 影片 -> `/video-research`；將含時間戳記的逐字稿、OCR 結果與影格視為證據。
- 經過對抗式驗證的多來源報告 -> 深度研究工具組。
