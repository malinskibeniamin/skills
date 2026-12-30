---
title: /ux-copy
description: 编写或审查产品界面文案。适用于修改按钮、标签、标题、对话框、错误、空状态、提示消息、帮助、i18n 或术语。
type: skill
sidebar:
  label: /ux-copy
---
![“/ux-copy”技能示意图](/diagrams/skills/ux-copy.svg)

[打开可编辑的 Excalidraw 源文件](/diagrams/skills/ux-copy.excalidraw)

好的界面文案能让人预判每个控件的作用。如果缩短后的版本改变了这种预判，它就更差。

## 编写

1. 阅读操作的处理代码。如果文案与代码不一致，描述代码的实际行为并报告差异；问题可能出在代码中。
2. 先写控件文案。每个标签都说明实际会发生什么：需要管理员批准时，用“Request access”，而不是“Join”。
3. 仅针对用户仍可能误解的内容添加正文，并参照[影响决定的事实](https://github.com/malinskibeniamin/skills/blob/main/ux-copy/REFERENCE.md#facts-that-change-the-decision)。好的文案保持不变。

阅读 [REFERENCE.md](https://github.com/malinskibeniamin/skills/blob/main/ux-copy/REFERENCE.md)，了解措辞、大小写、长度和示例。
使用项目术语表和规范产品名称；[GLOSSARY.md](https://github.com/malinskibeniamin/skills/blob/main/ux-copy/GLOSSARY.md) 仅适用于特定产品。
处理本地化和词汇时，加载 [better-writing](https://github.com/malinskibeniamin/skills/blob/main/jakubkrehel-skills/better-writing/SKILL.md)；以本技能的规则为准。

不得编造行为、权限、原因或恢复方法；在界面之外指出信息缺口。
仅进行请求的修改。不得暗示已经获得人工批准。

## 审查

结合上下文阅读变更的文案。提供位置、原文引用、问题模式名称以及改写或删除建议。
无问题的审查须列出读过的文件和检查过的不同 UI 字符串数量。
不能依据源码声称已进行视觉检查。审查不修改文件。

## 范围和检查

涵盖 TSX/JSX、i18n 和聊天 UI，不涵盖文档或回复。编写说明性文字时，请阅读 [Poteto](https://github.com/malinskibeniamin/skills/blob/main/shared/POTETO-NATIVE.md#writing)。

钩子：从 `scripts/` 安装 `ux-copy-check.sh`、`prose-style-check.sh` 和 `_hook-lib.sh`，
用于 PostToolUse `Edit|Write`；须确认已激活。例外须注明理由：
`// allow: ux-copy [reason]`、`<!-- allow: prose-style [reason] -->`。
[语气评估](https://github.com/malinskibeniamin/skills/blob/main/ux-copy/evals/RUBRIC.md)。
