# dotfiles

极简、声明式、面向 **Human + AI Agent** 的 macOS 开发环境配置仓库。

## 架构分层

| 层级 | 负责人 | 原则 |
| --- | --- | --- |
| **系统层** | `chezmoi` + `Brewfile` + `macos-defaults.sh` | 声明式、可审计、换机 1 条命令还原 |
| **终端层** | Rex（内置 libghostty）+ 30ms 纯 Zsh + `wt` | 无框架噪音、非交互 shell 友好、秒开隔离 worktree |
| **研发层** | `proto`（语言工具链）+ `moon`（任务 / monorepo） | 单一职责，按目录自动路由版本，AI Agent 子 shell 零配置命中 |

## 新机一键初始化（抹盘重装后）

```bash
# 1. 安装 Xcode CLI Tools & Homebrew
xcode-select --install
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/opt/homebrew/bin/brew shellenv)"

# 2. 安装 chezmoi 并一键拉取应用
brew install chezmoi
chezmoi init --apply https://github.com/Orenbek/dotfiles.git
```

`chezmoi apply` 会按顺序自动完成：
1. 渲染所有 dotfiles（`~/.zshrc`、`~/.zshenv`、`~/.gitconfig`、`wt.zsh`、`.prototools` 等）
2. 当 `Brewfile` 变动时，自动执行 `brew bundle`
3. 当系统设置脚本变动时，自动应用 macOS 手感调教（键盘、动画、Dock、Finder）
4. 当 `.prototools` 变动时，自动安装/同步 `proto` 管理的语言工具链

## 日常维护

- **增删软件**：编辑 `Brewfile`，然后 `chezmoi apply`（想强制清理不在清单里的软件：`brew bundle cleanup --file="$(chezmoi source-path)/../Brewfile" --force`）
- **本机/工作私有配置**：放在 `~/.zshrc.local`（不入库，自动被 `~/.zshrc` 加载）
- **隔离开发副本**：
  - `wt new <name>` — 在当前仓库 `.worktree/<name>` 建新分支/worktree、同步 `.env*` 并自动 `cd` 进入
  - `wt ls` — 查看当前仓库所有 worktree
  - `wt cd <name>` — 跳转到指定 worktree（`wt cd` 不带参数回主仓库根目录）
  - `wt rm <name>` — 安全删除 worktree 并清理分支
