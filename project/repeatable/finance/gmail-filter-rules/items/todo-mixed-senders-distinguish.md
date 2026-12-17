# 混合寄件者：蒐集如何區分重要信與行銷信

**狀態**：蒐集完成（唯讀），結論已記；不建規則（U4）｜2026-12-01 建立、2026-12-02 蒐集

## 使用者裁示（U4，原話見 requirements-raw.md）
同時寄重要信與行銷信的寄件者：先不動，先想辦法蒐集怎麼樣不會擋到重要的信；有這種狀況都用這個前提去做。

## 結論與證據（Gmail 搜尋 in:anywhere，2026-12-02）
**Anthropic（from:anthropic.com OR claude.com，32 封）— 能用寄件地址區分**
- 行銷：`no-reply@email.claude.com`（16 封：Claude Code 週報、guest pass、guide）。
- 該留：`invoice+statements@mail.anthropic.com`（5 封收據）、`card-expiring@mail.anthropic.com`（付款資訊更新）、`no-reply-<隨機id>@mail.anthropic.com`（9 封：登入連結、安全警示、訂閱確認、下載連結；id 每種不同，不能用完整地址比對）。
- `notice@email.anthropic.com`（1 封）：未判斷內容。
- 因此只針對 `no-reply@email.claude.com` 單一地址才不會擋到重要信；不可用 anthropic.com 網域。

**Microsoft（from:microsoft.com，48 封）— 多數屬重要信，行銷極少**
- 重要：account-security-noreply@accountprotection.microsoft.com／@account.microsoft.com（安全驗證碼、資訊已新增，23 封）。
- 服務條款通知：msa@communication.microsoft.com（3 封「使用規定更新」）、email@microsoft.microsoft.com（2 封更新條款）。
- 其他：no-reply@microsoft.com 15 封「每日排程」（2019–2023）、email@onedrive.microsoft.com 3、outlook@communication.microsoft.com 1、hotfix@microsoft.com 1（內容未判讀）。
- 未見明確行銷信；不建議規則，維持不動。

## 完成條件
每個混合寄件者有「能/不能區分」結論與證據：Anthropic＝能（用 no-reply@email.claude.com）；Microsoft＝無需處理。是否採用由使用者裁決。

## 2026-12-08 新增混合寄件者（只看主旨；依 U4 不排除、不改標已讀）
- 富邦 Service@mhu、一銀 FCB@news、元大 epaper@mail01u、渣打 org1-mailhunter、全球人壽 servicepromotion、flickrteam、paypal：廣告與帳單／條款／安全通知同一地址。
- 已在「自動已讀＋略過收件匣」篩選器內的 4 個也含通知：*@informationservices.hsbc.com.tw、do-not-reply-support@lastpass.com、*email.decathlon.tw、*@blood.org.tw。現有已讀設定未改。
- 用主旨或其他條件能否區分：未驗證。
