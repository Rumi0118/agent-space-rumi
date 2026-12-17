# 圖片資料夾封存：未使用的樣板圖

**狀態**：待辦（open）
來源：使用者 12-11 口述：「現在圖片資料夾裡面也有很多圖片用不到沒在用了，也會需要封存」。

## 範圍
- `D:\Dropbox\ImageShare\Dropbox\Game\Ankulua\GirlsFrontline\image\`。
- 封存到 `\\192.168.14.14\OldData`，先複製、核對、再刪本機（game-fix 規則 8(b)）。

## 待查
1. 列出 image 內所有 png，對全專案 lua 做字串搜尋（含以變數組成的檔名，如 `MissionWhiteCheck0..`、`MissionStep`、`GunLevel...` 前綴型），找出沒有任何引用的圖。
2. 注意不要把「近期剛做、尚待接入」的圖當成沒用：例如 `MissionWhiteCheck07.png` 目前未被引用，但它正是白色任務新地圖的定位圖（見 todo-white-mission-never-progresses-0of4-1207.md），不可封存。
3. 觀察期中的 `XxxNew` 新圖（如 `InfoRoomPageCheck.png`）也要排除。
4. 先出清單，再封存；清單過大時分批。
