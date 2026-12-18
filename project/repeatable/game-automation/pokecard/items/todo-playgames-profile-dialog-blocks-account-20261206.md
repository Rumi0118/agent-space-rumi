# TODO — 「建立 Play Games 個人資料」視窗蓋住遊戲，腳本沒有處理（2026-12-06）

## 現況（純事實，log＋截圖）

- 2026-12-06 清單抓圖單跑（`PokeCardWheelCap`）：02:38 啟動 account1 遊戲；02:46 account1 停在 Google Play 遊戲的「建立 Play Games 個人資料」視窗（鈕「取消」「登入帳戶」），`Enter_battle` 失敗。證據：[evidence-playgames-profile-dialog-20261206/0246_dialog.png](evidence-playgames-profile-dialog-20261206/0246_dialog.png)。
- 同時間 account2 在遊戲標題畫面，沒有這個視窗。
- 02:48 手動點「取消」→ 視窗關閉，回到遊戲標題畫面（[0248_after_cancel.png](evidence-playgames-profile-dialog-20261206/0248_after_cancel.png)）。沒有建立任何資料。
- 出現原因未知；是否之後啟動遊戲還會再跳，未知。

## 程式碼對照

- `BackTitle` 的對話框清單（`BackTitleClickIf` 那組）和關分頁清單都沒有這個視窗。

## 建議做法

- 「取消」（不建立個人資料）。「登入帳戶」不由腳本點。
- 另建函式：看到標題字（`playgames_title_text.png`）才點同一帳號 region 內的「取消」（`playgames_cancel_btn.png`）；沒看到則流程不變。樣板圖已從 02:46 畫面裁好放在證據資料夾。
- 確認事件：log 記到點擊＋點擊後視窗消失；確認前不寫已修復。

## 目前進度（2026-12-06）

- 離線比對：兩張樣板圖在 4 張有視窗的截圖上都是 1.000，另 5 張沒有視窗的截圖沒有命中。
- 處理函式只寫在測試副本，**正式 `PokeCard.py` 沒有**。後續單跑沒再跳出這個視窗，所以沒有 live 樣本。
- 下次跳出時才接：另建函式如下，接到 `BackTitle` 的路徑後實跑確認。完整測試副本封存於 `<NAS-SMB>\OldData\game-fix\pokecard\2026-12-06\PokeCardWheelCap.sikuli`。

```python
def PlayGamesCancelNew(acc):
    region = acc["region"]
    if not region or not region.exists(Pattern("playgames_title_text.png").similar(0.85), 0):
        return False
    r = common.pic_click(Pattern("playgames_cancel_btn.png").similar(0.85), region=region, method="find")
    common.write_log('PlayGames profile dialog -> cancel ret={}'.format(bool(r)))
    wait(2)
    return bool(r)
```

## 2026-12-08 `/game-fix --all pokecard`：接進 `BackTitle`

- `PlayGamesCancelNew(acc)` 接在 `BackTitle` 的 `TitleTapNew` 之前。
- 上面那段草稿用 `method="find"`，只找不點；接入版改成 `method="wait", sec=5`，log 帶 `click=` 與 `still=`，並加 `#DBG` 截圖 `*_PlayGamesDlg`。
- 樣板離線比對：4 張有框截圖 1.000，另 5 張無框 0 命中。
- 確認事件：log `PlayGames profile dialog -> cancel click=True still=False`。尚未遇到，不能說已修復。

## 2026-12-08 23:40–23:52 單跑
- 含本次改動的 `BackTitle`（`ERROR_DIALOG_PAIRS`、`PlayGamesCancelNew`）兩帳號跑完無例外。錯誤框／Play Games 框這次沒跳出，點擊本身仍待自然發生。
