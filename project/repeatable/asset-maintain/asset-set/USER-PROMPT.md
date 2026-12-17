# 原始需求（verbatim）

> 逐字保留使用者原話，不改寫、不摘要。新需求 append 在最下面。

---

## 2026-09-08 · session `claudecode-a3`

這邊需要把
R:\claude-skills\02-project\repeatable\asset-maintain\asset-set
完整的機制套用進我們這邊

---

## 2026-09-08（追問澄清）· session `claudecode-a3`

AskUserQuestion：「完整的機制套用進來」具體範圍是什麼？
答：還要把 3 個 skill 本體也更新到 R 的最新版本。

（即：範圍涵蓋 (a) 本治理專案本身的建立、(b) `skills/{asset-set,execute-division,execute-item}` 三個既有 skill 更新到 R 現行版本兩部分。）

---

## 2026-12-18

把環境整理記錄到
https://github.com/Rumi0118/agent-space-rumi/tree/master/project/repeatable/asset-maintain/asset-set
把該做的還沒做的都記錄成 ITEM
這邊還有額外想到的就是

1. Skill 要用新版的 /asset-set 重新整理過
2. 每一個 project 也要用 /project-systematize 整理過
3. https://github.com/Rumi0118/agent-knowledge 資料夾要分類整理
4. https://github.com/Rumi0118/agent-space-rumi/tree/master/project 資料夾也要分類整理
5. 封存的存到 https://github.com/Rumi0118/agent-space-rumi/tree/master/archived
6. 三個 REPO 也要完整備份到 <NAS-SMB>\OldData\Claude_backup
7. <NAS-SMB>\OldData 有很多之前的散亂 claude 做的備份，要整理到 <NAS-SMB>\OldData\Claude-archived，並且避免再次被搞亂

---

## 2026-12-18

agent-framework 與 agent-space-rumi 安裝來源跟狀況
還有現在三個 REPO 等狀況都記錄到 <已停用的舊路徑>\project\repeatable\asset-maintain
並且用 /project-systematize 整理過

（使用者後續指定記錄位置改為本專案。）

---

## 2026-12-18

你給的路徑是 workflow-backup 底下，但它已經停用、解除掛載，之前你也說不要再讀寫它。這份記錄要放哪裡？

會發生這個問題也是因為原本的路徑還保留
要徹底重新整理本地端的資料夾狀況
避免路徑名稱被誤解
這個也做成一個 item 處理

## 2026-12-18（續）

都記錄回專案和 item
接著開始做第一個 item：用新版 /asset-set 重整 Skill

記得我們目的是整理 https://github.com/Rumi0118/agent-knowledge 的 SKILL
