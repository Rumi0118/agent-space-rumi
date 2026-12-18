# F10根因重新定位：不是account1特有問題，是共用process週期性凍結

**狀態**：已完成
**記錄日期**：2026-09-09（續）

## 內容

使用者質疑「可是account2就沒有這個問題，你有交叉比對嗎」——逼出真正的交叉比對。承認之前只看「account1失敗、account2成功」這個不對稱結果就下結論，沒有真的把兩邊時間軸攤開看。

把兩次卡死事件的account1/account2 log依時間交錯重新排列，抓到同一個訊號：整個process（兩帳號log心跳）連續10-11分鐘完全沒有任何活動，空白結束瞬間精準對上account1的`SECONDARY_TIMEOUT`觸發時刻。改判根因：不是account1畫面/region有問題，是整個單執行緒process週期性卡住約10-11分鐘；account1因為每次都比account2早打完戰鬥、更早進入計時保護狀態，剛好被那段凍結吃光額度——是計時器競爭的假象，不是account1真的比較不穩。

查game-scheduler log發現兩次凍結窗口都有`SyncArchive job started`（背景robocopy），可能相關但未證實因果。依使用者指示把「先做跨實體時間軸交叉比對」這個方法分享給Nikke/GF2討論固化——後續三邊討論後在`commands/game-shared-change-guard.md`加了B-1小節（commit`9278171`）。GF2額外驗證「為什麼四次都是account1中獎」是account1每次都比account2早打完戰鬥的確定性原因，不是純運氣。
