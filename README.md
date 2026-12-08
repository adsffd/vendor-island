# 廠商島

一張島嶼地圖,讓廠商各自認領一塊地、建立自己的檔案。
網站本身是靜態網頁,放在 GitHub Pages 上;資料與登入由 Supabase(免費方案即可)提供。

檔案:

| 檔案 | 用途 |
|---|---|
| `index.html` | 網站本體(地圖、名錄、表單) |
| `config.js` | 填入你的 Supabase 網址與金鑰 |
| `schema.sql` | 建立資料表與權限規則,只要執行一次 |

## 一、建立 Supabase 資料庫(約 5 分鐘)

1. 到 https://supabase.com 註冊並按 **New project**,名稱隨意,區域建議選 Tokyo 或 Singapore。
2. 專案建好後,左側選 **SQL Editor** → **New query**,貼上 `schema.sql` 全部內容,按 **Run**。
3. 左側選 **Project Settings → API**,複製:
   - **Project URL**
   - **anon public** key
4. 打開 `config.js`,把這兩個值貼進去取代 `YOUR-PROJECT` 與 `YOUR-ANON-KEY`。

> anon key 是設計給前端公開使用的,放在網站上沒問題。**不要**使用 service_role key。

## 二、放上 GitHub Pages

1. 在 GitHub 建立一個新的 repository(例如 `vendor-island`),設為 Public。
2. 把這個資料夾的 `index.html`、`config.js`(以及 README、schema.sql,可有可無)上傳到 repository 根目錄。
   網頁上傳:repository 頁面 → **Add file → Upload files**,拖進去後按 **Commit changes**。
3. 到 repository 的 **Settings → Pages**:
   - Source 選 **Deploy from a branch**
   - Branch 選 **main**、資料夾 **/(root)**,按 **Save**。
4. 等一兩分鐘,頁面上方會出現網址,類似 `https://你的帳號.github.io/vendor-island/`。

## 三、設定登入連結的回跳網址

廠商用 Email 登入:輸入信箱 → 收到登入連結 → 點了就回到網站並完成登入,不需要密碼。

1. Supabase 後台左側選 **Authentication → URL Configuration**。
2. **Site URL** 填你的 GitHub Pages 網址(例如 `https://你的帳號.github.io/vendor-island/`)。
3. **Redirect URLs** 也加入同一個網址,按 Save。

> Supabase 內建的寄信服務每小時只能寄少量信件,適合測試與小規模使用。
> 廠商多的話,到 **Authentication → Emails → SMTP Settings** 接上自己的寄信服務(例如 Resend、Gmail SMTP)。

## 四、把自己設成管理員(可刪除任何一筆)

1. 先在網站上用你的 Email 登入一次。
2. Supabase 後台 **Authentication → Users**,找到你的帳號,複製 **User UID**。
3. 到 **SQL Editor** 執行(換成你的 UID):

```sql
insert into public.admins (user_id) values ('貼上你的-User-UID');
```

重新整理網站後,你在任何廠商檔案上都會看到「刪除」按鈕。

## 常見問題

- **頁面顯示「尚未設定 Supabase」**:`config.js` 還沒填,或上傳的版本不是填好的那份。
- **出現「permission denied for table vendors」**:舊版 schema.sql 少了授權,到 SQL Editor 執行 schema.sql 裡以 `grant` 開頭的四行。
- **點了登入連結卻回到 localhost 或錯誤頁**:檢查第三步的 Site URL 與 Redirect URLs。
- **想改分區、地塊數量或類別**:在 `index.html` 裡找 `const Z=`(分區與地塊排列)和 `const CATS=`(類別)。
- **也可以放在 Cloudflare Pages 或 Netlify**:直接上傳整個資料夾即可,第三步的網址換成新網址。
