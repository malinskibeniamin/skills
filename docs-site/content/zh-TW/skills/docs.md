---
description: 撰寫或審查以事實為依據的技術文件：README、設計規格、研究筆記與操作手冊。用於文件撰寫或審查，不用於一般聊天、介面文案或代理程式指示。
related:
  - /skills/development-lifecycle
  - /skills/tdd
  - /skills/review
search:
  boost: 1
  keywords:
    - docs
sidebar:
  label: /docs
title: /docs
type: skill
---
![技能 /docs 的圖表](/diagrams/skills/docs.svg)

[開啟可編輯的 Excalidraw 原始檔](/diagrams/skills/docs.excalidraw)

撰寫任務範圍內的文字時，請閱讀 [Poteto 適配指南](https://github.com/malinskibeniamin/skills/blob/main/shared/POTETO-NATIVE.md#writing)。

撰寫讀者能夠理解、驗證與使用的文件。

## 載入指引 [#load-guidance]

1. 先閱讀[工具組相容性規則](https://github.com/malinskibeniamin/skills/blob/main/shared/FLIGHTRULES-COMPATIBILITY.md)。
2. 完整閱讀[固定版本的上游 docs 技能](https://github.com/malinskibeniamin/skills/blob/main/vendor/flightrules/skills/docs/SKILL.md)。
3. 上游指引與相容性規則不同時，套用相容性規則。閱讀
   [溝通規則](https://github.com/malinskibeniamin/skills/blob/main/shared/communication.md)，了解首次閱讀的結構與作者意圖。

撰寫函式庫文件網站或使用 `/matt-perfect-docs` 時，請閱讀固定版本的 [Perfect Docs](https://github.com/malinskibeniamin/skills/blob/main/vendor/mattpocock/upstream/skills/in-progress/perfect-docs/SKILL.md)。先確認讀者的目標：執行第一個範例、理解概念、完成任務，還是查閱 API。每項事實僅在一個權威位置說明。請在乾淨的使用端專案驗證改動的快速入門，核對 API 名稱與公開匯出是否一致，並在移動網址時檢查重新導向。沿用網站現有的章節和檢查，不要把局部修改擴大成移轉整個網站。

## 撰寫或審查 [#write-or-review]

1. 確認讀者、要求的文件、來源證據與終點。沿用
   既有路徑、範本與術語。僅要求審查時，提出發現，不進行編輯。
2. 先說明讀者需要的成果。區分目前行為、提案、估算
   與未知事項。為數字主張提供來源，並為所述結果提供可重現的指令。
3. 保留作者意圖，以及原樣的程式碼、指令、識別字、引用的錯誤與事實。
   簡化文字，但不刪除重要限定條件。使用儲存庫支援的格式，為有意義的結構繪製圖表；
   將提議的路徑標示為提案。
4. 對照來源驗證每項修改後的主張。執行儲存庫的文件與連結檢查；
   若沒有檢查工具，使用工具檢查修改後的內部檔案連結與相關交叉參照。
   支援時驗證片段錨點。絕不宣稱未執行的指令已成功。
5. 回報結果、實際觀察到的驗證情況與尚未解決的證據缺口。遵守
   要求的終點；此技能不授權無關的發布或設定操作。

撰寫公開 TypeScript API 的 JSDoc、可執行範例或交叉連結時，載入 [JSDoc 指南](https://github.com/malinskibeniamin/skills/blob/main/t3code-skills/jsdocs/SKILL.md)。一般技術文件仍由此技能負責。
