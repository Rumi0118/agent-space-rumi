# GF2 單輪執行效率——減少多餘的 BackTitle/重複導航

**狀態**：待辦（open，討論階段，使用者明確要求先不要動手，走 `/project-run` 但先給他看討論結果評斷）
**發現日期**：2026-09-27

## 使用者原話

> 和pokecard討論一下修復方式
> 看現在有甚什麼可以增加運作效率
> 讓一輪跑完需要的時間變短的
> 用規定好的方式處理
> 先不要急著做
> 先給我討論結果讓我評斷
> 記得剛剛他和nikke又重複踩雷的問題不要再犯
> 你也要記錄

## 背景：根目錄 TODO.md 既有的 3 條候選，逐一核對現況

| TODO 項目 | 現況核對結果 |
|---|---|
| GF2: Guild() 第二段 BackTitle 優化 | **已於 2026-08-24 commit `df35731` 修復**，TODO.md 沒勾掉，已補勾（見 workflow-backup commit `2822420`） |
| Nikke: MoneyBuyStep 連續 3 次 BackTitle 優化 | **已於同一個 commit `df35731` 修復**，順手一併補勾 |
| GF2: MissionPVPEnter() 加頁面狀態確認 | **仍然有效**，且找到比原始描述更明確的案例（見下方） |
| （新發現，原 TODO 沒提到）GF2: LivingRoom() 兩處無條件 BackTitle | **仍然有效**，見下方 |

## 候選 1：`LivingRoom()` 兩處無條件 `BackTitle()`

`GF2.py:230`（收派遣次數獎勵前）、`GF2.py:239`（收休息室好感度前）各有一次無條件 `BackTitle()`，緊接著又 `EnterRewardPage()` 重新導航。跟已經修好的 `Guild()` 案例（`df35731`）是同一種模式——`Guild()` 修法是「收獎勵後先 `exists()` 確認還在不在公會頁，是的話跳過 `BackTitle()`」。

## 候選 2：`MissionPVP()` 結尾背靠背呼叫兩次 `MissionPVPEnter()`

`GF2.py:594` 與 `598`：
```python
    MissionPVPEnter()
    if (common.pic_click(Pattern("1753949450759.png").similar(0.90), sec=10, method="exist", delay=3)):    
        GetRewardClick()
        common.savelog(1,'Mission',"PVP get reward")
    MissionPVPEnter()
    common.pic_click("1764694874713.png", sec=10, method="wait", delay=3)
```
兩次 `MissionPVPEnter()`（`GF2.py:514`，本身就是 `BackTitle()`+3 段導航+`GetRewardClick()`）中間只夾一個 `if` 分支的 `GetRewardClick()`，看起來是很明確的重複導航。這比原始 TODO 描述的「迴圈內 4 次呼叫」案例更直接——這裡是同一個函式結尾**連續兩次**呼叫，中間沒有畫面切換的必然理由。

## PokeCard 的意見（跨 session 訊息，2026-09-27）

**不是「直接刪掉某次呼叫」，是用真實畫面 check 讓 `detect_stage()`/`run_flow()` 的 resume-skip 機制自然跳過**——這樣即使之後某個中間步驟意外改變畫面狀態，程式還是會重新走一次完整導航，不會因為「假設安全」被之後的 regression 打臉（這正是 09-19 我自己在 Market FLOW 重構踩過的坑——`check` 設計錯了會比原本的無條件呼叫更危險）。

**針對候選 2 提出具體要先查證的問題**：中間那個 `GetRewardClick()` 會不會自己彈出廣告/彈窗（就是第二次 `MissionPVPEnter()` 裡的 `BackTitle()` 本來要清的那種東西）？

**已讀 `GetRewardClick()` 原始碼初步核對**（`GF2.py:105-109`）：
```python
def GetRewardClick():
    common.pic_click("1753837175128.png", sec=14, method="exist", delay=3)
    common.pic_click("1753840890885.png", sec=0, method="exist", delay=3)
    common.pic_click("1754361946024.png", sec=0, method="exist", delay=3)
    common.pic_click("1765280699141.png", sec=0, method="exist", delay=3)
```
四個呼叫全是 `method="exist"`（找到才點、找不到就跳過，不會主動彈出新東西），從程式碼結構上看像是「收拾/關閉已知彈窗」的用途，不像是會意外觸發新彈窗的函式。**但這只是讀程式碼的推論，不是畫面證據**——依 `agent/AGENT.md` 規則4/7，不能只憑這個就斷定「second 呼叫絕對安全可以直接砍」，需要 check-based 的保守設計而非直接刪除。

