# o1-a Nikke.py 58 個 `^def` 的 FLOW 適用性稽核表（C1–C6 逐函式）

稽核對象：`<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\Nikke.sikuli\Nikke.py`
sha256 = `6e30e84214dbce1d1c9a114fe50fffcfa8268a689c963a341bc48a2ad0a63d31`（稽核全程未變，與 Contract 基線一致）；`grep -c "^def "` = 58；行號範圍取自 `o1-a-c4-count.txt`。
本檔為 O1(a)「58 列」的枚舉產物。支援檔：`o1-a-c4-count.txt`（C4 算式與呼叫端）、`o1-a-structure-count.txt`（各函式 pic_click／exists／savelog 行數，僅作 C1 結構輔助）、`o1-a-c2-ls.txt`（C2 的 `ls` 核對）。

## 0. 圖例與涵蓋限制（如實記錄）

- 成立＝P；不成立＝F；N/A＝不評。
- `N/A†`＝前置判準（同列 C1／C4／C5 之 F）已不成立。Contract 規定 C1–C6 為「連言」（全部成立才可為 fix），所以前置不成立時，C2／C3／C6 不再逐項評；理由就是同列已標 F 的那一項。
- C1 的證據等級：
  - 「PNG」＝稽核者已用 `Read` 實際開啟該函式相關 PNG 並記錄觀察（見第 4 節）。
  - 「結構」＝僅依程式碼結構判斷（例如該函式只有 <3 個 `pic_click`，不可能有 ≥3 個連續導覽步驟）；**未逐張 Read PNG**。
  - 「N/A†」＝C4 或 C5 已不成立，未對該列做 C1 的 PNG 判讀。
- 涵蓋限制：Contract 要求 C1「必須用 Read 開啟各步驟 PNG」。本稽核只對通過 C4 且不在不做清單的兩個函式（`FrontlineBaseLevelUp`、`SimulationRoomBattle`）以及幾個外觀接近的函式（`SimulationRoom`、`SimulationRoomQuick`、`PersonalChallenge`、`PVP`、`PVProokie`、`GetDailyMission`、`FrontlineBaseRecycleRoomUpdateEnter`）做 PNG 判讀。其餘列的 C1 不是 PNG 判讀結果。這個限制不影響 fix＝0 的結論，因為連言判準下，C4 或 C5 任一不成立就足以排除；但表示「其餘列沒有 PNG 層級的 C1 證據」是事實。
- 分類欄（Contract O1(a)）：FLOW 候選／已是 FLOW／不適用／不做清單。`FrontlineBaseRecycleRoomUpdateEnter` 同時屬不做清單與已有 FLOW，分類記「已是 FLOW」，C5 照記 F。
- disposition：全部 58 列皆為 defer 或 accept，fix＝0。

## 1. 58 列函式表

