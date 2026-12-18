# `pokecard-selfpvp-room-exit-missing` Contract：私人對戰賽房間卡點修復

**狀態**：已完成（O1+O2 GREEN，O3明確不在本次範圍）
**記錄日期**：2026-09-11（續）

## 內容

處理上一節記錄的「私人對戰賽」私人房間卡點。O1五項稽核：確認`handle_enter()`win_target達成分支零離開私人房間步驟；核對`BattleReturn()`兩個marker圖在停留私人房間畫面時都會持續成立，導致誤判「已返回」；核對`BackTitle()`7個既有彈窗樣板圖沒有一個對應乾淨房間全螢幕畫面；用grid-overlay在卡點截圖上精確定位返回箭頭邊界；獨立推導確認`detect_stage()`/`run_flow()`不會在這個畫面卡迴圈。

O2實作：裁出返回箭頭樣板圖`1789122209416.png`，在`handle_enter()`win_target達成分支加上針對`self_pvp`目標的返回箭頭點擊（commit`4deb2a2`）。用「HEAD快照+scratchpad編輯+hash-object直接建commit」隔離既有`self_pvp_win`/`pool_target`等WIP。

獨立審核：解決了O1指認的具體機制、無WIP污染、無新增阻擋風險，額外發現一項低風險觀察（新裁圖示非房間專屬，但目前狀態機結構保證不會被誤觸發）。

O3依Contract明確定義不是這次工作，維持RED，等下次self_pvp打完最後一場自然觸發時驗證。
