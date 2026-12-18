# TODO — 遠端桌面連線中被叫回前面時，OpenRemote 仍找裝置清單，約 2 分後 `OpenRemote wait fail`（2026-12-05）

## 現況（純事實，log）

- 2026-12-05 17:10:08 `OpenRemote ClickRemote`：點工作列圖示後遠端畫面回來（`17:12:31 BTbackpre` 截圖可見）。
- 17:12:10 `OpenRemote wait fail`；17:12:56 `OpenRemote already open`，17:13 起流程恢復。
- 另一次同字樣：2026-11-27（成因未查）。

## 程式位置

- `libs\utility.sikuli\utility.py` `OpenRemote()`：開頭只在標題列按鈕當下找得到時回 `already open`；否則點工作列圖示後等裝置清單入口 `Enter_chrome_BX303-1.png`（10 次，中間按重新整理）。session 本來就連著時清單入口不會出現。
- `utility.py` 是 NIKKE／GF2／PokeCard 共用，要改需另取得裁示。

## 狀態

- 未改。被蓋住的情況由 [todo-selfpvp-crd-window-covered-by-other-window-20261205.md](todo-selfpvp-crd-window-covered-by-other-window-20261205.md) 的 `CrdFrontNew` 在更前面處理。

## 2026-12-06 處置：不改共用的 `utility.py`

- 12-05 17:10 的走法：標題列圖示當下找不到（視窗被蓋住）→ `OpenRemote ClickRemote` 點工作列圖示，連線視窗回到前面 → 之後仍等裝置清單 → 17:12:10 失敗 → 17:12:56 `OpenRemote already open`。
- `PokeCard.py` 的 `CrdFrontNew`（12-06 接入，`Game_run` 每圈開頭）會先把被蓋住的連線視窗叫回前面，這一型走到 `OpenRemote` 時標題列已找得到。
- 剩下的情況：在一圈中途才被蓋住，仍可能多花約 2 分鐘後自行恢復。
- 觀察：`CrdFrontNew` 接入後 log 再出現 `OpenRemote wait fail` 就回到本 item。
