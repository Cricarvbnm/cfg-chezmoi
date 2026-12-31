---
name: video-download
description: Download videos, audio, or metadata from Bilibili (B站), YouTube, and other supported sites using isolated yt-dlp + ffmpeg (with yutto fallback for Bilibili). Enforces anti-risk-control defaults and Windows cookie handling while leaving video consumption to the calling agent.
---

# Video Download

Download media files cleanly without polluting the global environment.

## Scope & Agent Handoff

- This skill only handles **inspecting metadata and downloading video/audio files**.
- **Do not dictate how to read the video.** Return the downloaded file path, duration, and size; let the calling agent decide whether to read the video natively, extract keyframes, or run ASR.

## Isolated Invocation (No Global Installs)

- **Windows / default (`pixi`)**:
  ```powershell
  pixi exec -s yt-dlp -s ffmpeg -- yt-dlp ...
  ```
  For **YouTube**, include `-s deno` for JS player challenges:
  ```powershell
  pixi exec -s yt-dlp -s ffmpeg -s deno -- yt-dlp ...
  ```
- **Linux / WSL (`nix`)**:
  ```bash
  nix shell nixpkgs#yt-dlp nixpkgs#ffmpeg -c yt-dlp ...
  ```
  For **YouTube**, add `nixpkgs#deno`.
- **Fallback**: Call `yt-dlp` directly only if both `yt-dlp` and `ffmpeg` are already on `PATH`.

## Anti-Risk-Control Defaults

1. **Clean & quote URLs**: Strip tracking query parameters (`?spm_id_from=...`, `&vd_source=...`, etc.) and wrap the canonical URL in double quotes: `"https://www.bilibili.com/video/BVxxxxxxxx"`.
2. **Low concurrency & pacing**: Keep fragment concurrency at `-N 1`. For multi-video, playlist, or multi-part downloads, always add randomized delays:
   ```text
   --sleep-requests 1.5 --sleep-interval 3 --max-sleep-interval 8
   ```
3. **Bilibili network path**: Prefer direct residential IP. If a system proxy triggers HTTP `412 Precondition Failed`, retry with `--proxy ""`.

## Inspect-First & Format Defaults

Check metadata and duration before downloading unknown or long videos:

```text
--simulate --print "%(id)s | %(title)s | %(duration_string)s" "<URL>"
```

Use `-F "<URL>"` to inspect available streams when needed.

**Default compatible `.mp4`** (`<=720p`, H.264/`avc1` + AAC/`m4a`; avoids oversized 4K/AV1 unless explicitly requested):

```text
-f "bv*[height<=720][vcodec^=avc1]+ba[ext=m4a]/bv*[height<=720]+ba/b[height<=720]/b" --merge-output-format mp4 -N 1 -P "<out_dir>" -o "%(id)s.%(ext)s" "<URL>"
```

**Audio-only**:

```text
-x --audio-format m4a -N 1 -P "<out_dir>" -o "%(id)s.%(ext)s" "<URL>"
```

**Output path**: Always save to a scratch/temp directory or caller-specified path via `-P <dir>`, never into a project repository root.

## Cookies & Windows Pitfalls

- **Windows Chrome / Edge**: Do **not** use `--cookies-from-browser chrome` or `edge` (broken by App-Bound Encryption v20 and SQLite file locks).
- **Bilibili authenticated downloads** (1080p+, VIP, bangumi): Reuse `SESSDATA` from `~/.bilibili-cli/credential.json` (created via `bili login`):
  - Pass directly to `yutto -c <SESSDATA>`, or
  - Write a temporary Netscape `cookies.txt` for `yt-dlp --cookies <file>` and delete it immediately after download.
  - Never print, echo, or commit cookie/credential values.
- **Other sites**: Use `--cookies-from-browser firefox` (with Firefox closed) or a user-exported Netscape `cookies.txt`.

## Bilibili Fallback Engine (`yutto`)

When `yt-dlp` hits HTTP `412`, bangumi restrictions, or complex multi-part anthologies on Bilibili, fall back to `uvx yutto` paired with `pixi`'s `ffmpeg` (upstream `BBDown` was archived in May 2026):

```powershell
pixi exec -s ffmpeg -- uvx yutto -d "<out_dir>" --no-danmaku -q 64 "https://www.bilibili.com/video/BVxxxxxxxx"
```

- Add `-c "<SESSDATA>"` when authenticated (e.g., 1080p+ / VIP / bangumi).
- Add `--download-interval 3` for batch or multi-part downloads.
