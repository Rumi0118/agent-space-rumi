# O1c Evidence — no-touch-baseline.md

執行日期：2026-09-22

## (a) 不可觸碰基準 — 21 個檔案的 `git hash-object` blob hash

`checked_files = 21`（判定基準，唯一合法比對依據；`git log -1` 僅供輔助追溯，不用於比對）

| # | 檔案 | git hash-object |
|---|---|---|
| 1 | `project/repeatable/game-automation/game-scheduler/agent/AGENT.md` | `774cd731b37bcfa29d89edbb4cee599a151a6823` |
| 2 | `project/repeatable/game-automation/game-scheduler/runtime/PROCESS_LOG.md` | `99313214c8d4a774331429d795cf3a3b266eb21b` |
| 3 | `project/repeatable/game-automation/gf2/agent/PROJECT.md` | `fcd4813426b056cdd12a33686f1e9680f520e598` |
| 4 | `project/repeatable/game-automation/gf2/runtime/PROCESS_LOG.md` | `853e53f09a06d09fcca3c7e075793fac13f9194a` |
| 5 | `project/repeatable/game-automation/gf2/items/todo-sec0-exist-audit-pointer.md` | `8d4be016c8d549e92cfda62be89282f15a7dbe2d` |
| 6 | `project/repeatable/game-automation/gf2/runtime/sec0-exist-audit.md` | `6609fd1a097704678fb23f4cfff807e61c47f0e8` |
| 7 | `project/repeatable/game-automation/nikke/agent/AGENT.md` | `60da011624b6f2b6916ad4bab39cdff327311415` |
| 8 | `project/repeatable/game-automation/nikke/agent/PROJECT.md` | `60370069ad38eb50f2a849cdb08fbc1ce9ca90bf` |
| 9 | `project/repeatable/game-automation/nikke/archive/2026-09-17-old-storage-style/RESUME.md` | `1e46eb7740888b0a3aa44acc64e27b9aac8d26da` |
| 10 | `project/repeatable/game-automation/nikke/items/todo-buy-series-f12.md` | `da26908f37b0b78625e07d16eee7466678f38c57` |
| 11 | `project/repeatable/game-automation/nikke/runtime/PROCESS_LOG.md` | `66eabebb347561d18bfd4c252d4c75fa4b95e4a5` |
| 12 | `project/repeatable/game-automation/nikke/items/todo-missionspe-enddate-f6.md` | `461d49dc8737f7cf09990fc3ef8b59675c24d22d` |
| 13 | `project/repeatable/game-automation/pokecard/agent/PROJECT.md` | `2be9a09aee7024ae9b5ebfd296af0845a7b4c4ff` |
| 14 | `project/repeatable/game-automation/pokecard/runtime/PROCESS_LOG.md` | `806a78c779fcd78dc745c39d1ddc2afc18163eeb` |
| 15 | `project/repeatable/game-automation/pokecard/items/done-sec0-trap-found-missed-sop-lesson.md` | `c4b7888b4258da8bc160dc719d05243e1bb793ca` |
| 16 | `project/repeatable/game-automation/pokecard/items/done-sec0-trap-sop-and-cross-notify.md` | `2556674d49f2bf364d8d15cf40060b6e5a9ad365` |
| 17 | `project/repeatable/game-automation/pokecard/items/todo-backtitle-forced-ad-not-recognized.md` | `2297b74b1ce069d3b356ca220e9a76bf4732fd09` |
| 18 | `project/repeatable/game-automation/pokecard/items/todo-capturepic-race-condition-enoent.md` | `b5fd3dc73acebd52090a7ed45c54898759686ef5` |
| 19 | `project/repeatable/game-automation/pokecard/items/todo-selfpvp-win-holo-reveal-not-recognized.md` | `e428f6a1e1ea42bf5a9e4847bb5be59b7b5296df` |
| 20 | `TAXONOMY.md` | `7ef84e5f82c1a83fe2c95878b8385965b8764b4a` |
| 21 | `CONTRACT.md` | `fdbb4ba0364585d61c09ca89f0139a30e9f1ac70` |

---

## (b) 待搬遷內容引用窮舉 — 兩階段掃描

### 第一階段：機械掃描（候選池）

