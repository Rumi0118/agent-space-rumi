---
name: feedback-wiki-inject-via-local-http
description: 大段文字注入 DokuWiki textarea 的可靠方法：PowerShell 起本機 HTTP listener + browser JS fetch，比 base64 chunk 更穩定
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 4bea5e02-c0d7-4ad2-b5e5-aa0b0cfbd3e5
  modified: 2026-07-30T15:26:10.301Z
---

當需要把大段文字（數 KB）注入 DokuWiki edit 頁 textarea 時，用 PowerShell 本機 HTTP listener + browser fetch 取代 base64 分 chunk 注入。

**Why:** base64 chunk 注入法需要把 3200-char base64 字串 verbatim 寫入 javascript_tool 參數，實際操作時容易截短（只拿到 2424/3200），導致 base64 不完整而失敗。HTTP listener 讓 browser 直接 fetch 本機檔案，繞過 tool parameter 字串長度問題。

**How to apply:**

```powershell
# Step 1：背景跑 HTTP listener（run_in_background: true）
$port = 18765
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")
$listener.Start()
$bytes = [IO.File]::ReadAllBytes('C:\path\to\file.txt')
$ctx = $listener.GetContext()
$r = $ctx.Response
$r.Headers.Add("Access-Control-Allow-Origin","*")
$r.ContentType = "text/plain; charset=utf-8"
$r.ContentLength64 = $bytes.Length
$r.OutputStream.Write($bytes,0,$bytes.Length)
$r.OutputStream.Close()
$listener.Stop()
```

```javascript
// Step 2：browser JS（緊接著 PowerShell 背景啟動後執行）
const resp = await fetch('http://localhost:18765/');
const text = await resp.text();
const ta = document.getElementById('wiki__text');
ta.value = text;
ta.dispatchEvent(new Event('input', {bubbles:true}));
ta.dispatchEvent(new Event('change', {bubbles:true}));
```

**注意：**
- wiki 是 http 不是 https，fetch localhost 不會有 mixed content 問題
- CORS header `Access-Control-Allow-Origin: *` 必要
- PowerShell 要 `run_in_background: true`，JS call 要在 PS 啟動後立刻發出（listener 在等）
- Start-Job 傳 HttpListener 會序列化失敗，用前景 blocking + run_in_background 取代
