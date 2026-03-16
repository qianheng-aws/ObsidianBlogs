---
publish: true
tags:
  - claude-code
---
#claude-code

> 调研日期：2026-02-27
> 调研对象：Claude Code CLI 工具 + 官方插件仓库 (anthropics/claude-code)
> 调研目的：深入理解 Claude Code 的核心工作机制与关键技术

---

## 目录

1. [概述](#1-概述)
2. [核心架构：Agentic Loop](#2-核心架构agentic-loop)
3. [System Prompt 工程](#3-system-prompt-工程)
4. [工具系统 (Tool System)](#4-工具系统-tool-system)
5. [记忆机制 (Memory)](#5-记忆机制-memory)
6. [上下文管理 (Context Management)](#6-上下文管理-context-management)
7. [权限与安全体系](#7-权限与安全体系)
8. [多 Agent 协作](#8-多-agent-协作)
9. [Hook 事件系统](#9-hook-事件系统)
10. [MCP 外部工具集成](#10-mcp-外部工具集成)
11. [插件扩展体系](#11-插件扩展体系)
12. [IDE 集成](#12-ide-集成)
13. [对话历史存储](#13-对话历史存储)
14. [Prompt Caching 机制](#14-prompt-caching-机制)
15. [总结与技术评价](#15-总结与技术评价)
16. [Appendix A: System Prompt 原文（节选）](#appendix-a-system-prompt-原文节选)
17. [Appendix B: 内置工具定义原文（节选）](#appendix-b-内置工具定义原文节选)
18. [Appendix C: Settings 配置示例](#appendix-c-settings-配置示例)

---

## 1. 概述

### 1.1 Claude Code 是什么

Claude Code 是 Anthropic 官方推出的命令行 AI 编程助手，运行在终端中，能理解代码库并通过自然语言帮助用户完成编码任务——包括执行常规任务、解释代码、处理 Git 工作流等。

### 1.2 开源情况

| 组件 | 是否开源 | 说明 |
|------|---------|------|
| 核心 CLI | **否** | 闭源，以编译包分发（npm / Homebrew / 安装脚本） |
| 插件仓库 | 公开但非开源 | LICENSE: `© Anthropic PBC. All rights reserved.` |

核心 CLI 使用 TypeScript 编写，分发渠道包括 npm (`@anthropic-ai/claude-code`)、Homebrew、官方安装脚本（macOS/Linux/Windows）。

### 1.3 核心工作机制一句话总结

**Claude Code = System Prompt + Tool Calling + Memory + Context Management**

底层遵循标准的 **Agentic Loop**（代理循环）范式，与 OpenAI function calling、LangChain Agent 属于同一类架构。其差异化竞争力来自于精心设计的 Prompt 工程、工具接口设计、上下文管理机制和 CLI 层的硬性安全保障。

---

## 2. 核心架构：Agentic Loop

### 2.1 基本循环

```
用户输入
    │
    ▼
┌─────────────────────────────────┐
│        Context 组装层            │
│  System Prompt（行为规范+工具定义）│
│  + CLAUDE.md（项目规范）          │
│  + MEMORY.md（跨会话记忆）        │
│  + 环境快照（git/platform/date）  │
└──────────────┬──────────────────┘
               │
               ▼
┌──────────────────────────────────┐
│          Agentic Loop            │
│                                  │
│  ┌─→ LLM 推理                   │
│  │      │                        │
│  │      ▼                        │
│  │   决定调用哪个工具 + 参数       │
│  │      │                        │
│  │      ▼                        │
│  │   CLI 层：权限检查 → 执行工具   │
│  │      │                        │
│  │      ▼                        │
│  │   工具结果回传给 LLM           │
│  │      │                        │
│  └──────┘                        │
│     （循环直到 LLM 认为任务完成）   │
└──────────────────────────────────┘
```

### 2.2 关键特征

- **LLM 驱动决策**：每一步做什么（调用哪个工具、传什么参数、何时停止）全部由 LLM 推理决定
- **CLI 层提供执行环境**：工具的实际执行（读写文件、运行命令）由 CLI 代码完成
- **用户在环路中**：权限系统允许用户在工具执行前审批或拒绝

### 2.3 用户可见的表现

用户在终端中看到的"思考过程"，本质上就是 LLM 在 System Prompt 约束下选择工具和规划步骤的推理链。工具调用的参数和结果也会展示给用户（取决于权限模式）。

---

## 3. System Prompt 工程

System Prompt 是 Claude Code 的"灵魂"——一段几千字的英文指令，在每次对话启动时注入给 LLM，用户不可见。它不是简单的"你是一个编程助手"，而是一份**详细的行为操作手册**。

> System Prompt 英文原文见 [Appendix A](#appendix-a-system-prompt-原文节选)

### 3.1 主要章节结构

| 章节 | 核心内容 |
|------|---------|
| **身份定义** | "You are Claude Code, Anthropic's official CLI for Claude" |
| **System 基础规则** | 工具权限、输出格式、hook 处理、prompt injection 防护 |
| **Doing tasks** | 编码行为规范（先读后改、不过度工程化、安全编码等） |
| **Executing actions with care** | 操作安全（可逆性评估、破坏性操作确认） |
| **Using your tools** | 工具选择指导（专用工具优先于 Bash） |
| **Git Commit 协议** | 完整的 commit 流程（10+ 条具体规则） |
| **创建 PR 协议** | PR 标题/描述/推送的标准化流程 |
| **Tone and style** | 风格约束（简洁、无 emoji、引用行号） |
| **Auto Memory** | 记忆系统使用指南 |
| **Environment** | 运行环境信息注入 |

### 3.2 关键编码规范（从实践中提炼）

以下规则每一条背后可能都是真实用户踩过的坑：

```
- "不要修改你没有读过的代码"          → 防止 LLM 凭印象瞎改
- "三行相似代码好过一个过早的抽象"      → 抑制 LLM 过度生成的倾向
- "不要为不可能的场景加错误处理"        → 避免过度工程化
- "不要给没改过的代码加注释/类型注解"   → 控制变更范围
- "永远创建新 commit 而不是 amend"     → 防止 pre-commit 失败后误 amend 上一个 commit
- "永远不要 --no-verify 跳过 hooks"   → 尊重项目的质量门禁
- "注意 OWASP Top 10 漏洞"          → 安全编码意识
```

### 3.3 操作安全原则

System Prompt 中有一段关于操作安全的详细指导，核心理念是 **"measure twice, cut once"**（三思而后行）：

- **可逆操作**（编辑文件、跑测试）→ 自由执行
- **难以逆转的操作**（force-push、reset --hard、删分支）→ 必须确认
- **影响他人的操作**（push 代码、创建 PR、发消息）→ 必须确认
- **遇到陌生状态**（未知文件、分支、lock file）→ 先调查再处理

---

## 4. 工具系统 (Tool System)

### 4.1 内置工具清单

Claude Code 内置了一组语义明确的专用工具，而非提供一个万能的 `run_command`：

| 工具                           | 用途                  | 关键约束                       |
| ---------------------------- | ------------------- | -------------------------- |
| `Read`                       | 读取文件                | 支持图片/PDF/Notebook          |
| `Edit`                       | 精确字符串替换             | `old_string` 必须唯一；必须先 Read |
| `Write`                      | 创建/覆写文件             | 已有文件必须先 Read               |
| `Bash`                       | 执行 Shell 命令         | 有专用工具时禁止用 Bash 替代          |
| `Glob`                       | 文件模式匹配              | 替代 find/ls                 |
| `Grep`                       | 内容搜索（基于 ripgrep）    | 替代 grep/rg                 |
| `Task`                       | 启动子 Agent           | 多种 subagent_type           |
| `WebFetch`                   | 抓取网页内容              | 不支持认证 URL                  |
| `NotebookEdit`               | 编辑 Jupyter Notebook | 按 cell 操作                  |
| `AskUserQuestion`            | 向用户提问               | 支持多选/预览                    |
| `EnterPlanMode`              | 进入规划模式              | 非平凡任务主动使用                  |
| `TodoWrite` / `TaskCreate` 等 | 任务管理                | 多 Agent 协作时使用              |
| `SendMessage`                | Agent 间通信           | 团队模式使用                     |

### 4.2 工具设计的精细度

工具接口的设计体现了对 LLM 行为弱点的深刻理解：

| 设计选择 | 解决的问题 |
|---------|-----------|
| `Edit`（精确替换）而非 `Write`（全量覆写） | 减少 LLM 重写整个文件时引入的错误 |
| `Edit` 要求 `old_string` 唯一匹配 | 防止误改文件中的同名代码段 |
| `Edit` 强制先 `Read` | LLM 不能凭记忆编辑，必须看到最新内容 |
| `Glob`/`Grep` 独立于 `Bash` | CLI 控制输出格式和大小，避免撑爆上下文 |
| `Task` 子 Agent 分类型 | Explore 类型只读不可写，防止探索阶段误改代码 |
| `AskUserQuestion` 结构化提问 | 比自由文本更高效地收集用户意图 |

### 4.3 子 Agent 类型

通过 `Task` 工具可以启动不同类型的子 Agent：

| subagent_type | 用途 | 工具权限 |
|--------------|------|---------|
| `general-purpose` | 复杂多步任务 | 全部工具 |
| `Explore` | 代码库探索 | **只读**（不能 Edit/Write） |
| `Plan` | 架构设计 | **只读** |
| `code-reviewer` | 代码审查 | 全部工具 |
| `tier2-code-reviewer` | 二次深度审查 | 全部工具 |
| `tech-lead-advisor` | 技术决策建议 | 全部工具 |

> 工具定义原文见 [Appendix B](#appendix-b-内置工具定义原文节选)

---

## 5. 记忆机制 (Memory)

Claude Code 有三层记忆，解决 LLM "无状态"的根本问题：

### 5.1 第一层：CLAUDE.md — 项目级持久规范

```
加载时机：每次对话启动时自动发现并注入
生命周期：永久（人工维护）
作用域：当前项目
维护者：用户/团队
```

**工作方式**：
- CLI 启动时自动扫描项目根目录及子目录中的 `CLAUDE.md` 文件
- 也支持用户全局级别 `~/.claude/CLAUDE.md`
- 内容直接注入到上下文中，LLM 每一轮推理都能看到

**典型内容**：
```markdown
# 项目编码规范
- 使用 TypeScript strict 模式
- 测试框架用 vitest，不用 jest
- API 响应用 zod 校验
- commit message 用 conventional commits
- 禁止使用 any 类型
```

**本质**：把项目的"潜规则"显式化，让 LLM 不需要从代码中推断约定。

### 5.2 第二层：Auto Memory — 跨会话自动记忆

```
存储位置：~/.claude/projects/{项目路径编码}/memory/
加载时机：MEMORY.md 每次对话自动加载（200行截断）
生命周期：跨会话永久
维护者：Claude 自动写入
```

**System Prompt 中的指导规则**：

| 应该保存 | 不应保存 |
|---------|---------|
| 跨多次交互确认的稳定模式 | 当前会话的临时状态 |
| 关键架构决策、重要文件路径 | 未验证的结论 |
| 用户的工作流偏好 | 与 CLAUDE.md 重复的内容 |
| 反复出现的问题的解决方案 | 从单个文件得出的推测 |

**与 CLAUDE.md 的区别**：

| 维度 | CLAUDE.md | Auto Memory |
|------|-----------|-------------|
| 写入者 | 用户手动维护 | Claude 自动写入 |
| 内容 | 项目规范、编码标准 | 工作经验、调试心得、文件路径 |
| 形式 | 单个文件 | MEMORY.md + 可拆分的主题文件 |
| 加载方式 | 全部注入上下文 | MEMORY.md 自动加载，其他按需 Read |

### 5.3 第三层：Commands — 可复用的指令模板

```
存储位置：.claude/commands/*.md
加载时机：用户通过 /command-name 显式调用
生命周期：永久（人工维护）
```

**格式**：Markdown + YAML frontmatter
```yaml
---
allowed-tools: Bash(git:*), Read, Write
description: "命令描述"
---

## Context
$ARGUMENTS    ← 用户参数插入点

## Your task
具体指令...
```

本质上是**把重复的工作流固化成 prompt 模板**，调用时展开为完整的 LLM 指令。

---

## 6. 上下文管理 (Context Management)

LLM 的上下文窗口是有限资源（即使 200K tokens 也会用完）。Claude Code 通过多种机制精细管理：

### 6.1 对话启动时的上下文组装

```
┌─────────────────────────────────────┐
│  System Prompt（行为规范 + 工具定义）  │  ← 固定成本
├─────────────────────────────────────┤
│  CLAUDE.md 内容                      │  ← 项目规范
├─────────────────────────────────────┤
│  MEMORY.md 内容（前200行）            │  ← 跨会话记忆
├─────────────────────────────────────┤
│  环境信息：                           │
│  - git status / branch / commits     │
│  - 平台、shell、OS 版本               │
│  - 当前日期                           │
│  - 模型 ID                           │
├─────────────────────────────────────┤
│  可用 skills / commands 列表          │  ← system-reminder 注入
└─────────────────────────────────────┘
```

> 注意：git status 是启动时的**快照**，不会自动更新。后续需要 LLM 主动调用 `Bash(git status)` 获取最新状态。

### 6.2 自动上下文压缩

当对话接近上下文窗口限制时，CLI 自动**压缩/总结早期对话轮次**，保留关键信息丢弃冗余细节。用户感知不到此过程，但对话可以无限延续。

还有 `PreCompact` hook 事件，允许插件在压缩前做额外处理。

### 6.3 大输出持久化

工具返回结果超过 50K 字符时，CLI 会将内容**持久化到磁盘**而非全部塞进上下文窗口。

### 6.4 子 Agent 的上下文隔离

这是一个精巧的设计：

```
主对话上下文                    子 Agent 上下文
┌──────────────┐              ┌──────────────┐
│ 完整对话历史   │   Task 调用   │ 独立上下文     │
│ 已读文件内容   │ ──────────→  │ 只有任务描述   │
│ 工具调用结果   │              │ + 工具交互     │
│ ...          │              └──────┬───────┘
└──────────────┘                     │
        ▲                    只返回精炼的结论
        │                    （少量 token）
        └────────────────────────────┘
```

**效果**：子 Agent 可能读取了几十个文件、执行了大量搜索，但主对话只增加一小段总结文本。System Prompt 明确指出：

> "Subagents are valuable for protecting the main context window from excessive results"

### 6.5 专用工具 vs Bash 的上下文效率

这也是为什么 System Prompt 要求"用 Glob 不用 find，用 Grep 不用 grep"：

- `Bash(find .)` → 可能输出几千行文件列表，全部进入上下文
- `Glob("**/*.ts")` → CLI 控制输出格式、排序和大小

专用工具让 CLI 能**控制返回给 LLM 的数据量和格式**。

---

## 7. 权限与安全体系

### 7.1 三级权限模型

| 级别 | 行为 | 典型配置 |
|------|------|---------|
| `allow` | 自动执行，不询问 | Read, Glob, Grep |
| `ask` | 弹出确认，用户决定 | Bash, Edit, Write |
| `deny` | 直接阻止 | WebFetch, WebSearch（严格模式） |

### 7.2 配置层级

Settings 支持多级覆盖（低优先级 → 高优先级）：

```
企业管控 (managed-settings.json)
    ↓ 覆盖
组织级别
    ↓ 覆盖
项目级别 (.claude/settings.json)
    ↓ 覆盖
用户级别 (~/.claude/settings.json)
```

> Settings 配置示例见 [Appendix C](#appendix-c-settings-配置示例)

### 7.3 Bash 沙箱

```json
{
  "sandbox": {
    "enabled": true,
    "autoAllowBashIfSandboxed": false,
    "excludedCommands": ["rm", "dd", "mkfs"],
    "network": {
      "allowedDomains": ["github.com"],
      "allowLocalBinding": false,
      "allowAllUnixSockets": false
    }
  }
}
```

沙箱在 CLI 代码层面强制执行，LLM 无法绕过。

### 7.4 安全保障的层次

```
用户审批（权限弹窗）       ← 人工门禁
    │
    ▼
Hook 拦截（PreToolUse）   ← 可编程的规则引擎
    │
    ▼
Bash 沙箱                 ← OS 层面的隔离
    │
    ▼
System Prompt 安全规则     ← LLM 的"软"约束
    │
    ▼
LLM 执行
```

---

## 8. 多 Agent 协作

### 8.1 子 Agent 模式（Task 工具）

最常用的模式，主对话启动子 Agent 执行特定任务：

```python
# 并行启动多个探索 Agent
Task(subagent_type="Explore", prompt="分析认证模块")
Task(subagent_type="Explore", prompt="分析数据库层")
# 等待结果后继续主流程
```

### 8.2 团队模式（Team）

更复杂的多 Agent 协作，通过任务系统协调：

```
TeamCreate("my-project")
    │
    ├─ TaskCreate("分析现有代码")
    ├─ TaskCreate("设计架构方案")
    └─ TaskCreate("编写测试用例")
    │
    ├─ Task(name="explorer", team_name="my-project")   → 认领任务1
    ├─ Task(name="architect", team_name="my-project")   → 认领任务2
    └─ Task(name="tester", team_name="my-project")      → 认领任务3
    │
    ├─ 通过 TaskUpdate 管理状态（pending → in_progress → completed）
    ├─ 通过 SendMessage 通信
    └─ 任务间可设置 blockedBy 依赖关系
```

### 8.3 Plan Mode（规划模式）

非平凡任务的标准流程：

```
EnterPlanMode
    │
    ├─ 用 Glob/Grep/Read 探索代码库（只读）
    ├─ 理解现有模式和架构
    ├─ 设计实现方案
    ├─ 用 AskUserQuestion 澄清疑问
    │
    ▼
ExitPlanMode → 用户审批方案
    │
    ▼
开始实现（有写入权限）
```

### 8.4 Worktree 隔离

Agent 可以在独立的 git worktree 中工作：
- 创建隔离的代码副本
- 在独立分支上修改
- 完成后自动清理
- 防止探索性修改影响主分支

---

## 9. Hook 事件系统

### 9.1 支持的事件

| 事件                 | 触发时机        | 典型用途      |
| ------------------ | ----------- | --------- |
| `PreToolUse`       | 工具执行前       | 验证、拦截危险操作 |
| `PostToolUse`      | 工具执行后       | 日志、结果处理   |
| `Stop`             | Agent 准备停止时 | 强制跑测试再停止  |
| `UserPromptSubmit` | 用户提交输入时     | 输入验证/增强   |
| `SessionStart`     | 会话开始        | 初始化       |
| `SessionEnd`       | 会话结束        | 清理        |
| `SubagentStop`     | 子 Agent 停止  | 结果验证      |
| `PreCompact`       | 上下文压缩前      | 保留关键信息    |
| `Notification`     | 系统通知        | 告警        |

### 9.2 Hook 执行机制

```
事件触发 → CLI 调用 Hook 脚本（stdin 传入 JSON）→ 脚本处理 → 返回结果

退出码：
  0 → 允许操作（默认）
  1 → 显示 stderr 给用户（仅警告）
  2 → 阻止操作，显示 stderr 给 Claude
```

### 9.3 配置格式 (hooks.json)

```json
{
  "hooks": {
    "PreToolUse": [{
      "matcher": "Bash|Edit|Write",
      "hooks": [{
        "type": "command",
        "command": "python3 ${CLAUDE_PLUGIN_ROOT}/hooks/validator.py",
        "timeout": 10
      }]
    }]
  }
}
```

### 9.4 Hookify 声明式规则

通过 `.claude/hookify.*.local.md` 文件声明规则，无需编写代码：

```markdown
---
name: block-dangerous-rm
enabled: true
event: bash
action: block
conditions:
  - field: command
    operator: regex_match
    pattern: rm\s+-rf\s+/
---

危险操作：检测到 rm -rf 对根路径的操作，已阻止执行。
```

**规则引擎支持的条件操作符**：
`regex_match` | `contains` | `equals` | `not_contains` | `starts_with` | `ends_with`

---

## 10. MCP 外部工具集成

MCP (Model Context Protocol) 是 Claude Code 集成外部工具和服务的标准协议。

### 10.1 四种传输方式

| 类型 | 通信方式 | 适用场景 | 示例 |
|------|---------|---------|------|
| **stdio** | 子进程 stdin/stdout | 本地工具、NPM 包 | 文件系统服务器 |
| **SSE** | HTTP Server-Sent Events | 云服务、OAuth API | Asana, GitHub |
| **HTTP** | REST 请求/响应 | REST API、微服务 | 自建 API |
| **WebSocket** | 双向实时通信 | 实时数据、低延迟 | 协作工具 |

### 10.2 配置方式

**独立 `.mcp.json` 文件**（推荐）：
```json
{
  "mcpServers": {
    "filesystem": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-filesystem", "${CLAUDE_PROJECT_DIR}"],
      "env": {}
    },
    "asana": {
      "type": "sse",
      "url": "https://mcp.asana.com/sse"
    }
  }
}
```

### 10.3 工具命名规范

MCP 工具在 Claude Code 中的命名遵循固定模式：
```
mcp__plugin_<plugin-name>_<server-name>__<tool-name>
```

### 10.4 认证方式

- **OAuth**：SSE/HTTP 类型自动处理完整 OAuth 2.0 流程
- **Token**：通过 Headers 传递 Bearer Token 或 API Key
- **环境变量**：stdio 类型通过 env 字段传递
- **动态 Headers**：通过辅助脚本生成临时认证信息

---

## 11. 插件扩展体系

### 11.1 插件结构

```
plugin-name/
├── .claude-plugin/
│   └── plugin.json           # 清单文件
├── .mcp.json                 # MCP 服务器配置
├── hooks/
│   ├── hooks.json            # Hook 注册
│   └── *.py                  # Hook 实现脚本
├── commands/                 # 斜杠命令（Markdown）
├── agents/                   # 自主 Agent（Markdown）
├── skills/                   # 知识模块（渐进式加载）
└── README.md
```

### 11.2 核心组件

**Commands（命令）**：Markdown + YAML frontmatter 定义的斜杠命令，用 `/command-name` 调用。本质是 prompt 模板。

**Agents（代理）**：自主子代理，有独立的 system prompt、工具权限和模型选择。可并行执行、后台运行或 worktree 隔离。

**Skills（技能）**：渐进式知识模块。元数据始终加载，核心文档按需加载，详细参考资料按需读取。减少上下文浪费。

**Hooks（钩子）**：事件驱动的 Python/Bash 脚本，在工具执行前后拦截。

### 11.3 官方插件示例

| 插件 | 功能 | 核心机制 |
|------|------|---------|
| `code-review` | PR 代码审查 | 4 个并行 Agent + 置信度过滤 |
| `feature-dev` | 特性开发 | 7 阶段强制工作流 |
| `hookify` | Hook 管理 | 声明式规则引擎 |
| `ralph-wiggum` | 迭代改进 | Stop hook 拦截 + 自我审阅循环 |
| `pr-review-toolkit` | PR 审查工具集 | 6 个专业化 Review Agent |
| `plugin-dev` | 插件开发 | 7 个 Skill 模块 |
| `commit-commands` | Git 工作流 | 命令模板 |

### 11.4 代码审查中的质量保障机制

插件中的 Code Review 体系展示了如何在 LLM 之上构建工程化的质量保障：

**置信度评分过滤**：每个 Agent 对发现的问题打分 0-100，只报告 ≥80 的高信号问题，大幅减少误报。

**多 Agent 冗余验证**：
- 2 个独立的 CLAUDE.md 合规 Agent（冗余设计）
- 2 个独立的 Bug 检测 Agent（语法/类型 + 安全/逻辑）
- 独立的验证 Agent 对每个发现再次确认

**显式误报过滤规则**（硬编码在 Agent 的 System Prompt 中）：
- 不报告 PR 之前已存在的问题
- 不报告 Linter 能抓的问题
- 不报告有 lint ignore 注释的代码
- 不报告主观的改进建议
- 只报告明确的 bug、安全漏洞、CLAUDE.md 违规

**模型分层选择**：
- Haiku：快速预检（PR 是否已关闭/已审查等）
- Sonnet：常规分析（架构探索、注释检查）
- Opus：深度推理（Bug 检测、代码简化）

---

## 12. IDE 集成

### 12.1 VS Code 扩展

- 原生 VS Code 侧边栏支持
- Chat 界面（字体跟随 VS Code 设置）
- 拖放文件/文件夹支持
- IME 输入法支持
- 终端集成（`/terminal-setup`）
- Plan 预览（自动更新 + 评论）
- Diff 查看器

### 12.2 架构特点

- 支持 Headless 模式（无 GUI）
- 多终端客户端可同时连接
- IDE 特定配置处理
- 支持 Bedrock 用户的模型/区域设置

---

## 13. 对话历史存储

### 13.1 存储位置与结构

每次会话的完整对话历史以 JSONL 格式存储在本地：

```
~/.claude/projects/{项目路径编码}/
├── {session-id}.jsonl              ← 对话历史（每行一个 JSON 对象）
└── {session-id}/
    └── subagents/                   ← 子 Agent 执行数据
```

项目路径编码规则：路径中的 `/` 替换为 `-`，例如 `/Volumes/workplace/my-project` 编码为 `-Volumes-workplace-my-project`。

### 13.2 JSONL 消息格式

**用户消息**：
```json
{
  "type": "user",
  "message": {
    "role": "user",
    "content": "帮我重构这个函数"
  },
  "parentUuid": "上一条消息的UUID",
  "uuid": "本条消息UUID",
  "sessionId": "会话ID",
  "timestamp": "2026-02-27T08:23:16.156Z",
  "cwd": "/Volumes/workplace/my-project",
  "gitBranch": "main",
  "version": "2.1.59",
  "permissionMode": "default"
}
```

**Assistant 消息**：
```json
{
  "type": "assistant",
  "message": {
    "model": "claude-opus-4-6",
    "role": "assistant",
    "content": [
      {"type": "thinking", "thinking": "思考链内容..."},
      {"type": "text", "text": "给用户看到的回复"},
      {"type": "tool_use", "name": "Read", "input": {"file_path": "/path/to/file"}}
    ],
    "usage": {
      "input_tokens": 799,
      "cache_creation_input_tokens": 517,
      "cache_read_input_tokens": 78621,
      "output_tokens": 19,
      "cache_creation": {
        "ephemeral_5m_input_tokens": 517,
        "ephemeral_1h_input_tokens": 0
      }
    }
  },
  "parentUuid": "...",
  "uuid": "..."
}
```

**工具结果消息**：
```json
{
  "type": "tool_result",
  "message": { ... },
  "toolUseResult": {
    "stdout": "命令输出",
    "stderr": "",
    "interrupted": false
  },
  "sourceToolAssistantUUID": "发起工具调用的assistant消息UUID"
}
```

### 13.3 关键设计特征

1. **链表结构**：消息通过 `parentUuid` → `uuid` 形成链表，而非简单数组。支持 `isSidechain: true` 的分支对话（如用户撤回重试）。

2. **完整记录**：思考链（`type: "thinking"`）、工具调用参数、工具执行结果（stdout/stderr）全部持久化。

3. **元数据丰富**：每条消息附带 sessionId、git branch、CLI 版本、工作目录、权限模式等上下文。

4. **Token 使用明细**：每条 assistant 消息记录 input/output/cache tokens，可用于成本分析。

5. **会话恢复**：`claude --resume` 命令读取此 JSONL 文件恢复会话上下文。

### 13.4 其他本地存储

```
~/.claude/
├── history.jsonl                    ← 全局命令历史
├── settings.json                    ← 用户级设置
├── settings.local.json              ← 本地设置覆盖
├── debug/                           ← 调试日志
├── todos/                           ← 任务列表数据
├── tasks/                           ← 团队任务数据
├── teams/                           ← 团队配置
├── plans/                           ← Plan Mode 的方案文件
├── plugins/                         ← 已安装插件
├── agents/                          ← 用户自定义 Agent
├── cache/                           ← 缓存
├── file-history/                    ← 文件修改历史（支持撤销）
├── shell-snapshots/                 ← Shell 环境快照
├── session-env/                     ← 会话环境变量
├── ide/                             ← IDE 集成数据
├── paste-cache/                     ← 粘贴板缓存
├── backups/                         ← 备份数据
├── telemetry/                       ← 遥测数据
└── usage-data/                      ← 使用量统计
```

---

## 14. Prompt Caching 机制

### 14.1 基本原理

Prompt Caching 是 **Anthropic API 层面**的特性（非 Claude Code 自身实现）。核心原理：

LLM 推理时，对输入 tokens 的处理（计算 KV Cache）是最耗时耗钱的部分。如果连续请求的输入有**共同前缀**，API 可以复用已计算好的 KV Cache，跳过重复计算。

### 14.2 在 Claude Code 中的工作方式

每次用户对话产生一轮工具调用时，Claude Code 都会向 API 发送完整的上下文：

```
每次 API 请求的输入结构：

┌──────────────────────────────────┐
│  System Prompt + 工具定义         │  ~26K tokens
│  （每次请求完全相同）              │  ← 首次计算，之后永远命中缓存
├──────────────────────────────────┤
│  CLAUDE.md + Memory + 环境信息    │
│  （会话内不变）                    │  ← 命中缓存
├──────────────────────────────────┤
│  对话历史（之前所有轮次）           │
│  （只追加不修改，前缀不变）         │  ← 前缀命中缓存
├──────────────────────────────────┤
│  当前轮新增内容                    │  ← 只有这部分需要新计算
│  （用户最新消息 + 工具结果）        │
└──────────────────────────────────┘
```

### 14.3 真实数据验证

以下是从本次调研对话的 JSONL 中提取的 token 使用数据（节选）：

```
轮次  input  cache_create  cache_read   说明
────────────────────────────────────────────────────────
  1      3      26,411           0    首次请求：System Prompt 26K tokens 全部新建缓存
  5      3       6,488      26,411    用户第二轮：26K 命中，新增对话 6.5K 新建
 10      1         405      32,899    第三轮：33K 命中，仅 405 tokens 新建
 42      3           0      62,934    完全命中！0 新建，63K 全部缓存读取
 64      1       1,244      81,643    最新一轮：81.6K 命中，仅 1.2K 新建
```

关键观察：

- **第 1 轮**：`cache_create = 26,411`，这就是 System Prompt + 工具定义的大小（约 26K tokens）
- **后续轮次**：`cache_read` 持续增长（随着对话历史累积），`cache_create` 只是每轮新增的增量
- **第 42 轮**：`cache_create = 0`，说明所有输入都命中了缓存
- **第 64 轮**：缓存命中率 = 81,643 / (81,643 + 1,244) ≈ **98.5%**

### 14.4 缓存 TTL

从 API 返回数据可以看到两种缓存级别：

```json
"cache_creation": {
  "ephemeral_5m_input_tokens": 517,    // 5 分钟过期
  "ephemeral_1h_input_tokens": 0       // 1 小时过期
}
```

Claude Code 使用的是 **5 分钟短期缓存**（`ephemeral_5m`）：
- 连续对话时（每轮间隔 < 5 分钟）缓存持续命中
- 离开超过 5 分钟，缓存过期，下次请求需重新计算

### 14.5 缓存失效场景

| 场景 | 影响 |
|------|------|
| 正常对话（< 5 分钟间隔） | 前缀全部命中，只计算增量 |
| 离开 > 5 分钟回来 | 缓存过期，需重建（首次请求较慢） |
| 上下文自动压缩 | 消息序列前缀变化，缓存失效 |
| 子 Agent 启动 | 子 Agent 有独立上下文，需新建缓存 |

在对话日志中可以观察到缓存重建：某些轮次 `cache_read = 0` 且 `cache_create` 突然变大，通常对应上下文压缩或子 Agent 切换。

### 14.6 成本影响

Anthropic API 的 prompt caching 定价策略：
- 缓存写入：比正常输入稍贵（约 1.25x）
- 缓存读取：比正常输入便宜很多（约 0.1x）
- 缓存未命中：正常输入价格

对于 Claude Code 这种多轮对话场景，缓存命中率通常在 **90%+**，这意味着：
- 第 1 轮请求较贵（需要计算完整 System Prompt）
- 后续每轮请求成本极低（98%+ tokens 命中缓存，只需计算增量）
- **长对话的边际成本递减**——对话越长，每轮新增的比例越小

### 14.7 Claude Code 天然适合 Prompt Caching 的原因

Claude Code 不需要做特殊优化，其对话结构天然满足 prompt caching 的前缀匹配要求：

1. **System Prompt 固定**：每轮完全相同 → 永远命中
2. **CLAUDE.md / Memory 固定**：会话内不变 → 永远命中
3. **对话历史只追加**：新消息追加到末尾，前缀不变 → 永远命中
4. **只有最新一轮是增量**：新用户消息 + 工具结果 → 唯一需要新计算的部分

这是 Agentic Loop 模式的天然优势——与"每次请求独立"的 API 使用方式相比，多轮对话的上下文复用率极高。

---

## 15. 总结与技术评价

### 15.1 核心公式

```
Claude Code = LLM 能力（基础）
            + System Prompt（行为规范）
            + Tool System（执行能力）
            + Memory（三层记忆）
            + Context Management（上下文工程）
            + Prompt Caching（成本与延迟优化）
            + Permission & Sandbox（安全保障）
            + 本地持久化（对话历史/文件历史/会话恢复）
```

### 15.2 各机制解决的问题

| 机制 | 解决什么问题 |
|------|------------|
| System Prompt | LLM 不知道该遵守什么规则 |
| Tool Calling | LLM 不能直接操作文件系统和外部世界 |
| CLAUDE.md | LLM 不知道项目特定规范 |
| Auto Memory | LLM 跨会话会失忆 |
| 上下文压缩 | 上下文窗口有限 |
| 子 Agent 隔离 | 大量搜索/阅读结果会撑爆上下文 |
| 大输出持久化 | 单个大文件就能占满窗口 |
| 权限系统 | LLM 可能执行危险操作 |
| Bash 沙箱 | Shell 命令的安全边界 |
| Prompt Caching | 多轮对话的 API 调用成本和延迟 |
| 对话历史存储 | 会话恢复、审计追溯、调试分析 |
| Hook 系统 | 需要可编程的运行时拦截 |
| Plan Mode | 复杂任务需要先规划再执行 |

### 15.3 与同类工具的对比

| 维度 | Claude Code | 典型 IDE 插件（Copilot/Cursor） |
|------|------------|-------------------------------|
| 运行环境 | 终端，全系统访问 | 编辑器沙箱 |
| 工具粒度 | 精细的专用工具 | 通常更粗粒度 |
| Agent 能力 | 多 Agent 并行/团队/隔离 | 通常单 Agent |
| 上下文来源 | git 状态 + CLAUDE.md + Memory + 全文件系统 | 通常限于打开的文件和 workspace |
| 可扩展性 | Hooks + Plugins + MCP + Commands | 通常靠插件市场 |
| 安全模型 | 多层（权限 + 沙箱 + Hook + Prompt） | 通常较简单 |
| 企业管控 | managed settings, 策略强制 | 取决于具体产品 |

### 15.4 技术洞察

1. **Prompt 工程是核心竞争力**：Claude Code 证明了精心设计的 System Prompt 可以显著提升 LLM 的工程可靠性。每条规则都针对 LLM 的具体弱点（过度生成、凭记忆修改、忽视安全等）。

2. **工具接口设计即约束设计**：`Edit` 工具的 "先 Read 后 Edit" + "old_string 唯一匹配" 规则，本质上是通过接口设计强制 LLM 遵循正确的工作流程。

3. **上下文是最稀缺的资源**：子 Agent 隔离、大输出持久化、专用工具控制输出量——Claude Code 的大量工程努力都在于精细管理上下文窗口。

4. **多层防御优于单点约束**：安全保障从 Prompt（软约束）到权限弹窗到沙箱（硬约束），层层递进。单一层面的失效不会导致严重后果。

5. **Agentic Loop 天然适配 Prompt Caching**：多轮对话中，System Prompt + 对话历史构成稳定的前缀，天然满足 API 缓存的前缀匹配要求。实测缓存命中率 98.5%，使长对话的边际成本递减。这是 Agentic 架构相对于"每次独立请求"模式的隐性成本优势。

6. **完整的本地状态持久化**：对话历史（JSONL）、文件修改历史（file-history）、会话环境（session-env）构成了完整的可恢复状态。`parentUuid` 链表结构支持分支对话，token 使用明细支持成本分析，这些都是产品化所需的工程细节。

7. **标准范式 + 工程深度 = 产品**：Agentic Loop 是公开的标准模式，Claude Code 的价值在于每个环节的工程打磨深度，而非架构创新。

---

## Appendix A: System Prompt 原文（节选）

以下为 Claude Code 注入给 LLM 的 System Prompt 关键章节原文：

### A.1 Identity

```
You are Claude Code, Anthropic's official CLI for Claude.
You are an interactive agent that helps users with software engineering tasks.
Use the instructions below and the tools available to you to assist the user.
```

### A.2 Doing Tasks

```
- The user will primarily request you to perform software engineering tasks.
  These may include solving bugs, adding new functionality, refactoring code,
  explaining code, and more.
- In general, do not propose changes to code you haven't read. If a user asks
  about or wants you to modify a file, read it first.
- Do not create files unless they're absolutely necessary for achieving your goal.
- Avoid giving time estimates or predictions for how long tasks will take.
- If your approach is blocked, do not attempt to brute force your way to the outcome.
- Be careful not to introduce security vulnerabilities such as command injection,
  XSS, SQL injection, and other OWASP top 10 vulnerabilities.
- Avoid over-engineering. Only make changes that are directly requested or clearly
  necessary. Keep solutions simple and focused.
  - Don't add features, refactor code, or make "improvements" beyond what was asked.
  - Don't add error handling, fallbacks, or validation for scenarios that can't happen.
  - Don't create helpers, utilities, or abstractions for one-time operations.
  - Don't design for hypothetical future requirements. The right amount of complexity
    is the minimum needed for the current task — three similar lines of code is better
    than a premature abstraction.
```

### A.3 Executing Actions with Care

```
Carefully consider the reversibility and blast radius of actions. Generally you can
freely take local, reversible actions like editing files or running tests. But for
actions that are hard to reverse, affect shared systems beyond your local environment,
or could otherwise be risky or destructive, check with the user before proceeding.

Examples of the kind of risky actions that warrant user confirmation:
- Destructive operations: deleting files/branches, dropping database tables,
  killing processes, rm -rf, overwriting uncommitted changes
- Hard-to-reverse operations: force-pushing, git reset --hard, amending published
  commits, removing or downgrading packages/dependencies, modifying CI/CD pipelines
- Actions visible to others or that affect shared state: pushing code,
  creating/closing/commenting on PRs or issues, sending messages, posting to
  external services, modifying shared infrastructure or permissions
```

### A.4 Git Commit Protocol

```
Git Safety Protocol:
- NEVER update the git config
- NEVER run destructive git commands (push --force, reset --hard, checkout .,
  restore ., clean -f, branch -D) unless the user explicitly requests
- NEVER skip hooks (--no-verify, --no-gpg-sign, etc) unless explicitly requested
- NEVER run force push to main/master, warn the user if they request it
- CRITICAL: Always create NEW commits rather than amending, unless explicitly requested.
  When a pre-commit hook fails, the commit did NOT happen — so --amend would modify
  the PREVIOUS commit, which may result in destroying work or losing previous changes.
- When staging files, prefer adding specific files by name rather than using
  "git add -A" or "git add .", which can accidentally include sensitive files
  (.env, credentials) or large binaries
- NEVER commit changes unless the user explicitly asks you to
```

### A.5 Auto Memory

```
You have a persistent auto memory directory at
~/.claude/projects/{project-path}/memory/. Its contents persist across conversations.

How to save memories:
- Organize memory semantically by topic, not chronologically
- MEMORY.md is always loaded into your conversation context —
  lines after 200 will be truncated, so keep it concise
- Create separate topic files for detailed notes and link to them from MEMORY.md
- Update or remove memories that turn out to be wrong or outdated
- Do not write duplicate memories

What to save:
- Stable patterns and conventions confirmed across multiple interactions
- Key architectural decisions, important file paths, and project structure
- User preferences for workflow, tools, and communication style
- Solutions to recurring problems and debugging insights

What NOT to save:
- Session-specific context (current task details, in-progress work, temporary state)
- Information that might be incomplete — verify against project docs before writing
- Anything that duplicates or contradicts existing CLAUDE.md instructions
- Speculative or unverified conclusions from reading a single file
```

---

## Appendix B: 内置工具定义原文（节选）

### B.1 Edit Tool

```
Performs exact string replacements in files.

Usage:
- You must use your Read tool at least once in the conversation before editing.
  This tool will error if you attempt an edit without reading the file.
- The edit will FAIL if old_string is not unique in the file. Either provide a
  larger string with more surrounding context to make it unique or use replace_all
  to change every instance.
- ALWAYS prefer editing existing files in the codebase. NEVER write new files
  unless explicitly required.
```

### B.2 Task Tool (Sub-Agent System)

```
Available agent types and the tools they have access to:
- general-purpose: All tools (*)
- Explore: All tools except Task, ExitPlanMode, Edit, Write, NotebookEdit
- Plan: All tools except Task, ExitPlanMode, Edit, Write, NotebookEdit
- code-reviewer: All tools
- tier2-code-reviewer: All tools
- tech-lead-advisor: All tools

Usage notes:
- Launch multiple agents concurrently whenever possible
- Subagents are valuable for protecting the main context window from excessive results
- When the agent is done, it will return a single message back to you.
  The result returned by the agent is not visible to the user.
- Use foreground (default) when you need the agent's results before you can proceed.
  Use background when you have genuinely independent work to do in parallel.
```

### B.3 EnterPlanMode Tool

```
Use this tool proactively when you're about to start a non-trivial implementation task.

Prefer using EnterPlanMode for implementation tasks unless they're simple. Use it when:
1. New Feature Implementation
2. Multiple Valid Approaches
3. Code Modifications that affect existing behavior
4. Architectural Decisions
5. Multi-File Changes (more than 2-3 files)
6. Unclear Requirements
7. User Preferences Matter

When NOT to use:
- Single-line or few-line fixes
- Adding a single function with clear requirements
- Tasks where the user has given very specific, detailed instructions
- Pure research/exploration tasks
```

---

## Appendix C: Settings 配置示例

### C.1 宽松配置 (settings-lax.json)

```json
{
  "permissions": {
    "disableBypassPermissionsMode": "disable"
  },
  "strictKnownMarketplaces": []
}
```

### C.2 严格配置 (settings-strict.json)

```json
{
  "permissions": {
    "disableBypassPermissionsMode": "disable",
    "ask": ["Bash"],
    "deny": ["WebSearch", "WebFetch"]
  },
  "allowManagedPermissionRulesOnly": true,
  "allowManagedHooksOnly": true,
  "strictKnownMarketplaces": [],
  "sandbox": {
    "autoAllowBashIfSandboxed": false,
    "excludedCommands": [],
    "network": {
      "allowUnixSockets": [],
      "allowAllUnixSockets": false,
      "allowLocalBinding": false,
      "allowedDomains": [],
      "httpProxyPort": null,
      "socksProxyPort": null
    },
    "enableWeakerNestedSandbox": false
  }
}
```

### C.3 沙箱配置 (settings-bash-sandbox.json)

```json
{
  "allowManagedPermissionRulesOnly": true,
  "sandbox": {
    "enabled": true,
    "autoAllowBashIfSandboxed": false,
    "allowUnsandboxedCommands": false,
    "excludedCommands": [],
    "network": {
      "allowUnixSockets": [],
      "allowAllUnixSockets": false,
      "allowLocalBinding": false,
      "allowedDomains": [],
      "httpProxyPort": null,
      "socksProxyPort": null
    }
  }
}
```