方法：(1) 以 `baseline-inventory.md` 每個「待搬遷」區塊的獨特識別詞彙（57 個關鍵詞，逐一對應到 O1(a)(c)(d) 全部 43 個待搬遷區塊，見下方對應表）grep 19 個跨專案檔案；(2) 併用 locator pattern（`§[A-Za-z0-9]+(-[0-9]+)?`／`第[0-9一二三四五六七八九十]+[行條項段點步]`／`開頭第`／`最前面`／`SOP §`）補掃，避免遺漏語法本身沒被關鍵詞覆蓋、但用 §/行號/散文位置語直接引用的情況。

**關鍵詞→待搬遷區塊對應表**（節錄自 43 個區塊，逐一至少 1 個關鍵詞，完整清單見執行時 `/tmp/keywords.txt` 57 項）：run-validate 13 個 (a) 區塊、template-recapture 21 個 (a)+1 個 (c)+2 個 (d) 區塊、nikke-limited-event 5 個 (a)+1 個 (c) 區塊，逐一對應（略，見上方 baseline-inventory.md 各區塊清單，每項均已指派關鍵詞）。

第一階段機械命中總數：**76 筆關鍵詞命中 + 補充 locator pattern 掃描後，19 個檔案裡對 3 個來源 SKILL 名稱的全部提及共 40 筆**（含關鍵詞命中與純 skill 名稱提及的聯集，逐一在下表分類）。

### 第二階段：人工核對（全部 40 筆 skill 名稱提及逐一分類）

`checked_findings_scope = 19`（19 個檔案全部掃描完畢）

