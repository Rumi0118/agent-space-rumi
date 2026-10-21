# prl lint 加規則：要求純 ASCII 成品的 task.md 不得含非 ASCII 字元

## 現象
2026-10-21 用 project-run-local 做 inventory／archive 腳本時，task.md 內出現中文字（如「已完成」）會被本地／免費模型原樣抄進 `.py` 原始碼，使「純 ASCII」check 失敗；archive 因此 BLOCKED 3 輪、archive2 失敗 1 輪，各約 5-10 分鐘／輪。task.md 全改 ASCII（中文以 `\u` 轉義文字寫出）後第 2 輪即 PASS。

## 為什麼 agent 不能直接處理
這是固定機械動作（不需 LLM 判斷），應由 `prl.sh lint` 擋下；但 prl 屬 project-run-local 治理資產，改動要走 `/asset-set` + `/execute-division`，且需使用者裁示規則範圍（是否僅在 check.sh 含 ASCII 檢查時才擋）。

## 建議下一步
在 `prl.sh lint` 加一條：當 check.sh 內含對 `out/` 的 ASCII 檢查（如 `LC_ALL=C grep -q -P '[^\x00-\x7F]'`）時，task.md 含任何非 ASCII 位元組即 lint 失敗並指出行號；另在 SKILL 的 Rules for the caller 加一句「規格全 ASCII、regex 逐字給」。

```reverify
manual: needs ssh
```
