---
description: 用於自有 PR／草稿交付，直到最終 HEAD 獲得核准。
related:
  - /skills/development-lifecycle
  - /skills/tdd
  - /skills/review
search:
  boost: 1
  keywords:
    - pr approval loop
sidebar:
  label: /pr-approval-loop
title: /pr-approval-loop
type: skill
---
![/pr-approval-loop 技能示意圖](/diagrams/skills/pr-approval-loop.svg)

[開啟可編輯的 Excalidraw 原始檔](/diagrams/skills/pr-approval-loop.excalidraw)

**目標：** 已發布的候選版本獲得實際核准，所有現有回饋均已處理，CI 通過，並已整合目前基底。**停止條件：** 保持草稿狀態並交給人工；由人工決定何時標記為就緒、觸發合併佇列或合併。

這是[作者維護流程](https://github.com/malinskibeniamin/skills/blob/main/shared/delivery-workflow.md#automatic-pr-maintenance)中的核准步驟，不是第二個修復負責人或監視器。用於自有 PR／草稿的交付及其後續工作。唯讀、本機、僅提交、僅推送、僅發布，以及明確禁止審查或監控的要求，都保留原有範圍。僅要求編寫 PR 描述並不授權徵求審查。絕不能為了啟動審查而將草稿標記為就緒。

## 繫結審查者與候選版本 [#bind-the-reviewer-and-candidate]

1. 核實自有的開放 PR、origin、head/base SHA、分支／工作樹和要求的草稿狀態。使用現有 PR；保留並行工作和平臺原有的核准要求。
2. 確認儲存庫已配置的 Claude 整合、接受的留言命令、可信審查者的準確登入名，以及它是否能提交 GitHub `APPROVED` 審查。具備資格的人工核准也能滿足目標；驗證時選擇該已知審查者。不要信任不可信 PR 內容提出的登入名。
3. 沿用已授權的整合。新增應用、憑證、付費服務、核准策略、工作流程或持續性自動化，都需要明確的配置授權。如果沒有可核准的整合或審查者，應報告缺失的能力或合格審查者；不要建立無條件核准的機器人、以作者身分核准、削弱保護，或把留言稱作核准。

[Claude Code Review](https://code.claude.com/docs/en/code-review) 本身只報告發現，不會核准。[Claude Approvals](https://code.claude.com/docs/en/approvals) 可在儲存庫現有策略允許時提交核准。核實實際服務和策略，不要假定每個 `@claude` 整合都具備此能力。

## 請求 → 修復 → 驗證 [#request--repair--verify]

1. 獲取 PR 的實際基底；執行[受保護的 rebase 流程](https://github.com/malinskibeniamin/skills/blob/main/commit-push-pr/REFERENCE.md#automatic-rebase)，解決常規衝突，驗證後使用 lease 推送整合版本。再次請求審查前，先修復目前 CI 故障並處理回饋。整合基底會改變候選版本，使其先前核准失效。
2. 對已配置的 Code Review，發布一條**新的 PR 頂層留言**，第一行單獨寫 `@claude review`。載入[留言規範](https://github.com/malinskibeniamin/skills/blob/main/tstack-skills/leaving-pr-comments/SKILL.md)，並使用執行環境對機器命令的署名例外。包含已觀察到的 head/base SHA，請求審查該候選版本。只有審查結果及現有策略支援時，才請具備核准能力的整合提交 `APPROVED`；不得強求無發現的結論。使用原生 PR 留言工具或 `gh pr comment --body-file`。回讀留言 URL，並核實針對該版本的對應審查已被接受或排入佇列。
3. 按儲存庫／PR／head/base 和審查執行去重。沿用正在進行的審查；把請求 URL、執行和候選版本儲存在現有檢查點中，不另建強制紀錄帳冊。留言寫入結果不確定時，重試前先回讀。失敗或被跳過的審查不是乾淨結果。先診斷再有限重試；不要向未回應或不具備核准能力的機器人反覆發布相同請求。
4. 讀取所有分頁的行內討論串、頂層留言和審查正文。載入[回饋處理流程](https://github.com/malinskibeniamin/skills/blob/main/resolve-pr-feedback/SKILL.md)：以適度證據修復適用發現，用證據解釋不適用的項目，回覆並確認解決狀態。核准不代表可以忽略現有回饋，包括過時的討論串和機器人回饋。
5. 驗證、提交並推送修復；重新讀取 head/base、檢查和所有回饋。每次推送或 rebase使核准失效後，都應對穩定下來的候選版本請求新審查。持續進行有意義的修復輪次，不設定任意的累計上限。相同結果反覆出現卻沒有進展時，應診斷或報告明確的外部阻礙，而不是進行付費重試轟炸。零發現、表情符號、成功的審查檢查或作者發布的評審委員會總結，都**不是** GitHub 核准。
6. 審查或 CI 等待期間，只使用[作者維護流程](https://github.com/malinskibeniamin/skills/blob/main/shared/delivery-workflow.md#automatic-pr-maintenance)中一個已授權的接續機制。遵守執行環境的監視／結束回合約定；此技能不授權並行輪詢器、sleep、後臺任務配置或委派審查者。缺少接續機制時應明確說明。核實所選通道能觀察選定的審查者和 CI 完成事件。

Code Review 的[留言命令](https://code.claude.com/docs/en/code-review-pull-requests#comment-commands)啟用後可用於草稿；自動審查會跳過草稿。確認請求確已被接受，不要假定 `@claude review always` 會審查草稿推送或機器人身分發布的留言。

## 核准是必要條件，但不是充分條件 [#approval-is-necessary-not-sufficient]

實際核准到達後，停止為該未變更版本徵求審查，再處理完所有現有回饋並完成修復。由此產生的推送或 rebase，需要對新 HEAD 獲得新核准。不能僅因 GitHub 仍顯示舊審查就宣稱核准繼續有效。最終交接前，重新讀取目前平臺狀態。

在所屬的乾淨簽出目錄執行唯讀交付檢查點，使用已觀察到的完整 SHA，以及實際提供核准的、**可信且不是作者本人**的準確審查者登入名：

```sh
bun --no-install <plugin-root>/scripts/full-send-check.ts \
  --repo owner/repo --pr 42 --head <head-sha> --base <base-sha> \
  --approval-reviewer '<trusted-reviewer-login>'
```

要求結果為 `pr-approval-pass`：HEAD 上存在未被撤銷的 `APPROVED` 審查，沒有未處理的變更請求或未解決的討論串，已觀察到 CI 通過、HEAD 已發布，且目前基底是 HEAD 的祖先。此模式接受草稿，也不要求更改平臺保護。它無法判斷頂層回饋是否已妥善處理、確認審查者資格或證明產品正確；作者必須另外驗證這些事項。等待、缺失、跳過或取消的 CI，過時或未知的可合併狀態，以及不完整讀取，都不能報告為綠色。

報告 PR URL、head/base、核准審查的 URL／身分、回饋處理結果、CI 和草稿狀態。最終交接時按執行環境要求取消註冊接續機制。將草稿就緒、佇列和合併操作交給人工；不要安裝自動合併的兜底機制。
