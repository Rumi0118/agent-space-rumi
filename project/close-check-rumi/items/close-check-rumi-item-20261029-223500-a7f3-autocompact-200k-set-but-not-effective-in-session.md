# autoCompactWindow 已寫入 settings.json 且 verify 為 OK，但本 session 實際仍用 1M 視窗、97% 才 auto-compact

## 現象

2026-10-29 `/framework-install` 後，使用者回報「autocompact 沒有設定成 200K」。實測：

- `~/.claude/settings.json` 第 356 行有 `"autoCompactWindow": 200000`，`deploy-item.ps1 -Op check -ItemId autocompact-window-200k` 回 `OK`（manifest 項目 `type: setting`，`settings_key: autoCompactWindow`、`settings_value: 200000`）。
- 同一個 session 用 `get_usage` 讀到的實際值是 `contextWindow: 1000000`、`autoCompactsAtPercent: 97`，不是 200K。
- 專案層 `C:\AI_cowork\.claude\settings.local.json` 沒有 `autoCompactWindow`，所以不是被專案層蓋掉。
- 這個 session 當天 21:54 才被 `/framework-install` 把 5 個 hook 項目由 `LEGACY_HOOK_FORMAT` 改寫成巢狀格式，`settings.json` 的修改時間也是 21:54，晚於 session 啟動。

因此 `autocompact-window-200k` 的 `OK` 只證明「檔案內容等於 manifest 值」，不證明設定在執行端生效。

有兩個互相獨立的可能原因，目前都沒有驗證（我當時只說了前兩個，漏了第三個）：

1. session 啟動時就已讀過 `settings.json`，新值要重開 session 才生效（`/framework-install` 步驟 3 也寫「改完需重開 session 才生效」）。
2. 這個宿主（Claude Desktop 的 Cowork 功能）的 `settingSources` 不含 `user`，`~/.claude/settings.json` 整份從未被讀取；本機 MEMORY `project-pretooluse-hook-dispatch-broken`（2026-08-25）用對照實驗確認過這一點，之後只靠把 hook 鏡射進專案層 `settings.local.json` 繞過。
3. 安裝前 `settings.json` 的 hook 仍是舊的扁平格式（`LEGACY_HOOK_FORMAT`），依 `/framework-install` 的說明，新版 Claude Code 會因此整份 settings.json 驗證失敗、`autoCompactWindow` 等設定都不生效；21:54 已改寫成巢狀格式，若是這個原因，下次啟動的 session 就會生效。

```reverify
manual: 在新開的 session 執行 get_usage，看 contextWindow 與 autoCompactsAtPercent 是否已是 200K 對應值；檔案內容檢查不能代表實際生效，所以沒有機械檢查。
```

## 為什麼 agent 不能直接處理

- 判定原因 1 或 3 需要「重開 session 後再量一次」，本 session 內做不到，收尾時使用者也已關閉視窗。
- 若是原因 2，修法有兩條：把 `autoCompactWindow` 鏡射到每個專案的 `settings.local.json`（會新增 per-project 設定，且要決定寫進哪些專案），或回報 Anthropic 讓宿主納入 `user` 層；兩者都是使用者的取捨，且宿主啟動設定本機看不到。
- 在還沒驗證前直接往 `C:\AI_cowork\.claude\settings.local.json` 加一份，會把「未驗證的繞法」變成永久設定，並讓日後無法分辨哪一層真的生效。

## 建議下一步

1. 先開一個新 session，執行 `get_usage`（或看 composer 的 context 顯示），確認 `contextWindow`／`autoCompactsAtPercent`。
2. 若已是 200K：原因是 1 或 3，本項結案；順帶讓 `/framework-verify` 的 `autocompact-window-200k` 說明「`OK` 只代表檔案值正確」。
3. 若仍是 1M：原因 2 成立。用 `[[project-pretooluse-hook-dispatch-broken]]` 同一套對照法（在專案層放同一個鍵再量一次）確認專案層有效後，再決定是否把 `autoCompactWindow` 加進 manifest 的另一種項目類型（寫入專案層），並更新 `autocompact-window-200k` 的驗證方式，讓 verify 能檢查「實際生效值」而不只是檔案值。
