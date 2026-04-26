# 配置 Glance (Configuring Glance)

- [預配置頁面](#preconfigured-page)
- [配置檔案](#the-config-file)
  - [自動重新載入 (Auto reload)](#auto-reload)
  - [環境變數 (Environment variables)](#environment-variables)
    - [提供密鑰/密碼的其他方式](#other-ways-of-providing-tokenspasswordssecrets)
  - [包含其他配置檔 (Including other config files)](#including-other-config-files)
  - [圖示 (Icons)](#icons)
  - [配置架構 (Config schema)](#config-schema)
- [身分驗證 (Authentication)](#authentication)
- [伺服器設定 (Server)](#server)
- [文件設定 (Document)](#document)
- [品牌自定義 (Branding)](#branding)
- [主題 (Theme)](#theme)
  - [可用主題](#available-themes)
- [頁面與欄位 (Pages & Columns)](#pages--columns)
- [小組件 (Widgets)](#widgets)
  - [RSS](#rss)
  - [影片 (Videos)](#videos)
  - [Hacker News](#hacker-news)
  - [Lobsters](#lobsters)
  - [Reddit](#reddit)
  - [搜索 (Search)](#search-widget)
  - [組 (Group)](#group)
  - [拆分欄位 (Split Column)](#split-column)
  - [自定義 API (Custom API)](#custom-api)
  - [擴充功能 (Extension)](#extension)
  - [天氣 (Weather)](#weather)
  - [待辦事項 (Todo)](#todo)
  - [監控 (Monitor)](#monitor)
  - [版本發布 (Releases)](#releases)
  - [Docker 容器](#docker-containers)
  - [DNS 統計](#dns-stats)
  - [伺服器統計](#server-stats)
  - [儲存庫 (Repository)](#repository)
  - [書籤 (Bookmarks)](#bookmarks)
  - [日曆 (Calendar)](#calendar)
  - [日曆 (舊版)](#calendar-legacy)
  - [ChangeDetection.io](#changedetectionio)
  - [時鐘 (Clock)](#clock)
  - [市場 (Markets)](#markets)
  - [Twitch 頻道](#twitch-channels)
  - [Twitch 熱門遊戲](#twitch-top-games)
  - [iframe](#iframe)
  - [HTML](#html)


## 預配置頁面 (Preconfigured page)
如果您不想花時間閱讀所有可用的配置選項，只想快速上手，可以使用 [此 `glance.yml` 檔案](glance.yml) 並根據需求進行修改。它會產出如下圖所示的頁面：

![](images/preconfigured-page-preview.png)

您可以配置小組件、添加更多組件、增加額外頁面等。打造屬於您自己的儀表板！

## 配置檔案 (The config file)

### 自動重新載入 (Auto reload)
系統支援自動重新載入配置，這意味著您可以修改配置檔案並在儲存後立即生效，而無需重新啟動容器或服務。修改環境變數則不會觸發自動載入，仍需手動重啟。若刪除配置檔案，系統將停止監視該檔案（即使之後重新建立）。

> [!NOTE]
>
> 如果啟動 Glance 時配置無效，它會直接報錯並退出。如果您在 Glance 成功啟動後修改了配置但導致錯誤，您會在控制台中看到錯誤訊息，而 Glance 將繼續運行舊的配置。您可以繼續修改，直到配置無誤後，新的設定才會被載入。

> [!CAUTION]
>
> 重新載入配置檔案會清除快取數據，這意味著每次更動後都必須重新抓取資料。如果頻繁進行此操作，可能會導致某些 API 出現速率限制 (Rate Limiting)。未來將規劃支援在重新載入時保留快取的功能。

### 環境變數 (Environment variables)
配置檔案的任何位置都支援插入環境變數，使用語法為 `${ENV_VAR}`。嘗試使用不存在的環境變數會導致錯誤，且 Glance 將無法啟動或無法載入新配置。範例：

```yaml
server:
  host: ${HOST}
  port: ${PORT}
```

也可以嵌套在字串中間：

```yaml
- type: rss
  title: ${RSS_TITLE}
  feeds:
    - url: http://domain.com/rss/${RSS_CATEGORY}.xml
```

適用於任何類型的值，而不僅僅是字串：

```yaml
- type: rss
  limit: ${RSS_LIMIT}
```

如果您需要在配置中使用 `${NAME}` 語法而不希望被解析為環境變數，可以在前面加上反斜線 `\` 進行轉義：

```yaml
something: \${NOT_AN_ENV_VAR}
```

#### 提供密鑰/密碼的其他方式 (Other ways of providing tokens/passwords/secrets)

您可以使用 [Docker secrets](https://docs.docker.com/compose/how-tos/use-secrets/)，語法如下：

```yaml
# 只要 secret `github_token` 有提供給容器，這行會被取代為
# /run/secrets/github_token 檔案的內容
token: ${secret:github_token}
```

或者，您可以載入由環境變數指定路徑的檔案內容：

`docker-compose.yml`
```yaml
services:
  glance:
    image: glanceapp/glance
    environment:
      - TOKEN_FILE=/home/user/token
    volumes:
      - /home/user/token:/home/user/token
```

`glance.yml`
```yaml
token: ${readFileFromEnv:TOKEN_FILE}
```

> [!NOTE]
>
> 檔案內容在使用前會先自動修剪 (strip) 首尾的空白字元。

### 包含其他配置檔 (Including other config files)
支援從主配置檔中包含其他配置檔。使用 `$include` 指令後面加上檔案的相對或絕對路徑即可。若是相對路徑，則相對於主配置檔案。此外，被包含的檔案中也可以使用環境變數，且修改這些檔案也能觸發自動重新載入。範例：

```yaml
pages:
  - $include: home.yml
  - $include: videos.yml
  - $include: homelab.yml
```

被包含的檔案內容不應有額外的縮排，其數值應處於頂層級別，當它被包含時會自動根據位置添加正確的縮排。範例：

`glance.yml`

```yaml
pages:
  - name: 首頁
    columns:
      - size: full
        widgets:
          - $include: rss.yml
  - name: 新聞
    columns:
      - size: full
        widgets:
          - type: group
            widgets:
              - $include: rss.yml
              - type: reddit
                subreddit: news
```

`rss.yml`

```yaml
- type: rss
  title: 新聞
  feeds:
    - url: ${RSS_URL}
```

`$include` 指令可以用在配置檔的任何地方，不限於 `pages` 屬性，但必須獨佔一行並具有正確的縮排。

如果在運用 `$include` 時遇到 YAML 解析錯誤，報告的行號可能會不準確。這是因為檔案包含的操作是在解析 YAML 之前完成的（YAML 本身不支援包含檔案）。為了幫助調適，您可以使用 `config:print` 指令結合 `less -N` 來查看包含解析完畢後帶有行號的完整配置內容：

```sh
glance --config /path/to/glance.yml config:print | less -N
```

在 Docker 容器中運行時會稍微複雜一點：

```sh
docker run --rm -v ./glance.yml:/app/config/glance.yml glanceapp/glance config:print | less -N
```

這假設您要顯示的配置位於當前工作目錄且命名為 `glance.yml`。

## 圖示 (Icons)

對於支援指定圖示的小組件（如監控、書籤、Docker 容器等），您可以使用 `icon` 屬性指定圖片的 URL，或者是使用帶有前綴的多個圖庫名稱：

```yml
icon: si:immich # si 代表 Simple icons https://simpleicons.org/
icon: sh:immich # sh 代表 selfh.st icons https://selfh.st/icons/
icon: di:immich # di 代表 Dashboard icons https://github.com/homarr-labs/dashboard-icons
icon: mdi:camera # mdi 代表 Material Design icons https://pictogrammers.com/library/mdi/
```

> [!NOTE]
>
> 圖示是從外部加載的，託管於 `cdn.jsdelivr.net`。如果您不想依賴第三方服務，可以自行下載圖示並部署在本地。

Simple icons 圖庫以及 Material Design 圖示會根據您的淺色或深色主題自動反轉顏色，但其他圖示可能需要手動啟用此功能。您可以加上 `auto-invert` 前綴：

```yaml
icon: auto-invert https://example.com/path/to/icon.png # 使用 URL
icon: auto-invert sh:glance-dark # 使用 selfh.st 圖示
```

這預期圖示為黑色，並會在切換為深色主題時自動將其反轉為白色。

## 配置架構 (Config schema)

關於屬性說明、驗證以及 IDE 中的自動補全功能，@not-first 建立了一個 [schema](https://github.com/not-first/glance-schema)。非常感謝他們的貢獻，請去看看並給他們一顆星星！

## 身分驗證 (Authentication)

為了確保只有您和您授權的使用者能存取儀表板，您可以設置使用者名稱和密碼驗證。這透過頂層的 `auth` 屬性來完成。範例：

```yaml
auth:
  secret-key: # 此項必須設置為使用 secret:make CLI 指令生成的隨機值
  users:
    admin:
      password: 123456
    svilen:
      password: 123456
```

要生成密鑰 (secret key)，請執行以下指令：

```sh
./glance secret:make
```

或者使用 Docker：

```sh
docker run --rm glanceapp/glance secret:make
```

### 使用雜湊密碼 (Using hashed passwords)

如果您不想在配置檔或環境變數中存取明文密碼，可以提供密碼的雜湊值 (Hash)：

```sh
./glance password:hash mysecretpassword
```

或者使用 Docker：

```sh
docker run --rm glanceapp/glance password:hash mysecretpassword
```

接著在配置檔案中使用 `password-hash` 屬性代替 `password`：

```yaml
auth:
  secret-key: # 必須設置隨機密鑰
  users:
    admin:
      password-hash: $2a$10$o6SXqiccI3DDP2dN4ADumuOeIHET6Q4bUMYZD6rT2Aqt6XQ3DyO.6
```

### 防止暴力破解攻擊 (Preventing brute-force attacks)

Glance 會自動封鎖在 5 分鐘內連續身分驗證失敗 5 次的 IP 地址。為了讓此功能正常運作，Glance 必須知道請求的真實 IP。如果您使用了反向代理（如 nginx, Traefik, NPM 等），您必須在 `server` 配置中將 `proxied` 屬性設置為 `true`：

```yaml
server:
  proxied: true
```

設置為 `true` 時，Glance 會利用 `X-Forwarded-For` 標頭來判定請求的原始 IP，因此請確認您的反向代理已正確配置發送該標頭。

## 伺服器設定 (Server)
伺服器配置透過頂層屬性 `server` 進行。範例：

```yaml
server:
  port: 8080
  assets-path: /home/user/glance-assets
```

### 屬性列表 (Properties)

| 名稱 | 類型 | 必填 | 預設值 |
| ---- | ---- | -------- | ------- |
| host | 字串 | 否 |  |
| port | 數字 | 否 | 8080 |
| proxied | 布林值 | 否 | false |
| base-url | 字串 | 否 | |
| assets-path | 字串 | 否 |  |

#### `host`
伺服器監聽的地址。設置為 `localhost` 意味著只有運行伺服器的機器可以存取儀表板。預設會監聽所有網面 (interfaces)。

#### `port`
介於 1 到 65,535 之間的數字，只要該連接埠未被佔用即可。

#### `proxied`
如果您在 Glance 前方使用了反向代理，請設為 `true`。這會讓 Glance 使用 `X-Forwarded-*` 標頭來判斷原始請求詳細資訊。

#### `base-url`
Glance 託管的基礎 URL。除非您使用反向代理並將 Glance 放在子目錄下，否則無需指定。例如可以設為 `/glance`。注意開頭的斜線 (`/`) 是必需的，除非您提供完整網域名稱與路徑。

> [!IMPORTANT]
> 在將請求轉發至 Glance 伺服器前，您需要移除 `base-url` 前綴。
> 在 Caddy 中，您可以使用 [`handle_path`](https://caddyserver.com/docs/caddyfile/directives/handle_path) 或 [`uri strip_prefix`](https://caddyserver.com/docs/caddyfile/directives/uri)。

#### `assets-path`
指定一個目錄，該目錄下的內容將通過 `/assets/` 路徑對外服務。這對於像 Monitor 這樣需要指定圖示 URL 且您想自行託管圖示（而非指向外部來源）的情況非常有用。

> [!IMPORTANT]
>
> 透過 Docker 安裝時，該路徑應指向容器內的檔案。別忘了將您的資產路徑掛載到容器內對應的位置。
> 範例：
>
> 如果您的資產在：
> ```
> /home/user/glance-assets
> ```
>
> 您應該掛載：
> ```
> /home/user/glance-assets:/app/assets
> ```
>
> 且您的配置應包含：
> ```
> assets-path: /app/assets
> ```

##### 範例 (Examples)

假設您有一個目錄 `glance-assets`，裡面包含一個 `gitea-icon.png` 檔案，且您將資產路徑指定為：

```yaml
assets-path: /home/user/glance-assets
```

要指向該資產路徑中的檔案，請使用 `/assets/` 路徑，例如：

```yaml
icon: /assets/gitea-icon.png
```

## 文件設定 (Document)
如果您想在所有頁面的文件 `<head>` 中插入自定義 HTML，可以使用 `document` 屬性。範例：

```yaml
document:
  head: |
    <script src="/assets/custom.js"></script>
```

## 品牌自定義 (Branding)
您可以透過頂層屬性 `branding` 調整品牌的各個部分。範例：

```yaml
branding:
  custom-footer: |
    <p>Powered by <a href="https://github.com/glanceapp/glance">Glance</a></p>
  logo-url: /assets/logo.png
  favicon-url: /assets/logo.png
  app-name: "我的儀表板"
  app-icon-url: "/assets/app-icon.png"
  app-background-color: "#151519"
```

### 屬性列表 (Properties)

| 名稱 | 類型 | 必填 | 預設值 |
| ---- | ---- | -------- | ------- |
| hide-footer | 布林值 | 否 | false |
| custom-footer | 字串 | 否 |  |
| logo-text | 字串 | 否 | G |
| logo-url | 字串 | 否 | |
| favicon-url | 字串 | 否 | |
| app-name | 字串 | 否 | Glance |
| app-icon-url | 字串 | 否 | Glance 預設圖示 |
| app-background-color | 字串 | 否 | Glance 預設背景色 |

#### `hide-footer`
設為 `true` 時隱藏頁尾。

#### `custom-footer`
指定用於頁尾的自定義 HTML。

#### `logo-text`
指定用於導覽欄中代替 "G" 的自定義文字。

#### `logo-url`
指定用於導覽欄中代替 "G" 的自定義圖片 URL。如果同時設置了 `logo-text` 和 `logo-url`，僅會使用 `logo-url`。

#### `favicon-url`
指定自定義網站圖示 (favicon) 的 URL。

#### `app-name`
指定在瀏覽器分頁和 PWA 中顯示的網頁應用程式名稱。

#### `app-icon-url`
指定 PWA 和瀏覽器分頁圖示的 URL (512x512 PNG)。

#### `app-background-color`
指定 PWA 的背景顏色。必須是有效的 CSS 顏色。

## 主題 (Theme)
主題設定透過頂層屬性 `theme` 進行。顏色值採用 [HSL](https://giggster.com/guide/basics/hue-saturation-lightness/) (hue 色相, saturation 飽和度, lightness 亮度) 格式。您可以使用[像這樣的選色器](https://hslpicker.com/)將其他格式轉換為 HSL。數值之間以空格分隔，且不需要加上 `%` 符號。

範例：

```yaml
theme:
  # 這將成為預設主題
  background-color: 100 20 10
  primary-color: 40 90 40
  contrast-multiplier: 1.1

  disable-picker: false
  presets:
    gruvbox-dark:
      background-color: 0 0 16
      primary-color: 43 59 81
      positive-color: 61 66 44
      negative-color: 6 96 59

    zebra:
      light: true
      background-color: 0 0 95
      primary-color: 0 0 10
      negative-color: 0 90 50
```

### 可用主題 (Available themes)
如果您不想花時間配置自己的主題，有[數個現成的主題](themes_ch.md)可以直接複製數值。

### 屬性列表 (Properties)
| 名稱 | 類型 | 必填 | 預設值 |
| ---- | ---- | -------- | ------- |
| light | 布林值 | 否 | false |
| background-color | HSL | 否 | 240 8 9 |
| primary-color | HSL | 否 | 43 50 70 |
| positive-color | HSL | 否 | 與 `primary-color` 相同 |
| negative-color | HSL | 否 | 0 70 70 |
| contrast-multiplier | 數字 | 否 | 1 |
| text-saturation-multiplier | 數字 | 否 | 1 |
| custom-css-file | 字串 | 否 | |
| disable-picker | 布林值 | 否 | |
| presets | 物件 | 否 | |

#### `light`
方案為淺色或深色。這不會改變背景顏色，而是會反轉文字顏色，使其在淺色背景上看起來合適。

#### `background-color`
頁面和小組件的顏色。

#### `primary-color`
全頁面使用的顏色，主要用於表示未訪問過的連結。

#### `positive-color`
用於表示正向訊息，例如股價上漲、Twitch 頻道正在直播或監控的站點在線。若未設置，將使用 `primary-color` 的值。

#### `negative-color`
與 `positive-color` 相反。

#### `contrast-multiplier`
用於增加或減少文字的對比度（換句話說就是可見度）。值為 `1.3` 意味著文字會根據方案變亮/變暗 30%。如果您覺得頁面上的某些文字太暗難以閱讀，請使用此項。範例：

![對比度 1 與 1.3 的差異](images/contrast-multiplier-example.png)

#### `text-saturation-multiplier`
用於增加或減少文字的飽和度，當使用高飽和度的自定義背景顏色且需要文字顏色較中性時非常有用。`0.5` 意味著飽和度將降低 50%，`1.5` 則提高 50%。

#### `custom-css-file`
自定義 CSS 檔案的路徑，可以是外部連結或伺服器資產路徑內的檔案。範例：

```yaml
theme:
  custom-css-file: /assets/my-style.css
```

> [!TIP]
>
> 由於 Glance 使用了大量的實用類別 (utility classes)，針對某些元素可能較難定位。為了更輕鬆地美化特定小組件，每個小組件都有一個 `widget-type-{name}` 類別，例如，如果您想讓 RSS 小組件內的連結變大，可以使用以下選取器：
>
> ```css
> .widget-type-rss a {
>     font-size: 1.5rem;
> }
> ```
>
> 此外，您還可以使用每個小組件都具備的 `css-class` 屬性，為個別小組件設置自定義類別名稱。

#### `disable-picker`
設置為 `true` 時隱藏主題選取器並禁用切換主題的功能。所有先前選擇非預設定主題的使用者都將被切換回預設主題。

#### `presets`
定義頁面上主題選取器中可供選擇的額外主題預設。對於每個預設，您可以指定與預設主題相同的屬性，如 `background-color`、`primary-color`、`positive-color`、`negative-color`、`contrast-multiplier` 等，但不包括 `custom-css-file` 屬性。

範例：

```yaml
theme:
  presets:
    my-custom-dark-theme:
      background-color: 229 19 23
      contrast-multiplier: 1.2
      primary-color: 222 74 74
      positive-color: 96 44 68
      negative-color: 359 68 71
    my-custom-light-theme:
      light: true
      background-color: 220 23 95
      contrast-multiplier: 1.1
      primary-color: 220 91 54
      positive-color: 109 58 40
      negative-color: 347 87 44
```

要覆寫預設的深色和淺色主題，請分別使用鍵名 `default-dark` 和 `default-light`。

## 頁面與欄位 (Pages & Columns)
![頁面與欄位示意圖](images/pages-and-columns-illustration.png)

小組件透過頁面和欄位進行組織。每個頁面最多包含 3 個欄位，每個欄位可以有任意數量的小組件。

### 頁面 (Pages)
頁面透過頂層屬性 `pages` 進行定義。第一個定義的頁面會成為首頁，所有頁面會按照定義的順序自動添加到導覽欄中。範例：

```yaml
pages:
  - name: 首頁
    columns: ...

  - name: 影片
    columns: ...

  - name: 實驗室
    columns: ...
```

### 屬性列表 (Properties)
| 名稱 | 類型 | 必填 | 預設值 |
| ---- | ---- | -------- | ------- |
| name | 字串 | 是 | |
| slug | 字串 | 否 | |
| width | 字串 | 否 | |
| desktop-navigation-width | 字串 | 否 | |
| center-vertically | 布林值 | 否 | false |
| hide-desktop-navigation | 布林值 | 否 | false |
| show-mobile-header | 布林值 | 否 | false |
| head-widgets | 陣列 | 否 | |
| columns | 陣列 | 是 | |

#### `name`
顯示在導覽欄中的頁面名稱。

#### `slug`
用於存取頁面的 URL 友善標籤。例如，如果頁面標題是 "RSS Feeds"，您可以通過設置 slug 為 `feeds` 讓頁面通過 `localhost:8080/feeds` 訪問。若未定義，將從標題自動生成。

#### `width`
頁面在桌面版上的最大寬度。可選值為 `default`（預設）、`slim`（窄）和 `wide`（寬）。

#### `desktop-navigation-width`
桌面版導覽欄的最大寬度。如果您有幾個頁面使用的寬度與其他頁面不同，且不希望導覽欄在頁面跳轉時突然跳動，這將非常有用。可選值為 `default`、`slim` 和 `wide`。

以下是每個值對應的像素值：

* default: `1600px`
* slim: `1100px`
* wide: `1920px`

> [!NOTE]
>
> 使用 `slim` 時，該頁面允許的最大欄位數為 `2`。

#### `center-vertically`
設為 `true` 時，將頁面內容垂直居中。如果內容高度大於視窗高度，則此設置無效。

#### `hide-desktop-navigation`
是否在桌面版頁面頂部顯示導覽連結。

#### `show-mobile-header`
是否在行動版顯示帶有頁面名稱的頁面標題。標題特意設計了較大的垂直空白，以便將內容下移，讓在大螢幕手機上更容易操作。

預覽：

![](images/mobile-header-preview.png)

#### `head-widgets`

頂頭小組件 (Head widgets) 將顯示在頁面頂部、欄位上方，並佔用所有欄位的總寬度。您可以指定任何小組件，但某些組件效果會更好，例如市場行情、帶有 `horizontal-cards` 樣式的 RSS 訂閱源以及影片組件。範例：

![](images/head-widgets-preview.png)

```yaml
pages:
  - name: 首頁
    head-widgets:
      - type: markets
        hide-header: true
        markets:
          - symbol: SPY
            name: S&P 500
          - symbol: BTC-USD
            name: 比特幣
          - symbol: NVDA
            name: NVIDIA
          - symbol: AAPL
            name: Apple
          - symbol: MSFT
            name: Microsoft

    columns:
      - size: small
        widgets:
          - type: calendar
      - size: full
        widgets:
          - type: hacker-news
      - size: small
        widgets:
          - type: weather
            location: London, United Kingdom
```

### 欄位 (Columns)
欄位在每個頁面下使用 `columns` 屬性定義。欄位有兩種類型：`full`（全寬）和 `small`（窄），這指的是它們的寬度。窄欄位佔用固定寬度 (300px)，而全寬欄位則佔用剩餘的所有寬度。每個頁面最多可以有 3 個欄位，且必須包含 1 或 2 個全寬欄位。範例：

```yaml
pages:
  - name: 首頁
    columns:
      - size: small
        widgets: ...
      - size: full
        widgets: ...
      - size: small
        widgets: ...
```

### 屬性列表 (Properties)
| 名稱 | 類型 | 必填 |
| ---- | ---- | -------- |
| size | 字串 | 是 |
| widgets | 陣列 | 否 |

以下是一些可能的欄位配置：

![欄位配置 small-full-small](images/column-configuration-1.png)

```yaml
columns:
  - size: small
    widgets: ...
  - size: full
    widgets: ...
  - size: small
    widgets: ...
```

![欄位配置 full-small](images/column-configuration-2.png)

```yaml
columns:
  - size: full
    widgets: ...
  - size: small
    widgets: ...
```

![欄位配置 full-full](images/column-configuration-3.png)

```yaml
columns:
  - size: full
    widgets: ...
  - size: full
    widgets: ...
```

## 小組件 (Widgets)
小組件在每個欄位下使用 `widgets` 屬性定義。範例：

```yaml
pages:
  - name: 首頁
    columns:
      - size: small
        widgets:
          - type: weather
            location: London, United Kingdom
```

> [!NOTE]
>
> 目前並非所有小組件都設計為適應所有欄位尺寸，但有些組件提供了不同的「樣式」(styles) 來協助緩解此限制。

### 共享屬性 (Shared Properties)
| 名稱 | 類型 | 必填 |
| ---- | ---- | -------- |
| type | 字串 | 是 |
| title | 字串 | 否 |
| title-url | 字串 | 否 |
| hide-header | 布林值 | 否 (預設 false) |
| cache | 字串 | 否 |
| css-class | 字串 | 否 |

#### `type`
用於指定小組件類型。

#### `title`
小組件的標題。若留空，將由組件自行定義。

#### `title-url`
點擊小組件標題時跳轉的 URL。若留空，將由組件自行定義（若可用）。

#### `hide-header`
設為 `true` 時，小組件的標題列（header）將被隱藏。您不能隱藏組 (group) 組件的標題。

> [!NOTE]
>
> 如果小組件更新失敗，標題旁邊會出現一個紅點或圓圈，表示組件運作不正常。如果您隱藏了標題列，將無法看到此提示。

#### `cache`
將抓取到的數據保留在記憶體中的時長。數值為字串，格式為數字後接 s (秒), m (分), h (時), d (天)。範例：

```yaml
cache: 30s # 30 秒
cache: 5m  # 5 分鐘
cache: 2h  # 2 小時
cache: 1d  # 1 天
```

> [!NOTE]
>
> 並非所有小組件都可以修改快取時間。日曆和天氣組件固定每小時更新一次，且無法更改。

#### `css-class`
為特定的組件實例設置自定義 CSS 類別。

### RSS
顯示來自多個 RSS 訂閱源的文章列表。

範例：

```yaml
- type: rss
  title: 新聞
  style: horizontal-cards
  feeds:
    - url: https://feeds.bloomberg.com/markets/news.rss
      title: Bloomberg
    - url: https://moxie.foxbusiness.com/google-publisher/markets.xml
      title: Fox Business
    - url: https://moxie.foxbusiness.com/google-publisher/technology.xml
      title: Fox Business
```

#### 屬性列表 (Properties)
| 名稱 | 類型 | 必填 | 預設值 |
| ---- | ---- | -------- | ------- |
| style | 字串 | 否 | vertical-list |
| feeds | 陣列 | 是 |
| thumbnail-height | 浮點數 | 否 | 10 |
| card-height | 浮點數 | 否 | 27 |
| limit | 整數 | 否 | 25 |
| preserve-order | 布林值 | 否 | false |
| single-line-titles | 布林值 | 否 | false |
| collapse-after | 整數 | 否 | 5 |

##### `limit`
要顯示的最大文章數量。

##### `collapse-after`
在出現「顯示更多」(SHOW MORE) 按鈕前可見的文章數量。設為 `-1` 則永不折疊。

##### `preserve-order`
設為 `true` 時，將保留文章在訂閱源中的原始順序。如果訂閱源使用了特定的排序（表示重要性），這非常有用。如果您使用了此屬性且訂閱源很多，建議為每個 feed 單獨設置 `limit`。

##### `single-line-titles`
設為 `true` 時，當標題超過一行時會進行省略處理。僅適用於 `vertical-list` 樣式。

##### `style`
用於更改組件的外觀。可選值包括：

* `vertical-list` - 適用於全寬 (`full`) 和窄 (`small`) 欄位
* `detailed-list` - 適用於全寬 (`full`) 欄位
* `horizontal-cards` - 適用於全寬 (`full`) 欄位
* `horizontal-cards-2` - 適用於全寬 (`full`) 欄位

以下是每種樣式的預覽：

`vertical-list`

![RSS 小組件 vertical-list 樣式預覽](images/rss-feed-vertical-list-preview.png)

`detailed-list` (詳細列表)

![RSS 小組件 detailed-list 樣式預覽](images/rss-widget-detailed-list-preview.png)

`horizontal-cards` (橫向卡片)

![RSS 小組件 horizontal-cards 樣式預覽](images/rss-feed-horizontal-cards-preview.png)

`horizontal-cards-2` (橫向卡片 2)

![RSS 小組件 horizontal-cards-2 樣式預覽](images/rss-widget-horizontal-cards-2-preview.png)

##### `thumbnail-height` (縮圖高度)
用於修改縮圖高度。僅在樣式設為 `horizontal-cards` 時生效。預設為 `10` (單位為 `rem`)。若想將縮圖高度加倍，可設為 `20`。

##### `card-height` (卡片高度)
用於修改 `horizontal-cards-2` 樣式下的卡片高度。預設為 `27` (單位為 `rem`)。

##### `feeds` (訂閱源)
RSS/Atom 訂閱源陣列。您可以選擇性地自定義標題。

###### 個別 feed 的屬性
| 名稱 | 類型 | 必填 | 預設值 | 備註 |
| ---- | ---- | -------- | ------- | ----- |
| url | 字串 | 是 | | |
| title | 字串 | 否 | 由 feed 提供的標題 | |
| hide-categories | 布林值 | 否 | false | 僅適用於 `detailed-list` 樣式 |
| hide-description | 布林值 | 否 | false | 僅適用於 `detailed-list` 樣式 |
| limit | 整數 | 否 | | |
| item-link-prefix | 字串 | 否 | | |
| headers | 鍵值對 | 否 | | |

###### `limit` (限制)
顯示來自該特定 feed 的最大文章數。這在某個 feed 頻繁發文時很有用，可防止它淹沒其他訂閱源的文章。

###### `item-link-prefix` (連結前綴)
如果 RSS feed 返回的項目連結不包含根網域，且 Glance 無法自動偵測，您可以使用此屬性手動為每個連結添加前綴。

###### `headers` (標頭)
選擇性指定隨請求發送的標頭。範例：

```yaml
- type: rss
  feeds:
    - url: https://domain.com/rss
      headers:
        User-Agent: Custom User Agent
```

### 影片 (Videos)
顯示來自特定 YouTube 頻道的最新影片列表。

範例：

```yaml
- type: videos
  channels:
    - UCXuqSBlHAE6Xw-yeJA0Tunw
    - UCBJycsmduvYEL83R_U4JriQ
    - UCHnyfMqiRRG1u-2MsSQLbXA
```

預覽：
![](images/videos-widget-preview.png)

#### 屬性列表 (Properties)
| 名稱 | 類型 | 必填 | 預設值 |
| ---- | ---- | -------- | ------- |
| channels | 陣列 | 是 | |
| playlists | 陣列 | 否 | |
| limit | 整數 | 否 | 25 |
| style | 字串 | 否 | horizontal-cards |
| collapse-after | 整數 | 否 | 7 |
| collapse-after-rows | 整數 | 否 | 4 |
| include-shorts | 布林值 | 否 | false |
| video-url-template | 字串 | 否 | https://www.youtube.com/watch?v={VIDEO-ID} |

##### `channels` (頻道)
頻道 ID 列表。

獲取頻道 ID 的一種方法是轉到該頻道的頁面並點擊其簡介：

![](images/videos-channel-description-example.png)

然後向下捲動並點擊「分享頻道」，接著選擇「複製頻道 ID」：

![](images/videos-copy-channel-id-example.png)

##### `playlists` (播放清單)

播放清單 ID 列表：

```yaml
- type: videos
  playlists:
    - PL8mG-RkN2uTyZZ00ObwZxxoG_nJbs3qec
    - PL8mG-RkN2uTxTK4m_Vl2dYR9yE41kRdBg
```

播放清單 ID 可以在其連結中找到，格式如下：
```
https://www.youtube.com...&list={ID}&...
```

##### `limit` (限制)
要顯示的最大影片數量。

##### `collapse-after` (折疊觸發)
當使用 `vertical-list` 樣式時，在出現「顯示更多」按鈕前顯示的影片數量。

##### `collapse-after-rows` (折疊行數)
當使用 `grid-cards` 樣式時，在出現「顯示更多」按鈕前顯示的行數。

##### `style` (樣式)
用於更改組件外觀。可選值有 `horizontal-cards`、`vertical-list` 和 `grid-cards`。

`vertical-list` 預覽：

![](images/videos-widget-vertical-list-preview.png)

`grid-cards` 預覽：

![](images/videos-widget-grid-cards-preview.png)

##### `video-url-template` (影片 URL 模板)
用於取代影片的預設連結。當您運行自己的 YouTube 前端時非常有用。範例：

```yaml
video-url-template: https://invidious.your-domain.com/watch?v={VIDEO-ID}
```

占位符：

`{VIDEO-ID}` - 影片的 ID

### Hacker News
顯示來自 [Hacker News](https://news.ycombinator.com/) 的貼文列表。

範例：

```yaml
- type: hacker-news
  limit: 15
  collapse-after: 5
```

預覽：
![](images/hacker-news-widget-preview.png)

#### 屬性列表 (Properties)
| 名稱 | 類型 | 必填 | 預設值 |
| ---- | ---- | -------- | ------- |
| limit | 整數 | 否 | 15 |
| collapse-after | 整數 | 否 | 5 |
| comments-url-template | 字串 | 否 | https://news.ycombinator.com/item?id={POST-ID} |
| sort-by | 字串 | 否 | top |
| extra-sort-by | 字串 | 否 | |

##### `comments-url-template` (評論 URL 模板)
用於取代貼文評論的預設連結。如果您想使用替代前端，這很有用。範例：

```yaml
comments-url-template: https://www.hckrnws.com/stories/{POST-ID}
```

占位符：

`{POST-ID}` - 貼文的 ID

##### `sort-by` (排序依據)
指定貼文返回的順序。可選值為 `top` (最熱門)、`new` (最新) 和 `best` (最佳)。

##### `extra-sort-by` (額外排序依據)
可用於在已排序的貼文基礎上應用額外的排序。預設不應用任何額外排序，唯一可選的是 `engagement` (參與度)。

`engagement` 排序嘗試將點數和評論最多的貼文排在前面，同時也會平衡新舊貼文。

### Lobsters
顯示來自 [Lobsters](https://lobste.rs) 的貼文列表。

範例：

```yaml
- type: lobsters
  sort-by: hot
  tags:
    - go
    - security
    - linux
  limit: 15
  collapse-after: 5
```

預覽：
![](images/lobsters-widget-preview.png)

#### 屬性列表 (Properties)
| 名稱 | 類型 | 必填 | 預設值 |
| ---- | ---- | -------- | ------- |
| instance-url | 字串 | 否 | https://lobste.rs/ |
| custom-url | 字串 | 否 | |
| limit | 整數 | 否 | 15 |
| collapse-after | 整數 | 否 | 5 |
| sort-by | 字串 | 否 | hot |
| tags | 陣列 | 否 | |

##### `instance-url` (實例 URL)
如果您使用的是非 lobste.rs 官方的實例，請設置此項。範例：

```yaml
instance-url: https://www.journalduhacker.net/
```

##### `custom-url` (自定義 URL)
檢索貼文的自定義 URL。如果指定了此項，`instance-url`、`sort-by` 和 `tags` 屬性將被忽視。

##### `limit` (限制)
要顯示的最大貼文數量。

##### `collapse-after` (折疊觸發)
在出現「顯示更多」按鈕前顯示的貼文數量。設為 `-1` 則永不折疊。

##### `sort-by` (排序依據)
貼文返回的排序方式。可選值為 `hot` (熱門) 和 `new` (最新)。

##### `tags` (標籤)
僅限包含指定標籤之一的貼文。**按標籤過濾時不能指定排序方式，預設將採用 `hot`。**

### Reddit
顯示來自指定 subreddit 的貼文列表。

> [!WARNING]
>
> Reddit 不允許來自 VPS IP 的未授權 API 存取，如果您在 VPS 上託管 Glance，可能會收到 403 錯誤。作為替代方案，您可以[在 Reddit 上註冊應用程式](https://ssl.reddit.com/prefs/apps/)並在小組件中配置生成 ID 和密鑰（參見 `app-auth` 屬性），或者使用代理（參見 `proxy` 屬性），抑或透過 VPN 路由 Glance 流量。

範例：

```yaml
- type: reddit
  subreddit: technology
```

#### 屬性列表 (Properties)
| 名稱 | 類型 | 必填 | 預設值 |
| ---- | ---- | -------- | ------- |
| subreddit | 字串 | 是 |  |
| style | 字串 | 否 | vertical-list |
| show-thumbnails | 布林值 | 否 | false |
| show-flairs | 布林值 | 否 | false |
| limit | 整數 | 否 | 15 |
| collapse-after | 整數 | 否 | 5 |
| comments-url-template | 字串 | 否 | https://www.reddit.com/{POST-PATH} |
| request-url-template | 字串 | 否 |  |
| proxy | 字串或多參數物件 | 否 |  |
| sort-by | 字串 | 否 | hot |
| top-period | 字串 | 否 | day |
| search | 字串 | 否 | |
| extra-sort-by | 字串 | 否 | |
| app-auth | 物件 | 否| |

##### `subreddit`
要抓取貼文的 subreddit 名稱。

##### `style` (樣式)
更改組件外觀。可選值為 `vertical-list`、`horizontal-cards` 和 `vertical-cards`。前兩者設計用於全寬欄位，最後一個用於窄欄位。

`vertical-list`

![](images/reddit-widget-preview.png)

`horizontal-cards`

![](images/reddit-widget-horizontal-cards-preview.png)

`vertical-cards`

![](images/reddit-widget-vertical-cards-preview.png)

##### `show-thumbnails` (顯示縮圖)
是否顯示貼文縮圖。僅在 `style` 為 `vertical-list` 時生效。預覽：

![](images/reddit-widget-vertical-list-thumbnails.png)

> [!NOTE]
>
> 某些 subreddit 的縮圖無法運作，這是因為 Reddit API 沒有返回縮圖連結。目前尚無解決方案。

##### `show-flairs` (顯示標籤)
設為 `true` 時顯示貼文標籤 (flairs)。

##### `limit` (限制)
要顯示的最大貼文數量。

##### `collapse-after` (折疊觸發)
在出現「顯示更多」按鈕前顯示的貼文數量。設為 `-1` 則永不折疊。在使用 `vertical-cards` 和 `horizontal-cards` 樣式時不可用。

##### `comments-url-template` (評論 URL 模板)
用於取代評論的預設連結。如果您想使用舊版 Reddit 或第三方前端，這很有用。範例：

```yaml
comments-url-template: https://old.reddit.com/{POST-PATH}
```

占位符：

`{POST-PATH}` - 貼文的完整路徑，例如：

```
r/selfhosted/comments/bsp01i/welcome_to_rselfhosted_please_read_this_first/
```

`{POST-ID}` - `/comments/` 之後的 ID

`{SUBREDDIT}` - subreddit 名稱

##### `request-url-template` (請求 URL 模板)
用於抓取資料的自定義請求 URL。這在 VPS 遭到 Reddit 封鎖時非常有用，您可以透過一個接受 URL 作為路徑或參數的代理進行路由。

占位符：

`{REQUEST-URL}` - 會被替換為實際的請求 URL（例如 https://www.reddit.com/r/selfhosted/hot.json）。範例：

```
https://proxy/{REQUEST-URL}
https://your.proxy/?url={REQUEST-URL}
```

##### `proxy` (代理)
用於抓取資料的 HTTP/HTTPS 代理。這有助於繞過 Reddit 對 VPS 的限制。範例：

```yaml
proxy: http://user:pass@proxy.com:8080
proxy: https://user:pass@proxy.com:443
```

或者，您可以指定更詳細的代理選項：

```yaml
proxy:
  url: http://proxy.com:8080
  allow-insecure: true
  timeout: 10s
```

###### `allow-insecure`
設為 `true` 時，允許不安全的連接（例如代理使用自簽名憑證時）。

###### `timeout` (逾時)
等待代理響應的最大時間。格式為數字接單位（s, m, h, d）。範例：`10s` 代表 10 秒。

##### `sort-by` (排序依據)
指定貼文抓取順序。可選值為 `hot`、`new`、`top` 和 `rising`。

##### `top-period`
僅在 `sort-by` 設為 `top` 時有效。可選值為 `hour`、`day`、`week`、`month`、`year` 和 `all`。

##### `search` (搜尋)
搜尋關鍵字。也可以搜尋特定欄位，**但請注意 Reddit 可能隨時移除這些搜尋功能的支援**：

![](images/reddit-field-search.png)

##### `extra-sort-by` (額外排序)
在已排序的貼文之上應用額外排序。預設不應用，唯一可選的是 `engagement` (參與度)。

##### `app-auth` (應用授權)
```yaml
widgets:
  - type: reddit
    subreddit: technology
    app-auth:
      name: ${REDDIT_APP_NAME}
      id: ${REDDIT_APP_CLIENT_ID}
      secret: ${REDDIT_APP_SECRET}
```

若要在 Reddit 上註冊開發者應用，請造訪 [此頁面](https://ssl.reddit.com/prefs/apps/)。

### 搜索 (Search Widget)
顯示一個可以用於多個搜尋引擎的搜尋列。

範例：

```yaml
- type: search
  search-engine: duckduckgo
  bangs:
    - title: YouTube
      shortcut: "!yt"
      url: https://www.youtube.com/results?search_query={QUERY}
```

預覽：

![](images/search-widget-preview.png)

#### 鍵盤快捷鍵 (Keyboard shortcuts)
| 按鍵 | 動作 | 條件 |
| ---- | ------ | --------- |
| <kbd>S</kbd> | 聚焦搜詢列 | 目前未聚焦於其他輸入欄位 |
| <kbd>Enter</kbd> | 在原分頁搜詢 | 搜尋列已聚焦且不為空 |
| <kbd>Ctrl</kbd> + <kbd>Enter</kbd> | 在新分頁搜尋 | 搜尋列已聚焦且不為空 |
| <kbd>Escape</kbd> | 取消聚焦 | 搜尋列已聚焦 |
| <kbd>Up</kbd> | 自動填入自頁面開啟後的最後一筆搜尋紀錄 | 搜尋列已聚焦 |

> [!TIP]
>
> 您可以將 `new-tab` 屬性設為 `true`，讓搜尋預設在新分頁開啟。<kbd>Ctrl</kbd> + <kbd>Enter</kbd> 則會變為在原分頁開啟。

#### 屬性列表 (Properties)
| 名稱 | 類型 | 必填 | 預設值 |
| ---- | ---- | -------- | ------- |
| search-engine | 字串 | 否 | duckduckgo |
| new-tab | 布林值 | 否 | false |
| autofocus | 布林值 | 否 | false |
| target | 字串 | 否 | _blank |
| placeholder | 字串 | 否 | 在此輸入以搜尋… |
| bangs | 陣列 | 否 | |

##### `search-engine` (搜尋引擎)
可以使用下表的值，或自定義搜尋引擎 URL。使用 `{QUERY}` 指代關鍵字位置。

| 名稱 | URL |
| ---- | --- |
| duckduckgo | `https://duckduckgo.com/?q={QUERY}` |
| google | `https://www.google.com/search?q={QUERY}` |
| bing | `https://www.bing.com/search?q={QUERY}` |
| perplexity | `https://www.perplexity.ai/search?q={QUERY}` |
| kagi | `https://kagi.com/search?q={QUERY}` |
| startpage | `https://www.startpage.com/search?q={QUERY}` |

##### `new-tab` (新分頁)
設為 `true` 時，預設搜尋行為將改為在新分頁開啟。

##### `autofocus` (自動聚焦)
設為 `true` 時，頁面載入後會自動聚焦於搜尋欄。

##### `target` (目標)
在新分頁打開搜尋結果時使用的 target 屬性。可選值有 `_blank`、`_self`、`_parent` 和 `_top`。

##### `placeholder` (提示字)
自定義搜尋欄內顯示的佔位文字。

##### `bangs`
什麼是 [Bangs](https://duckduckgo.com/bangs)？它們是便捷的快捷指令，讓您在同一個搜尋框中使用不同網站的搜尋。例如，如果您輸入 `!yt` 開頭，就能直接搜尋 YouTube：

![](images/search-widget-bangs-preview.png)

##### 每個 Bang 的屬性
| 名稱 | 類型 | 必填 |
| ---- | ---- | -------- |
| title | 字串 | 否 |
| shortcut | 字串 | 是 |
| url | 字串 | 是 |

###### `title`
當輸入快捷指令時，顯示在搜尋列右側的選擇性標題。

###### `shortcut` (快捷指令)
您想使用的任何值，不一定要以 `!` 開頭。

> [!IMPORTANT]
>
> 在 YAML 中，某些特殊字元（如 `!`）若放在開頭會有特殊含義。如果您的快捷指令以 `!` 開頭，請務必將其括在引號內：
> ```yaml
> shortcut: "!yt"
>```

###### `url`
搜尋引擎的 URL。使用 `{QUERY}` 指代關鍵字位置。範例：

```yaml
url: https://www.reddit.com/search?q={QUERY}
url: https://store.steampowered.com/search/?term={QUERY}
url: https://www.amazon.com/s?k={QUERY}
```

### 組 (Group)
透過索引標籤 (Tabs) 將多個小組件合併為一個。內部的小組件定義方式與頁面欄位完全相同。唯一的限制是您不能在組組件內再嵌套一個組組件或拆分欄位組件。

範例：

```yaml
- type: group
  widgets:
    - type: reddit
      subreddit: gamingnews
      show-thumbnails: true
      collapse-after: 6
    - type: reddit
      subreddit: games
    - type: reddit
      subreddit: pcgaming
      show-thumbnails: true
```

預覽：

![](images/group-widget-preview.png)

#### 共享屬性 (Sharing properties)

為了避免重複，您可以使用 [YAML 錨點 (anchors)](https://support.atlassian.com/bitbucket-cloud/docs/yaml-anchors/) 在小組件之間共享屬性。

範例：

```yaml
- type: group
  define: &shared-properties
      type: reddit
      show-thumbnails: true
      collapse-after: 6
  widgets:
    - subreddit: gamingnews
      <<: *shared-properties
    - subreddit: games
      <<: *shared-properties
    - subreddit: pcgaming
      <<: *shared-properties
```

### 拆分欄位 (Split Column)
將一個全寬 (full) 欄位垂直拆分為二，允許小組件水平並排顯示。在行動裝置或寬度不足時會自動轉回單一欄位。

在 `full` 欄位中並排顯示兩個小組件：

![](images/split-column-widget-preview.png)

<details>
<summary>顯示 <code>glance.yml</code></summary>
<br>

```yaml
# ...
- size: full
  widgets:
    - type: split-column
      widgets:
        - type: hacker-news
          collapse-after: 3
        - type: lobsters
          collapse-after: 3

    - type: videos
# ...
```
</details>
<br>

您也可以單純利用此組件實現各種全頁面版面，例如：

三欄位布局，所有欄位等寬：

![](images/split-column-widget-3-columns.png)

<details>
<summary>顯示 <code>glance.yml</code></summary>
<br>

```yaml
pages:
  - name: 首頁
    columns:
      - size: full
        widgets:
          - type: split-column
            max-columns: 3
            widgets:
              - type: reddit
                subreddit: selfhosted
                collapse-after: 15
              - type: reddit
                subreddit: homelab
                collapse-after: 15
              - type: reddit
                subreddit: sysadmin
                collapse-after: 15
```
</details>
<br>

四欄位布局，頁面設置為 `width: wide`：

![](images/split-column-widget-4-columns.png)

<details>
<summary>顯示 <code>glance.yml</code></summary>
<br>

```yaml
pages:
  - name: 首頁
    width: wide
    columns:
      - size: full
        widgets:
          - type: split-column
            max-columns: 4
            widgets:
              - type: reddit
                subreddit: selfhosted
                collapse-after: 15
              - type: reddit
                subreddit: homelab
                collapse-after: 15
              - type: reddit
                subreddit: linux
                collapse-after: 15
              - type: reddit
                subreddit: sysadmin
                collapse-after: 15
```
</details>
<br>

瀑布流布局 (Masonry)，最多 5 欄：

![](images/split-column-widget-masonry.png)

<details>
<summary>顯示 <code>glance.yml</code></summary>
<br>

```yaml
define:
  - &subreddit-settings
    type: reddit
    collapse-after: 5

pages:
  - name: 首頁
    width: wide
    columns:
      - size: full
        widgets:
          - type: split-column
            max-columns: 5
            widgets:
              - subreddit: selfhosted
                <<: *subreddit-settings
              - subreddit: homelab
                <<: *subreddit-settings
              - subreddit: linux
                <<: *subreddit-settings
              - subreddit: sysadmin
                <<: *subreddit-settings
              - subreddit: DevOps
                <<: *subreddit-settings
              - subreddit: Networking
                <<: *subreddit-settings
              - subreddit: DataHoarding
                <<: *subreddit-settings
              - subreddit: OpenSource
                <<: *subreddit-settings
              - subreddit: Privacy
                <<: *subreddit-settings
              - subreddit: FreeSoftware
                <<: *subreddit-settings
```
</details>
<br>

與 `group` 組件一樣，您可以插入任何類型的組件，甚至可以在 `split-column` 內放入 `group` 組件，但反之則不行。


### 自定義 API (Custom API)

使用自定義模板顯示來自 JSON API 的資料。

> [!NOTE]
>
> 配置此組件需要一些基礎的程式設計、HTML、CSS 知識，以及對 Go 模板語言和 Glance 概念的瞭解。

範例：

![](images/custom-api-preview-1.png)

<details>
<summary>顯示 <code>glance.yml</code></summary>
<br>

```yaml
- type: custom-api
  title: 隨機冷知識 (Random Fact)
  cache: 6h
  url: https://uselessfacts.jsph.pl/api/v2/facts/random
  template: |
    <p class="size-h4 color-paragraph">{{ .JSON.String "text" }}</p>
```
</details>
<br>

![](images/custom-api-preview-2.png)

<details>
<summary>顯示 <code>glance.yml</code></summary>
<br>

```yaml
- type: custom-api
  title: Immich 統計
  cache: 1d
  url: https://${IMMICH_URL}/api/server/statistics
  headers:
    x-api-key: ${IMMICH_API_KEY}
    Accept: application/json
  template: |
    <div class="flex justify-between text-center">
      <div>
          <div class="color-highlight size-h3">{{ .JSON.Int "photos" | formatNumber }}</div>
          <div class="size-h6">照片</div>
      </div>
      <div>
          <div class="color-highlight size-h3">{{ .JSON.Int "videos" | formatNumber }}</div>
          <div class="size-h6">影片</div>
      </div>
      <div>
          <div class="color-highlight size-h3">{{ div (.JSON.Int "usage" | toFloat) 1073741824 | toInt | formatNumber }}GB</div>
          <div class="size-h6">使用空間</div>
      </div>
    </div>
```
</details>
<br>

![](images/custom-api-preview-3.png)

<details>
<summary>顯示 <code>glance.yml</code></summary>
<br>

```yaml
- type: custom-api
  title: Steam 特惠
  cache: 12h
  url: https://store.steampowered.com/api/featuredcategories?cc=us
  template: |
    <ul class="list list-gap-10 collapsible-container" data-collapse-after="5">
    {{ range .JSON.Array "specials.items" }}
      <li>
        <a class="size-h4 color-highlight block text-truncate" href="https://store.steampowered.com/app/{{ .Int "id" }}/">{{ .String "name" }}</a>
        <ul class="list-horizontal-text">
          <li>{{ div (.Int "final_price" | toFloat) 100 | printf "$%.2f" }}</li>
          {{ $discount := .Int "discount_percent" }}
          <li{{ if ge $discount 40 }} class="color-positive"{{ end }}>打 {{ sub 100 $discount }} 折 ({{ $discount }}% off)</li>
        </ul>
      </li>
    {{ end }}
    </ul>
```
</details>

#### 屬性列表 (Properties)
| 名稱 | 類型 | 必填 | 預設值 |
| ---- | ---- | -------- | ------- |
| url | 字串 | 否 | |
| headers | 鍵值對 | 否 | |
| method | 字串 | 否 | GET |
| body-type | 字串 | 否 | json |
| body | 任意 | 否 | |
| frameless | 布林值 | 否 | false |
| allow-insecure | 布林值 | 否 | false |
| skip-json-validation | 布林值 | 否 | false |
| template | 字串 | 是 | |
| options | map | 否 | |
| parameters | 鍵值對 | 否 | |
| subrequests | map | 否 | |

##### `url`
要抓取資料的 URL。必須可從運行 Glance 的伺服器存取。

##### `headers` (標頭)
指定隨請求發送的標頭。

##### `method` (方法)
使用的 HTTP 方法。可選值包括 `GET`、`POST`、`PUT`、`PATCH`、`DELETE`、`OPTIONS` 和 `HEAD`。

##### `body-type`
隨請求發送的 body 類型。可選值為 `json` 和 `string`。

##### `body`
隨請求發送的 body。可以為字串或 map。範例：

```yaml
{{ ... }}
body-type: json
body:
  key1: value1
  key2: value2
  multiple-items:
    - item2
```

```yaml
body-type: string
body: |
  key1=value1&key2=value2
```

##### `frameless` (無框架)
設為 `true` 時，將移除小組件周圍的邊框和內距 (padding)。

##### `allow-insecure`
是否忽略無效或自簽名的憑證。

##### `skip-json-validation` (跳過 JSON 驗證)
設為 `true` 時，將跳過 JSON 驗證步驟。這對於返回 JSON Lines (每行一個獨立 JSON 物件) 格式的 API 非常有用。

##### `template` (模板)
用於顯示資料的模板。它基於 Go 語言的 `html/template` 套件，建議閱讀[官方文件](https://pkg.go.dev/text/template)以瞭解基礎邏輯（條件判斷、迴圈等）。此外，它使用 [tidwall/gjson](https://github.com/tidwall/gjson) 進行 JSON 解析，進階選取器用法可參考其文件。更多解釋和函式定義見 [此處](custom-api_ch.md)。

##### `options` (選項)
傳遞給模板的一個 map，可用於調整小組件行為。

<details>
<summary>查看範例</summary>

<br>

與其在模板內部定義選項（這樣每次修改都要動到模板）：

```yaml
- type: custom-api
  template: |
    {{ /* 使用者可配置選項 */ }}
    {{ $collapseAfter := 5 }}
    {{ $showThumbnails := true }}
    {{ $showFlairs := false }}

     <ul class="list list-gap-10 collapsible-container" data-collapse-after="{{ $collapseAfter }}">
      {{ if $showThumbnails }}
        <li>
          <img src="{{ .JSON.String "thumbnail" }}" alt="縮圖" />
        </li>
      {{ end }}
      {{ if $showFlairs }}
        <li>
          <span class="flair">{{ .JSON.String "flair" }}</span>
        </li>
      {{ end }}
     </ul>
```

您可以使用 `options` 屬性來檢索並定義變數的預設值：

```yaml
- type: custom-api
  template: |
    <ul class="list list-gap-10 collapsible-container" data-collapse-after="{{ .Options.IntOr "collapse-after" 5 }}">
      {{ if (.Options.BoolOr "show-thumbnails" true) }}
        <li>
          <img src="{{ .JSON.String "thumbnail" }}" alt="縮圖" />
        </li>
      {{ end }}
      {{ if (.Options.BoolOr "show-flairs" false) }}
        <li>
          <span class="flair">{{ .JSON.String "flair" }}</span>
        </li>
      {{ end }}
    </ul>
```

如此一來，您可以選擇性地在組件配置中設置屬性：

```yaml
- type: custom-api
  options:
    collapse-after: 5
    show-thumbnails: true
    show-flairs: false
```

這意味著同一個模板可以被多個小組件重複使用，並給予不同參數：

```yaml
# `custom-widgets` 只是個名稱，用來定義 YAML 錨點，見 https://support.atlassian.com/bitbucket-cloud/docs/yaml-anchors/
custom-widgets:
  - &example-widget
    type: custom-api
    template: |
      {{ .Options.StringOr "custom-option" "未定義" }}

pages:
  - name: 首頁
    columns:
      - size: full
        widgets:
          - <<: *example-widget
            options:
              custom-option: "值 1"

          - <<: *example-widget
            options:
              custom-option: "值 2"
```

目前 `.Options` 物件支援的方法有：`StringOr`、`IntOr`、`BoolOr` 和 `FloatOr`。

</details>

##### `parameters` (參數)
隨 API 請求發送的查詢參數 (query parameters) 鍵值對。

##### `subrequests` (次要請求)
一個額外請求的 map，會與主請求併發執行，並可透過模板中的 `.Subrequest` 屬性存取。範例：

```yaml
- type: custom-api
  cache: 2h
  subrequests:
    another-one:
      url: https://uselessfacts.jsph.pl/api/v2/facts/random
  title: 隨機冷知識
  url: https://uselessfacts.jsph.pl/api/v2/facts/random
  template: |
    <p class="size-h4 color-paragraph">{{ .JSON.String "text" }}</p>
    <p class="size-h4 color-paragraph margin-top-15">{{ (.Subrequest "another-one").JSON.String "text" }}</p>
```

次要請求支援與主請求相同的所有屬性（除了 `subrequests` 本身），因此您可以使用 `headers`、`parameters` 等。

您可以定義變數來縮短寫法：

```yaml
  template: |
    {{ $anotherOne := .Subrequest "another-one" }}
    <p>{{ $anotherOne.JSON.String "text" }}</p>
```

您也可以像處理主請求一樣存取次要請求的 `.Response` 屬性：

```yaml
  template: |
    {{ $anotherOne := .Subrequest "another-one" }}
    <p>{{ $anotherOne.Response.StatusCode }}</p>
```

> [!NOTE]
>
> 設置此屬性會覆寫 URL 中原本存在的任何查詢參數。

```yaml
parameters:
  param1: value1
  param2:
    - item1
    - item2
```

### 擴充功能 (Extension)
顯示由外部來源（第三方）提供的組件。想瞭解更多開發擴充功能的資訊，請參考 [擴充功能文件](extensions_ch.md) (開發中)。

```yaml
- type: extension
  url: https://domain.com/widget/display-a-message
  allow-potentially-dangerous-html: true
  parameters:
    message: 哈囉，世界！
```

#### 屬性列表 (Properties)
| 名稱 | 類型 | 必填 | 預設值 |
| ---- | ---- | -------- | ------- |
| url | 字串 | 是 | |
| fallback-content-type | 字串 | 否 | |
| allow-potentially-dangerous-html | 布林值 | 否 | false |
| headers | 鍵值對 | 否 | |
| parameters | 鍵值對 | 否 | |

##### `url`
擴充功能的 URL。**請注意，此 URL 原有的查詢參數會被移除，取而代之的是 `parameters` 中定義的參數。**

##### `fallback-content-type`
若 URL 沒有返回有效的 `Widget-Content-Type` 標頭，則使用的備用內容類型。目前僅支援 `html`。

##### `headers`
選擇性指定隨請求發送的標頭。範例：

```yaml
headers:
  x-api-key: ${SECRET_KEY}
```

##### `allow-potentially-dangerous-html` (允許潛在危險 HTML)
是否允許擴充功能顯示 HTML。

> [!WARNING]
>
> 此屬性名稱聽起來很嚇人是有原因的。它僅供熟悉開發與使用自定義擴充功能的開發者使用。如果您不明白這代表什麼，或**無法百分之百確定**擴充功能 URL 是安全的，請不要啟用它。

##### `parameters`
隨請求發送給擴充功能的查詢參數。

### 天氣 (Weather)
顯示特定地點的天氣資訊。資料由 https://open-meteo.com/ 提供。

範例：

```yaml
- type: weather
  units: metric
  hour-format: 12h
  location: London, United Kingdom
```

> [!NOTE]
>
> 名稱相同的美國城市可以指定州別作為第二個參數，例如：
>
> * Greenville, North Carolina, United States
> * Greenville, South Carolina, United States
> * Greenville, Mississippi, United States


預覽：

![](images/weather-widget-preview.png)

每個長條代表 2 小時間隔。黃色背景代表日照時間。藍點表示降水機率較高的時段。將滑鼠懸停在長條上可查看精確溫度。

#### 屬性列表 (Properties)

| 名稱 | 類型 | 必填 | 預設值 |
| ---- | ---- | -------- | ------- |
| location | 字串 | 是 |  |
| units | 字串 | 否 | metric |
| hour-format | 字串 | 否 | 12h |
| hide-location | 布林值 | 否 | false |
| show-area-name | 布林值 | 否 | false |

##### `location` (地點)
要抓取天氣資訊的城市和國家名稱。若使用無效地點啟動應用程式會導致錯誤。您可以使用 [地理編碼 API 頁面](https://open-meteo.com/en/docs/geocoding-api) 來搜尋特定地點。若有多個結果，Glance 將使用第一個。

##### `units` (單位)
顯示攝氏度或華氏度，可選 `metric` (公制) 或 `imperial` (英制)。

#### `hour-format` (時間格式)
顯示 12 小時制或 24 小時制。可選 `12h` 或 `24h`。

##### `hide-location`
選擇性地不顯示地點名稱。

##### `show-area-name` (顯示行政區)
是否顯示州別或行政區域名稱。若設為 `true`，地點將顯示為：

```
Greenville, North Carolina, United States
```

否則（預設情況下）將顯示為：

```
Greenville, United States
```

### 待辦事項 (Todo)

一個簡單的待辦事項列表，支援新增、編輯和刪除任務。內容儲存在瀏覽器的本地儲存空間 (Local Storage)。

範例：

```yaml
- type: to-do
```

預覽：

![](images/todo-widget-preview.png)

若要調整任務順序，請拖曳任務頂部：

![](images/reorder-todo-tasks-prevew.gif)

若要刪除任務，將滑鼠懸停於其上點擊垃圾桶圖示。

#### 屬性列表 (Properties)

| 名稱 | 類型 | 必填 | 預設值 |
| ---- | ---- | -------- | ------- |
| id | 字串 | 否 | |

##### `id`

待辦清單的 ID。如果您想使用多個待辦清單，必須為每個清單指定不同的 ID。ID 用於在瀏覽器的本地儲存中區分資料。這意味著同一個 ID 的清單會共享相同的內容。

#### 鍵盤快捷鍵 (Keyboard shortcuts)
| 按鍵 | 動作 | 條件 |
| ---- | ------ | --------- |
| <kbd>Enter</kbd> | 在清單底部新增任務 | 聚焦在新增任務欄位時 |
| <kbd>Ctrl</kbd> + <kbd>Enter</kbd> | 在清單頂部新增任務 | 聚焦在新增任務欄位時 |
| <kbd>Down Arrow</kbd> | 聚焦於最後新增的任務 | 聚焦在新增任務欄位時 |
| <kbd>Escape</kbd> | 聚焦回新增任務欄位 | 聚焦於個別任務時 |

### 監控 (Monitor)
顯示多個站點是否可在線存取。系統會向指定 URL 發送 GET 請求，若響應碼為 200 即視為 OK。響應時長（毫秒）也會同時顯示。

範例：

```yaml
- type: monitor
  cache: 1m
  title: 服務狀態
  sites:
    - title: Jellyfin
      url: https://jellyfin.yourdomain.com
      icon: /assets/jellyfin-logo.png
    - title: Gitea
      url: https://gitea.yourdomain.com
      icon: /assets/gitea-logo.png
    - title: Immich
      url: https://immich.yourdomain.com
      icon: /assets/immich-logo.png
    - title: AdGuard Home
      url: https://adguard.yourdomain.com
      icon: /assets/adguard-logo.png
    - title: Vaultwarden
      url: https://vault.yourdomain.com
      icon: /assets/vaultwarden-logo.png
```

預覽：

![](images/monitor-widget-preview.png)

將滑鼠懸停在 "ERROR" 文字上可查看更多錯誤細節。

#### 屬性列表 (Properties)

| 名稱 | 類型 | 必填 | 預設值 |
| ---- | ---- | -------- | ------- |
| sites | 陣列 | 是 | |
| style | 字串 | 否 | |
| show-failing-only | 布林值 | 否 | false |

##### `show-failing-only` (僅顯示故障項目)
設為 `true` 時，僅列出離線的站點。

##### `style` (樣式)
更改組件外觀。可選值為 `compact` (緊湊)。

`compact` 預覽：

![](images/monitor-widget-compact-preview.png)

##### `sites` (站點配置)

個別站點的屬性：

| 名稱 | 類型 | 必填 | 預設值 |
| ---- | ---- | -------- | ------- |
| title | 字串 | 是 | |
| url | 字串 | 是 | |
| check-url | 字串 | 否 | |
| error-url | 字串 | 否 | |
| icon | 字串 | 否 | |
| timeout | 字串 | 否 | 3s |
| allow-insecure | 布林值 | 否 | false |
| same-tab | 布林值 | 否 | false |
| alt-status-codes | 陣列 | 否 | |
| basic-auth | 物件 | 否 | |

`title` (標題)

用於標示該站點的名稱。

`url` (網址)

被監控服務的網址，點擊標題時會跳轉到此處。若未指定 `check-url`，則此網址也用於狀態檢查。

`check-url` (檢查網址)

實際發送請求以判定狀態的網址。若未指定，則使用 `url`。

`error-url` (錯誤轉向網址)

若監控服務返回錯誤，點擊後會導向此網址。若未指定，則使用 `url`。

`icon` (圖示)

詳見 [圖示 (Icons)](#icons) 說明。

`timeout` (逾時)

等待伺服器響應的最長時間。超過此時間則視為不可達。範例：`5s`。

`allow-insecure`

是否忽略無效/自簽名憑證。

`same-tab`

是否在原分頁開啟連結。

`alt-status-codes`

除了 200 以外同樣視為「正常」的狀態碼。

```yaml
alt-status-codes:
  - 403
```

`basic-auth` (基本驗證)

受保護站點的 HTTP Basic Auth 憑據。

```yaml
basic-auth:
  username: your-username
  password: your-password
```

### 版本發布 (Releases)
顯示 GitHub、GitLab、Codeberg 或 Docker Hub 上特定儲存庫的最新版本。

範例：

```yaml
- type: releases
  show-source-icon: true
  repositories:
    - go-gitea/gitea
    - jellyfin/jellyfin
    - glanceapp/glance
    - codeberg:redict/redict
    - gitlab:fdroid/fdroidclient
    - dockerhub:gotify/server
```

預覽：

![](images/releases-widget-preview.png)

#### 屬性列表 (Properties)

| 名稱 | 類型 | 必填 | 預設值 |
| ---- | ---- | -------- | ------- |
| repositories | 陣列 | 是 |  |
| show-source-icon | 布林值 | 否 | false |  |
| token | 字串 | 否 | |
| gitlab-token | 字串 | 否 | |
| limit | 整數 | 否 | 10 |
| collapse-after | 整數 | 否 | 5 |

##### `repositories` (儲存庫)
要抓取最新版本的儲存庫列表。僅需 `owner/repo` 名稱。 GitLab、Codeberg 和 Docker Hub 的儲存庫需要加上前綴：

```yaml
repositories:
  - gitlab:inkscape/inkscape
  - dockerhub:glanceapp/glance
  - codeberg:redict/redict
```

Docker Hub 的官方鏡像可以省略 owner：

```yaml
repositories:
  - dockerhub:nginx
  - dockerhub:node
  - dockerhub:alpine
```

也可以指定具體 Tag：

```yaml
repositories:
  - dockerhub:nginx:latest
  - dockerhub:nginx:stable-alpine
```

若要包含預發布版 (prereleases)，請將儲存庫寫成物件格式並設置 `include-prereleases`：

**注意：此功能目前僅適用於 GitHub。**

```yaml
repositories:
  - gitlab:inkscape/inkscape
  - repository: glanceapp/glance
    include-prereleases: true
  - codeberg:redict/redict
```

##### `show-source-icon` (顯示來源圖示)
設為 `true` 時，會在儲存庫名稱旁顯示來源圖示 (GitHub/GitLab/Codeberg/Docker Hub)。

##### `token` (GitHub 權杖)
在未經驗證的情況下，GitHub 每小時限流 60 次請求。若追蹤儲存庫較多或快取時間極低，容易觸發限流。建議[從 GitHub 帳戶建立唯讀 token](https://github.com/settings/personal-access-tokens/new) 並在此處提供。

您可以透過 `${GITHUB_TOKEN}` 使用環境變數。

及在 `glance.yml` 中：

```yaml
- type: releases
  token: ${GITHUB_TOKEN}
  repositories: ...
```

##### `gitlab-token`
同上，但用於獲取 GitLab 版本。

##### `limit` (限制)
要顯示的最大版本數。

#### `collapse-after` (折疊觸發)
在出現「顯示更多」按鈕前顯示的版本數。設為 `-1` 則永不折疊。

### Docker 容器 (Docker Containers)

顯示 Docker 容器的狀態、圖示及選擇性的簡介。

![](images/docker-containers-preview.png)

```yaml
- type: docker-containers
  hide-by-default: false
```

> [!NOTE]
>
> 此組件需要存取 `docker.sock`。如果您在容器內運行 Glance，請掛載 socket：
>
> ```yaml
> services:
>   glance:
>     image: glanceapp/glance
>     volumes:
>       - /var/run/docker.sock:/var/run/docker.sock
> ```

容器的配置是透過各個容器的 labels 完成的：

```yaml
  jellyfin:
    image: jellyfin/jellyfin:latest
    labels:
      glance.name: Jellyfin
      glance.icon: si:jellyfin
      glance.url: https://jellyfin.domain.com
      glance.description: 電影與影集
```

或者，也可以在 `glance.yml` 的 `containers` 屬性中定義（鍵名為容器名，屬性名去掉 "glance." 前綴）：

```yaml
- type: docker-containers
  containers:
    container_name_1:
      name: 容器名稱
      description: 容器簡介
      url: https://container.domain.com
      icon: si:container-icon
      hide: false
```

對於由多個容器組成的服務，可在「主」容器設置 `glance.id` 並在「子」容器設置 `glance.parent`：

<details>
<summary>查看 <code>docker-compose.yml</code></summary>

<br>

```yaml
services:
  immich-server:
    image: ghcr.io/immich-app/immich-server
    labels:
      glance.name: Immich
      glance.icon: si:immich
      glance.url: https://immich.domain.com
      glance.description: 照片與影片管理
      glance.id: immich

  redis:
    image: docker.io/redis:6.2-alpine
    labels:
      glance.parent: immich
      glance.name: Redis

  database:
    image: docker.io/tensorchord/pgvecto-rs:pg14-v0.2.0
    labels:
      glance.parent: immich
      glance.name: 資料庫

  proxy:
    image: nginx:stable
    labels:
      glance.parent: immich
      glance.name: 代理伺服器
```
</details>
<br>

這會將所有子容器歸類在 `Immich` 容器下（滑鼠懸停時顯示）：

![](images/docker-container-parent.png)

若任一子容器離線，狀態會向上傳遞給父容器：

![](images/docker-container-parent2.png)

#### 屬性列表 (Properties)

| 名稱 | 類型 | 必填 | 預設值 |
| ---- | ---- | -------- | ------- |
| hide-by-default | 布林值 | 否 | false |
| format-container-names | 布林值 | 否 | false |
| sock-path | 字串 | 否 | /var/run/docker.sock |
| category | 字串 | 否 | |
| running-only | 布林值 | 否 | false |

##### `hide-by-default` (預設隱藏)
是否預設隱藏所有容器。若設為 `true`，您必須為想顯示的容器手動添加 `glance.hide: false` 標籤。反之則顯示所有容器，您可以用 `glance.hide: true` 隱藏特定項目。

##### `format-container-names` (格式化名稱)
設為 `true` 時，會自動將 `container_name_1` 格式的名稱轉換為 `Container Name 1`。

##### `sock-path`
Docker socket 路徑。也支援[遠端 socket](https://docs.docker.com/engine/daemon/remote-access/)或透過 [docker-socket-proxy](https://github.com/Tecnativa/docker-socket-proxy) 代理。

###### `category` (類別)
僅顯示具有指定 `glance.category` 標籤的容器。適用於想在多個組件中顯示不同容器集合的情況。

<details>
<summary>查看範例</summary>
<br>


```yaml
services:
  jellyfin:
    image: jellyfin/jellyfin:latest
    labels:
      glance.name: Jellyfin
      glance.category: media

  gitea:
    image: gitea/gitea:latest
    labels:
      glance.name: Gitea
      glance.category: dev-tools

  vaultwarden:
    image: vaultwarden/server:latest
    labels:
      glance.name: Vaultwarden
      glance.category: dev-tools
```

然後按類別過濾：

```yaml
- type: docker-containers
  title: 開發工具
  category: dev-tools

- type: docker-containers
  title: 媒體服務
  category: media
```

</details>

##### `running-only` (僅顯示運行中)
設為 `true` 時僅顯示目前正在運行的容器。

#### 標籤列表 (Labels)
| 名稱 | 說明 |
| ---- | ----------- |
| glance.name | 顯示名稱。若未指定則使用容器原始名稱。 |
| glance.icon | 詳見 [圖示 (Icons)](#icons) 說明。 |
| glance.url | 點擊標題跳轉的 URL。 |
| glance.same-tab | 是否在原分頁開啟。預設為 `false`。 |
| glance.description | 在 UI 中顯示的小段簡介。 |
| glance.hide | 是否隱藏該容器。 |
| glance.id | 自定義 ID，用於父子結構分組。 |
| glance.parent | 父容器 ID。 |
| glance.category | 容器類別，用於按類別過濾。 |

### DNS 統計 (DNS Stats)
顯示來自自託管廣告過濾 DNS 的統計數據，支援 AdGuard Home, Pi-hole 或 Technitium。

範例：

```yaml
- type: dns-stats
  service: adguard
  url: https://adguard.domain.com/
  username: admin
  password: ${ADGUARD_PASSWORD}
```

預覽：

![](images/dns-stats-widget-preview.png)

> [!NOTE]
>
> 使用 AdGuard Home 時，頂部第三個統計數據為平均延遲；使用 Pi-hole 或 Technitium 時則為封鎖總量。

#### 屬性列表 (Properties)

| 名稱 | 類型 | 必填 | 預設值 |
| ---- | ---- | -------- | ------- |
| service | 字串 | 否 | pihole |
| allow-insecure | 布林值 | 否 | false |
| url | 字串 | 是 |  |
| username | 字串 | 當服務為 `adguard` 時 |  |
| password | 字串 | 當服務為 `adguard` 或 `pihole-v6` 時 |  |
| token | 字串 | 當服務為 `pihole` 時 |  |
| hide-graph | 布林值 | 否 | false |
| hide-top-domains | 布林值 | 否 | false |
| hour-format | 字串 | 否 | 12h |

##### `service` (服務類型)
可选 `adguard`、`technitium`、`pihole` (5.x 以下版本) 或 `pihole-v6` (6.x 以上版本)。

##### `allow-insecure`
是否允許不安全/自簽名憑證。

##### `url`
服務的基礎網址。

##### `username` (使用者名稱)
僅在 AdGuard Home 下需要。

##### `password` (密碼)
AdGuard Home 需要管理密碼。
Pi-hole v6+ 同樣需要管理密碼或 App 密碼 ( Settings -> Web Interface / API )。

##### `token` (權杖)
Pi-hole v5 及更早版本需要 API Token。
Technitium 也需要從管理界面生成的 Token。

##### `hide-graph` (隱藏圖表)
是否隱藏查詢量時間分佈圖。

##### `hide-top-domains` (隱藏熱門網域)
是否隱藏被封鎖最多的網域列表。

##### `hour-format` (時間格式)
圖表上的時間顯示格式。

### 伺服器統計 (Server Stats)
顯示 Glance 所在伺服器或其他伺服器的 CPU、記憶體及磁碟使用情況。

範例：

```yaml
- type: server-stats
  servers:
    - type: local
      name: 本機服務
```

預覽：

![](images/server-stats-preview.gif)

> [!NOTE]
>
> 該組件目前仍在開發中，某些功能可能不穩定或隨後調整。

若要顯示遠端伺服器資料，該伺服器需運行 Glance Agent。您可以在[此處](https://github.com/glanceapp/agent)下載 Agent，但請注意它仍處於開發階段。未來將支援 Glances 等其他提供商。

若 CPU 溫度超過 80°C，CPU 旁會出現火焰圖案，且進度條會轉為紅色（或您的負向顏色）以提醒注意：

![](images/server-stats-flame-icon.png)

#### 屬性列表 (Properties)
| 名稱 | 類型 | 必填 | 預設值 |
