---
name: feedback-log-first-fix-on-confirmed-cause
description: 遇到 flaky / 難重現的 bug 不用推測修，先加 LOG / forensic dump 蒐集現場，等真的再遇到、DIAG 揭示真因之後才動 code
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 5514cc42-2668-4f8a-bec4-939332a9b401
  modified: 2026-08-09T06:33:00.645Z
---

**Rule**: 遇到 flaky / 難以穩定重現的失敗，不要靠推測直接修。先加 LOG 或 forensic dump 蒐集現場，等真的再遇到、確認 root cause 之後才修。

**Why**: 用戶 2026-08-09 對 ask-chatgpt-web（前身 ask-gpt）exit 6 flake 的處理方式明確表達過兩次：
- 「不要這麼快修，你先嘗試看你上面的推測對不對，每次都是推測講的很確定」
- 「在那個位置加遇到 exit 6 就跳脫，遇到了就停下來蒐集資訊，下次遇到就可以蒐集狀態了」

實測價值：第一次真的遇到 flake 時，DIAG 揭露的是「ChatGPT landing State B」（無 `#prompt-textarea` + 5 個 dialog + 1 個 hidden-id textarea），與我先前推測的四個假設（selector 過期 / Cloudflare turnstile / disk cache 冷 / 日常 Chrome 干擾）**全部都不同**。若當時憑推測加 auto-retry 或改 selector，會是錯誤修法且遮蔽真相。

**How to apply**:

- **Flake / 難重現**：優先加診斷（stderr DIAG、file log、metrics counter），不動修復邏輯。
- **有明確 assertion 失敗訊息 + steps to reproduce**：直接修，不必先加 log。
- **可視性檢核**：diagnostic 若走 stderr，還要確認每一層 wrapper 沒把它 silently 吃掉。要嘛寫檔案，要嘛每層 wrapper 顯式 relay。ask-chatgpt-web v2.0.1 就是 v2.0.0 shipped forensic dump 但被 wrapper 靜默丟掉的實例。
- **確認 threshold**：對同一 signature 累積 ≥ 2-3 次觀察後再定調 fix；一次觀察可能是 transient。
- **拒絕的 anti-pattern**：
  - 加 retry / 加 timeout / 擴 selector「因為看起來像 X」——沒有 DIAG 證實 X 是真的機制之前，這些都是候補刪除項
  - 用「讓 error 消失」（auto-retry、swallow exception）當修法而不先理解——症狀壓抑會阻止未來累積證據
  - 三個假設被否定後還繼續 guess——那是加更多 instrumentation 的信號，不是繼續推測的信號

**適用範圍**：browser automation、CI flake、race condition、外部 API 間歇失敗、任何無法穩定重現的問題。

**不適用**：deterministic bug（有 stack trace 或明確 assertion）、用戶回報「每次都會」的 issue（那不是 flake）。

**Cross-reference**：詳細案例 walk-through 見 ask-chatgpt-web asset 內 `KNOWLEDGE.md` § "log-first-fix-on-confirmed-cause" 與 § "exit-6-flake-observed"。
