# GlancePK369 功能網頁搭載追蹤

本文件用於追蹤與記錄目前 `glancePK369` 專案執行後所搭載的網頁分頁及其功能配置。當 `glance.yml` 設定發生變動時，應同步更新此文件。

## 🌐 存取資訊
- **主要位址**: [http://localhost:8080](http://localhost:8080)
- **設定檔路徑**: `sandbox/config/glance.yml`

---

## 📄 頁面清單
目前共配置 **1** 個分頁：
1. [Home (首頁)](#home-首頁)

---

## 🛠 頁面詳細配置

### Home (首頁)
此頁面採用三欄式佈局，具體搭載組件如下：

#### 1. 左側欄 (Small)
| 功能組件 | 類型 (Type) | 說明 |
| :--- | :--- | :--- |
| **日曆** | `calendar` | 顯示當前日期，週一起始。 |
| **RSS 訂閱源** | `rss` | 追蹤 `selfh.st`, `ciechanow.ski`, `Josh Comeau` 等部落格。 |

#### 2. 中間欄 (Full)
| 功能組件 | 類型 (Type) | 說明 |
| :--- | :--- | :--- |
| **科技新聞組** | `group` | 整合 `Hacker News` 與 `Lobsters` 即時新聞。 |
| **YouTube 影片** | `videos` | 顯示 `LTT`, `Jeff Geerling`, `Fireship`, `MKBHD`, `Veritasium` 最新影片。 |
| **Reddit 社群** | `group` | 監控 `r/technology` 與 `r/selfhosted` 熱門貼文。 |

#### 3. 右側欄 (Small)
| 功能組件 | 類型 (Type) | 說明 |
| :--- | :--- | :--- |
| **天氣預報** | `weather` | 顯示倫敦 (London, UK) 目前天氣。 |
| **金融市場** | `markets` | 追蹤 `SPY`, `BTC-USD`, `NVDA`, `AAPL`, `MSFT` 價格。 |
| **GitHub 發布** | `releases` | 追蹤 `glance`, `gitea`, `immich`, `syncthing` 的新版本。 |

---

## 📝 維護說明
- **更新時機**: 每次修改 `sandbox/config/glance.yml` 中的 `pages` 或 `widgets` 配置後。
- **更新方式**: 手動更新此文檔中對應的表格內容。
- **最後更新日期**: 2026-04-25
