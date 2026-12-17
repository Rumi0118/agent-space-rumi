# 修完的運作細節只存 item、item 封存後遺落（2026-11-27）

**狀態**：處理中（五個專案骨架已建、simply-check yes；只差確認事件）
**來源**：使用者 2026-11-27（原話見 `skills/game-fix/history/requirements-raw.md` 同日節）。

## 事實
- 起因：MissionSpe MISSION 段 11-27 改版時，樣板只認蛋形圖示，點到 Event 09；使用者要的是第 11 關。SOP 早有「樣板要鎖定關卡編號」一句，但「要打哪一關、為什麼、怎麼驗證」只散在 item，改版時沒被查到，同類錯誤重犯。
- 既有規則 13 只涵蓋「規則、判斷邏輯、使用者裁示」；「運作細節」（流程鏈、樣板鎖定對象、驗證判準、環境注意）沒有明確落點。

## 已做
- game-fix `SKILL.md` 新增規則 17：每次收尾前把運作細節寫進專案 `runtime/OPERATION-DETAILS.md`，並確認 `agent/AGENT.md` 有指到；item 只留事件過程。
- nikke 專案：建立 `runtime/OPERATION-DETAILS.md`（MissionSpe 流程鏈／樣板／驗證／日期／單跑環境），`agent/AGENT.md` 3c 指向 SOP 與該檔。

- 2026-11-27 使用者選「現在建骨架」：gf2、pokecard、ankulua-gf、game-scheduler 各建 `runtime/OPERATION-DETAILS.md`，內容取自各專案既有 item／RESUME／LOG，每條標出處，不寫無證據的成因。
- 規則 17 文字精簡到只留使用者原話意思；`/simply-check` 跑 6 次，前 5 次 no（無出處的限制：晉升替代條件、刪完再確認、樣板必須含數字、改字的原話等，均已刪除或改回逐字），第 6 次 `simply-1 | yes | deviation: 無`。
- nikke 3c 與 `limited-event-recapture-SOP.md` 該節改成只留使用者原話與 11-27 事實。

## 待做（本 item 未完）
- 確認事件：下一次任何專案 `/game-fix` 收尾時，OPERATION-DETAILS.md 有更新。
- 2026-11-27 後續：simply-check 指出規則 17 寫死檔名 `runtime/OPERATION-DETAILS.md` 無使用者原話，已改成「專案常駐文件（規則 13）」（SKILL.md、SPEC 第 17 列）；重跑 `simply-1 | yes | deviation: 無`。各專案的 OPERATION-DETAILS.md 檔本身保留。

## 2026-12-01 確認事件（nikke）
- 12-01 nikke 跑 `/game-fix --all`：`nikke/runtime/OPERATION-DETAILS.md`（14:41 更新）新增 12-01 的 BIOS 重置彈窗、PersonalChallengeNew／FlowNew、MoneyBuyFlowNew、GetDailyMissionNew 等節，各節含原因、做法、驗證與觀察期；nikke `agent/AGENT.md` 3c 指到該檔。這是 nikke 的第一次確認，其他專案（gf2、pokecard、ankulua-gf、game-scheduler）仍待各自下次 `/game-fix`。
- 註：本 item 內的「規則 17」已於 2026-12-01 併入規則 13（使用者裁示）。

## 2026-12-03 觀察檢查（/game-fix --all game-scheduler）
- 通過：運作細節寫進 agent/AGENT.md「遠端開機紀錄」，runtime/OPERATION-DETAILS.md 有指到。

## 2026-12-05 觀察檢查（`/game-fix --all pokecard`，觀察清單第 1 項）
- 通過：本輪運作細節寫進 pokecard `runtime/OPERATION-DETAILS.md` §7（遠端未連上的判定）、§8（單跑無聲中止先查桌機電源事件），`agent/AGENT.md` 段落清單有指到。

## 2026-12-08 ankulua-gf 觀察（/game-fix --all gf，清單第 1 項）
- 通過：運作細節寫進 ankulua-gf `runtime/OPERATION-DETAILS.md`；`agent/AGENT.md` 原本沒有指到該檔，本輪收尾補上讀取順序第 2 項。缺口：靠收尾自己查才發現。

## 2026-12-11 確認事件（`/game-fix --all game-fix`）
- 本輪做法細節寫進常駐文件：SPEC-game-fix.md 規則 11 列（observation-check 掃描）、skills/game-fix/history/requirements-raw.md「2026-12-11」節，不只放 item。

## 2026-12-11 結案（第 4 次 `/game-fix --all game-fix`）
五個專案骨架已建，確認事件已出現：12-01 nikke/runtime/OPERATION-DETAILS.md 14:41 新增修復細節節（見本 item 事實段），12-03/12-05/12-08 各專案觀察檢查段亦記錄；規則 13 已寫入 SKILL。
