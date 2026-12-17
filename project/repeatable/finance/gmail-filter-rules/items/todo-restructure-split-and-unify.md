# 重整篩選器：拆條、11.新聞 已讀

**狀態**：todo｜2026-12-01 建立

## 背景（XML 備份實測）
單條字數上限被逼近：#17 1345、#38 1155、#27 1092、#28 1081、#35 999。上限確切值未驗證。

## 要做
1. 逼近單條字數上限（U8）的篩選器拆條整理（G3）。
2. 11.新聞：確定是新聞/廣告內容者統一已讀（U6，條件式）；哪幾條算此類待使用者確認（#17 #52 現已讀；#35 #38 #55 現未已讀）。
3. 列出逐條「改前 → 改後」清單給使用者確認。

## 完成條件
清單經使用者確認並套用；套用後內容與清單一致。改動前依 U1 匯出 XML。

## 2026-12-08 11.新聞 #35 #38 #55 信件判讀（只看主旨，未開信、未改 Gmail）
- #55：推銷／電子報（clickability、hbrtaiwan 活動信、gu-global、nutraville）；pinealxt 搜尋未回結果，未確認。
- #38 有重要通知：servicepromotion@transglobe.com.tw、flickrteam@arrow.flickr.com、paypal@mail.paypal.com（已裁示維持原樣）。看不出：canalplus-maurice.com、mc-vision.net。其餘有來信者為純新聞／廣告。
- #35 有重要通知：Service@mhu.taipeifubon.com.tw、FCB@news.firstbank.tw、epaper@mail01u.yuantabank.com.tw、services@org1-mailhunter.standardchartered.com.tw。多為廣告但有舊公告：citibank@emailapps.globalcommon.citi.com、hello@e.happycashcard.com.tw。看不出：asus.com（僅一封俄文主旨）。其餘有來信者為純新聞／廣告。
- 無來信的寄件者未判讀（垃圾桶／垃圾郵件未搜）。

### 2026-12-08 判讀明細（補上列摘要）
**#55**：clickability＝澳洲 NDIS 電子報（2026）；event-news@mail.hbrtaiwan.com＝活動／訂閱推銷（2026）；gu-global＝優惠券到期提醒（2025）；nutraville＝健康／理財類疑似垃圾行銷（2025）。

**#38 有來信 27、查無 14**
- 純新聞／廣告 22：ntd-service@ap.ntdtv.com、marketing-tw@mail.sony.tw、chanchao_edm@e-mail.chanchao.com.tw、greenpeace.org、no_reply@email.mindmanager.com、no-reply@mail.ncku.edu.tw（校友電子報）、news@updates.ubisoft.com、asuswebstorage.com、info.hbrtaiwan.com、email@edm.uniqlo.tw、donotreply@zeczec.com、taiwan@tw.mkt.samsung.com、edm.sony.com.tw、crm_asia@samsung.com、no-reply@daily.techbang.com、edm.techbang.com、service@regentint.com.tw、jkosapp@jkos.com、hiyesmarketing@gmail.com、hbrtaiwan@epaper.cwgv.com.tw、edm.user@u-shopping.com.tw、news.nianticlabs.com。
- 混合：全球人壽（客服中心搬遷／保戶權益與交易安全／更新密碼／櫃檯零現金繳款）、flickrteam（2026 Data Security Incident Notice）、paypal（帳戶活動、爭議款，2022）。
- 看不出：canalplus-maurice（寄給他人名字的促銷，2026 一封 AVIS IMPORTANT）、mc-vision（2024 多封 IMPORTANT，未開）。
- 查無：no-reply@sonymobile-promotion.com、MKT@asuswebstorage.com、sub1@cw.com.tw、service@asuswebstorage.com、mail.benesse.com.tw、help@eobot.com、no-reply-contacts@flickr.com、service@mail01u.yuantabank.com.tw、CTI_Service@yuanta.com、crm.marketing@samsung.com、hello@email.shopback.com.tw、deals@email.shopback.com.tw、onlineservice@cht.com.tw、ec_events@transglobe.com.tw。

**#35 有來信 18、查無 18**
- 純新聞／廣告 11：sogo.com.tw、greentw.greenpeace.org、mgplay.com.tw、cmoney、ec-system@mm.gu-global.com、visa@mailmall.post.gov.tw、gvm.tw、contact@info.foodpanda.hk、new@applemusic.com、gvm@epaper.cwgv.com.tw、epaper@rutenedm.com.tw。
- 混合：富邦（帳單出帳、繳款截止、信用卡重要通知）、一銀（約定條款修訂、繳款截止日、保險公司變更）、元大（舊版行動銀行終止、權益調整）、渣打（御璽卡權益通知）。
- 舊公告：citibank@emailapps.globalcommon.citi.com（2023 含星展網銀預先註冊）、hello@e.happycashcard.com.tw（2022 終止業務公告）。
- 看不出：asus.com（僅一封俄文主旨）。
- 查無：epaer@mail.yuantabank.com.tw、news.spotifymail.com、hello@spotify.com、angel008300@crm945.com、gpea.hk@act.greenpeace.org、support@photobucket.com、edm@rutenedm.com.tw、mailerd@books.com.tw、market@asuswebstorage.com、replies@t.logmein.com、info@gomaji.com、no_reply@mindjet.com、mailperformance@aasi.espmp-agfr.net、em.feedly.com、reply@pub.zinio.com、no-reply@yahoo.com.tw、info@mkt.samsung.com、noreply@mi.com。

**既有已讀新聞寄件者（XML entry 16／51／62）查無的 40 個**：feedblitz@mail.feedblitz.com、30@cwgv.com.tw、xuite.net@xuite.net、yam@tracking.edm.yam.com、donotreply@photobucket.com、edm@ebp.eracom.com.tw、newsletter@mail.mobile01.com、gpea.tw@act.greenpeace.org、hbrtaiwan@cwgv.com.tw、service@mail.grad.ncku.edu.tw、admin@591.com.tw、support@lastpass.com、service@goyourlife.com、visa@edm.post.gov.tw、info.mts.tw@gmail.com、gvm@cwgv.com.tw、invmail.tp@blood.org.tw、greenpeace.tw@mailing.greenpeace.org、service@mail.ntch.edu.tw、service@9ta.com.tw、ezding@ezding.com.tw、wundermail@wunderlist.com、PlayStation@eu.playstationmail.net、msn@e.microsoft.com、service@joinbao.com、windows@communication.microsoft.com、mailings-noreply@teamviewer.com、noom-coach@newsletters.noom.com、service@mh.taipeifubon.com.tw、edm.firstbank.tw、Citibank@emailapps.apac.citi.com、MMA@edm.mma.com.tw、bank.csc@ebmail.chinatrust.com.tw、no-reply@flipboard.com、news@wt9.ecrm.com.tw、informationservices.hsbcdirect.com.tw、goldenmind@newermail.com、epaper.kgibank.com、epaper@mail.yuantabank.com.tw、news@tt4.ecrm.com.tw。
