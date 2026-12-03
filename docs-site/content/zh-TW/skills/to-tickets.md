---
description: 將計劃拆分為具有明確阻塞邊的貫穿式工單。
related:
  - /skills/development-lifecycle
  - /skills/tdd
  - /skills/review
search:
  boost: 1
  keywords:
    - to tickets
sidebar:
  label: /to-tickets
title: /to-tickets
type: skill
---
![「/to-tickets」技能示意圖](/diagrams/skills/to-tickets.svg)

[開啟可編輯的 Excalidraw 原始檔](/diagrams/skills/to-tickets.excalidraw)

當下方工作流程需要模型可呼叫的技能時，請為每個相依技能分別呼叫 Skill 工具。沒有此工具的宿主應依[相依技能載入規則](https://github.com/malinskibeniamin/skills/blob/main/writing-for-agents/SKILL-MECHANICS.md#loading-dependencies)完整閱讀標準 `SKILL.md`。僅供使用者呼叫的技能應建議由使用者執行，不要自動呼叫。

使用 `GLOSSARY.md` 中的領域術語並遵循相關 ADR。若存在 `GLOSSARY-MAP.md`，依對照找到相應脈絡的詞彙表。

將已批准的計劃、規格或對話變成可獨立驗證的縱向切片。
若存在 `CLAUDE.md`，先讀它；否則讀 `AGENTS.md`。遵循其中的 Issue tracker 指標。缺失時使用 `/work-automation-kit` 或本地後備方案。

## 1. 收集 [#1-gather]

使用現有對話上下文。獲取傳入規格、問題或 URL 的完整正文和評論。僅在當前程式碼或領域詞彙仍不清楚時探索；遵循專案詞彙表和 ADR。先讓變更變容易，再做容易的變更。

## 2. 起草切片 [#2-draft-slices]

每個工單：

- 貫穿所需層次的狹窄端到端路徑，而非某一層的橫向切片。
- 可獨立演示或驗證，並適合一個全新上下文視窗。
- 只宣告真實阻塞項；沒有阻塞即表示可開始。
- 描述使用者行為和驗收，不寫易過期的檔案路徑或程式碼片段。

**寬泛重構是例外。** 使用 expand、migrate、contract：在舊形式旁增加新形式；按可獨立保持綠色的批次遷移呼叫方；最後刪除舊形式。每個 migrate 批次都被 expand 阻塞。contract 被所有 migrate 批次阻塞。若批次不能獨立保持綠色，使用整合分支和最終 integrate-and-verify 工單。

若多個工單圖仍成立，使用 `/plan-arbiter`。若大型圖的前沿或阻塞關係需要檢查，使用 `/visual-plan`。

套用[建置工單圖約定](https://github.com/malinskibeniamin/skills/blob/main/shared/ticket-graph.md)：發布前驗證參照與循環相依；說明每個切片的公開驗收測試接縫能捕捉什麼、未涵蓋什麼。交接前重新讀取已發布工單及其阻塞關係。

## 3. 確認 [#3-confirm]

用編號列表展示**標題**、**阻塞於**和**交付內容**。詢問粒度、邊關係以及是否拆分或合併。迭代到使用者批准。

## 4. 釋出 [#4-publish]

每個工單釋出一個事項，阻塞者優先。不要修改或關閉父事項。

- **本地：** 寫入 `.scratch/<feature-slug>/tickets/<NN>-<slug>.md`，從 `01` 編號。每個檔案列出阻塞工單編號和標題。
- **跟蹤器：** 每個工單建立一個問題。有原生子問題和阻塞關係時使用它們，否則寫明確連結。應用已配置的 `ready-for-agent` 角色。

前沿由所有阻塞項已完成的工單組成。

```markdown
# <NN> -- <工單標題>
**構建內容：** <使用者視角的端到端行為>
**阻塞於：** <工單編號和標題，或 None -- 可立即開始>
**狀態：** ready-for-agent
## 驗收標準
- [ ] <可觀察標準>
```

追蹤器中的工單若有父工單，在 `## Parent` 中寫明其標題及追蹤器參照，接著加入 `## What to build` 與 `## Acceptance criteria`。已設定原生阻塞關係時省略 `## Blocked by`；僅在替代方案中使用該區段，讓依賴關係只有一個事實來源。
不要內聯實現細節。對於 `/prototype` 程式碼，新增指向其持久位置的上下文指標。
