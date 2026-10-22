# synocam-web-ui-autotest 第 2 階段（Jenkins 入口）停在設計階段，等使用者決策後由 opus session 接手

## 現象
- round-20261022a 完成 P1 唯讀調查與 p2 設計草案，P3（patch、本地 commit、p3-diff.patch）、REPORT.md、RESULT-CHECK 更新、jenkins-maintain RESUME 追加尚未做；JenkinsScripts 未 push、Jenkins 未建 job。證據：`agent-workspace/synocam/synocam-web-ui-autotest/runtime/round-20261022a/rc/p1-survey.md`、`rc/p2-design.md`、`runtime/items/todo-phase2-jenkins-entry.md`。
- 使用者已決策六項（沿用 SynoCam-CI 與 release-test 機器、不改 DS725p 路徑假設、lib 只用 origin 既有版本、SEND_MAIL 預設 Yes、不做排程、機器清單沿用）；Jenkins 與 DS725p 環境脫鉤。p1-survey.md 的 c 節與 item 的「阻礙」章節因混談兩邊環境已 stale（item 已註明）。
- 待查證：release-test 在 agent 上如何裝 lib（是否需改 master 的 jenkins_job.yml）、PROJECT_NAMESPACE、RUN_OPT 預設、device_version／pkg_version；待使用者決定：驗證標準、MAIL_LIST、timeout。

```reverify
check: git -C /home/jenkins/agent-workspace log --oneline -3 -- synocam/synocam-web-ui-autotest/runtime/round-20261022a/rc/p3-diff.patch
still-true-if: empty
```

## 為什麼 agent 不能直接處理
- JenkinsScripts push 與在 Jenkins 建 job 需使用者明確同意；驗證標準與 MAIL_LIST 屬使用者決定；使用者要求由另一個 opus session 接手。

## 建議下一步
- 由 opus session 依 item 內接手 prompt 執行：唯讀查證未知項 → 補完 p2-design.md → P3 → 停下等「push 吧」。
- 此外 jenkins-maintain `runtime/RESUME.md` 第 4 項（寄信）字樣已 stale（build 80 已 Send mail success），接手時一併更正。
