# 佇列狀況網頁的 Office 登入憑證需要使用者本人設定（Posh-SSH、set-cred、帳號）

來源：2026-11-24 session（佇列即時狀況網頁 http://10.17.173.1/Rumi_tmp/queue-status/，背景匯出搬到 10.17.173.1）。

## 現象

佇列即時狀況網頁的背景匯出要用 Office 登入資料讀取佇列試算表。credential-security 的登入流程還差三件事，必須由使用者本人完成：
1. 在執行機安裝 Posh-SSH 模組。
2. 本人執行 set-cred 輸入密碼（存成 SecureString store）。
3. 提供要使用的帳號名稱。

在這之前，背景匯出無法用正式憑證登入。

```reverify
manual: needs user to install Posh-SSH, run set-cred and supply the account
```

## 為什麼 agent 不能直接處理

依使用者設定的安全限制：agent 不輸入、不接收、不轉述明碼；密碼只能由使用者本人執行 set-cred 輸入；不得寫程式把 SecureString 轉回明碼或印出；store 檔不進 git clone、不複製到其他機器；Office 登入資料只限這個網頁使用（可放在 10.17.173.1）。安裝模組與選帳號也需要使用者決定。

## 建議下一步

使用者本人：安裝 Posh-SSH → 執行 set-cred 輸入密碼 → 告知帳號。之後由 agent 驗證背景匯出能登入並更新 status.json，再以 token-saving-check ts-12 比對網頁 status.json 與佇列試算表 tid=2 一致。
