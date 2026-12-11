---
title: /prime
description: 启动或恢复仓库工作，或只读了解进展。用于新对话、上下文压缩后或 /prime。
type: skill
sidebar:
  label: /prime
---

![/prime 技能示意图](/diagrams/skills/prime.svg)

[打开可编辑的 Excalidraw 源文件](/diagrams/skills/prime.excalidraw)

要了解上下文和设计理由，请阅读 [Poteto](https://github.com/malinskibeniamin/skills/blob/main/shared/POTETO-NATIVE.md#orientation-and-explanation)。如果只是了解进展，请使用 [tstack 的只读流程](https://github.com/malinskibeniamin/skills/blob/main/shared/TSTACK.md#catch-up)；建议下一步，但仅在用户要求时恢复工作。

用法：`/prime` 或 `/prime <seed>`（交接信息、议题/PR/Jira、Git 引用、URL 或任务）。
示例：`/prime #123`、`/prime /tmp/handoff.md`。

## 流程 [#flow]

1. 检查仓库的当前状态并确认起始信息；在验证前不要信任这些信息。不需要脚本。
2. 只阅读最有用的文件：适用的 AGENTS/CLAUDE、术语表及其索引、ADR、起始信息中的引用、差异和相关测试或审查。
3. 返回题为 **Prime 简报** 的启动简报：状态、目标、规则、代码索引、风险、行动与下一步阅读材料。

用 `/agent-watchdog` 核查其他运行中的说法，用 `/plan-arbiter` 比较相互竞争的方案，用 `/read-the-damn-docs` 确认当前的外部事实。不要向用户展示模式，也不要粘贴完整文件；概述内容并附上路径。
没有起始信息时：差异 -> 文件 -> 负责人 -> 文档。同一仓库、分支、HEAD 和起始信息已有最新的 `prime-current` 时可跳过重复工作，除非任务或 PR 已变更。参见 [REFERENCE.md](https://github.com/malinskibeniamin/skills/blob/main/prime/REFERENCE.md)。