| # | 函式 | 行號 | C1 | C2 | C3 | C4（算式引用行號） | C5 | C6 | 分類 | disposition | 備註／來源 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | IsTuesday | 49–51 | F（結構：非頁面導覽，0 點擊） | N/A† | N/A† | F：0 步／Σ0 | P | N/A† | 不適用 | accept | 日期判斷小工具 |
| 2 | savelog | 52–79 | F（結構：非頁面導覽，0 點擊） | N/A† | N/A† | F：0 步／Σ0 | P | N/A† | 不適用 | accept | log 寫入；122 個呼叫端 |
| 3 | LoginCheck | 80–88 | N/A†（C5 F） | N/A† | N/A† | F：0 步／Σ0 | F（遠端連線層） | N/A† | 不做清單 | accept | 遠端連線層，Contract「不做」；無待裁示 todo |
| 4 | EnterGame | 89–144 | N/A†（C5 F） | N/A† | N/A† | F：1 步／Σ3（L112:3） | F（遠端連線層） | N/A† | 不做清單 | accept | 同上 |
| 5 | GetRewardClick | 145–147 | F（結構：1 個點擊） | N/A† | N/A† | F：0 步／Σ0 | P | N/A† | 不適用 | accept | 單步共用小函式，21 個呼叫端 |
| 6 | BackTitle | 148–193 | N/A†（C5 F） | N/A† | N/A† | F：0 步／Σ0 | F（不做：BackTitle） | N/A† | 不做清單 | defer | `items/todo-2026-10-06-backtitle-15min-timeout-after-infinitepass.md`；停在諮詢頁行為待裁示；36 個呼叫端 |
| 7 | CloseLevelUpBuy | 194–197 | F（結構：2 個點擊） | N/A† | N/A† | F：0 步／Σ0 | F（不做：F12 購買系列） | N/A† | 不做清單 | defer | `items/todo-buy-series-f12.md` |
| 8 | MoneyBuyStep | 198–206 | N/A†（C5 F） | N/A† | N/A† | F：3 步／Σ6（L201:2+L202:2+L203:2） | F（不做：F12） | N/A† | 不做清單 | defer | `items/todo-buy-series-f12.md`；不可逆購買 |
| 9 | MoneyBuy | 207–215 | F（結構：0 個點擊） | N/A† | N/A† | F：0 步／Σ0 | F（不做：F12） | N/A† | 不做清單 | defer | `items/todo-buy-series-f12.md` |
| 10 | CloseRemoteChrome | 216–225 | F（結構：2 個點擊；遠端層） | N/A† | N/A† | F：0 步／Σ0 | F（遠端連線層） | N/A† | 不做清單 | accept | 遠端連線層，Contract「不做」 |
| 11 | InfiniteEnter | 226–243 | N/A†（C5 F） | N/A† | N/A† | F：3 步／Σ6（L232:2+L233:2+L234:2） | F（不做：F2 InfinitePass） | N/A† | 不做清單 | defer | `items/todo-1780481669791-infinitepass-location-lead.md`、`items/todo-2026-10-06-backtitle-15min-timeout-after-infinitepass.md` |
| 12 | InfinitePass | 244–271 | N/A†（C5 F） | N/A† | N/A† | F：1 步／Σ2（L259:2） | F（不做：F2） | N/A† | 不做清單 | defer | `items/todo-infinitepassgetcheck-undefined.md`（L249 呼叫未定義的 `InfinitePassGetCheck`，見 finding F-1） |
| 13 | BuyCheck | 272–277 | F（結構：2 個點擊） | N/A† | N/A† | F：2 步／Σ4（L273:2+L275:2） | F（不做：F12） | N/A† | 不做清單 | defer | `items/todo-buy-series-f12.md` |
| 14 | BuyNormalStep | 278–286 | F（結構：1 個點擊） | N/A† | N/A† | F：1 步／Σ2（L279:2） | F（不做：F12） | N/A† | 不做清單 | defer | `items/todo-buy-series-f12.md` |
| 15 | BuyNormal | 287–305 | N/A†（C5 F） | N/A† | N/A† | F：4 步／Σ8（L289:2+L294:2+L297:2+L301:2） | F（不做：F12） | N/A† | 不做清單 | defer | `items/todo-buy-series-f12.md` |
| 16 | BuyPVP | 306–327 | N/A†（C5 F） | N/A† | N/A† | F：5 步／Σ10（L308+L309+L312+L320+L322 各 2） | F（不做：F12） | N/A† | 不做清單 | defer | `items/todo-buy-series-f12.md` |
| 17 | BuyDiamond | 328–341 | N/A†（C5 F） | N/A† | N/A† | F：5 步／Σ10（L330+L331+L334+L335+L336 各 2） | F（不做：F12） | N/A† | 不做清單 | defer | `items/todo-buy-series-f12.md` |
| 18 | BuyJunk | 342–371 | N/A†（C5 F） | N/A† | N/A† | F：5 步／Σ10（L344+L345+L348+L362+L364 各 2） | F（不做：F12） | N/A† | 不做清單 | defer | `items/todo-buy-series-f12.md` |
| 19 | Buy | 372–378 | F（結構：0 個點擊） | N/A† | N/A† | F：0 步／Σ0 | F（不做：F12） | N/A† | 不做清單 | defer | `items/todo-buy-series-f12.md` |
| 20 | GetRewardOpen | 379–389 | F（結構：1 個點擊） | N/A† | N/A† | F：1 步／Σ2（L385:2） | P | N/A† | 不適用 | accept | 單步收獎小函式 |
| 21 | GetRewardQuick | 390–400 | F（結構：2 個點擊） | N/A† | N/A† | F：2 步／Σ4（L393:2+L395:2） | P | N/A† | 不適用 | accept | |
| 22 | GetRewardDefense | 401–407 | F（結構：1 個點擊） | N/A† | N/A† | F：1 步／Σ2（L404:2） | P | N/A† | 不適用 | accept | |
| 23 | FrontlineBaseEnterBase | 408–418 | F（結構：1 個點擊＋exists 迴圈） | N/A† | N/A† | F：1 步／Σ2（L412:2） | P | N/A† | 不適用 | accept | 進基地迴圈（`exists(...,45)`＋`BackTitle()`），已是各 FLOW／函式的 recover／起手動作 |
| 24 | FrontlineBaseMissionComplete | 419–431 | F（結構：2 個點擊） | N/A† | N/A† | F：1 步／Σ2（L424:2） | P | N/A† | 不適用 | accept | |
| 25 | FrontlineBaseMissionSetOff | 432–444 | N/A†（C4 F；結構上 3 個點擊但非 ≥3 個 wait＋delay） | N/A† | N/A† | F：1 步／Σ2（L437:2） | P | N/A† | 不適用 | accept | |
| 26 | FrontlineBaseGetHeartPeopleAsk | 445–464 | N/A†（C5 F） | N/A† | N/A† | F：1 步／Σ2（L447:2） | F（不做：GetHeart） | N/A† | 不做清單 | defer | `items/todo-f13-residual-followups.md`、`items/todo-frontlinebasegetheart-finish-never-increments-loop-exhausts-cap.md` |
| 27 | FrontlineBaseGetHeartStep | 465–491 | N/A†（C5 F） | N/A† | N/A† | **P**：6 步／Σ60（L469:14+L470:14+L471:14+L472:14+L481:2+L484:2） | F（不做：GetHeart） | N/A† | 不做清單 | defer | 通過 C4 但在不做清單，只記 finding F-5；`items/todo-frontlinebasegetheart-finish-never-increments-loop-exhausts-cap.md`、`items/done-frontlinebasegetheart-hang-fix-f13.md` |
| 28 | FrontlineBaseGetHeart | 492–510 | F（結構：1 個點擊） | N/A† | N/A† | F：1 步／Σ2（L502:2） | F（不做：GetHeart） | N/A† | 不做清單 | defer | 同 26；L501 `finish + 1` 為無作用運算式，見 finding F-3 |
| 29 | FrontlineBaseRecycleRoomUpdateEnter | 511–527 | N/A†（C4 F、C5 F） | N/A† | N/A† | F：3 步／Σ6（L519:2+L521:2+L523:2） | F（不做：RecycleRoom） | N/A† | 已是 FLOW | defer | 已有 `FLOW = [`（L517）3 stage 皆無 `check`；`items/todo-f16-recover-path-passive-verification.md`、`PROJECT.md:83`、Nikke.py:511-526 註解，見 finding F-7 |
| 30 | FrontlineBaseRecycleRoomUpdate | 528–561 | N/A†（C5 F） | N/A† | N/A† | F：4 步／Σ8（L531:2+L532:2+L533:2+L537:2） | F（不做：RecycleRoom） | N/A† | 不做清單 | defer | 同 29；仍用 `StepsRun`（L535）；8 個呼叫端 |
| 31 | FrontlineBaseRecycleRoom | 562–580 | F（結構：0 個點擊，僅分派呼叫） | N/A† | N/A† | F：0 步／Σ0 | F（不做：RecycleRoom） | N/A† | 不做清單 | defer | 同 29 |
| 32 | **FrontlineBaseLevelUp** | 581–600 | **P**（PNG：步驟 1–3 為 3 個不同畫面；見第 3 節） | **F**（6 步形式：步驟 4、5 無點擊後專屬標記圖，需新裁圖，本 session 不可）；4 stage 形式 C2 可成立，但改走 C3(a) | **F**（(a)(d)：6 步形式無法建立唯一 check；4 stage 形式需合併同頁步驟，頁面數等價無法證明；(c) 可保留；(e)(f) 差異可列但不能補救前兩項） | **P**：6 步／Σ84（L584:14+L585:14+L586:14+L587:14+L588:14+L589:14） | P | **F**（(b)：L587 toggle 點擊非冪等且無狀態圖；L589「開始增強」為消耗／升級動作，重入理由寫不出；(a) 可行） | FLOW 候選 | defer | 見第 3 節；解除條件寫入 `items/todo-nikke-flow-state-candidates.md` |
| 33 | FrontlineBase | 601–639 | F（結構：3 個點擊但多為分派呼叫的收獎點擊，無 ≥3 連續導覽；未 Read PNG） | N/A† | N/A† | F：2 步／Σ4（L631:2+L633:2） | P | N/A† | 不適用 | accept | 主流程分派函式 |
| 34 | EnterArk | 640–646 | F（結構：1 個點擊） | N/A† | N/A† | F：1 步／Σ2（L644:2） | P | N/A† | 不適用 | accept | 11 個呼叫端；PNG：1722242228573＝方舟 |
| 35 | PVP | 647–656 | N/A†（C4 F；PNG 觀察見第 4 節，未逐一證明為不同畫面） | N/A† | N/A† | F：2 步／Σ4（L650:2+L651:2） | P | N/A† | 不適用 | accept | |
| 36 | PVProokie | 657–677 | N/A†（C4 F；PNG 觀察見第 4 節） | N/A† | N/A† | F：2 步／Σ4（L660:2+L661:2） | P | N/A† | 不適用 | accept | |
| 37 | PVPchampionCheck | 678–700 | N/A†（C5 F） | N/A† | N/A† | **P**：8 步／Σ30（L680:3+L681:3+L682:14+L690:2+L691:2+L692:2+L694:2+L695:2） | F（不做：F11） | N/A† | 不做清單 | defer | 通過 C4 但在不做清單，只記 finding F-5；`items/todo-pvpchampion-fail-0831-f11.md` |
| 38 | PVPchampion | 701–710 | F（結構：0 個點擊） | N/A† | N/A† | F：0 步／Σ0 | F（不做：F11） | N/A† | 不做清單 | defer | `items/todo-pvpchampion-fail-0831-f11.md` |
| 39 | FinishBattle | 711–736 | N/A†（C5 F） | N/A† | N/A† | F：0 步／Σ0 | F（不做：FinishBattle） | N/A† | 不做清單 | defer | `items/todo-2026-10-08-finishbattle-100-cap-0531-0542.md`；10 個呼叫端 |
| 40 | TribeTower | 737–761 | N/A†（C5 F） | N/A† | N/A† | F：3 步／Σ6（L742:2+L747:2+L751:2） | F（不做：TribeTower） | N/A† | 不做清單 | defer | `items/todo-2026-10-08-finishbattle-100-cap-0531-0542.md`、`items/todo-2026-10-03-0533-run-ended-without-nikke-end-after-tribetower.md`（僅供參考，不做因果推定） |
| 41 | SimulationRoomBattle | 762–798 | **F**（PNG：三向分支，非連續導覽；見第 5 節） | N/A† | **F**（(a)(d)(f)：無唯一 stage 圖、分支結構、無統一起手動作） | **P**：15 步／Σ30（L766+L771+L772+L773+L774+L779+L780+L784+L785+L786+L787+L788+L791+L792+L793 各 2） | P | **F**（(b)：模擬開始／戰鬥為消耗動作，重入理由寫不出） | FLOW 候選 | accept | 另不符 O1 規則 7：自己的 start 標記被註解（L763），見 finding F-8；0 個活躍呼叫端鏈（SimulationRoom 無人呼叫），見 F-2 |
| 42 | SimulationRoom | 799–816 | **F**（PNG：L804 難度「5」、L805「C 基準獎門檻」為同一頁選項，獨立畫面 <3） | N/A† | N/A† | F：5 步／Σ10（L802+L803+L804+L805+L806 各 2） | P | N/A† | 不適用 | accept | 0 個活躍呼叫端（主流程 L1313 已註解），見 F-2 |
| 43 | SimulationRoomQuick | 817–840 | **F**（PNG：六角「5」「C」「快速」為同頁控制項） | N/A† | N/A† | F：8 步／Σ16（L820+L830+L831+L832+L833+L835+L837+L838 各 2） | P | N/A† | 不適用 | accept | |
| 44 | GetDailyMission | 841–863 | **F**（PNG 部分：1722394646559「全部領取」同圖點 3 次於同一信箱頁，且含 2 次 EnterArk 重入，非單向連續導覽） | N/A† | N/A† | F：8 步／Σ16（L845+L846+L849+L852+L857+L858+L860+L861 各 2） | P | N/A† | 不適用 | accept | |
| 45 | InterceptionBOSSin | 864–903 | F（結構：1 個點擊） | N/A† | N/A† | F：1 步／Σ2（L895:2） | F（不做：F10） | N/A† | 不做清單 | defer | `items/todo-interceptionboss-fail-0831-f10.md` |
| 46 | InterceptionBOSS | 904–924 | F（結構：2 個點擊） | N/A† | N/A† | F：2 步／Σ4（L911:2+L913:2） | F（不做：F10） | N/A† | 不做清單 | defer | `items/todo-interceptionboss-fail-0831-f10.md` |
| 47 | MissionSpeEnter | 925–936 | F（結構：2 個點擊） | N/A† | N/A† | F：1 步／Σ2（L930:2） | F（不做：MissionSpe*） | N/A† | 不做清單 | defer | `items/todo-missionspe-enddate-f6.md`、`items/todo-missionspe-dead-switch.md` |
| 48 | MissionSpe | 937–983 | N/A†（C5 F） | N/A† | N/A† | **P**：12 步／Σ80（L942:14+L943:14+L944:10+L945:2+L947:2+L955:2+L959:2+L960:2+L969:2+L970:2+L978:14+L979:14） | F（不做：MissionSpe*；使用者 WIP） | N/A† | 不做清單 | defer | 通過 C4 但在不做清單，只記 finding F-5；`items/todo-missionspe-enddate-f6.md`、`items/todo-missionspe-dead-switch.md`、`items/todo-missionspe-comment-typo-f9.md` |
| 49 | OpenBoxEnter | 984–993 | F（結構：1 個點擊） | N/A† | N/A† | F：0 步／Σ0 | P | N/A† | 不適用 | accept | |
| 50 | OpenBoxItem2 | 994–1035 | N/A†（C4 F；結構上 9 個點擊但為迴圈內重複操作） | N/A† | N/A† | F：1 步／Σ2（L1005:2） | P | N/A† | 不適用 | accept | |
| 51 | OpenBox2 | 1036–1061 | F（結構：0 個點擊，僅分派呼叫） | N/A† | N/A† | F：0 步／Σ0 | P | N/A† | 不適用 | accept | |
| 52 | PersonalChallenge | 1062–1078 | N/A†（C4 F；PNG 觀察見第 4 節：RAID icon／快速戰鬥／進行戰鬥／MAX，未逐一證明為不同畫面） | N/A† | N/A† | F：3 步／Σ6（L1067:2+L1069:2+L1070:2） | P | N/A† | 不適用 | accept | |
| 53 | ChromeOpen | 1079–1108 | F（結構：非遊戲頁面導覽，0 點擊） | N/A† | N/A† | F：0 步／Σ0 | P | N/A† | 不適用 | accept | 遠端 Chrome 工具（字面上不在不做清單，以 C1／C4 不成立 accept） |
| 54 | ChromeClose | 1109–1115 | F（結構：非遊戲頁面導覽，0 點擊） | N/A† | N/A† | F：0 步／Σ0 | P | N/A† | 不適用 | accept | 同上 |
| 55 | is_valid_post_url | 1116–1120 | F（結構：字串判斷，0 點擊） | N/A† | N/A† | F：0 步／Σ0 | P | N/A† | 不適用 | accept | |
| 56 | BalalinkPostClick | 1121–1231 | N/A†（C5 F） | N/A† | N/A† | F：1 步／Σ3（L1152:3） | F（不做：Balalink） | N/A† | 不做清單 | defer | `items/todo-balalinkpostclick-f15-fix-triggered-still-failing-f17.md` |
| 57 | Balalink | 1232–1261 | N/A†（C5 F） | N/A† | N/A† | F：5 步／Σ15（L1235+L1241+L1243+L1253+L1256 各 3） | F（不做：Balalink） | N/A† | 不做清單 | defer | 同 56 |
| 58 | ExitAPP | 1262–1281 | F（結構：1 個點擊；遠端層） | N/A† | N/A† | F：0 步／Σ0 | F（遠端連線層） | N/A† | 不做清單 | accept | 遠端連線層，Contract「不做」 |

