---
name: reference-srm-ui-login-env
description: 本機登入 SRM 網頁 UI 的環境資料（proxy 工具路徑、launch.json 條目命名、router 位址）；通用做法見 srm-ui-operate skill
metadata:
  node_type: memory
  type: reference
  originSessionId: ab0d9b4d-8454-46bf-b7b9-82bc9669cde2
  modified: 2026-12-09T03:01:48.942Z
---

通用步驟：agent-knowledge `srm/srm-ui-operate/SKILL.md`（commit f8303d52）。

- 本機反向代理：`C:\AI_cowork\tools\local-reverse-proxy\proxy.js <本機port> <router URL>`；`C:\AI_cowork\.claude\launch.json` 的 `proxy-<主機名>` 條目（例：`proxy-rumi560` → port 18560 → `http://rumi560.synology.me:8000`，`proxy-rumi2200` 為 18601）。
- 本輪 VPN Plus 測試四台：rumi560 10.17.52.137、rumi2200 10.17.53.139、rumi2600 10.17.52.17、rumi6600 10.17.52.136；帳號 admin1（可 sudo）。密碼向使用者索取，不存檔。
- WebAPI 直呼基底：`http://<host>:8000/webapi`（`auth.cgi`、`entry.cgi`）。

**Why:** skill 規範禁止把 IP/路徑/帳號寫進 skill，環境資料放 memory。
**How to apply:** 登入某台 router UI 前先看 launch.json 有無對應 proxy 條目，沒有就照 skill §一新增。
