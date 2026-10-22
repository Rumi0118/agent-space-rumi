# 取 Jenkins build console 並彙整逐機逐測項結果的步驟重複手寫，應固化成 script

## 現象
- 2026-10-22 synocam-web-ui-autotest round-20261022b 的 P5 為了彙整 Jenkins build #2 的結果，重複手寫同一套動作：用 REST API（crumb＋cookie、Basic Auth）取 `consoleText` → 去 ANSI → 用 regex 解出每台機型每個測項的 ok／ERROR／FAIL／skipped → 輸出逐機統計與 test_0001 的 retry／SSLEOF 位置。
- 過程中因每次都要寫 scp＋ssh 腳本，且 shell 的反引號展開曾弄壞一次 STATE.md 的一行（已修正）。

```reverify
manual: 確認 synology-agent-script 是否已有 action 可由 job 名稱與 build 編號輸出逐機逐測項結果表
```

## 為什麼 agent 不能直接處理
- 新增 synology-agent-script 的 action 屬該專案的內容變更，且需要使用者另外裁示；本次收尾只記錄「這個固定動作存在」。憑證（Jenkins token）也不得寫進 script，需決定取得方式。

## 建議下一步
- 在 synology-agent-script 新增 action（輸入：job 名稱、build 編號；輸出：逐機測項結果表、各機 elapsed time、指定測項的 retry／例外關鍵字行），憑證從既有設定讀，不寫進 script。
- 完成後在 synocam-web-ui-autotest 的 P5 類收尾流程改呼叫該 action。