### 1.1 表內統計（由上表逐列計得；另以腳本複核，見第 8 節）

- 列數：58；有 C1–C6 六欄者：58。
- C4 成立（P）：5 列 —— FrontlineBaseGetHeartStep（Σ60）、FrontlineBaseLevelUp（Σ84）、PVPchampionCheck（Σ30）、SimulationRoomBattle（Σ30）、MissionSpe（Σ80）；其餘 53 列 C4 不成立。
- C4 成立且 C5 成立（不在不做清單）：2 列 —— FrontlineBaseLevelUp、SimulationRoomBattle。其餘 3 列（GetHeartStep、PVPchampionCheck、MissionSpe）屬不做清單，只能記 finding（F-5）。
- 分類：FLOW 候選 2、已是 FLOW 1、不適用 23、不做清單 32，合計 58。
- disposition：fix 0、defer 30、accept 28，合計 58。
  - defer 30：#6 7 8 9 11 12 13 14 15 16 17 18 19 26 27 28 29 30 31 32 37 38 39 40 45 46 47 48 56 57。
  - accept 28：#1 2 3 4 5 10 20 21 22 23 24 25 33 34 35 36 41 42 43 44 49 50 51 52 53 54 55 58。
- 排序（依 Contract O1 規則 2：C4 Σ 秒數大者優先、同分取呼叫端多者）：LevelUp 84（1 呼叫端 L1321）＞ MissionSpe 80（不做）＞ GetHeartStep 60（不做）＞ PVPchampionCheck 30（不做，2 呼叫端）／SimulationRoomBattle 30（1 呼叫端）。能參與 fix 排序且 C5 成立的只有 LevelUp（84）與 SimulationRoomBattle（30），兩者皆有任一 C 不成立，所以沒有 fix。

