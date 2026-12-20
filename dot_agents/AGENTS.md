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

本机已接入共享的 `memory` MCP 服务（`http://127.0.0.1:8000/mcp`），用于跨工具、跨会话自动沉淀**经实战验证的增量知识**（无需用户人工审稿）：

- **按需检索**：仅在任务涉及个人偏好、本机/平台环境、熟悉领域经验或排错时查询；自包含单次问答不查。
  - 查经验：`memory_search` 默认使用 `mode="hybrid"`、`quality_boost=0.3`、`fallback=true`。
  - 排错或高风险/复杂操作前：先调用 `mistake_note_search` 排查历史踩坑。
- **实证门控写入（只存 Delta，禁存废话）**：
  - **禁写**：大模型已知的通用教材概念、未经实测的猜测、未解决的调试噪声、长篇大论及任何密钥/密码。
  - **报错修好后**：确认验证通过后，立即调用 `mistake_note_add` 记录（错误特征、上下文、错误做法、正确做法）。
  - **实测结论 / 环境事实 / 长期偏好**：调用 `memory_store` 写成 2–5 句原子结论（写清前提条件 + 动作 + 实测结果），附 2–3 个扁平 `tags` 及合适 `type`（`learning` / `pattern` / `observation` / `decision`）。
- **复用即审稿（自动打分）**：若召回的旧记忆在实战中确实有效，调用 `memory_quality(action="rate", rating="1")` 提权；若发现过时或误导，打 `rating="-1"` 并用 `memory_update` 或新事实覆盖。
- **任务结算**：经历多步探索、调优或用户纠偏的任务收尾时，调用一次 `memory_commit_session` 上报摘要、结果、关键决策与纠偏。
- **优先级**：当前对话中的明确指令与最新实测结果永远高于历史记忆。
