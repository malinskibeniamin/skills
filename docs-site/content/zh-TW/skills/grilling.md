---
description: 精煉任務說明，或在仍有待決選項時檢驗計畫、決策、構想、腦力激盪方法和介面配置。
related:
  - /skills/development-lifecycle
  - /skills/tdd
  - /skills/review
search:
  boost: 1
  keywords:
    - grilling
sidebar:
  label: /grilling
title: /grilling
type: skill
---
![／grilling 技能示意圖](/diagrams/skills/grilling.svg)

[開啟可編輯的 Excalidraw 原始檔](/diagrams/skills/grilling.excalidraw)

僅在獲得明確委派授權後，才為每個代理程式使用全新情境與獨立完整的證據說明；否則在目前情境中查明事實。

先[界定問題](https://github.com/malinskibeniamin/skills/blob/main/shared/POTETO-NATIVE.md#framing)。若使用者只要求精煉任務說明，回傳改寫後的說明即可。

面臨重要的產品或設計選擇時，請閱讀 [Poteto 適配指南](https://github.com/malinskibeniamin/skills/blob/main/shared/POTETO-NATIVE.md#product-and-planning)。


解決影響重大的未知事項，而非每項細節：只要仍有保留給使用者決定的重大決策尚未定案，就不得撰寫正式環境程式碼或進行實作。呼叫此技能並不代表授權委派。

撰寫計畫、RFC 或回覆時，閱讀[溝通規則](https://github.com/malinskibeniamin/skills/blob/main/shared/communication.md)。
依[相依技能載入規則](https://github.com/malinskibeniamin/skills/blob/main/writing-for-agents/SKILL-MECHANICS.md#loading-dependencies)載入技能。

## 1. 建立證據 [#1-build-evidence]

提問前，先檢查程式碼庫、測試、文件、環境、檔案系統與工具。指出盲點。實際行為比文字說明更有說服力時，先做原型。

`/brain-dump` 是選用步驟。保留每個機會方向，並從其**答案登錄表**開始：不要再次詢問 **已確定** 項目；只有當不利後果值得關注時才質疑 **暫定** 項目；只有當 **未知** 項目可能使某個方向失效或改變其優先順序時才詢問。較偏好直接審訂草稿？使用 `/branch-brief`。

## 2. 探索模式 [#2-explore-mode]

當分歧涉及介面或狀態所有權時，載入 "codebase-design"，以其呼叫端草圖作為替代方案的依據。將這些內容保留為決策產物，而非正式環境程式碼。

尚無既定方向時，提出 2 至 3 種做法，並說明取捨、可逆性、證據與建議。針對相互競爭的計畫，以 "plan-arbiter" 呼叫 Skill 工具。**挑戰變體：**已有既定方向時，為最佳替代方案提出最有力的論證，並指出哪些情況會證明目前選擇有誤。

對於面向客戶的 UI，請在提問前放置一份 **ASCII 線框圖**。針對每種實質不同的版面配置，在帶有 `text` 標記的程式碼圍欄中繪製草圖，使用實際標籤、控制項、分組、順序，以及固定或可捲動區域。保持方框邊界對齊；將草圖視為結構示意，而非像素級精確稿。只有當版面組成改變時，才同時顯示桌面版與行動版。共用版面只需繪製一次，並註明差異。

繪製決策樹，找出目前可回答的決策前緣。在同一個編號回合中，使用以下**問題格式**詢問整個前緣：

```markdown
**Q1 -- <question title>**
<question or choices>

**Recommended:** <answer>

---

**Q2 -- <question title>**
<question or choices>
```

有把握且可逆的**建議：**答案屬於假設，而非問題：用一行說明後繼續進行。只詢問證據無法定論，且應由使用者決定的事項。

**停止訊號：**「不要再問問題」、「直接做」、「不要問」，或僅指明終點（「建立 PR 草稿」），都表示在本次工作階段剩餘期間停止提問。採納所有尚未定案的建議，將其列為假設，並繼續推進至終點；只有遇到不可逆或保留給使用者決定的決策時才暫停。

提問時，讓「是」表示接受建議方案。

尚未確定的先決條件只會延後其所屬分支。每個回合後都重新計算前緣。在目前流程中查明事實。僅在獲得明確授權後才委派任務，並使用全新情境和獨立完整的任務說明。應由使用者作出的決策仍由使用者決定。

## 3. 結束 [#3-exit]

解決會改變架構的選擇，或保留給使用者決定。將其餘事項分類為：**查詢 -> 原型 -> 可逆假設 -> 暫停觸發條件**。在沒有任何未解決事項會悄然使下一個工作切片失效時結束。

## 4. 計畫關卡 [#4-plan-gate]

彙整一份**證據包**：需求、計畫、規格與標準來源、預計路徑、程式碼儲存庫事實、假設與未解決的決策。

- **快速**：少於三項工作，且沒有重大的架構、產品或 UX 選擇；在目前流程中直接檢查規格、標準與價值。
- **標準**：在目前流程中直接套用產品／規格、工程／標準與設計／UX 的審查觀點。
- **深度風險**：標準關卡，再分別以 "resilience-review" 與 "steelman" 呼叫 Skill 工具，檢視可信且影響重大或難以逆轉的假設。

面向：規格 -> `plan-product-hat`；標準 -> `plan-engineering-hat`；設計／UX -> `plan-design-hat`；另加對抗性／價值觀點。深度風險觸發條件：驗證、遷移、公開 API、破壞性操作、並行處理、Temporal、跨服務工作，以及單向門決策。

**專家登錄表：**針對價值，以 "product" 呼叫 Skill 工具；針對計畫中的 Go 或 `go.mod` 工作，另以 "golang" 呼叫；只有在反覆遺漏問題後，才加入其他專家。每個面向都以證據回報 `APPROVED`、`NEEDS_CHANGES`、`BLOCKED` 或 `SKIPPED`，並說明任何略過原因。依根本原因合併重複發現；研究事實問題，並在遇到會阻擋進度的使用者決策時停止。

只有當使用者要求以計畫／grill 為終點時，才要求確認。[ETHOS: 承諾前先探索]

以 "domain-modeling" 呼叫 Skill 工具，將領域術語記錄於 `GLOSSARY.md`；只有當取捨難以逆轉，且缺少背景時會令人意外，才建立 ADR。
