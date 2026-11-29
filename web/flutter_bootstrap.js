{{flutter_js}}
{{flutter_build_config}}

// 不帶 serviceWorkerSettings：Flutter 的 service worker 已經停用，帶了的話，
// 只要網站上有任何 service worker（例如推播用的 push-sw.js），它就會換成會自己解除註冊的版本，推播訂閱跟著被清掉。
_flutter.loader.load();