## 2. Findings（每項都有 disposition）

| ID | 內容 | disposition | 去向 |
|---|---|---|---|
| F-1 | `InfinitePassGetCheck` 在 L249 被呼叫，但 58 個 `^def` 內沒有此函式（`grep` 的 def 數＝0；見 `o1-a-c4-count.txt` 末兩行）。首次真實 NameError 紀錄於 10-05 07:20:08（既有 todo） | defer | `items/todo-infinitepassgetcheck-undefined.md`（使用者 2026-08-29 裁示先記錄不修，屬不做清單 F2） |
| F-2 | `SimulationRoom` 在主流程 L1313 被註解、全檔 0 個活躍呼叫端；`SimulationRoomBattle` 只被 `SimulationRoom`（L813）呼叫，因此正式排程下是不可達程式碼 | accept | 僅記錄；不影響 FLOW 判定（SimulationRoomBattle 本來就因 C1／C3／C6 不成立） |
| F-3 | `FrontlineBaseGetHeart` L501 `finish + 1` 為無作用運算式（不賦值） | defer | 既有 todo `items/todo-frontlinebasegetheart-finish-never-increments-loop-exhausts-cap.md`（不做清單 GetHeart） |
| F-4 | `FrontlineBaseLevelUp` 在 11 日 log 中有 4 個早晨窗口（10-02 05:37:19、10-04 06:15:26、10-06 05:43:09、10-07 05:50:07）各出現同一組 5 筆 `Failed:`（依序 1753454523555 → 1777959787193 → P(1777959815126) T:38,-1 → 1777960092026 → 1777960070810，約 15 秒間隔），其餘 15 個窗口 0 筆；4 次中第一個失敗的圖皆為 1753454523555（「進入」）。依方法論 5 不編因果；失敗截圖皆為「前哨基地」基地頁、看不到「進入」按鈕 | defer | 寫入 `items/todo-nikke-flow-state-candidates.md` 的被動觀察欄（來源：`o1-d-levelup-windows.txt`） |
| F-5 | `FrontlineBaseGetHeartStep`（Σ60）、`PVPchampionCheck`（Σ30）、`MissionSpe`（Σ80）通過 C4，但皆屬不做清單，C5 不成立，只能記錄、不得改動 | defer | 各自既有 todo（見表內備註）；其中 MissionSpe 為使用者 WIP 範圍 |
| F-6 | 本機 10-11 04:41 的 captures（`044115_1753454523555.p.png`、`044142_1753454475275.p.png`）顯示畫面停在好友對話框。Contract 外觀察，只記錄，不推定與任何函式的因果 | defer | 記入 `items/todo-nikke-flow-state-candidates.md`「Contract 外觀察」 |
| F-7 | `FrontlineBaseRecycleRoomUpdateEnter` 現有 FLOW（L517）3 個 stage 皆無 `check` 欄位，`detect_stage` 會退回以 action() 當偵測（真點擊）。這是既有決定（Nikke.py:511-526 註解、`PROJECT.md:83`），屬不做清單 | defer | `items/todo-f16-recover-path-passive-verification.md` |
| F-8 | `SimulationRoomBattle` 自己的 start 標記 `savelog(1,'SimulationRoomBattle','Start')` 在 L763 被註解，不符 O1 規則 7（被選 fix 的函式須已有 start 標記） | accept | 僅記錄；該函式已因 C1／C3／C6 不成立不可為 fix |

