# 擴充功能 (Extensions)

> [!IMPORTANT]
>
> **本文件以及擴充功能特性目前仍在開發中。API 未來可能會有所變動。您需要自行負責維護您開發的擴充功能。**

## 概述 (Overview)

為了將開發擴充功能所需的知識降到最低，擴充功能並非複雜的協議，而僅僅是對伺服器的 HTTP 請求，並返回一些特殊的標頭 (Headers)。Glance 與擴充功能之間的互動如下圖所示：

![](images/extension-overview.png)

如果您知道如何架設 HTTP 伺服器並了解一些 HTML 和 CSS，就可以開始構建自己的擴充功能了。

> [!TIP]
>
> 預設情況下，擴充功能小組件的快取時間為 30 分鐘。為了避免每次修改擴充功能後都要重啟 Glance，您可以將小組件的快取時間設置為 1 秒：
> ```yaml
> - type: extension
>   url: http://localhost:8081
>   cache: 1s
> ```

## 標頭 (Headers)

### `Widget-Title`
用於指定小組件的標題。如果未提供，小組件標題將預設為 "Extension"。

### `Widget-Title-URL`
用於指定點擊小組件標題時將打開的 URL。如果使用者在其配置中指定了 `title-url`，則該配置的優先級將高於此標頭。

### `Widget-Content-Type`
用於指定擴充功能返回的內容類型。如果未提供，內容將以純文字形式顯示。

### `Widget-Content-Frameless`
當設置為 `true` 時，小組件內容將以無框形式顯示，不帶預設的背景或「外框」。

## 內容類型 (Content Types)

> [!NOTE]
>
> 目前僅支援 `html` 內容類型。長期目標是提供通用的內容類型，如 `videos`、`forum-posts`、`markets`、`streams` 等，這些類型將以 JSON 格式返回，並由 Glance 使用現有的樣式和功能顯示，讓擴充功能開發者在專注於提供數據的同時，也能實現原生外觀。

### `html`
將內容顯示為 HTML。這要求使用者將 `allow-potentially-dangerous-html` 屬性設置為 `true`，否則內容將顯示為純文字。

#### 使用現有的類別 (Classes) 和功能
Glance 中的大部分特性都可以輕鬆地在您的自定義 HTML 擴充功能中使用。以下是其中一些特性的範例：

```html
<p class="color-subdue">暗色文字 (Subdue)</p>
<p>基礎色文字 (Base)</p>
<p class="color-highlight">高亮色文字 (Highlight)</p>
<p class="color-primary">主色調文字 (Primary)</p>
<p class="color-positive">正向色文字 (Positive)</p>
<p class="color-negative">負向色文字 (Negative)</p>

<hr class="margin-block-15">

<p class="size-h1">字體大小 1</p>
<p class="size-h2">字體大小 2</p>
<p class="size-h3">字體大小 3</p>
<p class="size-h4">字體大小 4</p>
<p class="size-base">基礎字體大小</p>
<p class="size-h5">字體大小 5</p>
<p class="size-h6">字體大小 6</p>

<hr class="margin-block-15">

<a class="visited-indicator" href="#notvisitedprobably">帶有訪問過標記的連結</a>

<hr class="margin-block-15">

<a class="color-primary-if-not-visited" href="#notvisitedprobably">若未訪問過則顯示主色調的連結</a>

<hr class="margin-block-15">

<p>事件發生於 <span data-dynamic-relative-time="<unix timestamp>"></span> 前</p>

<hr class="margin-block-15">

<ul class="list-horizontal-text">
    <li>水平</li>
    <li>列表</li>
    <li>包含</li>
    <li>多個</li>
    <li>文字</li>
    <li>項目</li>
</ul>

<hr class="margin-block-15">

<ul class="list list-gap-10 list-with-separator">
    <li>列表</li>
    <li>帶有</li>
    <li>間距</li>
    <li>以及</li>
    <li>橫線</li>
    <li>分隔</li>
</ul>

<hr class="margin-block-15">

<ul class="list collapsible-container" data-collapse-after="3">
    <li>可折疊</li>
    <li>列表</li>
    <li>包含</li>
    <li>多個</li>
    <li>項目</li>
    <li>點擊</li>
    <li>下方</li>
    <li>按鈕</li>
    <li>就會</li>
    <li>展開</li>
</ul>

<hr class="margin-bottom-15">

<p class="margin-bottom-10">延遲載入的圖片：</p>

<img src="https://picsum.photos/200" alt="" loading="lazy">

<hr class="margin-block-15">

<p class="margin-bottom-10">貼文列表：</p>

<ul class="list list-gap-14 collapsible-container" data-collapse-after="5">
    <li>
        <a class="size-h3 color-primary-if-not-visited" href="#link">Lorem ipsum dolor, sit amet consectetur adipisicing elit. Voluptatum, ipsa?</a>
        <ul class="list-horizontal-text">
            <li data-dynamic-relative-time="<unix timestamp>"></li>
            <li>3,321 分</li>
            <li>139 則評論</li>
        </ul>
    </li>
    <li>
        <a class="size-h3 color-primary-if-not-visited" href="#link">Lorem ipsum dolor, sit amet consectetur adipisicing elit. Voluptatum, ipsa?</a>
        <ul class="list-horizontal-text">
            <li data-dynamic-relative-time="<unix timestamp>"></li>
            <li>3,321 分</li>
            <li>139 則評論</li>
        </ul>
    </li>
    <li>
        <a class="size-h3 color-primary-if-not-visited" href="#link">Lorem ipsum dolor, sit amet consectetur adipisicing elit. Voluptatum, ipsa?</a>
        <ul class="list-horizontal-text">
            <li data-dynamic-relative-time="<unix timestamp>"></li>
            <li>3,321 分</li>
            <li>139 則評論</li>
        </ul>
    </li>
</ul>
```

以上所有內容將呈現如下效果：

![](images/extension-html-reusing-existing-features-preview.png)

**類別名稱或特性可能會隨時變動，再次提醒，您需要自行負責維護您開發的擴充功能。**
