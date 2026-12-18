# `pokecard-personalenterlimit-wheeltarget-timeout` Contract：WheelToTarget短等待修復

**狀態**：已完成（O1+O2 GREEN，O3待account1/account2真的推進到WheelToTarget_level才能驗證）
**記錄日期**：2026-09-14（三續）

## 內容

使用者確認長期未commit的`pool_target`等WIP至少一週沒人動過（先前臆測跟`PersonalEnterLimit`有關是誤判），要求「先參考`sikulix-maintain-method`修復流程再判斷」。接手處理account1持續數小時卡在`RunPool(target="limit")`的`PersonalEnterLimit()`無限重試迴圈。

找到2026-09-13已有的查證先例：`PersonalEnterLimit`/`Enter_battle`/`WheelToTarget`確認不是本session任何修復造成的回歸，使用者當時已裁示不回復舊版本。QA計畫審核三輪（第一輪抓到`common.py`的`detect_stage()`「check缺席時fallback用action當探測」設計，會讓`WheelToTarget_level`這個FLOW步驟同一週期被呼叫兩次，若只延長單一lambda會拖慢健康路徑；第二輪抓到新增的`stuck_capture_label`參數也要比照隔離；第三輪核准）。

用真實Detail log精確量測5組週期共10筆時間戳，確認短等待假說成立。O2修復：`WheelToTarget()`新增`click_check_sec`/`stuck_capture_label`可選參數（皆預設None，其餘2個既有呼叫點零行為差異）；`PersonalEnterLimit()`的`WheelToTarget_level`步驟拆成獨立`"check"`（沿用短等待）與`"action"`（新增30秒等待+失敗截圖）兩個lambda（commit`e13f390`）。

這是`sikulix-maintain-method`「方法論2：detect_stage() check-fallback設計」的起源案例。

## 2026-11-12 追加（純記錄）
- game-fix 規則 10 稽核把本項涉及的逾時出口（`WheelToTarget` 3 分鐘 `return False`／`WaitWindows`）列為「逾時後放棄」，未動；是否改成復原重試的 `待裁示` 記在 `todo-find-games-timeout-recurring-20261110.md` 2026-11-12 節。本項原結論不變。