## 3. FrontlineBaseLevelUp 詳細判定（唯一通過 C4 且 C5 成立的真候選；disposition = defer）

函式範圍 L581–600；自己的 `savelog(1,'FrontlineBaseLevelUp','start')` 在 L582（O1 規則 7 成立）；1 個呼叫端 L1321（主流程，回傳值未被使用）。

### 3.1 現行程式（Read 自 Nikke.py，未改）

```
L582 savelog(1,'FrontlineBaseLevelUp','start')
L583 FrontlineBaseEnterBase()
L584 pic_click("1777956425943.png", wait, sec=14, delay=14, click_away=True)    # 同步器設施 icon
L585 pic_click("1753454523555.png", 同參數)                                      # 「進入」
L586 pic_click("1777959787193.png", 同參數)                                      # 「增強」
L587 pic_click(Pattern("1777959815126.png").targetOffset(38,-1), 同參數)         # toggle「使用消耗道具」
L588 pic_click("1777960092026.png", 同參數)                                      # 「自動選擇」
L589 pic_click("1777960070810.png", 同參數)                                      # 「開始增強」（Read 時為灰階）
L590–596 （註解掉的舊版 6 個點擊，sec=14/25、delay=2，不是現行程式）
L597 GetRewardClick()                                                            # 1722239994580「點擊領取獎勵」exist sec=14
L598 pic_click("1778781917040.png", sec=25, method="exist", delay=2, click_away=True)   # 「確認」
L599 BackTitle()
```

