[跳轉至函式定義](#functions)

## 範例 (Examples)

瞭解模板如何運作品最好的方式就是參考範例。以下是一些最常見的使用案例：

JSON 響應 (JSON response)：

```json
{
  "title": "我的標題",
  "content": "我的內容"
}
```

要存取 JSON 響應中的這兩個欄位，您可以使用以下方式：

```html
<div>{{ .JSON.String "title" }}</div>
<div>{{ .JSON.String "content" }}</div>
```

輸出：

```html
<div>我的標題</div>
<div>我的內容</div>
```

<hr>

JSON 響應：

```json
{
  "author": "張三",
  "posts": [
    {
      "title": "標題 1",
      "content": "內容 1"
    },
    {
      "title": "標題 2",
      "content": "內容 2"
    }
  ]
}
```

要迴圈遍歷貼文陣列，您可以使用以下方式：

```html
{{ range .JSON.Array "posts" }}
  <div>{{ .String "title" }}</div>
  <div>{{ .String "content" }}</div>
{{ end }}
```

輸出：

```html
<div>標題 1</div>
<div>內容 1</div>
<div>標題 2</div>
<div>內容 2</div>
```

請注意，在存取標題和內容時省略了 `.JSON`，這是因為 `range` 函式會將上下文 (context) 切換到目前的陣列元素。

如果您想在 `range` 內部存取最頂層的上下文，可以使用以下方式：

```html
{{ range .JSON.Array "posts" }}
  <div>{{ .String "title" }}</div>
  <div>{{ .String "content" }}</div>
  <div>{{ $.JSON.String "author" }}</div>
{{ end }}
```

輸出：

```html
<div>標題 1</div>
<div>內容 1</div>
<div>張三</div>
<div>標題 2</div>
<div>內容 2</div>
<div>張三</div>
```

<hr>

JSON 響應：

```json
[
    "蘋果",
    "香蕉",
    "櫻桃",
    "西瓜"
]
```

有些尷尬的是，當目前的上下文是基本類型而非物件時，指定類型的方式是使用空字串作為鍵值（key）。因此，要迴圈遍歷字串陣列，您可以使用以下方式：

```html
{{ range .JSON.Array "" }}
  <div>{{ .String "" }}</div>
{{ end }}
```

輸出：

```html
<div>蘋果</div>
<div>香蕉</div>
<div>櫻桃</div>
<div>西瓜</div>
```

要存取特定索引的項目，可以使用以下方式：

```html
<div>{{ .JSON.String "0" }}</div>
```

輸出：

```html
<div>蘋果</div>
```

<hr>

JSON 響應：

```json
{
    "user": {
        "address": {
            "city": "台北",
            "state": "台灣"
        }
    }
}
```

為了輕鬆地存取深層嵌套的物件，您可以使用以下點號標記法（dot notation）：

```html
<div>{{ .JSON.String "user.address.city" }}</div>
<div>{{ .JSON.String "user.address.state" }}</div>
```

輸出：

```html
<div>台北</div>
<div>台灣</div>
```

也支援在路徑的任何地方使用索引：

```json
{
    "users": [
        {
            "name": "李四"
        },
        {
            "name": "王五"
        }
    ]
}
```

```html
<div>{{ .JSON.String "users.0.name" }}</div>
<div>{{ .JSON.String "users.1.name" }}</div>
```

輸出：

```html
<div>李四</div>
<div>王五</div>
```

<hr>

JSON 響應：

```json
{
    "user": {
        "name": "趙六",
        "age": 30
    }
}
```

要檢查某個欄位是否存在，可以使用以下方式：

```html
{{ if .JSON.Exists "user.age" }}
  <div>{{ .JSON.Int "user.age" }}</div>
{{ else }}
  <div>未提供年齡</div>
{{ end }}
```

輸出：

```html
<div>30</div>
```

<hr>

JSON 響應：

```json
{
    "price": 100,
    "discount": 10
}
```

計算可以對整數（ints）或浮點數（floats）執行。如果兩個數字都是整數，將返回整數，否則返回浮點數。如果您嘗試除以零，將返回 0。如果您提供了非數字的值，將返回 `NaN`。

```html
{{ sub (.JSON.Int "price") (.JSON.Int "discount") }}
```

輸出：

```html
90
```

其他運算包括 `add` (加)、`mul` (乘)、`div` (除) 和 `mod` (取餘數)。

<hr>

JSON 響應：

```json
{
  "posts": [
    {
      "title": "探索量子計算的深度",
      "date": "2023-10-27T10:00:00Z"
    },
    {
      "title": "永續生活初學者指南",
      "date": "2023-11-15T14:30:00+01:00"
    },
    {
      "title": "酸種麵包烘焙藝術",
      "date": "2023-12-03T08:45:22-08:00"
    }
  ]
}
```

要解析日期並顯示相對時間（例如：2h, 1d 等），您可以使用以下方式：

```html
{{ range .JSON.Array "posts" }}
  <div>{{ .String "title" }}</div>
  <div {{ .String "date" | parseTime "rfc3339" | toRelativeTime }}></div>
{{ end }}
```

`parseTime` 函式接受兩個參數：日期字串的佈局（layout）和日期字串本身。佈局可以是以下之一："RFC3339"、"RFC3339Nano"、"DateTime"、"DateOnly"、"TimeOnly"，或者是 Go 語言 [日期格式](https://pkg.go.dev/time#pkg-constants) 中的自定義佈局。

輸出：

```html
<div>探索量子計算的深度</div>
<div data-dynamic-relative-time="1698400800"></div>

<div>永續生活初學者指南</div>
<div data-dynamic-relative-time="1700055000"></div>

<div>酸種麵包烘焙藝術</div>
<div data-dynamic-relative-time="1701621922"></div>
```

您不必擔心內部實作，Glance 會在客戶端自動動態填充正確的相對時間。

這裡需要注意的是，`toRelativeTime` 的回傳值必須作為 HTML 標籤（如 `div`、`li`、`span` 等）的一個屬性使用。

<hr>

在某些情況下，您可能想知道響應的狀態碼。這可以使用以下方式：

```html
{{ if eq .Response.StatusCode 200 }}
  <p>成功！</p>
{{ else }}
  <p>獲取數據失敗</p>
{{ end }}
```

您也可以存取響應標頭：

```html
<div>{{ .Response.Header.Get "Content-Type" }}</div>
```

<hr>

JSON 響應：

```json
{"name": "Steve", "age": 30}
{"name": "Alex", "age": 25}
{"name": "John", "age": 35}
```

上述格式為 "[ndjson](https://docs.mulesoft.com/dataweave/latest/dataweave-formats-ndjson)" 或 "[JSON Lines](https://jsonlines.org/)"，其中每一行都是一個獨立的 JSON 物件。要解析此格式，您必須先在配置中禁用 JSON 驗證檢查，因為預設情況下響應預期為單個有效的 JSON 物件：

```yaml
- type: custom-api
  skip-json-validation: true
```

然後，要迭代每個物件，您可以使用 `.JSONLines`：

```html
{{ range .JSONLines }}
  <p>{{ .String "name" }} 今年 {{ .Int "age" }} 歲</p>
{{ end }}
```

輸出：

```html
<p>Steve 今年 30 歲</p>
<p>Alex 今年 25 歲</p>
<p>John 今年 35 歲</p>
```

關於從 JSON Lines 響應中選擇數據的其他方式，請參閱 [tidwall/gjson](https://github.com/tidwall/gjson/tree/master?tab=readme-ov-file#json-lines) 的文件。例如，要獲取所有名稱的陣列，您可以使用以下方式：

```html
{{ range .JSON.Array "..#.name" }}
  <p>{{ .String "" }}</p>
{{ end }}
```

輸出：

```html
<p>Steve</p>
<p>Alex</p>
<p>John</p>
```

<hr>

在某些情況下，您可能需要進行兩次連續的 API 呼叫，並將第一次呼叫的結果用於第二次呼叫。為了實現這一點，您可以從模板本身內部發起額外的 HTTP 請求，使用以下語法：

```yaml
- type: custom-api
  url: https://api.example.com/get-id-of-something
  template: |
    {{ $theID := .JSON.String "id" }}

    {{
      $something := newRequest (concat "https://api.example.com/something/" $theID)
        | withParameter "key" "value"
        | withHeader "Authorization" "Bearer token"
        | getResponse
    }}

    {{ $something.JSON.String "title" }}
```

在這裡，`$theID` 從第一次 API 呼叫的結果中檢索並用於第二次 API 呼叫。`newRequest` 函式建立一個新請求，而 `getResponse` 函式執行它。您還可以使用 `withParameter` 和 `withHeader` 選擇性地向請求添加參數和標頭。

如果您需要向需要動態參數的 URL 發起請求，可以在 YAML 中省略 `url` 屬性，並完全從模板內部運行請求：

```yaml
- type: custom-api
  title: 過去 24 小時的事件
  template: |
    {{
      $events := newRequest "https://api.example.com/events"
        | withParameter "after" (offsetNow "-24h" | formatTime "rfc3339")
        | getResponse
    }}

    {{ if eq $events.Response.StatusCode 200 }}
      {{ range $events.JSON.Array "events" }}
        <div>{{ .String "title" }}</div>
        <div {{ .String "date" | parseTime "rfc3339" | toRelativeTime }}></div>
      {{ end }}
    {{ else }}
      <p>獲取數據失敗: {{ $events.Response.Status }}</p>
    {{ end }}
```

*請注意，您需要手動檢查正確的狀態碼。*

## 函式定義 (Functions) {#functions}

以下函式可用於 `JSON` 物件：

- `String(key string) string`: 以字串形式回傳鍵值。
- `Int(key string) int`: 以整數形式回傳鍵值。
- `Float(key string) float`: 以浮點數形式回傳鍵值。
- `Bool(key string) bool`: 以布林值形式回傳鍵值。
- `Array(key string) []JSON`: 以 `JSON` 物件陣列形式回傳鍵值。
- `Exists(key string) bool`: 如果鍵值存在於 JSON 物件中則回傳 true。

以下函式可用於 `Options` 物件：

- `StringOr(key string, default string) string`: 回傳字串形式的鍵值，如果不存在則回傳預設值。
- `IntOr(key string, default int) int`: 回傳整數形式的鍵值，如果不存在則回傳預設值。
- `FloatOr(key string, default float) float`: 回傳浮點數形式的鍵值，如果不存在則回傳預設值。
- `BoolOr(key string, default bool) bool`: 回傳布林值形式的鍵值，如果不存在則回傳預設值。
- `JSON(key string) JSON`: 回傳序列化為字串的 `JSON` 物件，如果不存在則拋出錯誤。

以下是由 Glance 提供的輔助函式：

- `toFloat(i int) float`: 將整數轉換為浮點數。
- `toInt(f float) int`: 將浮點數轉換為整數。
- `toRelativeTime(t time.Time) template.HTMLAttr`: 將 Time 轉換為相對時間（如 2h, 1d 等）並動態更新。**注意：** 此函式的值必須作為 HTML 標籤的屬性使用，例如 `<span {{ toRelativeTime .Time }}></span>`。
- `now() time.Time`: 回傳目前時間。
- `offsetNow(offset string) time.Time`: 回傳帶有偏移量的目前時間。偏移量可以是正數或負數，格式必須為 "3h"、"-1h" 或 "2h30m10s"。
- `duration(str string) time.Duration`: 將字串（如 `1h`、`24h`、`5h30m` 等）解析為 `time.Duration`。
- `parseTime(layout string, s string) time.Time`: 將字串解析為 time.Time。佈局必須符合 Go 語言的 [日期格式](https://pkg.go.dev/time#pkg-constants)。您也可以使用以下預設值替代字面格式："unix"、"RFC3339"、"RFC3339Nano"、"DateTime"、"DateOnly"。
- `formatTime(layout string, s string) time.Time`: 將 `time.Time` 格式化為字串。佈局使用與 `parseTime` 相同的格式。
- `parseLocalTime(layout string, s string) time.Time`: 同上，但在缺少時區資訊時，將使用本地時區而非 UTC。
- `parseRelativeTime(layout string, s string) time.Time`: `{{ .String "date" | parseTime "rfc3339" | toRelativeTime }}` 的簡寫。
- `add(a, b float) float`: 兩數相加。
- `sub(a, b float) float`: 兩數相減。
- `mul(a, b float) float`: 兩數相乘。
- `div(a, b float) float`: 兩數相除。
- `mod(a, b int) int`: 除法後的餘數 (a % b)。
- `formatApproxNumber(n int) string`: 將數字格式化為更易讀的形式，例如 1000 -> 1k。
- `formatNumber(n float|int) string`: 使用逗號格式化數字，例如 1000 -> 1,000。
- `trimPrefix(prefix string, str string) string`: 去除字串的前綴。
- `trimSuffix(suffix string, str string) string`: 去除字串的後綴。
- `trimSpace(str string) string`: 去除字串兩端的空白。
- `replaceAll(old string, new string, str string) string`: 取代字串中所有出現的指定子字串。
- `replaceMatches(pattern string, replacement string, str string) string`: 取代字串中所有符合正規表達式的部分。
- `findMatch(pattern string, str string) string`: 尋找字串中第一個符合正規表達式的部分。
- `findSubmatch(pattern string, str string) string`: 尋找字串中第一個符合正規表達式的子匹配。
- `sortByString(key string, order string, arr []JSON): []JSON`: 根據字串鍵值對 JSON 物件陣列進行升冪或降冪排序。
- `sortByInt(key string, order string, arr []JSON): []JSON`: 根據整數鍵值對 JSON 物件陣列進行升冪或降冪排序。
- `sortByFloat(key string, order string, arr []JSON): []JSON`: 根據浮點數鍵值對 JSON 物件陣列進行升冪或降冪排序。
- `sortByTime(key string, layout string, order string, arr []JSON): []JSON`: 根據時間鍵值對 JSON 物件陣列進行升冪或降冪排序。佈局必須符合 Go 語言的日期格式。
- `concat(strings ...string) string`: 將多個字串連接在一起。
- `unique(key string, arr []JSON) []JSON`: 根據給定鍵值回傳唯一的 JSON 物件陣列。
- `percentChange(current float, previous float) float`: 計算兩個數字之間的百分比變化。
- `startOfDay(t time.Time) time.Time`: 回傳指定時間當天的開始。
- `endOfDay(t time.Time) time.Time`: 回傳指定時間當天的結束。

以下由 Go 語言 `text/template` 提供的輔助函式同樣可用：

- `eq(a, b any) bool`: 比較兩個值是否相等。
- `ne(a, b any) bool`: 比較兩個值是否不相等。
- `lt(a, b any) bool`: 比較 a 是否小於 b。
- `le(a, b any) bool`: 比較 a 是否小於或等於 b。
- `gt(a, b any) bool`: 比較 a 是否大於 b。
- `ge(a, b any) bool`: 比較 a 是否大於或等於 b。
- `and(args ...bool) bool`: 如果**所有**參數皆為 true 則回傳 true；接受兩個或以上布林值。
- `or(args ...bool) bool`: 如果**任一**參數為 true 則回傳 true；接受兩個或以上布林值。
- `not(a bool) bool`: 回傳值的相反布林值。
- `index(a any, b int) any`: 回傳陣列中指定索引的值。
- `len(a any) int`: 回傳陣列的長度。
- `printf(format string, a ...any) string`: 回傳格式化後的字串。