## 待使用者決定（2026-09-28 部分已裁示，見下方修復記錄）

1. ~~兩個候選要不要排進 `/project-run`~~ → **`LivingRoom()` 已裁示執行**（分兩級，見下方修復記錄）；`MissionPVP()` 候選（需要畫面驗證 `GetRewardClick()` 是否彈出殘留UI）**使用者裁示擱置**，先不動手，等有機會實際看到畫面再處理
2. `LivingRoom()` 修法方向：**未用 FLOW/STATE 重構**，維持既有 `if not exists(...): BackTitle()...` 輕量模式（比照 `Guild()`），風險/工作量較低，且該函式其餘部分本來就不是 FLOW 設計，不需要為這兩處局部優化整個重構
3. page-marker 圖片驗證：已用 `Read` 工具開圖確認 `LivingRoom()` 兩處候選用到的所有圖片內容（見下方修復記錄），不是憑檔名猜

## 2026-09-28：`LivingRoom()` 兩處修復記錄（`/project-run` + Contract 流程，QA 兩輪核准，使用者授權核准後直接執行）

完整 Contract：`plans/gf2-livingroom-redundant-backtitle-removal/gf2-livingroom-redundant-backtitle-removal.md`（O1 audit + O2 fix + O3 待真實驗證）。使用者裁示：F6（`RebootRemoteByChrome` sec=0／帳號登出）與 `MissionPVP()` 候選需要畫面驗證，先擱置；`LivingRoom()` 這兩處「不需要看畫面就能確定安全」，QA 核准後**直接執行，不需要再停下來等使用者確認**（跟本檔案先前討論階段的授權層級不同）。

**Tier 1（`GF2.py:239`，已刪除）**：`GF2.py:236-239` 原本背靠背呼叫兩次 `BackTitle()`，中間只隔一行 `savelog`（不碰畫面）。`BackTitle()` 自身的函式契約（`GF2.py:141-169`）保證執行完必定回到標題畫面，且其 15 分鐘逾時的 `WhileForceBreak_Reboot` 分支不會繞過這個確認直接返回（QA 第一輪親自查證）——第二次呼叫的前置條件邏輯必然為真，不是機率性的「大概率安全」。已刪除第二次呼叫。

**Tier 2（`GF2.py:230`，已改條件呼叫）**：`GF2.py:219-232` 三次 `EnterRewardPage()` 呼叫都用同一張錨點圖 `1764308797771.png`（「調度室」圖示）不同 `targetOffset`。第 1→2 次（220→224 行）中間完全沒有 `BackTitle()` 且已經是正式運作中的版本；第 3 次（230 行）改成 `if not exists(Pattern("1764308797771.png"), 0): BackTitle()`。QA 第一輪指出這個類比比 `Guild()` precedent 弱（`Guild()` 的 check image 跟後續點擊目標是同一張圖，這裡是同一圖不同 offset），且 224→230 行之間多了兩個步驟（226/227 行：`1764433355552.png`=物品圖示、`1764433372881.png`=「確認」按鈕，是「收過剩點數」觸發的物品彈窗關閉流程，220→222 沒有這段）——已在 Contract 如實記錄這個推論落差。關鍵緩解因子：`EnterRewardPage()` 內部的 `EnterPage()`（`GF2.py:171-182`）有獨立的自癒機制，偵測不到自己的 `checkIcon`（`1754359550951.png`「日活躍度報酬」，跟 guard 用的圖不同）會自動補 `BackTitle()`——guard 就算誤判，最壞只是多一次幾秒等級的重試，不是靜默錯誤。

**執行**：P1 確認 GF2 未執行；`game-automation` repo 工作區有既有的 `SpecialEndDate1` 等 WIP（非本 session、尚未 commit），依方法論6「HEAD快照隔離」手法只 commit 這兩處修改，commit 前重新 `git status` 復查（TOCTOU 防護）。commit `db5c140`，已 push origin+nas，三方 HEAD 一致。工作區實際檔案已同步套用修復。

