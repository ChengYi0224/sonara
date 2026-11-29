# 共用元件

做新畫面前先看這份。這裡有的就直接用，不要在頁面裡另寫一份。這次需要、這裡又沒有的，做成共用元件放進 `lib/presentation/widgets/`，再加進這份清單。

## 文字

| 元件 | 用途 | 位置 |
|---|---|---|
| `MarkdownText` | 顯示 Markdown，標題、清單、粗體、引用都照格式顯示。關係摘要、陪聊回覆都用它 | `widgets/markdown_text.dart` |
| `markdownPreview()` | 把 Markdown 換成一行純文字，給清單裡一兩行的預覽用 | `widgets/markdown_text.dart` |
| `PageHeading` | 分頁最上面的大標題，可以加一行副標題 | `widgets/common.dart` |
| `SectionHeader` | 卡片裡的區塊標題，左邊圖示，右邊可以放按鈕 | `widgets/common.dart` |
| `Pill` | 小標籤，例如狀態 | `widgets/common.dart` |

使用者自己打的字不要用 `MarkdownText`，照原樣顯示，裡面的星號、井號才不會被吃掉。

## 狀態

| 元件 | 用途 | 位置 |
|---|---|---|
| `LoadingView` | 整塊內容載入中 | `widgets/state_views.dart` |
| `MessageView` | 空狀態，可以放一顆按鈕帶使用者去做下一步 | `widgets/state_views.dart` |
| `ErrorView` | 載入失敗，附重試按鈕 | `widgets/state_views.dart` |

## 回饋與提示

| 元件 | 什麼時候用 | 位置 |
|---|---|---|
| `showToast()` | 操作完成的結果，幾秒後自己消失 | `widgets/common.dart` |
| `AlertBar` | 要處理才會消失的錯誤或警告，放在頁面頂端，點了帶到處理的地方 | `widgets/alert_bar.dart` |

## 其他

| 元件 | 用途 | 位置 |
|---|---|---|
| `Avatar` | 大頭貼，沒有圖片時顯示名字的第一個字，可以加角標 | `widgets/avatar.dart` |
| `BrandMark` | Sonara 的標誌 | `widgets/brand_mark.dart` |

## 用 Flutter 內建的

| 需求 | 用法 |
|---|---|
| 滑過去才看的短說明 | `Tooltip`，圖示按鈕直接用 `IconButton` 的 `tooltip` |
| 要輸入資料、或要確認才執行 | `showModalBottomSheet`，例如追蹤對象、編輯聯絡人；只要確認的用 `showDialog` 加 `AlertDialog` |