| # | 位置 | 引用文字 | 位置性宣稱？ | 分類理由 |
|---|---|---|---|---|
| 1 | `game-scheduler/agent/AGENT.md:73` | Skill 清單表格列（run-validate） | 否 | 純 skill 名稱/用途表格列，無位置宣稱 |
| 2 | `game-scheduler/agent/AGENT.md:74` | Skill 清單表格列（template-recapture） | 否 | 同上 |
| 3 | `game-scheduler/runtime/PROCESS_LOG.md:156` | 「樣式與...`game-sikulix-run-validate`的範本一致」 | 否 | 泛指風格一致，無具體章節/行號 |
| 4 | `gf2/agent/PROJECT.md:93` | 「Skill("game-sikulix-template-recapture")」 | 否 | 純路由指標 |
| 5 | `gf2/agent/PROJECT.md:136` | Skill 清單表格列 | 否 | 同 #1 |
| 6 | `gf2/agent/PROJECT.md:137` | Skill 清單表格列 | 否 | 同 #1 |
| 7 | `gf2/runtime/PROCESS_LOG.md:164` | 「已寫進 skills/.../SKILL.md」 | 否 | 純「已寫入」歷史事實，不主張現在的檔內位置 |
| 8 | `gf2/runtime/PROCESS_LOG.md:287` | 「依 game-sikulix-run-validate SKILL：GF2 folder mode...」 | 否 | 引用內容屬於 (d) 適用範圍/觸發條件表格（留在原地），不受搬遷影響 |
| 9 | `gf2/items/todo-sec0-exist-audit-pointer.md:8` | 「已寫進 skills/.../SKILL.md」 | 否 | 同 #7 |
| 10 | `gf2/runtime/sec0-exist-audit.md:3` | 「已寫進 skills/.../SKILL.md（commit e02eedf）」 | 否 | 同 #7 |
| 11 | `nikke/agent/AGENT.md:52` | 「見 Skill("game-sikulix-run-validate")」 | 否 | 純路由指標 |
| 12 | `nikke/agent/PROJECT.md:137` | 「Skill(...)」路由 | 否 | 同 #1 |
| 13 | `nikke/agent/PROJECT.md:212` | Skill 清單表格列 | 否 | 同 #1 |
| 14 | `nikke/agent/PROJECT.md:213` | Skill 清單表格列 | 否 | 同 #1 |
| 15 | `nikke/agent/PROJECT.md:214` | Skill 清單表格列 | 否 | 同 #1 |
| 16 | `nikke/archive/.../RESUME.md:58` | 「重抓圖走 game-sikulix-nikke-limited-event-recapture」 | 否 | 純路由指標 |
| 17 | `nikke/archive/.../RESUME.md:64` | 「需要照 game-sikulix-template-recapture SOP 重新截圖」 | 否 | 泛指走一次 SOP，無具體章節 |
| **18** | `nikke/archive/.../RESUME.md:82` | 「這點在 `game-sikulix-run-validate` SKILL **情境B**已經確認過」 | **是（邊界案例）** | 「情境B」既是 (d) 表格內的行標籤（留在原地），也是 `## 情境B：直接執行PokeCard`（H2 標題，(a) 待搬遷）的同名標題——具名章節引用，讀者可能循該名稱去找「情境B」完整章節（已搬遷），判定為 finding |
| 19 | `nikke/items/todo-buy-series-f12.md:10` | 「需要照 game-sikulix-template-recapture SOP 重新截圖」 | 否 | 同 #17 |
| 20 | `nikke/runtime/PROCESS_LOG.md:385` | 「已寫進 skills/.../SKILL.md」 | 否 | 同 #7 |
| 21 | `nikke/items/todo-missionspe-enddate-f6.md:10` | 「重抓圖走 ...」 | 否 | 純路由 |
| 22 | `nikke/items/todo-missionspe-enddate-f6.md:15` | 「有沒有走 ... 換下一輪」 | 否 | 純路由 |
| **23** | `pokecard/agent/PROJECT.md:13` | 「由 Skill("game-sikulix-run-validate") **情境B** 與 live process...雙重確認」 | **是（邊界案例）** | 同 #18，「情境B」具名引用 |
| **24** | `pokecard/agent/PROJECT.md:14` | 「用 `game-sikulix-run-validate` **§B-3/B-4** 監控 log 走到預期序列」 | **是** | §B-3（監控主log）/§B-4（深度debug）明確指向 (a) 待搬遷標題，章節號引用 |
| 25 | `pokecard/runtime/PROCESS_LOG.md:509` | 「載入 game-sikulix-run-validate 確認...folder mode」 | 否 | 引用內容屬於 (d)（留在原地） |
| **26** | `pokecard/runtime/PROCESS_LOG.md:551` | 「grid overlay 技巧（`game-sikulix-template-recapture` SOP **§3**）」 | **是** | §3 = Grid Overlay 裁圖，(a) 待搬遷標題，章節號引用 |
| 27 | `pokecard/runtime/PROCESS_LOG.md:603` | 「可能需要再走一次 game-sikulix-template-recapture」 | 否 | 純路由，無章節 |
| 28 | `pokecard/runtime/PROCESS_LOG.md:1004` | 「沒有先讀...這兩份既有SOP」 | 否 | 純提及，無章節 |
| **29** | `pokecard/runtime/PROCESS_LOG.md:1006` | 「讀 game-sikulix-template-recapture，**開頭第一條**就是『進入本SOP前必做...』」 | **是** | 散文式位置宣稱，指向 (d-2) 方法論1（timeout排除法），待搬遷 |
| 30 | `pokecard/runtime/PROCESS_LOG.md:1024` | 「完整的重抓圖流程（偵察腳本、grid overlay裁圖等）」 | 否 | 泛稱內容類別，非具體位置/章節/行號宣稱 |
| 31 | `pokecard/runtime/PROCESS_LOG.md:1035` | 「明確寫進 skills/.../SKILL.md（commit e02eedf）」 | 否 | 同 #7 |
| 32 | `pokecard/runtime/PROCESS_LOG.md:1041` | 「SKILL.md：新增 sec=0 陷阱章節」（產出清單項） | 否 | 歷史產出記錄（該次session做了什麼），非現在式的檔內位置主張 |
| **33** | `pokecard/runtime/PROCESS_LOG.md:1221` | 「grid-overlay 技巧（`game-sikulix-template-recapture` SOP **§3**」 | **是** | 同 #26，另一處引用 |
| **34** | `pokecard/runtime/PROCESS_LOG.md:1228` | 「依 `game-sikulix-template-recapture` SOP **§6.3/6.4**」 | **是** | §6.3（裁圖範圍收窄）/§6.4（裁圖與命名），(a) 待搬遷標題 |
| **35** | `pokecard/items/done-sec0-trap-found-missed-sop-lesson.md:10` | 「讀SOP發現**開頭第一條**就是『先排除timeout太短誤判為圖片失效』」 | **是** | 同 #29 |
| 36 | `pokecard/items/done-sec0-trap-sop-and-cross-notify.md:8` | 「明確寫進...SKILL.md（commit e02eedf）」 | 否 | 同 #7 |
| 37 | `pokecard/items/todo-backtitle-forced-ad-not-recognized.md:15` | 「需要走 game-sikulix-template-recapture SOP 補新樣板圖」 | 否 | 純路由 |
| **38** | `pokecard/items/todo-capturepic-race-condition-enoent.md:16` | 「SKILL.md **第122行**已經記載過...race condition」 | **是** | 明確行號引用，(a) §1（建一次性偵察腳本）內容，待搬遷 |
| 39 | `pokecard/items/todo-capturepic-race-condition-enoent.md:22` | 「是否要在...SOP補一個...案例記錄」 | 否 | 未來式提議，非現有位置宣稱 |
| 40 | `pokecard/items/todo-selfpvp-win-holo-reveal-not-recognized.md:5` | 「SOP要求的『先有可用真實畫面證據才能動手裁圖』這個前提不成立」 | 否 | 內容原則的意譯轉述，無具體章節/行號/位置宣稱 |