**狀態**：O1（audit）GREEN、O2（fix）GREEN，**O3（下次真實排程驗證）維持 RED**——尤其要核對 `EnterRewardPage()`（232行前）有沒有觸發 `EnterPage()` 自己的重試訊號，藉此判斷 Tier 2 guard 的實際準確率，不是只看有沒有出錯。

## 裁示結果（2026-11-11（/game-fix --all 階段 B））
使用者選「先對照現況再跟我回報」：唯讀對照 MissionPVP 現行程式與近期 log，回報後再裁示，不改程式。

## 階段 C 現況對照（2026-11-12，/game-fix --all；唯讀，未改程式）
- `GF2.py:911` 與 `:915` 仍是背靠背兩次 `MissionPVPEnter()`，中間只有 `if` 分支（領取獎勵）。與 09-27 描述一致，未被改動。
- 11-11 正式 log：PVP 流程各輪都完整走完（06:49、15:05、19:19 `MissionPVP_Already complete`），沒有因為這段導航失敗的紀錄；耗時影響未量測。
- 同日 log 06:33:03 出現 `PVP_PickSlot pick slot x=570`（第二位被選中）→ 06:34:25 `FinishMission Mission complete`，**第二位路徑已在正式排程觀察到成功**（見 todo-missionpvp-ocs-scan-second-slot-1105）。
- 狀態：等使用者裁示是否做 check-based 的略過；本輪不動。

## 裁示結果（2026-11-16）
- 使用者選「做新函式：已經在畫面上就跳過（建議）」：另寫新版，看到已在實兵演練畫面就不再重進；舊版保留；接進主流程前再問使用者。`待裁示` 已裁示。

## 實作記錄（2026-11-16）
- 新增 `MissionPVPTailNew()`（未接入主流程）：與 `MissionPVP()` 檔尾相同，差別只在第二次 `MissionPVPEnter()` 前先 `exists("1764694874713.png",3)`，看到賽程獎勵頁籤就跳過重進並記 log `already on schedule tab screen, skip enter`。**未 live 跑**（鎖被佔用）；接入主流程前要使用者許可，且需單跑看跳過分支與不跳過分支都走得通。

## 2026-11-17 單跑驗證 MissionPVPTailNew（game-fix --all）
- 事實：`BackTitle()`＋`MissionPVPTailNew()` 單跑（#TMP try 內，持鎖，ExitAPP 後鎖釋放、java 0）。log 02:49:49 `MissionPVP_Already complete`、02:50:01 `MissionPVPTailNew_already on schedule tab screen, skip enter`、02:50:16 `ExitAPP_Start`，無 Failed／Exception。
- 未驗到：領獎正向路徑（當天已領，無獎可領）。
- 接入（2026-11-17 裁示後不需許可）：`MissionPVP()` 檔尾舊尾段前插 `if MISSION_PVP_NEW_TAIL: MissionPVPTailNew(); return`，旗標預設 True；舊尾段原封不動。已登記 STATE 晉升追蹤。#TMP 已拔，Jython 編譯 OK。
- 不能說：尚不能說「已修好」；要等排程輪實際走到領獎或跳過分支且連續成功。


## 2026-11-21 /game-fix --all 本輪記錄（只讀 log，未改程式；來源：NAS GF2_2026-11-20、本機 GF2_2026-11-21）
- 事實：與長期加速 item 第 1 輪目標重疊（`MarketListBuy` 每個分頁都重進市場，約 6 分／輪）；將以另建 `MarketListBuyNew` 承接，結果記在 longterm item。

> 2026-11-24 使用者裁示每專案效率 item 統整成一個：本檔併入主 item `todo-longterm-speedup-total-runtime.md`，時間記錄與結案成效記在主 item；本檔內容保留作證據。


## 2026-12-05 /game-fix：MissionPVPTail 晉升
- 11-20～12-05 每日排程走到「already on schedule tab screen, skip enter」，三張尾段樣板無 Failed；11-23、24、26、27 領到賽程獎勵（正向路徑已驗）。
- 舊尾段與旗標移除，`MissionPVPTailNew` 正名 `MissionPVPTail`；語法檢查通過。

2026-12-05 結案：背靠背 MissionPVPEnter 候選已由 MissionPVPTail 實作並晉升；效率追蹤併在 todo-longterm-speedup-total-runtime.md。
