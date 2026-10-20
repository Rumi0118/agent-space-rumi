# sgb-spec-gate item 的 /gate-qa 第 3 輪被使用者中止、尚待裁示是否重跑或判非收斂停止

## 現象
1. `agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-spec-gate-20261020/item.md`（已發布 `2344086`）：兩個 branch COMPLETE、自測 `SPEC-GATE-TESTS green=37 red=0`、對 backend v2.18.1 實跑 mismatches=21 且逐條對應主 item AC。/gate-qa 第 1、2 輪各 FAIL，兩輪 no 的題不同。
2. 第 3 輪由使用者中止並指示改為把卡住原因記成待辦：已發布 agent-workspace `asset-maintain/project-running-maintain/items/todo-gate-qa-non-convergent-open-ended-review.md`（`e005d610`，使用者否決「前輪 yes 沿用」後修正於 `6c1a9646`）。
3. 該 item 尚未 `done-` 改名、未封存，STATE.md 列仍為 pending。
4. 重驗方式見下方 block。

## 為什麼 agent 不能直接處理
1. 使用者明確中止第 3 輪，沒有新指示前不能自行再派 /gate-qa。
2. 改 gate／project-run §4／§16／SPEC 屬共享治理檔（agent-framework／agent-workspace SPEC），沒有授權不能動；是否判非收斂停止涉及使用者對成本與收尾的取捨。

## 建議下一步
- 使用者裁示二選一：(a) 待 project-running-maintain 該待辦的方向 1、2、4 落地後，用新的 fresh reviewer 只答 Contract 條款重跑 /gate-qa，PASS 後依 project-run §9 收尾；(b) 依 §16 判非收斂，留交接紀錄後結案為 stop，主 item 的 Plan 以現有紅燈基準進行。
- 相關：[[close-check-rumi-item-20261019-190000-d4a7-token-saving-spec-run-stuck-qa17]]（同型：QA 卡關）。

```reverify
manual: needs user ruling on rerun vs non-convergence stop
```