### 3.2 C1：PNG 觀察（逐張 Read）

| 圖 | 觀察 | 位置 |
|---|---|---|
| 1777956425943 | 前哨基地設施列上的「同步器」設施 icon | L584 |
| 1753454523555 | 「進入」按鈕 | L585（亦用於 RecycleRoomUpdateEnter，僅參考） |
| 1777959787193 | 橘色「增強」 | L586 |
| 1777959815126 | 「使用消耗道具」開關（`targetOffset(38,-1)` 點開關本體） | L587 |
| 1777960092026 | 「自動選擇」 | L588 |
| 1777960070810 | 「開始增強」（灰階裁圖） | L589 |
| 1778781917040 | 橘色「確認」 | L598（尾段） |
| 1734404723933 | 指揮中心 icon | FrontlineBaseEnterBase |
| 1722240917696 | 「前哨基地」標籤 | FrontlineBaseEnterBase |
| 1722239994580 | 「點擊領取獎勵」 | GetRewardClick |

結論：步驟 1–3（基地頁 → 同步器設施頁含「進入」→「增強」頁）為 3 個不同畫面，C1 成立；步驟 4–6（toggle／自動選擇／開始增強）屬「增強」頁上的同頁控制項。失敗截圖（10-02 `053939_1753454523555.p.png`、`054040_1777960070810.p.png`；10-04 `061750_…`；10-06 `054527_…`；10-07 `055225_…`）皆為「前哨基地」基地頁、設施列可見、無「進入」按鈕。

### 3.3 C2：`ls` 核對

`o1-a-c2-ls.txt`：被引用的 271 個不重複 PNG 檔名 `missing = 0`（含 LevelUp 全部圖）。但 C2 定義的「到達標記」（依 C3(d)）在 6 步形式中，步驟 4（toggle）與步驟 5（自動選擇）沒有「點擊後才出現、且不在上一步畫面上」的專屬圖，必須新裁圖；本 session 禁止新裁圖／無法遠端截圖，所以 6 步形式 C2 不成立。

### 3.4 C3(a)(d)：兩種形式逐步鏈

6 步形式（步驟數＝原本 6 個點擊）：