### findings（結構化清單，disposition 一律 `accept`）

| id | location | issue | disposition |
|---|---|---|---|
| F1 | `pokecard/items/todo-capturepic-race-condition-enoent.md:16` | 引用 `template-recapture SKILL.md 第122行`（§1 建一次性偵察腳本內的 CapturePic race condition 說明），該內容屬 O1(a) 待搬遷範圍，搬遷後行號指標失準 | accept |
| F2 | `pokecard/runtime/PROCESS_LOG.md:551` | 引用 `template-recapture SOP §3`（Grid Overlay 裁圖），待搬遷內容，搬遷後 §3 不再存在於 SKILL.md | accept |
| F3 | `pokecard/runtime/PROCESS_LOG.md:1221` | 同 F2，另一處引用 `template-recapture SOP §3` | accept |
| F4 | `pokecard/runtime/PROCESS_LOG.md:1228` | 引用 `template-recapture SOP §6.3/6.4`（裁圖範圍收窄／裁圖與命名），待搬遷內容 | accept |
| F5 | `pokecard/runtime/PROCESS_LOG.md:1006` | 引用 `template-recapture`「開頭第一條」指稱 timeout 排除法方法論（O1(d-2) 待搬遷段落），散文式位置宣稱 | accept |
| F6 | `pokecard/items/done-sec0-trap-found-missed-sop-lesson.md:10` | 同 F5，另一處「開頭第一條」引用 | accept |
| F7 | `pokecard/agent/PROJECT.md:14` | 引用 `game-sikulix-run-validate §B-3/B-4`（監控主log／深度debug），O1(a) 待搬遷內容，章節號引用 | accept |
| F8 | `pokecard/agent/PROJECT.md:13` | 引用 `game-sikulix-run-validate` 「情境B」——與 (a) 待搬遷的 `## 情境B：直接執行PokeCard` 標題同名，具名章節引用，讀者可能循此名稱找到已搬遷內容（該次引用本身的事實落在留在原地的 (d) 表格，屬邊界案例，仍記錄） | accept |
| F9 | `nikke/archive/2026-09-17-old-storage-style/RESUME.md:82` | 同 F8，另一處「情境B」具名引用 | accept |

**findings 筆數：9**（不是 Contract 草稿裡已知的 6 筆——執行時重新兩階段掃描，額外發現 F7/F8/F9 三筆「§B-3/B-4」與「情境B」具名引用，草稿裡沒有列出，證明「執行時必須重新掃描，不能只 confirm 已知筆數」這條要求是必要的）。

**已知限制**：以上 9 筆引用，本次搬遷（O2/O3）後全部會失準（內容已搬到對應 `sop-*.md`，不是遺失）。依使用者裁示與 O6 紅線，不越權修改 pokecard/nikke 專案任何檔案，全部 disposition = `accept`，只記錄供未來查證參考。
