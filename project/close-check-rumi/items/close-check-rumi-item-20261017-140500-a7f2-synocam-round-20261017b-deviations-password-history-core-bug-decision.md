# synocam round-20261017b：測試用相機被我主動啟用；探測腳本密碼進了 git 歷史；core 證據是否開產品 bug 待裁示

## 現象
- 偏離一（FC600 被我主動啟用）：2026-10-17 r6 任務中 FC600（10.17.52.13）是出廠重置後未啟用，為了進 debug mode 取 core，我呼叫 `cam.system.activate()` 兩次（11:5x 與 13:45）。兩次都先用 AskUserQuestion 問過、使用者同意，但此動作不在 r6 原授權範圍內。
- 偏離二（密碼進 git 歷史）：初版 publish（commit `94e4b1cc`）把帶明文帳密（相機 admin1、DebugMaster root）的探測腳本與 `sec2_probe.txt` 送進 agent-workspace。之後我把檔案內密碼改成 `<REDACTED>` 重傳（`b99f76f9`、`ff90f9ff`），但 `94e4b1cc` 的歷史仍含明文，已被 push。DS `/tmp` 的五支腳本已刪。
- 待裁示三（core 時間線）：FC600 的 0058 在 run29、run30 兩輪都是 FAIL，core-nvtd mtime 都在 0057 結束後 1–2 秒（run29 02:32:30、run30 12:27:38）。run29 取回的 core 是 03:31:15 的覆寫版（8146944 bytes，md5 f936b6c3940790fb31cc38262e1ec449，存 DS `evidence/core-20261017/FC600/`）；run30 的 core 已被結尾 factory reset 清掉。
- 重驗方式：`git -C /home/jenkins/agent-workspace log --oneline -- synocam/synocam-web-ui-autotest/runtime/round-20261017b/ | head`（應見 94e4b1cc、b99f76f9、ff90f9ff）；`git -C /home/jenkins/agent-workspace show 94e4b1cc --stat | grep probes`；REPORT 在 `synocam/synocam-web-ui-autotest/runtime/round-20261017b/REPORT.md` §9、§11。

## 為什麼 agent 不能直接處理
- 啟用相機超出原授權，是否追認只有使用者能定。
- 改寫歷史需要 force push，r6 規則禁止；密碼是否算外洩、要不要輪替屬使用者與資安判斷。
- 是否開產品 bug 是價值裁示，且我手上唯一保存的 core 不是 0058 當下那一份。

## 建議下一步
1. 確認這組相機帳密是否為共用測試帳密；若是，建議輪替，再決定是否要清 `94e4b1cc` 歷史。
2. 決定 FC600 保持已啟用狀態，或再 factory reset。
3. 決定是否用 REPORT §11-4d 的時間線表（兩輪重現）對 nvtd crash 開產品 bug。
4. 之後若要保存 core，要在 CI 期間（事前取得授權）取回，CI 結尾的 factory reset 會清掉。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
manual: human judgement
```
