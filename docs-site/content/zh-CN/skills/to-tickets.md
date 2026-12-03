---
description: 将计划拆分为具有明确阻塞边的贯穿式工单。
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
![`/to-tickets` 技能示意图](/diagrams/skills/to-tickets.svg)

[打开可编辑的 Excalidraw 源文件](/diagrams/skills/to-tickets.excalidraw)

当下文工作流需要模型可调用的技能时，请为每个依赖分别调用 Skill 工具。没有该工具的宿主应按[依赖加载规则](https://github.com/malinskibeniamin/skills/blob/main/writing-for-agents/SKILL-MECHANICS.md#loading-dependencies)完整读取规范 `SKILL.md`。仅供用户调用的技能应推荐给用户，不要自动调用。

使用 `GLOSSARY.md` 中的领域术语并遵循相关 ADR。若存在 `GLOSSARY-MAP.md`，按映射找到对应上下文的词汇表。

将已批准的计划、规格或对话变成可独立验证的纵向切片。
若存在 `CLAUDE.md`，先读它；否则读 `AGENTS.md`。遵循其中的 Issue tracker 指针。缺失时使用 `/work-automation-kit` 或本地后备方案。

## 1. 收集 [#1-gather]

使用现有对话上下文。获取传入规格、问题或 URL 的完整正文和评论。仅在当前代码或领域词汇仍不清楚时探索；遵循项目词汇表和 ADR。先让变更变容易，再做容易的变更。

## 2. 起草切片 [#2-draft-slices]

每个工单：

- 贯穿所需层次的狭窄端到端路径，而非某一层的横向切片。
- 可独立演示或验证，并适合一个全新上下文窗口。
- 只声明真实阻塞项；没有阻塞即表示可开始。
- 描述用户行为和验收，不写易过期的文件路径或代码片段。

**宽泛重构是例外。** 使用 expand、migrate、contract：在旧形式旁增加新形式；按可独立保持绿色的批次迁移调用方；最后删除旧形式。每个 migrate 批次都被 expand 阻塞。contract 被所有 migrate 批次阻塞。若批次不能独立保持绿色，使用集成分支和最终 integrate-and-verify 工单。

若多个工单图仍成立，使用 `/plan-arbiter`。若大型图的前沿或阻塞关系需要检查，使用 `/visual-plan`。

应用[构建工单图约定](https://github.com/malinskibeniamin/skills/blob/main/shared/ticket-graph.md)：发布前验证引用和循环依赖；说明每个切片的公共验收测试接缝能捕捉和遗漏什么。交接前重新读取已发布工单及其阻塞关系。

## 3. 确认 [#3-confirm]

用编号列表展示**标题**、**阻塞于**和**交付内容**。询问粒度、边关系以及是否拆分或合并。迭代到用户批准。

## 4. 发布 [#4-publish]

每个工单发布一个事项，阻塞者优先。不要修改或关闭父事项。

- **本地：** 写入 `.scratch/<feature-slug>/tickets/<NN>-<slug>.md`，从 `01` 编号。每个文件列出阻塞工单编号和标题。
- **跟踪器：** 每个工单创建一个问题。有原生子问题和阻塞关系时使用它们，否则写明确链接。应用已配置的 `ready-for-agent` 角色。

前沿由所有阻塞项已完成的工单组成。

```markdown
# <NN> -- <工单标题>
**构建内容：** <用户视角的端到端行为>
**阻塞于：** <工单编号和标题，或 None -- 可立即开始>
**状态：** ready-for-agent
## 验收标准
- [ ] <可观察标准>
```

对于跟踪器中的工单，存在父工单时，在 `## Parent` 中写明其标题和跟踪器引用，然后添加 `## What to build` 和 `## Acceptance criteria`。已设置原生阻塞关系时省略 `## Blocked by`；仅在回退方案中使用它，保证依赖关系只有一个事实来源。
不要内联实现细节。对于 `/prototype` 代码，添加指向其持久位置的上下文指针。
