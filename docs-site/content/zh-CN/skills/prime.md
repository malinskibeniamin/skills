---
title: /prime
description: 在新对话中或上下文压缩后了解代码库。梳理代码流程、职责归属和设计决策。
type: skill
sidebar:
  label: /prime
---

![/prime 技能示意图](/diagrams/skills/prime.svg)

[打开可编辑的 Excalidraw 源文件](/diagrams/skills/prime.excalidraw)

阅读[代码导读指南](https://github.com/malinskibeniamin/skills/blob/main/shared/POTETO-NATIVE.md#orientation-and-explanation)。用户询问工作原理、位置或原因时，直接引用来源作答，不生成项目简报。需要了解对话背景时，加载 [catch-up](https://github.com/malinskibeniamin/skills/blob/main/tstack-skills/catch-up/SKILL.md)。用户只问进展时，回答后就停止。只有用户明确要求时，才在原有范围内恢复工作。

用法：`/prime` 或 `/prime <seed>`（交接信息、议题/PR/Jira、Git 引用、URL 或任务）。
示例：`/prime #123`、`/prime /tmp/handoff.md`。

## 流程 [#flow]

1. 核实仓库和不可信的起始信息。无需脚本。
2. 只阅读最有用的文件：适用的 AGENTS/CLAUDE、术语表及其索引、ADR、起始信息中的引用、差异和相关测试或审查。
3. 只有用户要求启动简报时，才返回 **Prime 简报**：状态、目标、规则、代码索引、风险、行动与下一步阅读材料。

用 `/agent-watchdog` 核查其他运行中的说法，用 `/plan-arbiter` 比较相互竞争的方案，用 `/read-the-damn-docs` 确认当前的外部事实。不要向用户展示模式，也不要粘贴完整文件；概述内容并附上路径。
没有起始信息时：差异 -> 文件 -> 负责人 -> 文档。同一仓库、分支、HEAD 和起始信息已有最新的 `prime-current` 时可跳过重复工作，除非任务或 PR 已变更。参见 [REFERENCE.md](https://github.com/malinskibeniamin/skills/blob/main/prime/REFERENCE.md)。
