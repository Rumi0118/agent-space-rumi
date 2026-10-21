# synocam-web-ui-autotest 第 1 階段已完成，取代 e1a7／f2b8 兩筆待辦；三個 lib 庫仍有未提交變更

## 現象
- round-20261021e 已完成第 1 階段：origin/master＝0bbb453（保留 44／排除 32），run47 四機全綠，試算表 0045／0035 等列已搬（第 122 列保留列未動）。證據：`synocam/synocam-web-ui-autotest/runtime/round-20261021e/REPORT.md`、`rc/p4-push-verify.txt`、`rc/sheet-verify.txt`。
- 因此待辦 `close-check-rumi-item-20261021-190000-e1a7-synocam-p1-run46-new-fails-master-not-pushed` 與 `close-check-rumi-item-20261021-190100-f2b8-synocam-p1-sheet-rows-0045-0035-not-moved` 描述的現象（run46 新失敗、master 未推送、0045／0035 列未搬）已不成立；但兩者的 reverify 是 manual，依規則不自行封存。
- CI 工作樹（`/home/jenkins/SynoCam/source/` 下 python-synocamlib、python-synowebapi、python-synodeploy）仍有未提交變更，本 session 依公司規定未 commit。
- 本機 scratch（`C:\AI_cowork\scratch\p5`、`scratch\p7`、`tmp\r21e`）留有本輪的試算表操作 script 與備份；備份與證據已在遠端 round-20261021e/rc。

```reverify
check: git -C /home/jenkins/SynoCam/source/python-synocamlib status --short
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理
- e1a7／f2b8 為 manual reverify，規則要求一律保留，不得自行封存。
- 三個 lib 庫的 commit 屬公司規定（禁止 AI commit python-synocamlib／synowebapi／synodeploy），必須使用者自行提交。
- scratch 內的 script 是否值得保留給第 3 階段（修試算表）屬價值取捨。

## 建議下一步
- 確認 e1a7、f2b8 已解決後，將兩筆封存到 `archive/` 並於 STATE.md 標已解決（依據：上述 REPORT.md）。
- 使用者自行在 DS725+ 檢視並提交三個 lib 的變更。
- 第 3 階段開始前，決定 scratch\p5 的 sheet.mjs、apply.mjs 等是否收進專案（`agent-workspace/synocam/synocam-web-ui-autotest/` 的工具區）或刪除。
