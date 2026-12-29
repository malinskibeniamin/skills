---
description: 提交、推送與發佈 PR，或執行明確授權的合併；--no-pr 在推送後停止。
related:
  - /skills/development-lifecycle
  - /skills/tdd
  - /skills/review
search:
  boost: 1
  keywords:
    - commit push pr
sidebar:
  label: /commit-push-pr
title: /commit-push-pr
type: skill
---
![／commit-push-pr 技能圖解](/diagrams/skills/commit-push-pr.svg)

[開啟可編輯的 Excalidraw 原始檔](/diagrams/skills/commit-push-pr.excalidraw)

閱讀 [Poteto 適配指南](https://github.com/malinskibeniamin/skills/blob/main/shared/POTETO-NATIVE.md#execution)。

只載入一次相關的[參考章節](https://github.com/malinskibeniamin/skills/blob/main/commit-push-pr/REFERENCE.md)與[相依項目](https://github.com/malinskibeniamin/skills/blob/main/writing-for-agents/SKILL-MECHANICS.md#loading-dependencies)。優先使用主機提供的工具。

僅在明確要求時合併：[合併規範](https://github.com/malinskibeniamin/skills/blob/main/commit-push-pr/references/merge.md)。

## 前置檢查 [#preflight]

1. 先確認交付終點。若僅提交，略過遠端儲存庫與 `gh` 的前置檢查。
2. 檢查狀態、差異、分支及歷史記錄。推送或建立 PR 前，確認現有 PR；若自有 PR 落後基底分支，執行[自動變基](https://github.com/malinskibeniamin/skills/blob/main/commit-push-pr/REFERENCE.md#automatic-rebase)。
3. 推送／PR：[自動設定審查保障](https://github.com/malinskibeniamin/skills/blob/main/shared/review-enforcement.md)；遵守較窄的終點範圍。
4. 處理 PR 時檢查堆疊（允許時使用 `gh stack view --json`）。只負責一個層級；不得預設執行 `gh stack submit`。
5. 使用負責該領域的技能進行審查；已授權的評審團審查應保留實際涵蓋範圍，不要僅因是否具名呼叫技能而阻擋工作。
6. 對可執行的 PR 工作，載入 [dogfood](https://github.com/malinskibeniamin/skills/blob/main/dogfood/SKILL.md)；要求目前有效的 PASS。BLOCKED 需要使用者豁免。
7. 依用途暫存；歸屬不明時先詢問。

## 提交 [#commit]

若使用 Changesets，完成檢查後載入 [changesets](https://github.com/malinskibeniamin/skills/blob/main/t3code-skills/changesets/SKILL.md)。

1. 保留現有功能分支。若在預設分支上，依擁有者的規則為新分支命名；沒有規則時用 `type/description`。
2. 對每個內聚的群組，先執行 `git add <explicit paths>`，再使用 `type(scope): description`：小寫、5 至 72 個字元，結尾不加句號。
3. 明確要求僅提交時，檢查工作目錄乾淨後在此停止。
4. 推送／PR、任何 CI 修正或變基：顯示 `origin/<branch>..HEAD`，然後設定追蹤並推送。
5. 改寫由使用者擁有的功能分支時，使用 `--force-with-lease`，無須再次詢問許可。絕不可使用一般的強制推送；改寫預設、共用、他人擁有或正由他人並行使用的分支，需要明確許可。

## 提取要求 [#pull-request]

`--no-pr` 絕不會建立 PR。推送後執行[現有 PR 維護](https://github.com/malinskibeniamin/skills/blob/main/pr/SKILL.md#existing-pr)，再檢查工作目錄。

1. 基底：`"${CLAUDE_PLUGIN_ROOT:-.}/scripts/resolve-pr-base.sh"`。後續工作沿用目前的 PR 與[中繼資料](https://github.com/malinskibeniamin/skills/blob/main/commit-push-pr/references/metadata.md)，包括草稿狀態。建立草稿 PR 無須核准；堆疊使用 `/stacked-prs`。
2. 只載入一次[影響評估](https://github.com/malinskibeniamin/skills/blob/main/quantify-impact/SKILL.md)與[內文](https://github.com/malinskibeniamin/skills/blob/main/pr/SKILL.md)。[file-pr](https://github.com/malinskibeniamin/skills/blob/main/tstack-skills/file-pr/SKILL.md) 是另一個入口，並非必要步驟。
3. 必須提供[視覺證據](https://github.com/malinskibeniamin/skills/blob/main/commit-push-pr/REFERENCE.md#frontendcustomer-facing-detection--screenshot-table-phase-5)，或說明適用範圍內的例外。
4. 確認可見性。公開推送前，移除提交、標題、內文與證據中的內部組織、儲存庫、產品名稱、人名及私人連結。
5. 在內文簡述檢查結果、限制及實際試用情形。確認已發布的內文與媒體，更新過時的證據。

持續維護由[維護負責流程](https://github.com/malinskibeniamin/skills/blob/main/shared/delivery-workflow.md#automatic-pr-maintenance)統一負責；監看前先選擇原生接續機制，不要重複啟動派送器。

除非使用者明確要求，否則不要執行 `/visual-recap` 或 `/make-pr-easy-to-review`。

## 完成作業 [#completion]

PR／草稿：載入[核准循環](https://github.com/malinskibeniamin/skills/blob/main/pr-approval-loop/SKILL.md)。

1. 檢查 CI；缺少、等待中或略過的檢查都不算通過。
2. 自動修復適用的回饋、CI 問題及衝突；驗證並推送；透過單一、已授權的接續機制持續處理。
3. 回報 HEAD、PR、檢查結果、審查缺口，以及接續方式或阻礙；遵守較窄的停止條件。
4. 遵循 CLAUDE.md：意圖／影響／狀態，並在最後的狀態行附上完整 PR URL，包括更新時。

保留不相關的工作；明確回報失敗與復原方式。
