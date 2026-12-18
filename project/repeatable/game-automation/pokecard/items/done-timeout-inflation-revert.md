# 還原無佐證的timeout+600秒統一異動＋套用「method="find"」精準度診斷方法論

**狀態**：已完成（O1+O2 GREEN，O3 real-run 驗證仍 RED）
**記錄日期**：2026-09-17

## 內容

使用者看完近期一系列PokeCard timeout類Contract後裁示「先把過多的timeout精簡，依照我們的新方向處理問題」——記錄為`sikulix-maintain-method`方法論3（精準度優先，不預設用延長timeout當修法）與方法論4（預期會出現的確認用`common.pic_click(method="find")`取代裸`region.exists()`，失敗自動截圖；判準原話：「預期要出現的exists用method="find"，不知道會不會出現的exists再用region.exists」）。

查`git diff`發現工作區在`53290f0`之上，`SECONDARY_TIMEOUT`/`FRIEND_CLICK_TIMEOUT`/`BackTitle()`escalation（新抽出`BACKTITLE_TIMEOUT`常數）/`HOME_TIMEOUT`四項常數全部剛好+600秒、無任何Contract／commit／註解佐證。開`plans/pokecard-timeout-inflation-revert/`，QA計畫審核4輪核准（過程中QA抓到3項事實錯誤：`FRIEND_CLICK_TIMEOUT`真實出處誤植、「五輪QA」不實陳述、900秒被誤寫成某Contract校準的產物；也抓到我自己重新枚舉時的一個計數錯誤，7寫成應該是6）。

執行拆成三個獨立commit（game-automation repo）：
- `2a9dd06`（純還原）：4項常數改回840/780/900/1200秒
- `1607709`（method="find"重構）：依方法論4重新枚舉6個裸`region.exists(img,N>0)`候選點，5個判定「預期會出現」改用`pic_click(method="find")`，1個（`PersonalEnterLimit()`的CRD-gone錯誤偵測）判定「不確定會不會出現」維持不動
- `572f0c9`（回歸修正）：post-execution QA抓到`1607709`的5處轉換全部遺漏原本`region.exists()`帶的`region=region`參數——`pic_click()`的`region`預設`None`會退回`SCREEN`，兩帳號視窗同時在螢幕上時會讓account1誤命中account2的畫面，比原本的裸`region.exists()`更危險。已補上，同時更正`sikulix-maintain-method`方法論4文件本身的範例（bug源頭，連使用者原始提供的範例都帶著這個問題）＋新增修法設計原則第5點（轉換時務必保留原本的`region=`參數）。

三個commit均已push origin+nas，三方HEAD核對一致（`572f0c96879f6223a47774b5fd485a30f91f723c`）。

**O3狀態**：尚未發生，需等下次真實排程執行，核對(a)還原後的常數是否真的生效（依handler類型對應正確常數與計時錨點，`home`用`home_since`不是`status_time`）、(b)有無新錯誤類型、(c) Commit 3修正後的5個檢查點若曾失敗是否有實際產出新截圖。

**workflow-backup自己的NAS push**：記錄本次修復的Contract commit（`5840b33`）因為順手修正了Contract檔案本身的格式錯誤（`completion:`行位置），被自家I-1 hook判定為「Contract區塊被改但沒有`contract-amend:`前綴」拒收——已在使用者同意下修改commit訊息前綴（`86d2328`）並準備force-push；NAS本身也還有12個commit的既有backlog（被無關的`plans/game-wait-click-fail-reduction/`違規卡住），需要之後另外處理。

完整Evidence見`plans/pokecard-timeout-inflation-revert/pokecard-timeout-inflation-revert.md`。