| 步 | action 圖 | 可用 check 圖 | check 來源 | 結論 |
|---|---|---|---|---|
| S1 | 1777956425943 | 1753454523555 | 下一步的點擊圖，位於同步器設施頁 | 可 |
| S2 | 1753454523555 | 1777959787193 | 下一步的點擊圖，位於增強頁 | 可 |
| S3 | 1777959787193 | 1777959815126 | 下一步的點擊圖，位於增強頁（點「增強」後才出現） | 可 |
| S4 | 1777959815126（offset 38,-1） | 無 | 下一步 1777960092026 與 S4 本身同在增強頁，點擊前就可見 | 不可：check 會讓 S4 被誤判為已完成 |
| S5 | 1777960092026 | 無 | 下一步 1777960070810 同在增強頁，點擊前就可見 | 不可 |
| S6 | 1777960070810 | 1778781917040 或 1722239994580 | 尾段「確認」／「領取獎勵」畫面 | 可 |

4 stage 形式（合併 S4–S6）：S4' 的 check 可借尾段 1778781917040 或 1722239994580，C2／C3(d) 可成立；但把同頁 3 個點擊合併成 1 個 page-step 就是檢查表群組 8 的「合併 state」，C3(a) 要求證明「頁面數等價」，沒有點擊後截圖無法證明；若用 `and` 鏈把 3 個點擊接在一個 action，第一個點擊失敗就會短路後兩個，即群組 11／Pattern 2 的風險。stage 圖唯一性在 4 stage 形式下可成立，但 C3(a) 不成立。結論：C3 不成立。

### 3.5 C3(e)：失敗路徑差異清單（假想 FLOW 與現行函式）

1. 現行函式忽略 `pic_click` 回傳值，第 k 步失敗仍繼續盲點 k+1…6；`run_flow` 在第一個失敗步驟即 `write_log(name+" fail","detail")` 並回傳 False。
2. 尾段（`GetRewardClick()`、「確認」exist、`BackTitle()`）在 `run_flow` 回傳 False 時仍須照原樣執行，故 `run_flow` 回傳值必須被忽略；若不忽略就會短路尾段，C3 不成立。
3. 新增 detail log 行 `check <name>`／`detect <name>`（現行函式沒有）。
4. 重入時已到達的 stage 會被跳過，連同其 `delay=14` 一併跳過（這是 C4 衡量的「重入可跳過的固定等待」，不是正常 run 的省時；正常 run 的 `delay` 依 C3(b) 不變）。
5. `sec`／`delay`／`click_away`／`targetOffset` 參數須逐一保留於 action；check 不得帶這些參數（零等待）。
6. 若 stage 全不命中（-1）：`run_flow` 會先 `recover()` 再重掃一次（兩輪各掃全部 check），每輪是 N 次零等待 `exists(img,0)`。
7. QA 預先提醒的差異（recover 取代原起手呼叫時必列）：階段標記已可見時，不再重跑進基地（少一次 `FrontlineBaseEnterBase()`）。可接受的理由：該標記可見代表畫面已在基地之後的頁面，重跑「進基地」只會多走 `BackTitle()` 退出再進入的路徑；而正常 run 每個 stage 的 check 都不中（-1），recover 恰好執行 1 次，與原本起手呼叫同次數。

### 3.6 C3(f)：recover 對應

`recover=lambda: FrontlineBaseEnterBase()` 與原 L583 起手呼叫重合，必須把 L583 移出（擇一，不得兩者並存）。正常 run 的對應：原函式「進基地 1 次」＝FLOW「recover 1 次」；差異只有第 3.5 節第 7 項。`FrontlineBaseEnterBase` 的 `exists("1734404723933.png",45)` 迴圈若兩者並存，最壞多等 45 秒並進入 `BackTitle()` 迴圈，所以並存＝C3 不成立。

### 3.7 C6

- (a) 零等待裸 `exists(img,0)` check：LevelUp 各圖皆無 `region=`，S1–S3、S6 可行；S4、S5 無可用 check（3.4）。
- (b) 不可逆步驟重入理由：L587 toggle（`targetOffset(38,-1)`）為非冪等動作，沒有狀態圖可分辨目前 ON／OFF；L589「開始增強」為升級／消耗動作。`detect_stage` 從尾往頭掃，只有 S6 的 check（尾段「確認」／「領取獎勵」）存在時才會跳過 S6；若中途被打斷、尾段標記未出現，重入會從增強頁起重做，可能再次點 toggle 把「使用消耗道具」翻回 OFF，或在同頁再點一次「開始增強」。原函式則每次都先 `FrontlineBaseEnterBase()` 重置。「重入時不會被重複執行」的理由寫不出，C6(b) 不成立。
- 結論：C6 不成立。

### 3.8 結論與解除條件

C1 P／C2 F／C3 F／C4 P／C5 P／C6 F → 不得為 fix，disposition = defer。解除條件（寫入 `items/todo-nikke-flow-state-candidates.md`）：(1) 取得 S4、S5 點擊後的畫面截圖或證明其與其他 stage 不同；(2) 新增「使用消耗道具」開關狀態圖（新裁圖須使用者同意）；(3) 使用者對「開始增強」重入語意的裁示；(4) 另立 Contract。

