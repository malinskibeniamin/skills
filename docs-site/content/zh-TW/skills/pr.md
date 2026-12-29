---
description: 在撰寫 PR 說明，或持續更新目前工作階段中已開啟 PR 的範圍、商業價值與證據時使用。
related:
  - /skills/development-lifecycle
  - /skills/tdd
  - /skills/review
search:
  boost: 1
  keywords:
    - pr
sidebar:
  label: /pr
title: /pr
type: skill
---
![/pr 技能的示意圖](/diagrams/skills/pr.svg)

[開啟可編輯的 Excalidraw 原始檔](/diagrams/skills/pr.excalidraw)

完整的 [Matt Pocock 原始檔](https://github.com/malinskibeniamin/skills/blob/main/vendor/mattpocock/upstream/skills/engineering/pr/SKILL.md)與[原始署名](https://github.com/malinskibeniamin/skills/blob/main/vendor/mattpocock/upstream/skills/engineering/pr/CREDITS.md)已隨整套技能固定版本。此本機調整保留下列 PR 描述、證據及目前工作階段 PR 所有權規則。


閱讀[保護讀者注意力的契約](https://github.com/malinskibeniamin/skills/blob/main/shared/communication.md)。

## 現有 PR [#existing-pr]

在工作階段開始或恢復時、範圍、實作或證據發生實質變更後，以及交接前：

1. 使用主機提供的工具尋找此工作階段中仍開啟的 PR（允許時可用 `gh pr view`）。確認儲存庫、來源分支、目標分支及擁有權。查詢失敗不代表 PR 不存在。切勿選取無關的 PR 或擅自建立替代項目。
2. 將已發布的說明與**完整 PR 差異**、原始目標及目前的驗證結果比對，而非只看最近一輪對話或提交。對堆疊 PR，逐一對照父分支評估受影響的層級。檢查目前 PR 最新提交的[部署預覽](#deploy-previews)。依照[視覺標註](https://github.com/malinskibeniamin/skills/blob/main/commit-push-pr/REFERENCE.md#visual-annotations)檢查擷取畫面、標記及圖例是否過時。
3. 個別載入 [quantify-impact](https://github.com/malinskibeniamin/skills/blob/main/quantify-impact/SKILL.md)。重新評估商業價值及產品或程式碼庫影響；重用仍有效的證據、重跑已失效的比較，並移除缺乏依據的主張。價值未知時，明確寫出 `not established`。
4. 對已獲授權的修改或交付，一併更新受影響的擷取畫面、標記及圖例；保留人工開頭（意圖過時時提醒作者編輯），更新代理草擬的開頭，原地替換過時的代理項目，精簡說明受益對象、價值、證據及實質風險。更新[人工審查交接](https://github.com/malinskibeniamin/skills/blob/main/shared/review-contract.md#human-review-handoff)，包括審查人員指派、復原及偵測缺口。保留人工意圖與必要證據；連結詳細資料、略過準確說明、省略工作階段紀錄。
5. 編輯後重新讀取託管平台上的內文，確認其描述的是已發布的來源分支狀態。唯讀要求僅回報偏差，不進行編輯。明確要求僅本機修改或禁止推送時，延後發布；不可將尚未發布的工作描述為已交付。

## 部署預覽 [#deploy-previews]

建立、更新或交接 PR 時，先提供目前最新提交中[可直接開啟變更畫面的已驗證連結](https://github.com/malinskibeniamin/skills/blob/main/pr/SUMMARY-VIEWS.md#deploy-preview-entry-points)。使用 `**Deploy preview (<app/provider>):**` 和 `[從這裡開始測試：<情境>](<已驗證的預覽網址>)`。

若預期的預覽仍在等待、部署失敗或無法使用，開頭改為說明狀態與原因。如果無法驗證目標畫面，請標明備用入口及步驟，或說明驗證受阻的原因。推送後、部署完成後及交接前重新檢查，取代過時項目，不要重複新增。僅在既沒有預覽也不預期有預覽時省略此項。

## 內文範本 [#body-template]

使用精簡易懂、描述成果且符合儲存庫慣例的標題。標題與說明變更及原因的那一行屬於人類作者：保留其提供的措辭。代擬時，明確標示標題及開頭為等待人工編輯的代理草稿；不得聲稱由人類撰寫或已獲認可。已獲授權的草稿 PR 可繼續發布。維護時保留人工文字；意圖改變時指出問題，不要悄悄改寫。

無論是草稿或待審 PR，開頭都要讓讀者不必展開詳細資料就能看懂。[依變更選擇證據](https://github.com/malinskibeniamin/skills/blob/main/package-my-work/PACKAGING.md#per-pr-delivery)。若為 UI 變更，請將原生附件網址單獨放在一行，或使用下方播放器或 `<video src="...">`。非 UI 變更以圖表和結果取代播放器和表格。若行為和契約都沒有變更，在詳細資料外寫一行 `Evidence: <範例或實測結果>` 即可。移除未使用的預留位置，詳細資料中只保留一則包裝聲明。範本如下：

```markdown
**Deploy preview (<app/provider>):** <verified deep link, labeled fallback, or explicit state/reason; omit when inapplicable>

<one human-authored line about the change and why, or an explicitly labeled agent draft>

![](<hosted-recording-url>)

| Before | After |
| --- | --- |
| ![Previous state](<hosted-before-image>) | ![New state](<hosted-after-image>) |

[Try the prototype](<reviewer-accessible-url>) - <states/variants; access requirement>

<details>
<summary>Agent-generated description</summary>

- Lane / Review: <beneficiary, scope, closest-review paths and owner routing/gaps>
UI packaging: <同一已發布錄影的網址，或依 package-my-work 說明非 UI 的具體原因或擁有者核准的豁免>

- Testing: <commands, observed results, real-entrypoint evidence and gaps>
- Risk / Rollback: <failure modes, blast radius, recovery, detection and gaps>

<verified model/harness attribution when required>

</details>
```

驗證失敗或受阻、實質風險、回復成本高或偵測缺口，應在詳細資料之前提供簡短的**可見警告**。摺疊例行紀錄，不要隱藏阻礙。在代理說明中評估[人工審查交接](https://github.com/malinskibeniamin/skills/blob/main/shared/review-contract.md#human-review-handoff)的全部五項標準，無須新增五個制式標題。保留必要的參考資料、驗收標準及儲存庫專屬欄位。

使用可比較的[基底版本與候選版本的真實畫面](https://github.com/malinskibeniamin/skills/blob/main/commit-push-pr/REFERENCE.md#frontendcustomer-facing-detection--screenshot-table-phase-5)。無法比較時請說明原因，切勿虛構變更前的狀態。原型只能補充證據，不能取代證據。若有多個步驟，請用簡短的時間索引協助審查者找到邊界情況。

### 可點選的審查原型 [#clickable-review-prototypes]

當互動、難以到達的狀態或替代方案適合動手審查時，遵循[原型託管與驗證指南](https://github.com/malinskibeniamin/skills/blob/main/pr/SUMMARY-VIEWS.md#prototype-hosting-and-verification)。

## 描述與風險 [#description-and-risk]

撰寫或更新內文前，閱讀[補充描述指南](https://github.com/malinskibeniamin/skills/blob/main/pr/SUMMARY-VIEWS.md#supporting-description)，了解證據、決策變更及風險。
對於要求或計畫未明確決定、由代理作出的重要選擇，執行[決策差異稽核](https://github.com/malinskibeniamin/skills/blob/main/shared/decision-deltas.md)，直接呼叫 PR 工作流程時也適用。
PR 內文是供操作者使用的精簡摘要；額外摘要產物必須由使用者明確要求。
當存在 `BRANCH.md` 時，在 PR 內文中沿用其 `Goal`、`Decisions`、`Status`、`Known gaps` 與 `Verify`，且除非明確要求 `--track`，否則不要將 `BRANCH.md` 帶入合併差異。
符合條件的非 UI 契約需要[後端圖表](https://github.com/malinskibeniamin/skills/blob/main/excalidraw-diagram/PR-WORKFLOW.md)；UI 錄影仍須遵循 `package-my-work`。
說明回復路徑，並判斷變更是單向門還是雙向門。
列出受影響的使用者、呼叫端、契約及可信故障模式，包括共用消費端。
