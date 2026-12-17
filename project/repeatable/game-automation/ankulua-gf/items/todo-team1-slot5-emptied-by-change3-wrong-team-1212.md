# 第一隊第五位（獵豹M1）被換隊流程拿掉變空（2026-12-12 10:26～10:43）

使用者 2026-12-13：「查一下第一隊的第五位怎麼被拿掉變空了」

2026-12-13 使用者貼 10:40 換隊開始畫面（梯隊 1、第 5 格 Zas M21 圈起）：「這裡換錯隊了」。

2026-12-13 使用者指定正確行為：「這裡應該是把第九隊第五位換成zasm21不是第一隊第五位」。

## 事實（log＋截圖）
截圖在 `\\192.168.14.14\OldData\00 Old Game Log\Record\Detail\`，log 為 `0AutoLog\GirlsFrontline_Dec_12.txt`。

| 時間 | 事件 | 證據 |
|---|---|---|
| 10:24:08 | BackToTitle | log |
| 10:26:13 | 換隊開始，畫面是**梯隊 1**（目標是第 9 隊）：OBR／布倫／XM3／PP-19／**獵豹M1** | `GirlsFrontlineGFChange3Start_M9_1026.png` |
| 10:27:44 | 拿掉第 5 格後選入第 10 隊隊長（Zas M21）成功 | log `ChangeInSpe: GunChangeTeam10Leader.png` |
| 10:39:03 | BackToTitle | log |
| 10:40:58 | 換隊開始，畫面又是**梯隊 1**，第 5 格已是 Zas M21 | `GirlsFrontlineGFChange3Start_M9_1040.png` |
| 10:42:48 | 拿掉第 5 格後找不到隊長卡；選取列只剩 OBR／布倫／XM3／PP-19＋空格 | `...GunChangeTeam10Leader.png_fail_1042.png` |

10:42 之後腳本仍按 `ChangeTeamCheck.png`（`GirlsFrontlineChangeTeam.lua:256`），第一隊以 4 人確定。確定後的梯隊畫面沒有截圖，此步由選取畫面＋程式碼推得。

## 成因（`GirlsFrontlineChangeTeam.lua` `GFChange3`）
1. :246-249 只有畫面出現空格（`ChooseGunIn.png`）才切到目標隊；目標隊切換 :245 是註解掉的。畫面停在別隊且該隊滿員時，直接對該隊第 5 格動手。
2. :252-255 沒選到人也照樣按確定。
3. :260-263 事後只檢查第 9 隊有沒有空格，第一隊變空不會觸發 `GFChange3Fail`，所以 log 沒有任何警告。

## 未查證
- 為何 BackToTitle 之後編成畫面停在梯隊 1（`GFChangeQuick` :226-231 本應由地圖開第 9 隊）。只觀察到這兩次。
- 第一隊目前是否仍是空的、獵豹M1 是否已放回（以使用者回報為準）。

## 更正
調查中曾懷疑是 Reset 依 X 順序抓 Zas（`GFChangeInZasM21`）抽走第一隊的人。10:24～10:49 的 log 沒有 Reset，此假設不成立。

## 修法建議（走 `/game-fix`）
另建 `GFChange3New`：拿人之前一律先切到目標隊（`GFChangeChooseTeam(MTeamChange)`），沒選到人時不按確定、重試。

## 遊戲內處理
把獵豹M1 放回第一隊第 5 格。
2026-12-13 使用者：「我手動把第一對第五位換回去了」→ 已完成。程式仍未修。

## 修理進度（2026-12-13）
使用者 2026-12-13：「先想辦法解決換錯隊的問題」。

- known-good 快照：`D:\GameKnownGood\GF\2026-12-13_1206`。
- 正式 Lua 尚未修改。
- `GFChange3New` 草稿（在暫存區，可能被清掉，清掉就照下列設計重寫）：切到目標隊並確認頁籤已選中 → 開第 5 格選人 → 選到人才按確定；沒選到就退出、不按確定、重試（state flow，`RunFlow`）。
- 「頁籤已選中」要用彩色比對（`Pattern:color()`），灰階分不出來；第 7～10 隊樣板尚未裁。
- 待做：①等該輪 `ExitGame end` 後跑探針 `TestRun.lua`（取樣板圖，並確認選人畫面按返回、不按確定時第 9 隊第 5 格是否保留）②單跑 `GFChange3New` ③live 成功後接進 `GFChangeQuick`。

## 2026-12-14 log-review gf
- 換錯隊的程式尚未改。12-13 00:14、08:36 有 `GFChange3Fail`＋`Change Team Reset`；12-14 到 22:47 為 0 次。
- 12-14 17:41 `GirlsFrontlineTeam9` 截圖：第 5 位是 Zas M21（正常）。第一隊沒有當天截圖，未核對。

## 2026-12-17 log-review gf
- 12-16 01:56:57 `GFChange3Fail_0156` 與 01:57:03 `Change Team Reset` 各 1 次；12-15、12-17 為 0。程式未改。換隊失敗後第一隊第五位是否被清空，未核對。
