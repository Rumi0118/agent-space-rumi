# 清理PokeCard.py塞爆的Contract修復長註解

**狀態**：已完成
**記錄日期**：2026-09-14（續）

## 內容

使用者直接指出PokeCard.py累積很多近期修bug留下的超大行內註解（單一區塊15-30行），要求精簡，並要求先確認有沒有既定慣例。找到既定慣例：`sikulix-maintain-method/agent/PROJECT.md`「方法論1：Contract修復的程式碼註解紀律」（同一天稍早由這次抱怨催生建立）。

工作區本來就有一份未commit的WIP（`pool_target`等6組差異，19行增刪）。用「HEAD快照+scratchpad編輯+純文字diff核對」手法：在正式檔案上做16處註解精簡，同時在HEAD快照上重放同一組替換，用diff核對兩者差異剛好等於原始WIP，確認可以乾淨分離，把「HEAD+精簡」版本commit（`a5c46bf`，只含註解精簡不含WIP），commit後把完整版WIP複製回工作區。

精簡範圍（16處，1508→1345行）：全部收斂成一行`# plans/<contract>（日期/commit）：<摘要>`格式。刻意不清理：檔案開頭候選樣板圖清單、檔案底部手動模式切換區塊——這兩類是刻意保留的歷史候選/手動開關慣例，不是Contract修復敘事。同步建立`agent/PROJECT.md`「Contract修復索引」表格（14筆）。

驗證：`grep -c "^def "`確認函式數量精簡前後一致（49個）。純文件層面改動，不需要O3驗證。
