import 'dart:js_interop';

@JS('sonaraPush.supported')
external bool _supported();

@JS('sonaraPush.permission')
external String _permission();

@JS('sonaraPush.current')
external JSPromise<JSString?> _current();

@JS('sonaraPush.subscribe')
external JSPromise<JSString?> _subscribe(String publicKey);

@JS('sonaraPush.unsubscribe')
external JSPromise<JSString?> _unsubscribe();

bool pushSupported() {
  try {
    return _supported();
  } catch (_) {
    return false;
  }
}

String pushPermission() {
  try {
    return _permission();
  } catch (_) {
    return 'unsupported';
  }
}

Future<String?> currentPushSubscription() async => (await _current().toDart)?.toDart;

Future<String?> subscribePush(String publicKey) async =>
    (await _subscribe(publicKey).toDart)?.toDart;

Future<String?> unsubscribePush() async => (await _unsubscribe().toDart)?.toDart;
