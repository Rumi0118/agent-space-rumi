> /home/jenkins/agent-space-rumi/project 裡面幫我建立一個 project 叫做 space-install
> 負責處理 /home/jenkins/agent-space-rumi/install 的疑難雜症
> 參考
> /home/jenkins/agent-workspace/_template

## 2026-10-28（/auto-project-run synology-agent-script-maintain 負責範圍檢查）

> local-queue 到 /home/jenkins/agent-workspace/asset-maintain/token-saving
>
> auto-project-run 到 /home/jenkins/agent-space-rumi/project/space-install
> 並且幫我這個專案的管轄範圍幫我加上 /home/jenkins/agent-space-rumi/commands/auto-project-run.md

（追問「這個專案」指哪個，答：「space-install（建議）」）

## 2026-12-08（synology-git-backend 讀不到 repo）

> 把你上面遇到的synology-git-backend問題記錄到 item
> /home/jenkins/agent-space-rumi/project/space-install
> 在 space-install 的時候解決
> 目標是讓這個問題不要在發生

2026-12-11（MEMORY 轉 SKILL，記成 item；同時拿掉 /close-check-rumi 步驟 2）：

這個可能要改
因為整個機制都還不明朗
我的目標是把本地端的 MEMORY 有需要留存的全部都轉成 SKILL
避免多台電腦行為不一致，不過這個是個人項目
幫我先把它紀錄成一個 item 在 /home/jenkins/agent-space-rumi/project/space-install
然後把步驟二拿掉
之後再來考慮怎麼處理這件事情
