---
description: 完善任务描述，或在仍有待定选项时检验计划、决策、想法、头脑风暴方法和界面布局。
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
![/grilling 技能示意图](/diagrams/skills/grilling.svg)

[打开可编辑的 Excalidraw 源文件](/diagrams/skills/grilling.excalidraw)

只有获得明确的委派授权后，才为每个智能体使用全新上下文和独立完整的证据说明；否则在当前上下文中查明事实。

先[界定问题](https://github.com/malinskibeniamin/skills/blob/main/shared/POTETO-NATIVE.md#framing)。如果用户只要求完善任务描述，返回改写后的描述即可。

面临重要的产品或设计选择时，请阅读 [Poteto 适配指南](https://github.com/malinskibeniamin/skills/blob/main/shared/POTETO-NATIVE.md#product-and-planning)。


盘问旨在解决影响重大的未知因素，而不是要求明确每个细节：只要存在由用户保留决定权的重大决策，就不得编写生产代码或进行实现。调用此技能并不代表授权委派任务。

编写计划、RFC 或回复时，阅读[沟通规则](https://github.com/malinskibeniamin/skills/blob/main/shared/communication.md)。
按[依赖加载规则](https://github.com/malinskibeniamin/skills/blob/main/writing-for-agents/SKILL-MECHANICS.md#loading-dependencies)加载技能。

## 1. 构建证据 [#1-build-evidence]

提问前，先检查代码库、测试、文档、环境、文件系统和工具。指出盲点。实际行为比文字说明更有说服力时，先做原型。

`/brain-dump` 是可选的。保留每条机会方向，并从其**答案账本**开始：不要重复询问**已确定**项；只有当不利后果值得关注时才质疑**暂定**项；只有当**未知**项可能使某个方向失效或改变其优先级时才询问。更倾向于直接审订草稿？使用 `/branch-brief`。

## 2. 探索模式 [#2-explore-mode]

如果分歧涉及接口或状态所有权，加载 "codebase-design"，用其调用方草图作为替代方案的依据。将其保留为决策材料，而不是生产代码。

当尚无明确方向时，提出 2 到 3 种方案，并说明权衡、可逆性、证据和建议。对于相互竞争的计划，使用 "plan-arbiter" 调用 Skill 工具。**挑战变体：**当已有明确方向时，以最有力的方式论证最佳替代方案，并指出在什么情况下当前选择会是错误的。

对于面向客户的 UI，请在提问环节之前放置一个 **ASCII 线框图**：在带围栏的 `text` 块中，使用真实标签、控件、分组、顺序以及固定或滚动区域，勾勒每种存在实质差异的布局。保持方框边框对齐；将草图视为结构示意，而非像素级精确呈现。仅当布局构成发生变化时，才同时展示桌面端和移动端。共用的布局只需绘制一次，并标注差异。

绘制决策树，确定当前可回答的决策前沿。使用以下**问题格式**，在一轮带编号的问题中询问整个前沿：

```markdown
**Q1 -- <question title>**
<question or choices>

**Recommended:** <answer>

---

**Q2 -- <question title>**
<question or choices>
```

有把握且可逆的**建议：**答案应视为假设，而不是问题：用一行说明，然后继续推进。只询问证据无法确定且由用户决定的事项。

**停止信号：**“不要再问了”、“直接做”、“别问”或仅指定终点的指令（“创建 PR 草稿”）意味着在本次会话的剩余时间内停止提问。采纳所有尚未确定的建议，将其列为假设，并继续推进至指定终点；只有遇到不可逆或保留给用户决定的事项时才暂停。

提问时，让“是”表示接受推荐方案。

尚未确定的前置条件只会延迟其所在分支。每轮回答后重新计算前沿。在当前流程中查明事实。仅在获得明确授权后才委派任务，并使用全新的上下文和独立完整的任务说明。用户的决策应由用户作出。

## 3. 结束 [#3-exit]

解决会改变架构的决策，或保留给用户决定。对其他事项进行分类：**查找 -> 原型 -> 可逆假设 -> 暂停触发条件**。当不存在任何可能在不被察觉的情况下导致下一个工作切片失效的未解决事项时，即可结束。

## 4. 计划门禁 [#4-plan-gate]

汇集一个**证据包**：请求、计划、规范和标准来源、路径、代码仓库事实、假设和未解决的决策。

- **快速**：任务少于三个，并且没有重大的架构、产品或 UX 选择；在当前流程中检查规范、标准和价值。
- **标准**：在当前流程中分别从产品/规范、工程/标准和设计/UX 视角进行审查。
- **深度风险**：在标准审查的基础上，针对一个可信的、高影响或难以逆转的假设，分别使用 "resilience-review" 和 "steelman" 调用 Skill 工具。

维度：规范 -> `plan-product-hat`；标准 -> `plan-engineering-hat`；设计/UX -> `plan-design-hat`；另加对抗性/价值审查。深度风险触发条件：身份验证、迁移、公共 API、破坏性操作、并发、Temporal、跨服务变更和单向门决策。

**专家注册表：**价值审查使用 "product" 调用 Skill 工具，计划中的 Go 或 `go.mod` 工作使用 "golang" 单独调用 Skill 工具；只有在反复出现遗漏后，才添加专家。每个维度报告 `APPROVED`、`NEEDS_CHANGES`、`BLOCKED` 或 `SKIPPED` 并附上证据；跳过时必须说明原因。按根本原因合并重复发现；调查事实，遇到阻塞性的用户决策时暂停。

仅当用户请求以计划或盘问作为终点时，才要求确认。[ETHOS: Discover Before Commitment]

使用 "domain-modeling" 调用 Skill 工具，将术语记录到 `GLOSSARY.md` 中；只有当权衡难以逆转且令人意外时，才编写 ADR。
