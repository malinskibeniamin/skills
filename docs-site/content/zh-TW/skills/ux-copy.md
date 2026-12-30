---
title: /ux-copy
description: 撰寫或審查產品介面文案。適用於變更按鈕、標籤、標題、對話方塊、錯誤、空白狀態、提示訊息、說明、i18n 或術語。
type: skill
sidebar:
  label: /ux-copy
---
![「/ux-copy」技能圖解](/diagrams/skills/ux-copy.svg)

[開啟可編輯的 Excalidraw 原始檔](/diagrams/skills/ux-copy.excalidraw)

好的介面文案能讓人預判每個控制元件的作用。如果縮短後的版本改變了這種預判，它就更差。

## 撰寫

1. 閱讀操作的處理程式碼。如果文案與程式碼不一致，描述程式碼的實際行為並回報差異；問題可能出在程式碼中。
2. 先寫控制元件文案。每個標籤都說明實際會發生什麼：需要管理員核准時，用「Request access」，而不是「Join」。
3. 僅針對使用者仍可能誤解的內容加入內文，並參照[影響決定的事實](https://github.com/malinskibeniamin/skills/blob/main/ux-copy/REFERENCE.md#facts-that-change-the-decision)。好的文案維持不變。

閱讀 [REFERENCE.md](https://github.com/malinskibeniamin/skills/blob/main/ux-copy/REFERENCE.md)，了解措辭、大小寫、長度與範例。
使用專案術語表與標準產品名稱；[GLOSSARY.md](https://github.com/malinskibeniamin/skills/blob/main/ux-copy/GLOSSARY.md) 僅適用於特定產品。
處理在地化與詞彙時，載入 [better-writing](https://github.com/malinskibeniamin/skills/blob/main/jakubkrehel-skills/better-writing/SKILL.md)；以本技能的規則為準。

不得編造行為、權限、原因或復原方法；在介面之外指出資訊缺口。
僅進行要求的修改。不得暗示已獲得人工核准。

## 審查

結合上下文閱讀變更的文案。提供位置、原文引用、問題模式名稱，以及改寫或刪除建議。
無問題的審查須列出讀過的檔案與檢查過的不同 UI 字串數量。
不能依據原始碼聲稱已進行視覺檢查。審查不修改檔案。

## 範圍與檢查

涵蓋 TSX/JSX、i18n 與聊天 UI，不涵蓋文件或回覆。撰寫說明性文字時，請閱讀 [Poteto](https://github.com/malinskibeniamin/skills/blob/main/shared/POTETO-NATIVE.md#writing)。

鉤子：從 `scripts/` 安裝 `ux-copy-check.sh`、`prose-style-check.sh` 與 `_hook-lib.sh`，
用於 PostToolUse `Edit|Write`；須確認已啟用。例外須註明理由：
`// allow: ux-copy [reason]`、`<!-- allow: prose-style [reason] -->`。
[語氣評估](https://github.com/malinskibeniamin/skills/blob/main/ux-copy/evals/RUBRIC.md)。
