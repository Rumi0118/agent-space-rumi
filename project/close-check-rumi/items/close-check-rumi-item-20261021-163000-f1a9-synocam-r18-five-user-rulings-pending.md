# synocam-autotest r18 收尾：五項需使用者價值裁示的事項（第 90 列次數、D 文字、混合 commit、release_counter log、鎖 log 缺口）

## 現象
r18（round-20261021b，REPORT 已發布於 agent-workspace `synocam/synocam-web-ui-autotest/runtime/round-20261021b/REPORT.md`）完成後留下五項尚未決定的事，全部不影響已完成的內容，但各自阻擋下一步：
1. 第 90 列 D2 要求 times=7；test_0031 迴圈 timeout 為 60 秒，7 次錯誤登入放不進去，且硬規則 4 禁止加大 timeout。需使用者決定是否授權特例。
2. 第 144／145／150～152 列的 D 文字（原始 checklist，agent 不寫）與程式實際行為不一致（程式較嚴格）。需決定 D 是否改成與程式一致。詳見 `runtime/round-20261021b/items/todo-d-text-vs-code-mismatch.md`。
3. r17 commit 1419a50 把 0059 的 diag 呼叫混進修復 commit，helper 只在 diag commit；依現歷史直接推送測試 repo 會 NameError。P9 rehearsal（`rc/p9-push-rehearsal.md`）已手動拆除。需決定推送前是否以 rehearsal 內容為準。測試 repo（dev，HEAD 01836f7 之下共 7 個 r17／r18 本地 commit）依規定未推送。
4. `svs_slot.py` 的 release_counter log 是否保留。
5. run42 驗收第 2 項只部分達成：FileCountingSemaphore（sem_lock_SVS、sem_lock_stack_ip、bootstrap）只有等待 log，沒有取得／釋放 log（lib 不可由 AI commit）。需決定是否允許在測項側補 log-only 的取得／釋放紀錄。
另外 01836f7（第 89／112／114 列程式變更）於 run42 之後才併入 dev，尚未經 CI 驗證，下一輪 CI 才驗。

## 為什麼 agent 不能直接處理
1 涉及硬規則 4 的例外授權，agent 不得自行加例外；2 的 D 屬原始 checklist，agent 不得寫；3 涉及推送測試 repo（硬規則：未經同意不推）；4、5 是新增程式／log 的範圍決定，且 5 涉及公司規定 AI 不得 commit 的 lib 周邊。

## 建議下一步
- 使用者審閱 REPORT 末節「待使用者裁示／開放項」後逐項回覆；回覆後記入 `agent/DECISION.md`（D010 起）。
- 下一輪（r19）CI 以 `tools/launch_ci.sh` 四機執行，驗證 01836f7。

```reverify
manual: decisions of the user, not machine checkable
```
