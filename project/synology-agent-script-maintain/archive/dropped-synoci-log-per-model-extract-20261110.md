# 從 SynoCI 整輪 log 切出「某測項在各機型的結果」，每次都手打去色碼＋grep

- 建立：2026-11-10（/close-check-rumi Intent 2：不需要 LLM 介入的固定動作）
- 類型：固定動作待腳本化
- Priority：低

## 現象

2026-11-09～10 處理 synocam-web-ui-autotest svs test_0011（第 65 列）時，單項試跑 2 輪與 4 機全量 CI 共 3 份 SynoCI log，每份都在 NAS 手打同一串固定步驟才看得到結果：

1. `sed "s/\x1b\[[0-9;]*m//g"` 去掉 ANSI 色碼
2. `grep -a "| <機型> "`（BC500／BC800Z／DC400／FC600）切出單機的行
3. 再 grep 測項名稱（如 `test_0011_edge_disconnect`）找 OK／ERROR／FAIL、耗時與 traceback 起點
4. 另 grep 整輪各機的失敗清單

只有「log 路徑、測項名稱、機型清單」會變，沒有 LLM 判斷；之後每一輪 CI 驗收都會再做。

## 為什麼 agent 不能直接處理

做成腳本、放哪個 asset 要使用者裁示；本項只記錄這個固定動作存在。

## 建議下一步

做成腳本（例如 `synoci-log-extract`）：輸入 log 路徑、測項名稱（可多個），輸出每機型一列「結果、耗時、第一個 traceback 的檔案:行號與例外訊息」，另輸出整輪各機型失敗清單。是否動手、放在哪裡由使用者另行裁示。

```reverify
manual: 確認是否已有可用的 SynoCI log 依機型切測項結果的腳本
```

## 封存判定（2026-11-27，/auto-project-run review-2）

- dropped：目標已由 synocam 專案的 synoci_log_parse.py 交付（agent-workspace aae44fa9，見 synocam 的 done-solidify-synoci-log-parse-script-20261017），本專案不再另做。
