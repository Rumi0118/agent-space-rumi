# TODO — 程式碼運作邏輯要存進專案常駐文件，不能只放 todo item（2026-11-22 使用者指出）

建立：2026-11-22。狀態：處理中（game-fix 規則 13 已改；pokecard 常駐文件搬移待做）。

## 使用者原話（2026-11-22，verbatim）

> 有一些程式碼運作邏輯
> 要存在專案裡面
> agnet 常常習慣存在 todo item 裡面
> 解決完下變成封存
> 封存 agnet就不會再去看
> 下一次 agnet 就又忘記了
> 這個問題也要加一個 item 一併處理

（同日 01:33 使用者對 nikke 專案也說過同一件事，見 memory `feedback_domain_rules_go_to_agent_md_not_items`；這是第二次，所以要改流程本身。）

## 事實

- game-fix 規則 13 原寫「寫進：SOP、對應 item 的『裁示結果』、`STATE.md`」，把 item 列為存放處之一；步驟 10 的「寫回記錄」也只列 STATE／item／PROCESS_LOG。照這兩處做，運作邏輯就會落在 item。
- pokecard `agent/AGENT.md` §4「收工前」第一條是「完成一件事 → 新建 `done-<slug>.md`」，也把成果導向 item。
- 本輪實例（查證 2026-11-22）：下列邏輯目前只在 `items/`、`STATE.md`、`runtime/PROCESS_LOG.md`，`agent/AGENT.md` 與 `agent/PROJECT.md` 都沒有：
  - C-1 `MailRevealDismissNew`：卡片展示／獲得道具畫面怎麼收（來源 item：`todo-mail-receive-card-reveal-after-pack-open-stall-20261121.md`）。
  - C-2 `PersonalEnterLimitNew`：使用者裁示「改成『看到活動才算有活動』」，沒看到活動按鈕就視為無活動（來源 item：`todo-personalenterlimit-crd-gone-runpool.md`）。
- 這些 item 之後改 `done-` 或封存，agent 就讀不到，下次會再重新推導。

## 要做的事（只用既有文件，不新增機制）

1. game-fix：規則 13 改成「運作邏輯寫進常駐文件（`agent/AGENT.md` 硬性規則、`agent/PROJECT.md`／SOP、`STATE.md`），並說明 item 完成後會封存、封存後 agent 不會再看」；步驟 10 加一句指向規則 13。**已做（2026-11-22）**。
2. pokecard：把上面兩條邏輯寫進 `agent/PROJECT.md`（運作邏輯）並在 `agent/AGENT.md` 留一行指標。C-1 可先寫；C-2 等最後一輪實跑驗證完再寫，以免寫進未驗證的行為。
3. pokecard `agent/AGENT.md` §4 第一條補一句：運作邏輯另寫進 `PROJECT.md`，`done-` item 只留脈絡。
4. 做完在本 item 末尾追加「已併入（日期）：寫在哪幾個檔」，再改 `done-`。

## 不能說

- 其他專案（nikke／gf2／ankulua-gf／game-scheduler）的 item 是否也有同樣的情況，本輪沒查，不在本 item 範圍；使用者要查時另開。

## 待裁示

無（使用者已指定：加一個 item 一併處理）。

## 進度（2026-11-22）

- 步驟 2（C-1 部分）已做：`agent/PROJECT.md` 原本不存在（AGENT.md、README.md 都已指向它），已新建，寫入 `MailRevealDismissNew` 運作邏輯；`agent/AGENT.md` §1 第 4 點加一行指標。
- 步驟 3 已做：`agent/AGENT.md` §4 第一條補「運作邏輯另寫進 `PROJECT.md`，`done-` item 只留脈絡」。
- 步驟 2（C-2 部分）與步驟 4 未做：C-2 等最後一輪實跑驗證完才寫；步驟 4 等 C-2 寫完才做。
- 既有缺口（本輪不處理）：AGENT.md 引用 `PROJECT.md` 的「已知 bug pattern」「停止／重啟」「Contract 修復索引」三個章節，目前都沒有；收尾時問使用者。

## 已併入（2026-11-22）

- 步驟 1：game-fix 規則 13／步驟 10 已改（先前已做）。
- 步驟 2：C-1 `MailRevealDismissNew`、C-2 `PersonalEnterLimitNew` 的運作邏輯寫進 `agent/PROJECT.md` §1／§2；`agent/AGENT.md` 第 12 行指標已列兩節。
- 步驟 3：`agent/AGENT.md` §4 第一條已有「運作邏輯另寫進 `PROJECT.md`」。
- 本 item 改為 `done-`。
