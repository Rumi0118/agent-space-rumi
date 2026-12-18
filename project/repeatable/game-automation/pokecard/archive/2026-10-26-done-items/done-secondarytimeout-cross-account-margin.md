# `pokecard-secondarytimeout-cross-account-margin` Contract：SECONDARY_TIMEOUT 600→780秒

**狀態**：已完成（O1+O2 GREEN，O3後續於2026-09-14真實驗證GREEN）
**記錄日期**：2026-09-13（六續）

## 內容

延續「一次處理一個問題」裁示，處理`daily_get`/`daily_reward`/`mail_receive`共用的`SECONDARY_TIMEOUT`（600秒）對跨帳號飢餓缺乏安全邊際——這是`pokecard-friendclick-queue-drain-timeout`Contract當初明確稽核過但刻意排除在外的deferred風險，今晚已有2次真實案例（19:35:56、21:20:33）證實。

QA計畫審核三輪（第一輪抓到原始log已輪替出本機、量測方法對不上兩項缺陷；第二輪抓到21:20:33案例的時間戳應為21:09:57非21:10:10、613秒非600秒；第三輪核准）。執行O1九項稽核+O2修復：`SECONDARY_TIMEOUT`從600秒提高到780秒，跟`FRIEND_CLICK_TIMEOUT`對齊，沿用其已驗證過的120秒安全邊際設計（commit`fe6a2dc`）。執行後審核兩輪（第一輪抓到O2的`status:GREEN`跟`sync`欄位互相矛盾、`independent_review`是字面placeholder，補齊後第二輪APPROVED）。

O1稽核過程額外確認`daily_reward`誤鎖bug的具體機制——`BackTitle()`自己的reboot-escalation退出路徑不會設`secondary_timeout=True`，所以逾時檢查必須嚴格搶在其900秒escalation之前觸發。修法同時在程式碼註解記錄`SECONDARY_TIMEOUT`與`FRIEND_CLICK_TIMEOUT`數值相同（都是780秒）是刻意結果，防止未來被誤判成應簡化。
