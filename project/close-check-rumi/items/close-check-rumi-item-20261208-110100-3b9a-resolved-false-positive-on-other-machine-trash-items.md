# reverify.py 對「他機本機暫存」類 item 在本機誤判 RESOLVED，兩筆保留未封存

來源：/close-check-rumi 收尾（機器 10202-DT-007，2026-12-08）。歸屬：本專案收尾待辦。

## 現象

本輪 `reverify.py` 對 `items/` 回報兩筆 `RESOLVED`：`close-check-rumi-item-20261201-160000-9b2e-local-trash-20261201-asr-delegate-output.md` 與 `close-check-rumi-item-20261208-100100-9c3b-local-trash-20261208-agent-workspace-dirty-tar.md`。兩筆都是機器 10401-DT-010 的 `C:\ClaudeCode\tmp\.trash\...` 殘留，reverify 的 `ls` 在本機（10202-DT-007）找不到該路徑，所以判現象不成立；實際上現象發生在另一台機器，本機無法驗證。

```reverify
manual: 檢查的是各機自己的 C:/ClaudeCode/tmp/.trash，需在 10401-DT-010 上執行才有意義
```

## 為什麼 agent 不能直接處理

收尾規則要求「無法確認視為仍成立、不得自行封存」；封存需要在原機器確認路徑已清掉，這台機器做不到，貿然封存會讓那台機器的殘留永遠沒人處理。

## 建議下一步

在 10401-DT-010 上跑 `/close-check-rumi`（reverify 在該機會判真）後，再封存這兩筆；日後這類檢查應改寫成 `manual:` 並註明機器名（對應 [[close-check-rumi-item-20261127-005955-ed61-local-trash-20261127-pending-cleanup]]）。
