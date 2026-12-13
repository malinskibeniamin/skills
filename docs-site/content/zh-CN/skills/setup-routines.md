---
title: /setup-routines
description: 配置 Claude Code 例程，用于 PR 审查、代码库健康检查、问题分类和文档偏差检测。
type: skill
sidebar:
  label: /setup-routines
---
![《/setup-routines》技能示意图](/diagrams/skills/setup-routines.svg)

[打开可编辑的 Excalidraw 源文件](/diagrams/skills/setup-routines.excalidraw)

仅在用户明确要求配置 pstack、Benny 或 webhook，或处理相关问题分诊时，阅读 [Poteto 适配指南](https://github.com/malinskibeniamin/skills/blob/main/shared/POTETO-NATIVE.md#setup-and-automation)。

如果用户明确要求在 T3 Code 中建立持久自动化，推荐 [/t3-workflows](https://github.com/malinskibeniamin/skills/blob/main/t3code-skills/t3-workflows/SKILL.md)，并停止配置 Claude 例程。一次性计划任务和现有的 PR 监控仍使用各自原有的机制。编写工作流并不等于获得启用授权。

配置 [Claude Code 例程](https://claude.ai/code/routines)：由定时计划、GitHub 事件或 API 触发的云端会话。**约束模型：** 钩子和 CLAUDE.md 负责标准，提示词负责定义任务。用 `/agent-watchdog` 检查输出；仅在用户要求时使用 `/visual-recap`。

## 模板 [#templates]

| 模板 | 触发条件 | 结果 |
|---|---|---|
| [pr-review](https://github.com/malinskibeniamin/skills/blob/main/setup-routines/routines/pr-review.md) | `pull_request.opened` | 审查与行内评论 |
| [pr-feedback-resolve](https://github.com/malinskibeniamin/skills/blob/main/setup-routines/routines/pr-feedback-resolve.md) | `pull_request.review_submitted` | 修正、回复并解决讨论 |
| [issue-triage](https://github.com/malinskibeniamin/skills/blob/main/setup-routines/routines/issue-triage.md) | `issues.opened` | 分类、添加标签并调查 |
| [weekly-health](https://github.com/malinskibeniamin/skills/blob/main/setup-routines/routines/weekly-health.md) | 每周 | 发布健康报告议题 |
| [docs-drift](https://github.com/malinskibeniamin/skills/blob/main/setup-routines/routines/docs-drift.md) | 每周 | 为过时文档创建 PR 或议题 |

## 设置 [#setup]

1. **前提：** 可访问 Claude Code 网页端，已通过 `/web-setup` 连接 GitHub，并使用符合条件的方案。
2. **选择：** 钩子 → pr-review；处理反馈 → pr-feedback-resolve；议题分流 → issue-triage；质量门禁 → weekly-health；参考文档 → docs-drift。
3. **网页端：** 在[例程页面](https://claude.ai/code/routines)创建例程并命名，粘贴 `routines/*.md`，填入 `OWNER` 和 `REPO`，选择仓库和环境，设置事件、定时或 API 触发，移除不用的连接器后保存。
4. **CLI 仅用于定时计划：** `/schedule daily codebase health check at 9am`。GitHub 和 API 触发器在网页端设置。
5. **自定义：** 调整项目检查、标签、范围和连接器操作。保持提示词稳定，让仓库规则持续演进。示例和 API 设置见 [REFERENCE.md](https://github.com/malinskibeniamin/skills/blob/main/setup-routines/REFERENCE.md)。
6. **手动试跑一次：** 在网页端选择 **Run now** 或执行 `/schedule run`。跟踪返回的会话、检查输出并减少偏差。参考文档还涵盖约束、触发器和故障排查。

例程必须能在笔记本电脑关机后继续执行，并通过与交互式工作相同的 PostToolUse/Stop 门禁。
