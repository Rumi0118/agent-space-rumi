參考 /home/jenkins/agent-workspace/_template /home/jenkins/agent-space-rumi/project 新增 close-check-rumi 專案

可以，f2a6 走治理流程

---

以下併入自原 memory-consolidate 專案（2026-10-29 專案併入 close-check-rumi）：

幫我做一個我個人用的 command /home/jenkins/agent-space-rumi/commands
他會檢查所有機器內的 MEMORY，然後想辦法把所有 MEMORY 規則歸類回 SKILL 或者專案。因為我有四台電腦，每台 MEMORY 不同步做事會有落差，感覺困擾。

幫我 push 到 NAS，然後幫我把這件事情記錄成專案（/home/jenkins/agent-workspace/_template、/home/jenkins/agent-space-rumi/project），之後就用一件一件待辦 ITEM 來分類這些 MEMORY。

2026-10-29：

我想把這個 command 的執行併入 /home/jenkins/agent-space-rumi/commands/close-check-rumi.md 裡面的步驟
把 /home/jenkins/agent-space-rumi/project/[原 memory-consolidate 專案目錄] 專案範圍歸類進 /home/jenkins/agent-space-rumi/project/close-check-rumi
這樣專案項目比較少我注意力比較不會被分散

改成一張計畫表就好，不用每則一個 item

剛刪掉的兩則記憶，要同步到其他三台電腦刪除。
這件事情很難驗證
就不寫了
等各機器跑到 close-check-rumi 應該就會處理到了

2026-12-01（新建 item 須經 /initiative 與 /simply-check 審核）：

close-check-rumi 過程要新建立 item 的部分
我想要之後處理方式也一樣都要經過 
/initiative 和 
/simply-check 審核

2026-12-03（步驟 3 同步後加備份 script）：

幫我在 /close-check-rumi 裡面 sync repo 的步驟在加一個 sync
就是把這四個
/home/jenkins/agent-framework
/home/jenkins/agent-knowledge
/home/jenkins/agent-space-rumi
/home/jenkins/agent-workspace
都備份一份到 \\10.17.173.1\File Storage - Rumi\temp
這個步驟幫我用 script 完成
直接覆蓋上去就可以了，不用做得太複雜

2026-12-03 後續（備份 script 追加）：

先讓他備分成功

幫我修改 script 把 agent-framework.tar.gz agent-space-rumi.tar.gz 再另外多存一分到 \\rumihome.synology.me\download\claude-skills

把命令檔步驟 3 的描述也更新，然後發布

跑一次完整的備份 script 驗證

2026-12-11（close-check-rumi 瘦身）：

/home/jenkins/agent-framework/commands/close-session-check.md 還有那些部份可以做成 script 省 token 的 /home/jenkins/agent-space-rumi/commands/close-check-rumi.md 只是上面那個再套一層 差異這麼大並不合理

整個流程我沒有強制要求順序
把它整理成省 token 可以確實跑完的樣子就可以了
你提給我的建議和做法實際執行前用 /initiative 以及 /simply-check 檢查
一般問題自行排除，有需要裁決的用 ASK 口語化問我

2026-12-11 後續（步驟 6 範圍縮小）：

改成把 close-check-rumi 的專案分類
只限於處理這一次 close-check-rumi 建出來的新 item
這樣其他地方就不用動了
也省 token

2026-12-11 後續（新 item 檔名規則補記出處；步驟 6「新 item 檔名一律為 `items/close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4 位隨機 hex>-<slug>.md`」）：

問：close-check-rumi 新 item 的檔名要用「時間戳＋4 位亂碼」，這條規則沒有記到你的原話。它是 10/8 為了解決多個 session 同時開 item 撞號（item 47/60/61/62）加的，當時的 item 94 寫「由使用者裁示」，但沒留你說的話，所以 /simply-check 判它沒出處。這條要留著並把你這次的回答記成出處，還是刪掉？
答：留著，記成出處（建議）

2026-12-11 後續（拿掉步驟 2 MEMORY 快照上傳）：

這個可能要改
因為整個機制都還不明朗
我的目標是把本地端的 MEMORY 有需要留存的全部都轉成 SKILL
避免多台電腦行為不一致，不過這個是個人項目
幫我先把它紀錄成一個 item 在 /home/jenkins/agent-space-rumi/project/space-install
然後把步驟二拿掉
之後再來考慮怎麼處理這件事情
