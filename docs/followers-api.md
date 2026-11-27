# Followers API 契約

App 的「粉絲動態」分頁會呼叫下面三個端點，實作在 bestieAI
`app/api/routers/followers.py` / `app/services/follower_api_service.py`。

連到尚未部署這些端點的舊版後端時：

- 端點回 404 / 405 / 501 時，App 會顯示「粉絲追蹤即將上線」，並提供「預覽示範資料」按鈕。
- 用 `flutter run --dart-define=FOLLOWER_DEMO=true` 可以直接以示範資料啟動，
  「我的 → 粉絲動態示範資料」開關也能切換。

所有端點都需要 `Authorization: Bearer <token>`，資料一律只回傳目前登入使用者自己的。

## 快照模型

每次「掃描」都抓一次完整 follower 名單存成快照，再和上一份比對：

- 上一份有、這一份沒有 → `lost`（退追）
- 這一份有、上一份沒有 → `gained`（新粉絲）

第一次掃描只建立基準，`gained` / `lost` 都是 0。

## `GET /followers/overview`

```json
{
  "follower_count": 1238,
  "following_count": 642,
  "last_snapshot_at": "2026-09-30T13:14:00Z",
  "snapshots": [
    { "id": 21, "taken_at": "2026-09-30T13:14:00Z", "follower_count": 1238, "gained": 5, "lost": 4 }
  ]
}
```

- `snapshots`：用來畫趨勢圖，建議回傳最近 60 天，順序不限（App 端會排序）。
- 尚未掃描過時回 `snapshots: []`，App 會顯示「先建立第一份粉絲快照」。

## `GET /followers/changes?type=lost|gained&limit=200&offset=0`

`type` 省略時兩種都回傳。依 `detected_at` 由新到舊排序。

```json
[
  {
    "ig_user_id": "1234567890",
    "username": "mia.chen",
    "full_name": "Mia Chen",
    "profile_pic_url": "https://…",
    "type": "lost",
    "detected_at": "2026-09-30T13:14:00Z",
    "first_seen_at": "2025-05-02T08:00:00Z",
    "is_following_back": true
  }
]
```

| 欄位 | 必填 | 說明 |
| --- | --- | --- |
| `first_seen_at` | 否 | 第一次在快照裡看到對方追蹤你的時間，App 用來顯示「追蹤你約 1.6 年」 |
| `is_following_back` | 否 | 偵測當下你是否仍追蹤對方。退追名單的「你仍追蹤」標記與篩選都靠它 |
| `profile_pic_url` | 否 | 缺少或載入失敗時 App 會改用字母頭像 |

## `POST /followers/snapshot`

觸發一次掃描並回傳這次的快照彙總（格式同 `snapshots` 的元素）：

```json
{ "id": 22, "taken_at": "2026-10-01T02:00:00Z", "follower_count": 1239, "gained": 2, "lost": 1 }
```

掃描可能要幾十秒（App 的 receive timeout 是 120 秒）。

| 狀態碼 | 情況 |
| --- | --- |
| `409` | 使用者尚未透過 Bot `login` 綁定 IG，或 session 已失效；`detail` 會說明如何重新綁定 |
| `429` | 距上次掃描不到 10 分鐘（避免觸發 IG 風控），附 `Retry-After` 標頭 |

抓「追蹤中」名單失敗時仍會記錄快照，只是 `following_count` 與 `is_following_back` 為 `null`。