## 4. 其他 PNG 觀察（C1 輔助；Read 過的圖）

| 圖 | 觀察 | 位置／用途 |
|---|---|---|
| 1722242228573 | 方舟 icon | EnterArk L644 |
| 1754626062761 | 「PVP ARENA」立牌圖 | EnterArk 已在方舟頁的判斷（L641）；PVP L650、PVProokie L660 |
| 1722242287861 | 「Special 特殊競技場」 | PVP L651 |
| 1722242359668 | 深色底的白色圖形（用途不明） | PVP L652 |
| 1749126183607 | 「領取獎勵」 | PVP L653、PVProokie L674 |
| 1749126293768 | 「Rookie 新人競技場」 | PVProokie L661 |
| 1722394610642 | 灰色時鐘／信件類 icon | GetDailyMission L845 |
| 1722394646559 | 「全部領取」 | GetDailyMission L846、849、852（同一圖點 3 次） |
| 1777952328863 | RAID icon | PersonalChallenge |
| 1777952882582 | 快速戰鬥 | PersonalChallenge |
| 1777952939562 | 進行戰鬥 | PersonalChallenge |
| 1776657593272 | MAX | PersonalChallenge |
| 1753454475275 | 循環室 icon | FrontlineBaseRecycleRoomUpdateEnter |

PVP／PVProokie／PersonalChallenge 的 C4 皆不成立（Σ4／Σ4／Σ6），故未再對每一步判定是否為不同畫面。

## 5. SimulationRoomBattle（C4 成立、C5 成立；disposition = accept）

- PNG 觀察：1722255834773「不選擇」、1722255858286「確認」、1722242925650「進入戰鬥」、1722256692273「模擬結束」、1722256709772／1722256763891／1722256789294 為三張外觀相同的「確認」、1722256743875「不選擇增益效果，直接略過」對話框、1722245348499 戰鬥 icon（用途不明）、1722256570802 HARD 骷髏、1722256466128「集中治療室」、1722256489353「恢復」、1722256513543／1722256535070「確認」、1737086901988／1722245109236「開始模擬」。
- C1 F：L776–793 是「戰鬥／BOSS／治療」三向互斥分支（if／elif／elif），並非連續導覽；BOSS 分支 3 個目標是外觀相同的「確認」圖。
- C3 F：(a)(d) 無唯一 stage 圖；(f) 無統一起手動作（函式開頭是「防呆」清除對話框）。
- C6 F：(b) 模擬開始／戰鬥為消耗動作，重入理由寫不出。
- O1 規則 7 F：start 標記被註解（L763）。
- 另：SimulationRoom 無活躍呼叫端，正式排程下不可達（F-2）。

## 6. 通過 C4 的 5 列（Read 後的排序與去向）

| 排名 | 函式 | Σ秒數 | 呼叫端 | C5 | 去向 |
|---|---|---|---|---|---|
| 1 | FrontlineBaseLevelUp | 84 | 1（L1321） | P | defer（第 3 節：C2／C3／C6 不成立） |
| 2 | MissionSpe | 80 | 1（L1319） | F（不做） | defer（finding F-5） |
| 3 | FrontlineBaseGetHeartStep | 60 | 1（L500） | F（不做） | defer（finding F-5） |
| 4 | PVPchampionCheck | 30 | 2（L703、L704） | F（不做） | defer（finding F-5） |
| 4 | SimulationRoomBattle | 30 | 1（L813） | P | accept（第 5 節：C1／C3／C6 不成立） |

結論：C1–C6 全部成立者 0 個 → **0 個候選，fix＝0**。不得以放寬判準湊出 fix，也不另造新函式或新標記。

## 7. 回應 O1 規則的逐項對照

| 規則 | 對應 |
|---|---|
| (1) 58 列皆有 C1–C6 | 第 1 節 58 列，每列皆有六欄；N/A† 的意義見第 0 節 |
| (2) fix ≤1、排序 | 第 1.1、6 節：fix＝0 |
| (3) C1–C6 任一不成立不得 fix；不做清單只能 defer／accept 並寫來源 todo | 第 1 節備註欄；32 列不做清單皆寫來源（遠端層 4 列無待裁示 todo，標明「遠端連線層」） |
| (4) C4 算式引用行號 | 第 1 節 C4 欄，取自 `o1-a-c4-count.txt` |
| (5) C2 用 `ls` 核對 | `o1-a-c2-ls.txt`（271 個不重複 PNG，missing＝0） |
| (6) 一條 finding 指向 `todo-infinitepassgetcheck-undefined.md` | F-1 |
| (7) 被選 fix 的函式須已有 start 標記 | 無 fix；LevelUp 有（L582）、SimulationRoomBattle 無（F-8） |
| (8) 新增 savelog 須先確認唯一 | 無 fix，不新增標記 |

## 8. 複核（由本檔表格再計一次）

見 `o1-a-table-selfcheck.txt`（列數、分類計數、disposition 計數、C4 P 列清單）。
