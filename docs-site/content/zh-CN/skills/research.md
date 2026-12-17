---
description: 需要附有来源的报告、API 资料、阅读笔记或设计决策记录时使用。
related:
  - /skills/development-lifecycle
  - /skills/tdd
  - /skills/review
search:
  boost: 1
  keywords:
    - research
sidebar:
  label: /research
title: /research
type: skill
---
![/research 技能示意图](/diagrams/skills/research.svg)

[打开可编辑的 Excalidraw 源文件](/diagrams/skills/research.excalidraw)

为获授权的研究智能体提供全新上下文及来源、任务指针，不要复制协调者的对话。

恢复上下文、解释行为或设计理由时，请阅读 [Poteto 适配指南](https://github.com/malinskibeniamin/skills/blob/main/shared/POTETO-NATIVE.md#orientation-and-explanation)。


默认以内联方式开展研究；后台工作需要显式委派或使用 `/swarm`。

1. 将每项论断追溯到**一手资料**：官方文档、源代码、规范和第一方 API。
2. 写入单个 Markdown 产物，并为每项论断引用来源；标出所有无法确认的内容，并说明查找过的位置。
3. 遵循仓库的笔记约定：探索性调研保留在暂存区或记忆中；只有可供决策的研究结果才会进入 `docs/`。

## 路由 [#routing]

- 实现前比较界面模式 -> 改为加载 [/ui-research](https://github.com/malinskibeniamin/skills/blob/main/ui-research/SKILL.md)。
- 需要立即获取 API 或版本事实 -> 以内联方式使用 `/read-the-damn-docs`，不生成产物。
- 需要了解代码或设计为何存在 -> 阅读 [DESIGN-RATIONALE.md](https://github.com/malinskibeniamin/skills/blob/main/research/DESIGN-RATIONALE.md)；追溯
  源代码历史和决策证据，不臆测意图。
- 视频 -> `/video-research`；将带时间戳的转录文本、OCR 结果和帧画面视为证据。
- 需要经过对抗性验证的多来源报告 -> 使用深度研究框架。
- 此技能 -> 开展聚焦的资料阅读工作，并生成附有引用的 Markdown 产物。
