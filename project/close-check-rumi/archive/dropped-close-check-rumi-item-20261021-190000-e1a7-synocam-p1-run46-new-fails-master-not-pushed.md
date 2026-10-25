# synocam-web-ui-autotest phase 1：run46 出現 3 個新 FAIL，依 P4 停止，master 未 push，P5～P7 未做

## 現象
- phase 1（prompt 2026-10-21-p1＋addendum p1-addA）排除 0045（commit f631038）後重跑四機 CI（run46）。結果出現 3 個新 FAIL：DC400 test_0057（stream h265，RemoteDisconnected）、DC400 test_0065（operation log，RemoteDisconnected 連鎖）、FC600 test_0017（privacy mask disable 登入 ReadTimeout）。
- 這 3 項在 run44、run45 四機皆 PASS，測項程式未改；根因未確認，未改程式、未放寬斷言、未加 wait／retry。
- 依 P4 規則停止：release 分支 release/p1-20261021（僅本地，HEAD f631038）與 master 都沒有 push；P5（push＋預演＋回讀）、P6（0045 改為 excluded、STATE／RESUME／p1-done-vs-excluded 47/29／REPORT）、P7 都沒做。
- 證據與已寫的 todo：agent-workspace 的 synocam/synocam-web-ui-autotest/runtime/round-20261021d/rc/（run46-result.txt、run46_tab.json、run46-fail-evidence.txt、budget_run46.txt）；synocam/synocam-web-ui-autotest/runtime/items/todo-p3-test_0057-…、todo-p3-test_0065-…、todo-p3-test_0017-… 共三個。

## 為什麼 agent 不能直接處理
停止條件由 P4 規定，續行需要使用者在兩條路中擇一（排除這 3 項後再跑，或先補 log 查因再跑）；且 push master 屬使用者授權範圍，未經同意不得做。

## 建議下一步
- 使用者擇一：(a) 排除 0057／0065／0017 後重跑四機 CI；(b) 先在這 3 項補 log（請求前後相機狀態與回應時間）再重跑。
- 決定後續行 P5→P6→P7；P5 前先確認 release 分支 HEAD 與 CI 驗證過的 commit 一致。

```reverify
manual: completion depends on the user choosing how to proceed after run46; no read-only check can tell
```

## 2026-10-25 /auto-project-run 判定：dropped（前提已不成立）

依 [[close-check-rumi-item-20261022-002311-5481-synocam-p1-done-supersedes-e1a7-f2b8-and-lib-uncommitted]]：synocam 第 1 階段已完成並取代本項（該 item 本輪移往 synocam-web-ui-autotest/runtime/items/）。
