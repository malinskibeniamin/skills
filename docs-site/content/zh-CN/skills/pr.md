---
description: 在撰写 PR 描述，或持续更新当前会话中已打开 PR 的范围、业务价值和证据时使用。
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
![展示 /pr 技能的图表](/diagrams/skills/pr.svg)

[打开可编辑的 Excalidraw 源文件](/diagrams/skills/pr.excalidraw)

完整的 [Matt Pocock 源文件](https://github.com/malinskibeniamin/skills/blob/main/vendor/mattpocock/upstream/skills/engineering/pr/SKILL.md)和[原始署名](https://github.com/malinskibeniamin/skills/blob/main/vendor/mattpocock/upstream/skills/engineering/pr/CREDITS.md)已随整套技能固定版本。此本地适配保留下述 PR 描述、证据及当前会话 PR 所有权规则。


阅读[保护读者注意力的约定](https://github.com/malinskibeniamin/skills/blob/main/shared/communication.md)。

## 现有 PR [#existing-pr]

在会话开始或恢复时、范围、实现或证据发生实质变化后，以及交接前：

1. 用宿主工具查找本会话中仍打开的 PR（允许时可用 `gh pr view`）。核实仓库、源分支、目标分支和所有权。查询失败不代表 PR 不存在。不要选择无关的 PR，也不要擅自新建替代项。
2. 将已发布的描述与**完整 PR 差异**、原始目标及当前验证结果对照，而非只看最近一轮对话或提交。对于堆叠 PR，逐一对照父分支评估受影响的层。检查当前 PR 头提交的[部署预览](#deploy-previews)。按照[视觉标注](https://github.com/malinskibeniamin/skills/blob/main/commit-push-pr/REFERENCE.md#visual-annotations)检查截图、标记和图例是否过时。
3. 单独加载 [quantify-impact](https://github.com/malinskibeniamin/skills/blob/main/quantify-impact/SKILL.md)。重新评估业务价值及产品或代码库影响；复用仍有效的证据，重跑已失效的比较，并删除缺乏依据的主张。价值未知时明确写出 `not established`。
4. 对已获授权的修改或交付，一并刷新受影响的截图、标记及图例；保留人工开头（意图过时时提醒作者编辑），刷新代理草拟的开头，就地替换过时的代理条目，简明说明受益方、价值、证据及实质风险。更新[人工审查交接](https://github.com/malinskibeniamin/skills/blob/main/shared/review-contract.md#human-review-handoff)，包括审查人指派、恢复及检测缺口。保留人工意图和必需证据；链接详情，跳过准确描述，省略会话日志。
5. 编辑后重新读取托管平台上的正文，确认其描述的是已发布的源分支状态。只读请求仅报告偏差，不编辑。明确要求仅本地修改或禁止推送时，暂缓发布；绝不将未发布的工作描述为已交付。

## 部署预览 [#deploy-previews]

创建、更新或交接 PR 时，先提供当前头提交中[直接打开变更界面的已验证链接](https://github.com/malinskibeniamin/skills/blob/main/pr/SUMMARY-VIEWS.md#deploy-preview-entry-points)。使用 `**Deploy preview (<app/provider>):**` 和 `[从这里开始测试：<场景>](<已验证的预览地址>)`。

如果预期的预览正在等待、部署失败或不可用，开头改为说明状态和原因。如果无法验证目标界面，注明备用入口并给出步骤，或说明验证受到什么阻碍。推送后、部署完成后及交接前重新检查，替换过时条目，不要重复添加。仅在既没有预览也不预期有预览时省略此项。

## 正文模板 [#body-template]

使用简洁易懂、描述结果且符合仓库规范的标题。标题和说明变更及原因的那一行属于人类作者：保留其提供的措辞。代拟时，明确标记标题和开头为等待人工编辑的代理草稿；不得声称由人类撰写或已获认可。已获授权的草稿 PR 可以继续发布。维护时保留人工文本；意图变化时指出问题，不要悄悄改写。

无论是草稿还是待审 PR，开头都要让读者无需展开详情就能看懂。[按变更选择证据](https://github.com/malinskibeniamin/skills/blob/main/package-my-work/PACKAGING.md#per-pr-delivery)。对于 UI 变更，请单独一行放置原生附件 URL，或使用下方的播放器或 `<video src="...">`。非 UI 变更用图表和结果替换播放器和表格。若行为和契约均未变化，只需在详情外写一行 `Evidence: <示例或实测结果>`。移除未使用的占位符，详情内只保留一条打包声明。模板如下：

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
UI packaging: <同一已发布录屏的 URL，或按 package-my-work 说明非 UI 的具体原因或所有者批准的豁免>

- Testing: <commands, observed results, real-entrypoint evidence and gaps>
- Risk / Rollback: <failure modes, blast radius, recovery, detection and gaps>

<verified model/harness attribution when required>

</details>
```

验证失败或受阻、实质风险、回滚成本高或检测缺口，应在详情之前提供简短的**可见警告**。折叠常规记录，不要隐藏阻碍。在代理说明中评估[人工审查交接](https://github.com/malinskibeniamin/skills/blob/main/shared/review-contract.md#human-review-handoff)的全部五项标准，无需新增五个套话标题。保留必需的引用、验收标准及仓库专有字段。

使用可比较的[基准版本和候选版本的真实截图](https://github.com/malinskibeniamin/skills/blob/main/commit-push-pr/REFERENCE.md#frontendcustomer-facing-detection--screenshot-table-phase-5)。无法比较时说明原因，切勿虚构变更前的状态。原型只能补充证据，不能取代证据。若有多个步骤，用简短的时间索引帮助审查者定位边界情况。

### 可点击的审查原型 [#clickable-review-prototypes]

当交互、难以到达的状态或备选方案适合动手审查时，遵循[原型托管和验证指南](https://github.com/malinskibeniamin/skills/blob/main/pr/SUMMARY-VIEWS.md#prototype-hosting-and-verification)。

## 描述与风险 [#description-and-risk]

撰写或更新正文前，阅读[补充描述指南](https://github.com/malinskibeniamin/skills/blob/main/pr/SUMMARY-VIEWS.md#supporting-description)，了解证据、决策变化和风险。
对于请求或计划未明确、由代理作出的重要选择，执行[决策差异审计](https://github.com/malinskibeniamin/skills/blob/main/shared/decision-deltas.md)，直接调用 PR 工作流时也适用。
PR 正文是供操作人员使用的精简摘要；额外总结产物必须由用户明确要求。
当存在 `BRANCH.md` 时，在 PR 正文中复用其 `Goal`、`Decisions`、`Status`、`Known gaps` 和 `Verify`，且除非明确要求 `--track`，否则不要将 `BRANCH.md` 带入合并差异。
符合条件的非 UI 契约需要[后端图表](https://github.com/malinskibeniamin/skills/blob/main/excalidraw-diagram/PR-WORKFLOW.md)；UI 录屏仍须遵循 `package-my-work`。
说明回滚路径，并判断变更是单向门还是双向门。
列出受影响的用户、调用方、契约及可信故障模式，包括共享消费者。
