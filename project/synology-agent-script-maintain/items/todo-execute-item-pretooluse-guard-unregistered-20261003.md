# 待辦：execute-item 的 PreToolUse `allowed_paths` 守門規則從未註冊進 `settings.json`/`settings.local.json`

## 現象

`execute-item` 的設計假設存在一道 PreToolUse hook 守門規則，依 `allowed_paths` 限制每次派工只能
動到指定範圍內的檔案；但實際檢查 `settings.json`／`settings.local.json`，這條 matcher 從未被
註冊生效——守門規則只存在於設計文件/說明文字裡，執行期並無任何攔截在運作。

來源：`agent-workspace/asset-maintain/execute-item-tdd-maintain/items/todo-pretooluse-guard-not-
registered.md`（`/project-systematize` 整理 `execute-item-tdd-maintain` 時發現並完整記錄的既有
項目，本筆為 Session 收尾要求規則 1 轉錄登記，非重新調查）。

## 為什麼是「不需要 LLM 判斷的固定動作」

這是單純的設定檔補登：把既有、已設計好的 matcher 規則字面寫進 `settings.json`／
`settings.local.json` 對應欄位，屬機械性配置編輯，不涉及判斷或裁量——符合 Session 收尾要求規則 1
「Intent 2 中不需要 LLM 介入的固定動作」的定義，故立即加入本待辦列表存查，不等使用者回覆。

**注意**：「加入待辦」只是記錄這個動作存在，不等於「動手把 matcher 寫進去」已經執行——後者仍需
使用者另外裁示是否、何時、以何種內容註冊這條規則（例如 `allowed_paths` 的實際範圍定義需要人工
確認）。

## 建議下一步

使用者裁示後，依 `execute-item-tdd-maintain` 項目原文的規格補上對應 matcher 設定；詳細規格與
驗收標準請見來源項目全文 `agent-workspace/asset-maintain/execute-item-tdd-maintain/items/
todo-pretooluse-guard-not-registered.md`，本筆不重複展開。
