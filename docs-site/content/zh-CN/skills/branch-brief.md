---
description: 在编写代码前，起草并审订基于代码库事实的 BRANCH.md 契约。
related:
  - /skills/development-lifecycle
  - /skills/tdd
  - /skills/review
search:
  boost: 1
  keywords:
    - branch brief
sidebar:
  label: /branch-brief
title: /branch-brief
type: skill
---
![`/branch-brief` 技能示意图](/diagrams/skills/branch-brief.svg)

[打开可编辑的 Excalidraw 源文件](/diagrams/skills/branch-brief.excalidraw)

用一份人类能在几秒内扫读并审订的基于代码库的 `BRANCH.md` 契约，替代冗长的前置问答。识别优于回忆：先呈现该包当前已经存在的事实，再提出具体的“是/否”选项，而不是提出开放式问题。

改编自 Sebastian McKenzie 在 `sebmck/react`（`sebmck/one-update-path`）中的 `BRANCH.md` 工作流。加载 [TEMPLATE.md](https://github.com/malinskibeniamin/skills/blob/main/branch-brief/TEMPLATE.md) 获取完整的章节结构与篇幅伸缩规则。

## 1. 静默包侦察 [#1-silent-package-recon]

吸收用户的提示、限制条件和底线。在提出任何问题之前，先直接检查目标包：

- 核心归属文件、调用方、公开导出与共享状态所有者。
- 现有测试、类型检查、代码检查、构建与基准脚本（以及已知的既有失败项）。
- 用户可能未记在脑中的隐藏耦合或不变量。

明确区分观察到的仓库事实（`file:line` 与实际命令输出）和推断出的提议。绝不捏造测量数据、基准结果或已敲定的人类决策。

## 2. 起草 `BRANCH.md` [#2-draft-branch-md]

参考 [TEMPLATE.md](https://github.com/malinskibeniamin/skills/blob/main/branch-brief/TEMPLATE.md)，在工作树根目录用简洁直白的语言编写 `BRANCH.md`。根据任务规模调整长度（普通功能分支约 40 行；多 PR 长期路线使用完整表格），删去不适用的章节。

在草稿中清晰区分三个层次：

1. **包内既有事实（已观察）：** 具体文件、调用方、状态所有者和当前测试/检查基线，在人类做决定前补齐认知盲区。
2. **提议契约（`[proposed: yes/no]`）：** 判定标准（“以什么为准”）、目标、不在范围内事项、严格优先级顺序、关键不变量，以及 2–4 个附带一行理由的二元权衡。
3. **如实记录状态与验证：** 可直接运行的精确命令、尚未运行指标标注 `Not measured yet`，以及已知的既有失败项。

### 跟踪模式 [#tracking-mode]

- **默认（普通功能 PR）：** 将 `BRANCH.md` 加入 `.git/info/exclude`（通过 `git rev-parse --git-path info/exclude` 解析，确保兼容链接工作树），避免契约文件意外合入 `main`。
- **`--track`（长期实验分支）：** 让 Git 跟踪 `BRANCH.md`，并与代码变更在同一提交中同步更新。

## 3. 审订门禁 [#3-redline-gate]

展示精简草稿（或 `BRANCH.md` 摘要），并附带简短的 **请审订（是/否）** 列表，仅覆盖关键的 `[proposed]` 项。在重大提议决策未确认前，不要修改生产代码。

若用户给出推进信号（“go”、“看起来不错”、“全部同意”），则锁定所有待定提议并开始执行。

## 4. 锁定并持续维护 [#4-lock-and-maintain]

立即应用用户的审订意见：

- 将已确认或修改后的选择移入 `## Decisions`（`Decision | Why`），并移除 `[proposed]` 标记。
- 执行过程中，每当实际情况变化就更新 `BRANCH.md`：
  - `## Status`：记录真实数据，并标注 `Measured on latest code? (Yes / No)`。
  - `## Dead ends`：记录失败方案及原因/数据，防止恢复的会话和子智能体重复踩坑。
  - `## Known gaps`：如实记录尚未验证的浏览器、环境或边界场景。

只要存在 `BRANCH.md`，会话启动和上下文压缩后的钩子会自动将后续轮次和工作树重新锚定到该文件。

## 5. 干净交付 [#5-ship-cleanly]

通过 `/commit-push-pr` 或 `/pr` 创建或更新 PR 时，直接从 `BRANCH.md` 提取 `Goal`、`Decisions`、`Status`、`Known gaps` 和 `Verify` 写入 PR 描述。除非明确使用 `--track`，否则不要将 `BRANCH.md` 带入合并差异。
