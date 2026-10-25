# `local-ai-delegate-setup` 為 SETUP_STALE，`/framework-install` 回 REFUSED: UNREACHABLE

## 現象
- 2026-10-25 `/framework-verify` 回報 41 項中 1 項漂移：`local-ai-delegate-setup:SETUP_STALE`。
- `/framework-install` 執行該 SKILL 自帶設定腳本，結果 `REFUSED: UNREACHABLE`；其中 smoke task 失敗：`executor exit code 1 (see run.3.log)`，模型 `opencode/cat-jam-free`。
- 其餘 40 項皆 OK；SETUP_STALE 代表 SKILL 升版後驗證紀錄過期，尚未重新驗證通過。

```reverify
manual: needs deploy-item.ps1 -Op check against the local deployment (local path not portable)
```

## 為什麼 agent 不能直接處理
- 失敗原因在執行端（免費模型 `opencode/cat-jam-free` 可能下架或限流、或遠端 executor 不可達），修法可能要換模型或改 executor 設定，屬部署設定的取捨；agent 沒有可靠方式判斷是暫時性還是需要換模型。

## 建議下一步
- 讀 smoke 的 `run.3.log` 看實際錯誤；若是模型不可用，改設定中的免費模型後執行 `/framework-install`；若是連線問題，網路恢復後重跑一次即可。
- 通過後 `/framework-verify` 應回 41/41 OK。
