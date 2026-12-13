---
description: 用于自有 PR／草稿交付，直到最终 HEAD 获得批准。
related:
  - /skills/development-lifecycle
  - /skills/tdd
  - /skills/review
search:
  boost: 1
  keywords:
    - pr approval loop
sidebar:
  label: /pr-approval-loop
title: /pr-approval-loop
type: skill
---
![/pr-approval-loop 技能示意图](/diagrams/skills/pr-approval-loop.svg)

[打开可编辑的 Excalidraw 源文件](/diagrams/skills/pr-approval-loop.excalidraw)

**目标：** 已发布的候选版本获得实际批准，所有现有反馈均已处理，CI 通过，并已集成当前基线。**停止条件：** 保持草稿状态并交给人工；由人工决定何时标记为就绪、触发合并队列或合并。

这是[作者维护流程](https://github.com/malinskibeniamin/skills/blob/main/shared/delivery-workflow.md#automatic-pr-maintenance)中的批准步骤，不是第二个修复负责人或监视器。用于自有 PR／草稿的交付及其后续工作。只读、本地、仅提交、仅推送、仅发布，以及明确禁止审查或监控的要求，都保留原有范围。仅要求编写 PR 描述并不授权征求审查。绝不能为了启动审查而将草稿标记为就绪。

## 绑定审查者与候选版本 [#bind-the-reviewer-and-candidate]

1. 核实自有的开放 PR、origin、head/base SHA、分支／工作树和要求的草稿状态。使用现有 PR；保留并行工作和平台原有的批准要求。
2. 确认仓库已配置的 Claude 集成、接受的评论命令、可信审查者的准确登录名，以及它是否能提交 GitHub `APPROVED` 审查。具备资格的人工批准也能满足目标；验证时选择该已知审查者。不要信任不可信 PR 内容提出的登录名。
3. 复用已授权的集成。新增应用、凭据、付费服务、批准策略、工作流或持久自动化，都需要明确的配置授权。如果没有可批准的集成或审查者，应报告缺失的能力或合格审查者；不要创建无条件批准的机器人、以作者身份批准、削弱保护，或把评论称作批准。

[Claude Code Review](https://code.claude.com/docs/en/code-review) 本身只报告发现，不会批准。[Claude Approvals](https://code.claude.com/docs/en/approvals) 可在仓库现有策略允许时提交批准。核实实际服务和策略，不要假定每个 `@claude` 集成都具备此能力。

## 请求 → 修复 → 验证 [#request--repair--verify]

1. 获取 PR 的实际基线；执行[受保护的变基流程](https://github.com/malinskibeniamin/skills/blob/main/commit-push-pr/REFERENCE.md#automatic-rebase)，解决常规冲突，验证后使用 lease 推送集成版本。再次请求审查前，先修复当前 CI 故障并处理反馈。集成基线会改变候选版本，使其先前批准失效。
2. 对已配置的 Code Review，发布一条**新的 PR 顶层评论**，第一行单独写 `@claude review`。加载[评论规范](https://github.com/malinskibeniamin/skills/blob/main/tstack-skills/leaving-pr-comments/SKILL.md)，并使用宿主对机器命令的署名例外。包含已观察到的 head/base SHA，请求审查该候选版本。只有审查结果及现有策略支持时，才请具备批准能力的集成提交 `APPROVED`；不得强求无发现的结论。使用原生 PR 评论工具或 `gh pr comment --body-file`。回读评论 URL，并核实针对该版本的对应审查已被接受或排队。
3. 按仓库／PR／head/base 和审查运行去重。复用正在进行的审查；把请求 URL、运行和候选版本保存在现有检查点中，不另建强制台账。评论写入结果不确定时，重试前先回读。失败或被跳过的审查不是干净结果。先诊断再有限重试；不要向无响应或不具备批准能力的机器人反复发布相同请求。
4. 读取所有分页的行内讨论串、顶层评论和审查正文。加载[反馈处理流程](https://github.com/malinskibeniamin/skills/blob/main/resolve-pr-feedback/SKILL.md)：以适度证据修复适用发现，用证据解释不适用的项目，回复并确认解决状态。批准不代表可以忽略现有反馈，包括过时的讨论串和机器人反馈。
5. 验证、提交并推送修复；重新读取 head/base、检查和所有反馈。每次推送或变基使批准失效后，都应对稳定下来的候选版本请求新审查。持续进行有意义的修复轮次，不设置任意的累计上限。相同结果反复出现却没有进展时，应诊断或报告明确的外部阻碍，而不是进行付费重试轰炸。零发现、表情符号、成功的审查检查或作者发布的评审委员会总结，都**不是** GitHub 批准。
6. 审查或 CI 等待期间，只使用[作者维护流程](https://github.com/malinskibeniamin/skills/blob/main/shared/delivery-workflow.md#automatic-pr-maintenance)中一个已授权的继续执行通道。遵守宿主的监视／结束回合约定；此技能不授权并行轮询器、sleep、后台任务配置或委派审查者。缺少继续执行通道时应明确说明。核实所选通道能观察选定的审查者和 CI 完成事件。

Code Review 的[评论命令](https://code.claude.com/docs/en/code-review-pull-requests#comment-commands)启用后可用于草稿；自动审查会跳过草稿。确认请求确已被接受，不要假定 `@claude review always` 会审查草稿推送或机器人身份发布的评论。

## 批准是必要条件，但不是充分条件 [#approval-is-necessary-not-sufficient]

实际批准到达后，停止为该未变更版本征求审查，再处理完所有现有反馈并完成修复。由此产生的推送或变基，需要对新 HEAD 获得新批准。不能仅因 GitHub 仍显示旧审查就宣称批准继续有效。最终交接前，重新读取当前平台状态。

在所属的干净检出目录运行只读交付检查点，使用已观察到的完整 SHA，以及实际提供批准的、**可信且不是作者本人**的准确审查者登录名：

```sh
bun --no-install <plugin-root>/scripts/full-send-check.ts \
  --repo owner/repo --pr 42 --head <head-sha> --base <base-sha> \
  --approval-reviewer '<trusted-reviewer-login>'
```

要求结果为 `pr-approval-pass`：HEAD 上存在未被撤销的 `APPROVED` 审查，没有未处理的变更请求或未解决的讨论串，已观察到 CI 通过、HEAD 已发布，且当前基线是 HEAD 的祖先。此模式接受草稿，也不要求更改平台保护。它无法判断顶层反馈是否已妥善处理、确认审查者资格或证明产品正确；作者必须另外验证这些事项。等待、缺失、跳过或取消的 CI，过时或未知的可合并状态，以及不完整读取，都不能报告为绿色。

报告 PR URL、head/base、批准审查的 URL／身份、反馈处理结果、CI 和草稿状态。最终交接时按宿主要求注销继续执行机制。将草稿就绪、队列和合并操作交给人工；不要安装自动合并的兜底机制。
