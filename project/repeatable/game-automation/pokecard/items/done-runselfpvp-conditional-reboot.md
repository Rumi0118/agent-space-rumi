# `RunSelfPVP(5)`後`RebootRemote()`改成有條件觸發

**狀態**：已完成（O1+O2 GREEN，O3 待下次真實排程驗證）
**記錄日期**：2026-09-20

## 內容

`/project-run`要求先掃描所有待辦、挑影響最大的一項處理，判斷結果是 [done-runselfpvp-unconditional-reboot-workaround.md](done-runselfpvp-unconditional-reboot-workaround.md)——因為它是唯一「不管成功失敗、每次跑完都會執行」的項目（同一晚已觸發3次），跟其他待辦都是條件式/低頻發生不同。

QA計畫審核2輪核准（round1抓到Background排序表格漏列1個待辦項目、O2沒有落實`AGENT.md`P4對`RebootRemote()`異動需要使用者確認的硬性規則）。執行前依P4用`AskUserQuestion`實際跟使用者確認過這個具體改法，取得明確同意後才動手。

修法：把
```python
RunSelfPVP(5)
utility.RebootRemote() # 無條件執行
```
改成
```python
RunSelfPVP(5)
if not common.CheckDailyFinish('daily_reward', "exists"):
    utility.RebootRemote()  # 只在失敗時才重開機
```
沿用MAIN自己在同一個`if`區塊開頭就已經在用的判斷式，不新增邏輯、不改`RunSelfPVP()`函式本身。

執行過程踩到一次已知地雷並自我糾正：`git commit -m "..." -- <pathspec>`會用工作區當下內容（含這個活躍工作目錄裡其他未commit的WIP）覆蓋掉已經用`git hash-object`/`update-index --cacheinfo`隔離好的index，第一次commit意外夾帶了31/19行不相關WIP；發現後立即`git reset --soft HEAD~1`（尚未push，安全）撤銷，改用不帶尾端pathspec的`git commit`重做，最終commit確認只有2 insertions。

commit `36a7f3e`（`game-automation` repo），已push origin+nas，三方HEAD核對一致。

**O3狀態**：尚未發生，需等下次真實排程分別驗證「這輪成功時不再重開機」跟「這輪失敗時仍會重開機」兩種情況。

完整推導過程見 `plans/pokecard-runselfpvp-conditional-reboot/pokecard-runselfpvp-conditional-reboot.md` Evidence 段落。
