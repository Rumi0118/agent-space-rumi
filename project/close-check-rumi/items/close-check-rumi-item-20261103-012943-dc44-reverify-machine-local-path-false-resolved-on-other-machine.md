# reverify.py 在別台機器重驗「機器專屬路徑」的 item，誤判 RESOLVED（5a4b 案例）

## 現象

2026-11-03 在 10202-DT-005 執行 `/close-check-rumi` 步驟 6 的重驗：

- [[close-check-rumi-item-20261103-002001-5a4b-archive-move-archivesharerooot-empty-rc20261030-in-trash]] 的 reverify block 是 `test -d C:/ClaudeCode/tmp/.trash/20261103/rc20261030`、`still-true-if: exit0`。
- 該 item 記錄的是另一台機器（scratch 原路徑 `C:\AI_cowork\tmp\rc20261030`）的本機 `.trash` 目錄；10202-DT-005 上本來就沒有這個目錄，所以 `test -d` 回 exit 1，reverify.py 判為 `RESOLVED`。
- 現象在原機器上是否仍成立，從這台無法得知；本輪已人工判定為誤判，5a4b 保留不封存。
- reverify block 格式目前沒有「只在指定機器重驗」的欄位，任何檢查本機路徑的 item 在其他機器上都會出現同樣誤判。

```reverify
manual: 確認 close-check-rumi-scan 的 reverify.py 是否已支援機器限定欄位（例如 `machine: <COMPUTERNAME>`，非該機器時回 MANUAL/SKIP），且 5a4b 的 block 已補上該欄位；兩者皆完成即現象不成立
```

## 為什麼 agent 不能直接處理

- 要改 reverify block 的格式規格與 `reverify.py`、`check_block.py` 的行為，屬 close-check-rumi-scan SKILL 的設計變更（欄位名稱、非本機時回 MANUAL 還是 SKIP、既有 item 是否回填），收尾流程中不宜擅自改共用工具。
- 5a4b 現象的真偽只能在原機器上確認。

## 建議下一步

1. 在 close-check-rumi-scan 的 block 格式加入機器限定欄位，`reverify.py` 遇到非指定機器時回 `MANUAL`（不得回 `RESOLVED`）；`check_block.py` 對檢查本機絕對路徑（`C:/`、`~/`）的 block 要求帶此欄位。
2. 回填 5a4b 及其他檢查本機路徑的 item。
3. 在原機器上重驗 5a4b。
