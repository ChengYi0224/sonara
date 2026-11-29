// 網頁推播的瀏覽器介面。網頁版接到 web/index.html 的 window.sonaraPush，
// 其他平台（測試、Android）一律回報不支援。
export 'push_bridge_stub.dart' if (dart.library.js_interop) 'push_bridge_web.dart';
