<p align="center"><img src="docs/logo.png"></p>
<h1 align="center">Glance (繁體中文版)</h1>
<p align="center">
  <a href="#installation">安裝</a> •
  <a href="docs/configuration.md#configuring-glance">配置</a> •
  <a href="https://discord.com/invite/7KQ7Xa9kJd">Discord</a> •
  <a href="https://github.com/sponsors/glanceapp">贊助</a>
</p>
<p align="center">
  <a href="https://github.com/glanceapp/community-widgets">社群小組件</a> •
  <a href="docs/preconfigured-pages.md">預配置頁面</a> •
  <a href="docs/themes.md">主題</a>
</p>

<p align="center">一個輕量級、高度可客製化的儀表板，<br>在美觀、流暢的介面中顯示您的各種訂閱源</p>

![](docs/images/readme-main-image.png)

---

## 🚀 PK369 專屬開發者指南 (快速開始)

為了解決開發環境配置與安全問題，本專案已配置 **Docker 沙盒測試環境**。

### 前置需求：安裝 Docker Desktop

本專案使用 Docker 容器作為隔離的執行環境。開始之前，必須先安裝並啟動 **Docker Desktop**。

1.  前往 [Docker 官方下載頁面](https://www.docker.com/products/docker-desktop/)，選擇對應您晶片版本（**Apple Chip** 或 Intel）下載。
2.  安裝完成後，打開 **Docker Desktop**，等待左下角狀態變為綠色的 **"Engine Running"**。
3.  往後每次開發前，請確認 Docker Desktop 已在背景執行（選單列會出現鯨魚圖示 🐳）。

> **授權說明**：Docker Desktop 對個人開發者、小型團隊（< 250 人且年營收 < 1,000 萬美元）及教育/開源用途**完全免費**。

---

### 如何觀察執行狀態？

| 我想看什麼 | 去哪裡看 |
|---|---|
| Glance 儀表板的**畫面成果** | 瀏覽器開啟 [http://localhost:8080](http://localhost:8080) |
| 容器的**背景運行狀態**（CPU、記憶體）| 打開 **Docker Desktop App** → Containers |
| 容器的**即時日誌 / 錯誤訊息** | Docker Desktop → 點選容器名稱 → Logs，或用下方指令 |

---

### 1. 啟動開發沙盒
在終端機執行：
```bash
./sandbox/start-sandbox.sh
```
啟動後，請造訪：[http://localhost:8080](http://localhost:8080)

### 2. 開發流程
*   **修改代碼**：直接在根目錄下修改 Go 或 UI 相關代碼。
*   **套用變更**：再次執行 `./sandbox/start-sandbox.sh`，系統會自動重新編譯並重啟容器。
*   **修改配置**：直接編輯 `sandbox/config/glance.yml` 即可即時調整儀表板組件。

### 3. 🐳 Docker 指令速查表

#### 日常操作

| 我想做什麼 | 指令 |
|---|---|
| 修改代碼後重新部署 | `./sandbox/start-sandbox.sh` |
| 只改設定檔後快速更新 | `docker compose -f sandbox/docker-compose.sandbox.yml restart` |
| 確認容器是否正在跑 | `docker ps` |
| 停止沙盒服務 | `docker compose -f sandbox/docker-compose.sandbox.yml down` |
| 查看即時日誌（Debug） | `docker compose -f sandbox/docker-compose.sandbox.yml logs -f` |
| 只看最後 50 行日誌 | `docker compose -f sandbox/docker-compose.sandbox.yml logs --tail 50` |

#### 清理資源

```bash
# 刪除停止的容器與無用的 image（釋放磁碟空間）
docker system prune

# 查看 Docker 目前佔用的磁碟空間
docker system df
```

#### 直接操作本專案容器（容器名稱：`glance-pk369-sandbox`）

```bash
docker stop glance-pk369-sandbox
docker start glance-pk369-sandbox
docker logs glance-pk369-sandbox
```

---

## 特點
### 各種小組件 (Widgets)
* RSS 訂閱源
* Reddit 文章
* Hacker News 文章
* 天氣預報
* YouTube 頻道更新
* Twitch 頻道
* 市場價格 (股市/加密貨幣)
* Docker 容器狀態
* 伺服器狀態
* 自定義小組件
* [以及更多小組件清單...](docs/configuration_ch.md#widgets)

## 💡 核心概念 (Core Concepts)
為了更好地客製化您的儀表板，請了解以下基本術語：
*   **小組件 (Widget)**：網頁上呈現功能的基本單位，例如日曆、天氣、RSS 閱讀器等。
*   **配置 (Configuration)**：指透過 `glance.yml` 檔案進行的設定，用來定義頁面佈局、主題以及要啟用哪些小組件。
*   **擴充功能 (Extension)**：一種特殊的小組件類型，允許開發者執行自定義的腳本或程式碼，以擴充內建小組件之外的功能。

### 快速與輕量
* 低記憶體佔用
* 極少依賴項
* 極簡原生 JavaScript (Vanilla JS)
* 單一執行檔 (<20mb)，提供多種 OS 與架構版本，Docker 鏡像同樣輕巧
* 未快取的頁面通常在 ~1 秒內載入（取決於網路速度與組件數量）

### 高客製化
* 多種佈局
* 根據需求建立多個頁面/標籤頁
* 每個組件都有豐富的配置選項
* 部分組件提供多種樣式
* 支援自定義 CSS

### 行動裝置優化
專為隨身攜帶使用而設計，響應式介面完美適配手機。

![](docs/images/mobile-preview.png)

### 支援主題
透過調整幾個參數即可輕鬆建立自己的主題，或從[已有的主題](docs/themes.md)中選擇。

![](docs/images/themes-example.png)

<br>

## 📊 目前搭載功能
目前系統預設配置了 **Home (首頁)**，包含以下核心組件：
*   **資訊流**: RSS 訂閱、Hacker News、Reddit、YouTube、Twitch。
*   **工具**: 日曆、天氣 (倫敦)。
*   **數據**: 金融市場行情、GitHub 版本發布追蹤。

👉 詳細配置清單與組件細節請參考：[功能網頁搭載追蹤文件](docs/active-pages-tracking.md)

<br>

## 配置 (Configuration)
配置是透過 YAML 檔案完成的。要了解有關佈局、如何添加更多頁面以及如何配置組件的更多資訊，請參見[配置文檔](docs/configuration.md#configuring-glance)。

<details>
<summary><strong>預覽範例配置文件 (glance.yml)</strong></summary>
<br>

```yaml
pages:
  - name: Home
    columns:
      - size: small
        widgets:
          - type: calendar
            first-day-of-week: monday

          - type: rss
            limit: 10
            collapse-after: 3
            cache: 12h
            feeds:
              - url: https://selfh.st/rss/
                title: selfh.st
                limit: 4
```
</details>

<br>

## 安裝 (Installation)

請選擇以下其中一種方法：

<details>
<summary><strong>使用 Docker Compose (推薦)</strong></summary>
<br>

建立一個名為 `glance` 的新目錄，並執行以下命令下載模板檔案：

```bash
mkdir glance && cd glance && curl -sL https://github.com/glanceapp/docker-compose-template/archive/refs/heads/main.tar.gz | tar -xzf - --strip-components 2
```

然後根據需求修改：
* `docker-compose.yml`：配置端口、儲存卷等
* `config/home.yml`：配置首頁組件
* `config/glance.yml`：配置主題或增添頁面

當準備就緒，執行：
```bash
docker compose up -d
```
</details>

<details>
<summary><strong>手動二進制安裝</strong></summary>
<br>

預編譯的二進制檔案適用於 Linux、Windows 和 macOS。您可以從[最新版本頁面](https://github.com/glanceapp/glance/releases/latest)下載。

執行範例：
```bash
./glance --config ./glance.yml
```
</details>

<br>

## 常見問題 (Common issues)
* **請求超時**：通常是由 AdGuard 或 Pi-Hole 的頻率限制引起的。
* **佈局損壞**：通常是由 Dark Reader 擴充功能引起的，請為該域名停用 Dark Reader。

<br>

## 常見問答 (FAQ)
* **頁面會自動更新嗎？** 不會，需要刷新頁面。但時鐘等部分組件會動態更新。
* **組件更新頻率？** 資料僅在載入頁面時獲取並快取。快取時間可自定義。
* **我可以製作自己的組件嗎？** 可以，支援 iframe、html、extension 以及 custom-api 小組件。

<br>

## 從原始碼建置 (Building from source)

### 使用 Go 編譯
需求：Go >= v1.23
```bash
go build -o build/glance .
```

### 使用 Docker 建置
```bash
docker build -t owner/glance:latest .
```

<br>

## 貢獻指南 (Contributing guidelines)
* 在開發新功能前，請先提交功能請求。
* 使用 `dev` 分支作為基礎分支進行功能開發或 Bug 修復。
* 避免引入新的依賴項。
* 避免修改導致不兼容的配置。
* 圖標請優先使用 [heroicons](https://heroicons.com/)。
* **本專案不使用 `package.json`**。

<br>

## 感謝
感謝所有資助、回報問題或參與開發的貢獻者！
