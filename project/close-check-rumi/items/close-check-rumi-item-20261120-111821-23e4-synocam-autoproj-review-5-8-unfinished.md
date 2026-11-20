# 2026-11-20 synocam-web-ui-autotest 的 /auto-project-run review 停在 review-7：review-5 的執行指示、9 組合併、範圍外搬移與 review-8 輸出都未完成

## 現象

2026-11-20 在 10206-DT-016 對 `/home/jenkins/agent-workspace/synocam/synocam-web-ui-autotest` 跑 `/auto-project-run` review 模式，做到 review-7 時 session 收尾，下列項目都還沒完成：

- review-5：`list_runnable.py` 回報 44 個 `SKIP no-instruction` 的 item（`RUNNABLE-COUNT 7`），都還沒寫 `## 執行指示`。例如 `runtime/items/todo-acc2-bc800z-0058-ssh-banner.md`。
- 9 組合併候選尚未合併：
  - test_0069＋0071＋`todo-phase4-fc600-fisheye-probe`
  - test_0002＋0009
  - run67 拆開
  - acc2-dc-0066＋acc2-bc800z-0058
  - test0006-stream2＋acc2-cc-legal-bitrate
  - p3-0061～0064
  - p3-0035／0040／0041
  - `todo-result-check-20261019-rule-interpretation` 併入 `todo-result-check-20261019-coverage-gaps`，rc-20261015 同樣併入 rule-interpretation
  - 7 個 close-check-rumi 來源的 item 合成一張總表
- 範圍外候選（應搬到所屬專案）：`result-check-move-to-agent-knowledge-checklist`、`todo-auto-project-run-self-test-item-scope-ownership-red`。另有兩項存疑：`jenkins-trigger-poll`、`wiki-page`。
- review-8 的輸出還沒寫。
- 本輪 session 摘要見 agent-workspace `00-SNQ-wiki/inbox/session-20261120-closecheck-synocam-autoproj-review.md`（commit 3e34f4e1）。

```reverify
check: nas ls /home/jenkins/agent-workspace/synocam/synocam-web-ui-autotest/runtime/items
still-true-if: contains todo-result-check-20261019-rule-interpretation.md
check: nas grep -c 執行指示 /home/jenkins/agent-workspace/synocam/synocam-web-ui-autotest/runtime/items/todo-acc2-bc800z-0058-ssh-banner.md
still-true-if: contains 0
```

## 為什麼 agent 不能直接處理

收尾 session 不能再接續 review 本體：review-5 要逐項讀 44 個 item 才能寫執行指示；合併與範圍外搬移會改動測項的歸屬和內容，要由 `/auto-project-run` 的 review 步驟依序處理。兩個存疑項也還沒判定。這些都超出收尾 command 的範圍。

## 建議下一步

1. 另開 session 跑 `/auto-project-run /home/jenkins/agent-workspace/synocam/synocam-web-ui-autotest`，從 review-5 接續做下去。
2. 依上列清單逐組合併，用 [[project-run]] 的 `archive_item.py` 封存被併掉的 item。
3. 範圍外兩項搬到所屬專案；存疑兩項在 review 中判定歸屬。
4. 寫 review-8 輸出，再跑 `list_runnable.py` 確認 `SKIP no-instruction` 歸零。
