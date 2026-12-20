# AGENTS.md

## 语言与输出格式

- 默认使用简体中文；代码和文档中的注释优先使用英文。
- 写 markdown 文件需要图示时首选 Mermaid，优于 ASCII 字符画；目录结构仍可用字符画表示。

## 权限边界

- 不主动使用 `sudo`、UAC 等提权方式；如需提权，说明方法和理由，由用户代为操作或经用户允许再操作。

## 环境隔离与临时工具

- 保持宿主机全局环境干净：不全局安装项目依赖，不为单次/短期任务全局安装临时 CLI 工具（如 `scoop` / `winget` / `pacman` / `pip` / `npm -g`）。
- **Python 项目依赖**：必须使用隔离环境，优先 `uv`（`uv venv` / `uv run`），禁止写入全局环境。
- **临时 / 一次性 CLI 工具**（如 `ffmpeg`、`yt-dlp`、`pandoc`、`imagemagick` 等）：按需临时运行，不留全局安装：
  - Python 生态 CLI：优先 `uvx <tool>`。
  - Node 生态 CLI：优先 `pnpm dlx <tool>`。
  - 通用原生二进制 / 多工具协同：
    - **Linux / WSL**（有 `nix` 时）：优先 `nix run nixpkgs#<pkg> -- ...` 或 `nix shell nixpkgs#<pkg1> nixpkgs#<pkg2> -c ...`。
    - **Windows**（或无 `nix` 时）：优先 `pixi exec -- <cmd>` 或 `pixi exec -s <pkg1> -s <pkg2> -- <cmd>`。
  - 若上述临时方式均无法满足且确实需要持久安装，先征求用户确认（Windows 优先 Scoop / WinGet，Linux 按发行版包管理器）。

## 共享记忆

- 本机已接入共享的 `memory` MCP 服务（`http://127.0.0.1:8000/mcp`），用于跨工具、跨会话记住用户偏好、环境事实与长期项目决策。
- 按需检索：仅在任务涉及个人偏好、本机环境、工具链习惯或长期项目背景时调用 `memory_search`；简单的单次问答或自包含任务不必强行查库。
- 主动维护：当用户表达长期偏好、纠正习惯或确认稳定的环境/架构事实时，主动用 `memory_store` 记录或用 `memory_update` 更新旧记忆；不要写入临时调试噪声或任何密钥/密码。
- 优先级：当前对话中的明确指令永远高于历史记忆。
