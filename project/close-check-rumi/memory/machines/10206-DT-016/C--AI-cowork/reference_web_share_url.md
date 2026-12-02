---
name: reference-web-share-url
description: 用戶的 web 共用資料夾主機、個人暫存資料夾，以及 UNC 路徑 → http 網址的對應規律；發佈網頁後直接給網址
metadata:
  node_type: memory
  type: reference
  originSessionId: d833dc2c-37a4-428d-a2f6-dcd5e18b323c
  modified: 2026-12-02T08:35:39.586Z
---

- 主機：10.17.173.1；web 共用名稱：`web`；個人暫存資料夾：`Rumi_tmp`
- 規律：`\\10.17.173.1\web\Rumi_tmp\<頁面資料夾>\<檔名>` ↔ `http://10.17.173.1/Rumi_tmp/<頁面資料夾>/<檔名>`
- 例：`\\10.17.173.1\web\Rumi_tmp\credential-security\index.html` ↔ `http://10.17.173.1/Rumi_tmp/credential-security/index.html`
- 發佈完頁面後直接提供網址（UNC 只在被問時才給），並 fetch 一次確認有回應。
- 純 http 不是 secure context，頁面的複製按鈕要有 `execCommand` 備援。

**Why:** 用戶 2026-12-02 要求把這個規律記下來，以後直接給網址連結。skill 內不能寫具體 IP（全域規則），所以具體主機與資料夾放這裡，skill 只寫通用規律，見 web-builder 的「Share URL」。

**How to apply:** 用 [[web-builder]] 發佈網頁時，依此組出網址回覆。
