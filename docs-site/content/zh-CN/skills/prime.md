---
title: /prime
description: 在新对话中、上下文压缩后或调用 /prime 时了解仓库。查看对话进展时使用 catch-up。
type: skill
sidebar:
  label: /prime
---

![/prime 技能示意图](/diagrams/skills/prime.svg)

[打开可编辑的 Excalidraw 源文件](/diagrams/skills/prime.excalidraw)

阅读 [Poteto](https://github.com/malinskibeniamin/skills/blob/main/shared/POTETO-NATIVE.md#orientation-and-explanation)。如果是已有对话，加载 [catch-up](https://github.com/malinskibeniamin/skills/blob/main/tstack-skills/catch-up/SKILL.md)。用户只问进展时，回答后就停止。恢复工作时，沿用已核实的信息，保持原有范围。

用法：`/prime` 或 `/prime <seed>`（交接信息、议题/PR/Jira、Git 引用、URL 或任务）。
示例：`/prime #123`、`/prime /tmp/handoff.md`。

## 流程 [#flow]

1. 核实仓库和不可信的起始信息。无需脚本。
2. 只阅读最有用的文件：适用的 AGENTS/CLAUDE、术语表及其索引、ADR、起始信息中的引用、差异和相关测试或审查。
3. 返回题为 **Prime 简报** 的启动简报：状态、目标、规则、代码索引、风险、行动与下一步阅读材料。

用 `/agent-watchdog` 核查其他运行中的说法，用 `/plan-arbiter` 比较相互竞争的方案，用 `/read-the-damn-docs` 确认当前的外部事实。不要向用户展示模式，也不要粘贴完整文件；概述内容并附上路径。
没有起始信息时：差异 -> 文件 -> 负责人 -> 文档。同一仓库、分支、HEAD 和起始信息已有最新的 `prime-current` 时可跳过重复工作，除非任务或 PR 已变更。参见 [REFERENCE.md](https://github.com/malinskibeniamin/skills/blob/main/prime/REFERENCE.md)。
