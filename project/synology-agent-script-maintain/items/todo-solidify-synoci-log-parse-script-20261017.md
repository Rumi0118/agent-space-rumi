# todo：把「解析 SynoCI log 的失敗項／鎖等待／run 間差異」固化成通用腳本（2026-10-17）

## 現象
synocam round-20261016c 到 round-20261017b 這幾輪，每個 run 都要重新手寫 `parse_run.py`、`x30.py` 來整理四機的失敗項、耗時、鎖等待、前一個 run 的差異，都放在 scratch，換 session 就不在了，每次重寫耗費 token。這是不需要 LLM 判斷的固定動作。
- 重驗方式：`ls /home/jenkins/agent-workspace/synocam/synocam-web-ui-autotest/runtime/round-20261017b/parse_run.py` 可看到我寫過的版本；固化後 `ls` 應在 skill 的 script 目錄找到通用版。

## 為什麼 agent 不能直接處理
close-session-check 規定「加入待辦」與「動手固化」是兩件事，固化要不要做、放哪個 SKILL（synocam 專案內或 synology-agent-script）需使用者裁示。

## 建議下一步
以 `runtime/round-20261017b/parse_run.py` 為雛形，抽成接受 log 目錄與前一個 run 目錄的腳本，輸出四機總表、失敗項、`waited X s` 鎖等待與差異表。放置位置由使用者決定。
