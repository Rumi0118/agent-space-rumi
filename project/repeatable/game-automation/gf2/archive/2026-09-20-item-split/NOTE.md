# 項目拆分封存（2026-09-20）

`todo-market-weekfree-not-found-mon-thu.md` 依 `sikulix-maintain-method` 方法論5（同時間出現的多個症狀，分開記錄成獨立項目，不要編成單一因果故事）拆分成兩份獨立文件，內容完整保留、無遺漏：

- 09-14~09-17（重構前）連續找不到免費項目、成因未知的原始謎團 → `../../items/todo-market-weekfree-mon-thu-reset-logic-unknown.md`（仍是待辦，未解）
- 09-18 FLOW 重構 + 09-19 自己造成的回歸 + `/project-run` Contract 修復 → `../../items/done-market-weekfree-flow-check-regression-fix.md`（已完成，O3 待真實驗證）

拆分原因：這兩者是**不同機制**（一個是重構前舊碼的未知成因，一個是重構後新碼的已知回歸），原檔案雖然已經在文字裡明確排除因果關聯（「這是新的、由 09-18 那次 FLOW 重構自己造成的回歸，不是延續 09-14~09-17 那個原始謎團」），但同一份檔案混合「一個已解決／一個未解決」兩種狀態，會讓 `STATE.md` 索引表無法用一列對應一個機制，容易誤以為兩者已經一起結案。

本檔案（原始 `todo-market-weekfree-not-found-mon-thu.md`）用 `git mv` 保留於此，非刪除，供回溯查證。
