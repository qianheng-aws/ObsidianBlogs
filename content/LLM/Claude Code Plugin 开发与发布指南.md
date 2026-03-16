#claude-code
> 基于 Claude Code 官方文档整理，版本要求 ≥ 1.0.33

## 目录

- [一、Plugin 概述](#一plugin-概述)
- [二、Plugin 目录结构](#二plugin-目录结构)
- [三、插件清单 plugin.json](#三插件清单-pluginjson)
- [四、组件开发详解](#四组件开发详解)
  - [4.1 Skills（技能）](#41-skills技能)
  - [4.2 Agents（子代理）](#42-agents子代理)
  - [4.3 Hooks（事件钩子）](#43-hooks事件钩子)
  - [4.4 MCP Servers（外部工具集成）](#44-mcp-servers外部工具集成)
  - [4.5 LSP Servers（代码智能）](#45-lsp-servers代码智能)
  - [4.6 默认设置 settings.json](#46-默认设置-settingsjson)
- [五、开发与测试](#五开发与测试)
- [六、分发与发布](#六分发与发布)
  - [6.1 提交到 Anthropic 官方 Marketplace](#61-提交到-anthropic-官方-marketplace)
  - [6.2 自建 Marketplace](#62-自建-marketplace)
  - [6.3 团队级自动配置](#63-团队级自动配置)
- [七、Marketplace 配置详解](#七marketplace-配置详解)
  - [7.1 marketplace.json Schema](#71-marketplacejson-schema)
  - [7.2 Plugin Source 类型](#72-plugin-source-类型)
  - [7.3 托管与分发](#73-托管与分发)
  - [7.4 版本管理与发布渠道](#74-版本管理与发布渠道)
- [八、关键注意事项](#八关键注意事项)
- [九、常见问题排查](#九常见问题排查)
- [十、快速上手清单](#十快速上手清单)

---

## 一、Plugin 概述

Claude Code Plugin 是一个自包含的目录，用于扩展 Claude Code 的功能。一个 Plugin 可以包含以下组件的任意组合：

| 组件 | 说明 | 用途 |
|------|------|------|
| **Skills** | 用户/模型可调用的技能命令 | 添加 `/plugin-name:skill-name` 快捷命令 |
| **Agents** | 专门化的 AI 子代理 | 特定领域的自动化代理（如安全审查、代码评审） |
| **Hooks** | 事件驱动的自动化脚本 | 文件编辑后自动格式化、提交前自动检查等 |
| **MCP Servers** | Model Context Protocol 服务器 | 连接数据库、API、Slack 等外部服务 |
| **LSP Servers** | Language Server Protocol 服务器 | 代码跳转、类型检查、引用查找等代码智能 |

### Plugin vs 独立配置

| 方式 | 技能命名 | 适用场景 |
|------|----------|----------|
| **独立配置**（`.claude/` 目录） | `/hello` | 个人工作流、单项目定制、快速实验 |
| **Plugin**（含 `.claude-plugin/plugin.json`） | `/plugin-name:hello` | 团队共享、社区分发、跨项目复用、版本化发布 |

> **建议**: 先在 `.claude/` 中快速迭代，准备好分享时再转换为 Plugin。

---

## 二、Plugin 目录结构

```
my-plugin/
├── .claude-plugin/           # 元数据目录
│   └── plugin.json           # 插件清单（唯一放在此目录的文件）
├── commands/                 # 用户可调用的命令（Markdown 文件）
│   ├── status.md
│   └── logs.md
├── skills/                   # Agent Skills（目录 + SKILL.md）
│   ├── code-review/
│   │   └── SKILL.md
│   └── pdf-processor/
│       ├── SKILL.md
│       └── scripts/
├── agents/                   # 子代理定义（Markdown 文件）
│   ├── security-reviewer.md
│   └── performance-tester.md
├── hooks/                    # 事件钩子配置
│   └── hooks.json
├── .mcp.json                 # MCP 服务器配置
├── .lsp.json                 # LSP 服务器配置
├── settings.json             # 插件默认设置
├── scripts/                  # 钩子脚本、工具脚本
│   ├── security-scan.sh
│   └── format-code.py
├── README.md                 # 插件文档
├── LICENSE                   # 许可证
└── CHANGELOG.md              # 变更日志
```

**重要**: `commands/`、`agents/`、`skills/`、`hooks/` 等目录必须放在插件根目录，**不要**放在 `.claude-plugin/` 内部。`.claude-plugin/` 目录里只放 `plugin.json`。

### 默认文件位置参考

| 组件 | 默认位置 |
|------|----------|
| 插件清单 | `.claude-plugin/plugin.json` |
| 命令 | `commands/` |
| 代理 | `agents/` |
| 技能 | `skills/` |
| 钩子 | `hooks/hooks.json` |
| MCP 服务器 | `.mcp.json` |
| LSP 服务器 | `.lsp.json` |
| 默认设置 | `settings.json` |

---

## 三、插件清单 plugin.json

位于 `.claude-plugin/plugin.json`，定义插件的身份和配置。如果省略，Claude Code 会自动发现默认位置的组件，并从目录名推导插件名。

### 完整 Schema

```json
{
  "name": "my-plugin",
  "version": "1.0.0",
  "description": "插件的简短描述",
  "author": {
    "name": "Author Name",
    "email": "author@example.com",
    "url": "https://github.com/author"
  },
  "homepage": "https://docs.example.com/plugin",
  "repository": "https://github.com/author/plugin",
  "license": "MIT",
  "keywords": ["keyword1", "keyword2"],
  "commands": ["./custom/commands/special.md"],
  "agents": "./custom/agents/",
  "skills": "./custom/skills/",
  "hooks": "./config/hooks.json",
  "mcpServers": "./mcp-config.json",
  "outputStyles": "./styles/",
  "lspServers": "./.lsp.json"
}
```

### 字段说明

#### 必填字段

| 字段 | 类型 | 说明 | 示例 |
|------|------|------|------|
| `name` | string | 唯一标识符，kebab-case，用作命名空间前缀 | `"deployment-tools"` |

#### 元数据字段（可选）

| 字段 | 类型 | 说明 |
|------|------|------|
| `version` | string | 语义化版本号 |
| `description` | string | 插件用途说明 |
| `author` | object | 作者信息（`name` 必填，`email`/`url` 可选） |
| `homepage` | string | 文档 URL |
| `repository` | string | 源码仓库 URL |
| `license` | string | SPDX 许可证标识（如 `MIT`、`Apache-2.0`） |
| `keywords` | array | 发现和分类用的标签 |

#### 组件路径字段（可选）

| 字段 | 类型 | 说明 |
|------|------|------|
| `commands` | string \| array | 自定义命令文件/目录路径 |
| `agents` | string \| array | 自定义代理文件路径 |
| `skills` | string \| array | 自定义技能目录路径 |
| `hooks` | string \| array \| object | 钩子配置路径或内联配置 |
| `mcpServers` | string \| array \| object | MCP 配置路径或内联配置 |
| `lspServers` | string \| array \| object | LSP 配置路径或内联配置 |
| `outputStyles` | string \| array | 输出样式文件/目录路径 |

> **路径规则**: 自定义路径是追加到默认目录之上，不会替换默认目录。所有路径必须相对于插件根目录，以 `./` 开头。

---

## 四、组件开发详解

### 4.1 Skills（技能）

Skills 是最常用的插件组件，支持用户手动调用（`/plugin-name:skill-name`）或 Claude 根据上下文自动调用。

**目录结构**:

```
skills/
├── code-review/
│   ├── SKILL.md          # 必须
│   ├── reference.md      # 可选：补充参考资料
│   └── scripts/          # 可选：辅助脚本
└── deploy/
    └── SKILL.md
```

**SKILL.md 格式**:

```markdown
---
name: code-review
description: Reviews code for best practices and potential issues. Use when reviewing code, checking PRs, or analyzing code quality.
disable-model-invocation: true
---

# Code Review Skill

When reviewing code for "$ARGUMENTS", check for:
1. Code organization and structure
2. Error handling patterns
3. Security concerns (SQL injection, XSS, etc.)
4. Test coverage gaps

Be concise and actionable in your feedback.
```

**Frontmatter 字段**:

| 字段 | 说明 |
|------|------|
| `name` | 技能名称 |
| `description` | 技能描述，告诉 Claude 何时应该使用此技能 |
| `disable-model-invocation` | 设为 `true` 禁止 Claude 自动调用，仅限用户手动触发 |

**关键机制**:
- `$ARGUMENTS` 占位符捕获用户在技能名后输入的所有文本
- 用户调用: `/my-plugin:code-review src/auth.ts`
- 技能可以包含辅助文件（参考文档、脚本等）

Note:  Commands v.s. Skills, Commands 是旧方案，Skills 是新方案，两者已合并，功能基本等价，但 Skills 有额外能力。

### 4.2 Agents（子代理）

子代理是专门化的 AI 代理，可以被 Claude 自动调用或用户手动调用。

**文件格式** (`agents/security-reviewer.md`):

```markdown
---
name: security-reviewer
description: Specializes in security review of code changes. Invoke when reviewing security-sensitive code or performing security audits.
---

You are a security expert. When reviewing code, focus on:

1. **Injection attacks**: SQL injection, XSS, command injection
2. **Authentication/Authorization**: improper access controls, session management
3. **Data exposure**: sensitive data in logs, error messages, or responses
4. **Dependency risks**: known vulnerabilities in dependencies

Always provide severity ratings (Critical/High/Medium/Low) for each finding.
```

**集成方式**:
- 代理出现在 `/agents` 界面中
- Claude 可根据任务上下文自动调用
- 用户可手动选择调用
- 通过 `settings.json` 的 `agent` 字段可设为默认代理

### 4.3 Hooks（事件钩子）

Hooks 在 Claude Code 特定事件发生时自动执行操作。

**配置文件** (`hooks/hooks.json`):

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Write|Edit",
        "hooks": [
          {
            "type": "command",
            "command": "${CLAUDE_PLUGIN_ROOT}/scripts/format-code.sh"
          }
        ]
      }
    ],
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "prompt",
            "command": "Check if this command is safe to run: $ARGUMENTS"
          }
        ]
      }
    ]
  }
}
```

**支持的事件类型**:

| 事件 | 触发时机 |
|------|----------|
| `PreToolUse` | Claude 使用任何工具之前 |
| `PostToolUse` | Claude 成功使用工具之后 |
| `PostToolUseFailure` | 工具执行失败之后 |
| `UserPromptSubmit` | 用户提交 prompt 时 |
| `PermissionRequest` | 权限对话框显示时 |
| `SessionStart` | 会话开始时 |
| `SessionEnd` | 会话结束时 |
| `Stop` | Claude 尝试停止时 |
| `SubagentStart` | 子代理启动时 |
| `SubagentStop` | 子代理尝试停止时 |
| `Notification` | Claude Code 发送通知时 |
| `TeammateIdle` | 代理团队的队友即将空闲时 |
| `TaskCompleted` | 任务被标记为完成时 |
| `PreCompact` | 对话历史压缩之前 |

**Hook 类型**:

| 类型 | 说明 |
|------|------|
| `command` | 执行 shell 命令或脚本 |
| `prompt` | 用 LLM 评估一个 prompt（`$ARGUMENTS` 作为上下文） |
| `agent` | 运行带工具的代理验证器，用于复杂验证任务 |

**注意**: Hook 脚本通过 stdin 接收 JSON 格式的 hook 输入，可用 `jq` 提取字段（如 `jq -r '.tool_input.file_path'`）。

### 4.4 MCP Servers（外部工具集成）

MCP (Model Context Protocol) 是连接 AI 工具与外部数据源的开放标准。

**配置文件** (`.mcp.json`):

```json
{
  "mcpServers": {
    "plugin-database": {
      "command": "${CLAUDE_PLUGIN_ROOT}/servers/db-server",
      "args": ["--config", "${CLAUDE_PLUGIN_ROOT}/config.json"],
      "env": {
        "DB_PATH": "${CLAUDE_PLUGIN_ROOT}/data"
      }
    },
    "plugin-api-client": {
      "command": "npx",
      "args": ["@company/mcp-server", "--plugin-mode"],
      "cwd": "${CLAUDE_PLUGIN_ROOT}"
    }
  }
}
```

**集成行为**:
- 插件启用时 MCP 服务器自动启动
- 服务器能力作为标准 MCP 工具出现在 Claude 的工具集中
- 与用户的其他 MCP 服务器独立配置

### 4.5 LSP Servers（代码智能）

LSP 插件为 Claude 提供实时代码智能：即时诊断（类型错误、缺失导入）、代码导航（跳转定义、查找引用）。

**配置文件** (`.lsp.json`):

```json
{
  "typescript": {
    "command": "typescript-language-server",
    "args": ["--stdio"],
    "extensionToLanguage": {
      ".ts": "typescript",
      ".tsx": "typescriptreact"
    }
  },
  "python": {
    "command": "pyright-langserver",
    "args": ["--stdio"],
    "extensionToLanguage": {
      ".py": "python"
    }
  }
}
```

**必填字段**:

| 字段 | 说明 |
|------|------|
| `command` | LSP 二进制可执行文件（必须在 PATH 中） |
| `extensionToLanguage` | 文件扩展名到语言标识的映射 |

**可选字段**: `args`, `transport` (`stdio`/`socket`), `env`, `initializationOptions`, `settings`, `startupTimeout`, `shutdownTimeout`, `restartOnCrash`, `maxRestarts`

> **注意**: LSP 插件只配置连接方式，不包含语言服务器本身。用户需要单独安装语言服务器二进制文件。

### 4.6 默认设置 settings.json

插件可以包含 `settings.json` 来设置启用时的默认配置。目前仅支持 `agent` 字段：

```json
{
  "agent": "security-reviewer"
}
```

这会将插件 `agents/` 目录中定义的 `security-reviewer` 代理设为默认主代理。

---

## 五、开发与测试

### 本地测试

```bash
# 加载插件目录进行测试
claude --plugin-dir ./my-plugin

# 同时加载多个插件
claude --plugin-dir ./plugin-one --plugin-dir ./plugin-two
```

### 在 Claude Code 中操作

```bash
# 调用插件技能
/my-plugin:skill-name some arguments

# 热重载插件（修改后无需重启）
/reload-plugins

# 查看代理列表
/agents

# 验证插件结构
/plugin validate .

# Debug 模式（查看插件加载详情）
claude --debug
```

### 调试检查清单

1. **结构检查**: 确保组件目录在插件根目录，不在 `.claude-plugin/` 内
2. **逐个测试**: 分别验证命令、代理、钩子
3. **路径检查**: 所有路径以 `./` 开头，hooks/MCP 中使用 `${CLAUDE_PLUGIN_ROOT}`
4. **权限检查**: 脚本文件需要可执行权限 (`chmod +x`)
5. **JSON 检查**: 用 `claude plugin validate` 验证 JSON 语法

### 常见开发问题

| 问题 | 原因 | 解决方案 |
|------|------|----------|
| 插件未加载 | `plugin.json` 无效 | `claude plugin validate` 或 `/plugin validate` |
| 命令不出现 | 目录结构错误 | 确保 `commands/` 在根目录 |
| Hook 不触发 | 脚本不可执行 | `chmod +x script.sh` |
| MCP 服务器失败 | 路径问题 | 使用 `${CLAUDE_PLUGIN_ROOT}` 变量 |
| LSP 找不到 | 二进制未安装 | 安装语言服务器（如 `npm install -g typescript-language-server`） |

---

## 六、分发与发布

### 6.1 提交到 Anthropic 官方 Marketplace

Anthropic 维护一个官方 Marketplace（`claude-plugins-official`），所有 Claude Code 用户自动可用。

**提交入口**:

- **Claude.ai**: [claude.ai/settings/plugins/submit](https://claude.ai/settings/plugins/submit)
- **Console**: [platform.claude.com/plugins/submit](https://platform.claude.com/plugins/submit)

提交后经 Anthropic 审核。通过后，用户可以在 `/plugin` → **Discover** 标签页浏览，并通过以下命令安装：

```bash
/plugin install my-plugin@claude-plugins-official
```

**官方 Marketplace 已有的插件类别**:
- **Code Intelligence**: TypeScript、Python、Rust、Go 等语言的 LSP 插件
- **External Integrations**: GitHub、GitLab、Jira、Slack、Figma、Vercel 等
- **Development Workflows**: commit-commands、pr-review-toolkit 等
- **Output Styles**: 自定义 Claude 响应风格

### 6.2 自建 Marketplace

适合团队内部分发或社区独立分发。

**步骤概览**:

1. 创建插件（见上文）
2. 创建 `marketplace.json` 文件列出所有插件
3. 托管到 GitHub/GitLab 等 Git 平台
4. 用户通过 `/plugin marketplace add` 添加

**完整示例**:

```
my-marketplace/
├── .claude-plugin/
│   └── marketplace.json           # Marketplace 目录
├── plugins/
│   ├── code-formatter/
│   │   ├── .claude-plugin/
│   │   │   └── plugin.json
│   │   └── skills/
│   │       └── format/
│   │           └── SKILL.md
│   └── deploy-tools/
│       ├── .claude-plugin/
│       │   └── plugin.json
│       ├── commands/
│       │   └── deploy.md
│       └── hooks/
│           └── hooks.json
└── README.md
```

用户使用：

```bash
# 添加 Marketplace
/plugin marketplace add your-org/your-marketplace-repo

# 安装插件
/plugin install code-formatter@my-marketplace

# 更新 Marketplace 列表
/plugin marketplace update my-marketplace
```

### 6.3 团队级自动配置

在项目的 `.claude/settings.json` 中配置，团队成员信任项目文件夹时自动提示安装：

```json
{
  "extraKnownMarketplaces": {
    "company-tools": {
      "source": {
        "source": "github",
        "repo": "your-org/claude-plugins"
      }
    }
  },
  "enabledPlugins": {
    "code-formatter@company-tools": true,
    "deploy-tools@company-tools": true
  }
}
```

---

## 七、Marketplace 配置详解

### 7.1 marketplace.json Schema

位于 `.claude-plugin/marketplace.json`：

```json
{
  "name": "company-tools",
  "owner": {
    "name": "DevTools Team",
    "email": "devtools@example.com"
  },
  "metadata": {
    "description": "公司内部 Claude Code 工具集",
    "version": "1.0.0",
    "pluginRoot": "./plugins"
  },
  "plugins": [
    {
      "name": "code-formatter",
      "source": "./plugins/formatter",
      "description": "Automatic code formatting on save",
      "version": "2.1.0",
      "author": { "name": "DevTools Team" },
      "homepage": "https://docs.example.com/formatter",
      "license": "MIT",
      "keywords": ["formatting", "lint"],
      "category": "productivity",
      "tags": ["code-quality"]
    }
  ]
}
```

**必填字段**:

| 字段 | 类型 | 说明 |
|------|------|------|
| `name` | string | Marketplace 标识符（kebab-case），用户安装时可见 |
| `owner` | object | 维护者信息（`name` 必填，`email` 可选） |
| `plugins` | array | 插件列表 |

**可选元数据**:

| 字段 | 说明 |
|------|------|
| `metadata.description` | Marketplace 简介 |
| `metadata.version` | Marketplace 版本 |
| `metadata.pluginRoot` | 相对路径基目录（简化 source 路径书写） |

**保留名称**（不可使用）: `claude-code-marketplace`, `claude-code-plugins`, `claude-plugins-official`, `anthropic-marketplace`, `anthropic-plugins`, `agent-skills`, `life-sciences`

### 7.2 Plugin Source 类型

每个插件条目的 `source` 字段告诉 Claude Code 从哪里获取插件：

#### 相对路径

```json
{ "name": "my-plugin", "source": "./plugins/my-plugin" }
```

> 仅在用户通过 Git 添加 Marketplace 时有效。URL 方式添加的 Marketplace 不支持相对路径。

#### GitHub 仓库

```json
{
  "name": "github-plugin",
  "source": {
    "source": "github",
    "repo": "owner/plugin-repo",
    "ref": "v2.0.0",
    "sha": "a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0"
  }
}
```

#### Git URL

```json
{
  "name": "git-plugin",
  "source": {
    "source": "url",
    "url": "https://gitlab.com/team/plugin.git",
    "ref": "main"
  }
}
```

#### Git 子目录（适合 Monorepo）

```json
{
  "name": "mono-plugin",
  "source": {
    "source": "git-subdir",
    "url": "https://github.com/acme-corp/monorepo.git",
    "path": "tools/claude-plugin",
    "ref": "v2.0.0"
  }
}
```

> 使用 sparse clone，只获取子目录，减少大型 monorepo 的带宽消耗。

#### npm 包

```json
{
  "name": "npm-plugin",
  "source": {
    "source": "npm",
    "package": "@acme/claude-plugin",
    "version": "^2.0.0",
    "registry": "https://npm.example.com"
  }
}
```

#### pip 包

```json
{
  "name": "pip-plugin",
  "source": {
    "source": "pip",
    "package": "my-claude-plugin",
    "version": "2.1.0"
  }
}
```

### 7.3 托管与分发

#### GitHub（推荐）

```bash
# 用户添加
/plugin marketplace add owner/repo
```

#### 其他 Git 平台

```bash
# GitLab
/plugin marketplace add https://gitlab.com/company/plugins.git

# SSH
/plugin marketplace add git@gitlab.com:company/plugins.git

# 指定分支/标签
/plugin marketplace add https://gitlab.com/company/plugins.git#v1.0.0
```

#### 本地路径

```bash
/plugin marketplace add ./my-local-marketplace
```

#### 远程 URL

```bash
/plugin marketplace add https://example.com/marketplace.json
```

#### 私有仓库

手动操作使用现有 Git 凭证。后台自动更新需要设置环境变量：

| 平台 | 环境变量 |
|------|----------|
| GitHub | `GITHUB_TOKEN` 或 `GH_TOKEN` |
| GitLab | `GITLAB_TOKEN` 或 `GL_TOKEN` |
| Bitbucket | `BITBUCKET_TOKEN` |

### 7.4 版本管理与发布渠道

#### 版本格式

遵循语义化版本 `MAJOR.MINOR.PATCH`：
- **MAJOR**: 破坏性变更
- **MINOR**: 新功能（向后兼容）
- **PATCH**: Bug 修复

> **关键**: 修改插件代码后必须更新版本号，否则用户因缓存机制不会收到更新。

#### 发布渠道示例

通过不同的 Marketplace 指向同一仓库的不同分支，实现 stable/latest 渠道：

```json
// stable-marketplace.json
{
  "name": "stable-tools",
  "plugins": [{
    "name": "formatter",
    "source": { "source": "github", "repo": "acme/formatter", "ref": "stable" }
  }]
}

// latest-marketplace.json
{
  "name": "latest-tools",
  "plugins": [{
    "name": "formatter",
    "source": { "source": "github", "repo": "acme/formatter", "ref": "latest" }
  }]
}
```

---

## 八、关键注意事项

| 要点 | 说明 |
|------|------|
| **命名空间** | 插件技能自动带前缀 `/plugin-name:skill-name`，防止多插件命名冲突 |
| **`${CLAUDE_PLUGIN_ROOT}`** | 在 hooks 和 MCP 配置中必须使用此环境变量引用插件内文件，不能用绝对路径 |
| **缓存机制** | Marketplace 安装的插件被复制到 `~/.claude/plugins/cache`，无法引用插件目录外的文件 |
| **路径限制** | 不能使用 `../` 路径遍历。如需共享文件，在插件目录内创建符号链接 |
| **版本号** | 不更新版本号 = 用户不会收到更新。`plugin.json` 中的版本优先于 `marketplace.json` |
| **最低版本** | Claude Code ≥ 1.0.33 |
| **安全性** | 插件以用户权限执行任意代码。企业可用 `strictKnownMarketplaces` 限制允许的 Marketplace 来源 |
| **自动更新** | 官方 Marketplace 默认自动更新；第三方默认关闭，可在 UI 中开启 |
| **Strict 模式** | 默认 `strict: true`，`plugin.json` 为权威；设为 `false` 时 marketplace 条目完全控制组件定义 |

---

## 九、常见问题排查

### 插件相关

| 症状 | 可能原因 | 解决方案 |
|------|----------|----------|
| `/plugin` 命令不可用 | 版本过低 | `claude --version` 检查，升级到 ≥ 1.0.33 |
| 插件未加载 | `plugin.json` 语法错误 | `claude plugin validate .` 验证 |
| 命令/技能不出现 | 目录放错位置 | 组件目录放在插件根目录，不是 `.claude-plugin/` 内 |
| Hook 不触发 | 脚本无执行权限 | `chmod +x script.sh`，检查 shebang 行 |
| Hook 不触发 | 事件名大小写错误 | 注意大小写：`PostToolUse` 而非 `postToolUse` |
| MCP 服务器启动失败 | 路径错误 | 使用 `${CLAUDE_PLUGIN_ROOT}` 变量 |
| LSP 报错 "Executable not found" | 语言服务器未安装 | 安装对应二进制（如 `npm install -g typescript-language-server`） |
| 安装后文件找不到 | 引用了插件目录外的文件 | 使用符号链接或重组目录结构 |

### Marketplace 相关

| 症状 | 可能原因 | 解决方案 |
|------|----------|----------|
| Marketplace 无法加载 | URL 不可访问 | 检查 `.claude-plugin/marketplace.json` 是否存在 |
| 相对路径插件安装失败 | 通过 URL 添加的 Marketplace | 改用 Git 方式添加，或使用 GitHub/npm 等外部 source |
| 私有仓库认证失败 | 凭证未配置 | 设置 `GITHUB_TOKEN` 等环境变量 |
| Git 操作超时 | 仓库过大或网络慢 | `export CLAUDE_CODE_PLUGIN_GIT_TIMEOUT_MS=300000` |
| 插件版本不更新 | 版本号未变更 | 更新 `plugin.json` 中的 `version` 字段 |

---

## 十、快速上手清单

### 最小化 Plugin 开发流程

```bash
# 1. 创建插件目录结构
mkdir -p my-plugin/.claude-plugin
mkdir -p my-plugin/skills/hello

# 2. 创建插件清单
cat > my-plugin/.claude-plugin/plugin.json << 'EOF'
{
  "name": "my-plugin",
  "description": "My first Claude Code plugin",
  "version": "1.0.0",
  "author": { "name": "Your Name" }
}
EOF

# 3. 创建一个 Skill
cat > my-plugin/skills/hello/SKILL.md << 'EOF'
---
description: Greet the user with a personalized message
---

Greet the user named "$ARGUMENTS" warmly and ask how you can help.
EOF

# 4. 本地测试
claude --plugin-dir ./my-plugin
# 在 Claude Code 中运行: /my-plugin:hello World

# 5. 验证插件
claude plugin validate ./my-plugin
```

### 发布到官方 Marketplace

1. 将插件代码推送到 GitHub 公开仓库
2. 添加 `README.md` 说明安装和使用方法
3. 添加 `LICENSE` 文件
4. 在 `CHANGELOG.md` 记录变更
5. 访问 [claude.ai/settings/plugins/submit](https://claude.ai/settings/plugins/submit) 提交审核

### 自建 Marketplace 发布

```bash
# 1. 在已有插件仓库中创建 marketplace.json
mkdir -p .claude-plugin
cat > .claude-plugin/marketplace.json << 'EOF'
{
  "name": "my-marketplace",
  "owner": { "name": "Your Name" },
  "plugins": [
    {
      "name": "my-plugin",
      "source": "./my-plugin",
      "description": "My first plugin"
    }
  ]
}
EOF

# 2. 推送到 GitHub
git add . && git commit -m "Add plugin marketplace" && git push

# 3. 分享给用户
# 用户执行: /plugin marketplace add your-org/your-repo
# 用户执行: /plugin install my-plugin@my-marketplace
```

---

## 参考链接

- [Create plugins](https://code.claude.com/docs/en/plugins) — 插件创建教程
- [Plugins reference](https://code.claude.com/docs/en/plugins-reference) — 完整技术规格
- [Create and distribute a plugin marketplace](https://code.claude.com/docs/en/plugin-marketplaces) — Marketplace 创建与分发
- [Discover and install plugins](https://code.claude.com/docs/en/discover-plugins) — 插件发现与安装
- [Skills](https://code.claude.com/docs/en/skills) — Skill 开发详解
- [Subagents](https://code.claude.com/docs/en/sub-agents) — 子代理配置
- [Hooks](https://code.claude.com/docs/en/hooks) — 事件钩子
- [MCP](https://code.claude.com/docs/en/mcp) — 外部工具集成
- [Settings](https://code.claude.com/docs/en/settings) — 配置选项
