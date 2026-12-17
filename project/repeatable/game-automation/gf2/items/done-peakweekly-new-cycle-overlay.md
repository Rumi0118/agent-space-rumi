
## 修法實作（2026-11-09，依裁示「遇到遮罩就點掉」；未 live 驗證）
- 新樣板 `GF2.sikuli/gf2-pvp-newcycle-continue.png`（裁自 `063937_1753840933456.p.png`，「點擊螢幕任意位置繼續」文字，240x42）。
- `MissionPVPEnter()` 在 `GetRewardClick()` 後加：`exists(該圖,3)` 則 log `[MissionPVP] NewCycleOverlay clicked` 並點掉。
- 不能說：已修復。遮罩只在週期重置後首次進 PVP 出現，需等下個週期的 live 實跑才能確認（log 出現 NewCycleOverlay clicked 且後續 1753840933456 找到）。

## 裁示結果（2026-11-11（/game-fix --all 階段 B））
使用者選「全部改成 done，並把舊證據封存到 OldData (Recommended)」：本 item 改名 done-、舊證據依規則 9 封存；再現則重新開案。
