# F16 殘留 — recover-後-idx==-1 少見路徑的被動驗證

**狀態**：待辦（open，被動等待——不需要主動排時間查）
**發現日期**：2026-09-12

## 內容

[[done-common-py-detect-stage-run-flow-f16]] 的 `run_flow()` restart-from-0 新分支，目前只到程式碼推理層級確認對 `FrontlineBaseRecycleRoomUpdateEnter()` 安全，**尚未有 Nikke 真實觸發這條少見路徑（recover 後三張圖仍全部偵測不到）的 log/截圖驗證過**。

## 待辦

下次 `FrontlineBaseRecycleRoomUpdateEnter` 真的走到這條少見路徑時，查一次 log/截圖確認實際行為符合推導，不要只憑程式碼推理就當作已驗證修復。不影響現行運作，被動等待即可。

## 2026-12-04 /game-fix 收尾
- 結案：本檔要看的舊 FrontlineBaseRecycleRoomUpdateEnter 已隨晉升收尾移除（現行同名函式為原 New 版，各步有 check）。
