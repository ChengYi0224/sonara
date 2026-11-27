import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/config/env.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common.dart';
import 'google_button_stub.dart'
    if (dart.library.js_interop) 'google_button_web.dart' as platform;

bool get _isIos => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

/// 有帶入對應平台的 OAuth 用戶端 ID 才顯示 Google 登入。
bool get googleSignInAvailable =>
    _isIos ? Env.googleClientIdIos.isNotEmpty : Env.googleClientIdWeb.isNotEmpty;

Future<void>? _initFuture;

Future<void> _ensureInitialized() => _initFuture ??= GoogleSignIn.instance.initialize(
      clientId: kIsWeb
          ? Env.googleClientIdWeb
          : (_isIos ? Env.googleClientIdIos : null),
      // Android 與 iOS 原生要指定 serverClientId，拿到的 ID Token 後端才驗得過
      serverClientId: kIsWeb ? null : Env.googleClientIdWeb,
    );

/// 登入頁下方的「或」分隔線與 Google 登入按鈕。
class GoogleSignInSection extends ConsumerStatefulWidget {
  const GoogleSignInSection({super.key});

  @override
  ConsumerState<GoogleSignInSection> createState() => _GoogleSignInSectionState();
}

class _GoogleSignInSectionState extends ConsumerState<GoogleSignInSection> {
  StreamSubscription<GoogleSignInAuthenticationEvent>? _sub;
  late final Future<void> _ready;

  @override
  void initState() {
    super.initState();
    _ready = _ensureInitialized().then((_) {
      if (!mounted) return;
      _sub = GoogleSignIn.instance.authenticationEvents.listen(
        _onEvent,
        onError: _onError,
      );
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _onEvent(GoogleSignInAuthenticationEvent event) async {
    if (event is! GoogleSignInAuthenticationEventSignIn) return;
    final idToken = event.user.authentication.idToken;
    if (idToken == null) {
      _toast('Google 沒有回傳登入憑證，請再試一次');
      return;
    }
    final ok = await ref.read(authStateProvider.notifier).loginWithGoogle(idToken);
    // 成功時 router 會自動導向，失敗才需要提示
    if (!ok) _toast(ref.read(authStateProvider).errorMessage ?? 'Google 登入失敗');
  }

  void _onError(Object error) {
    if (error is GoogleSignInException &&
        error.code == GoogleSignInExceptionCode.canceled) {
      return;
    }
    _toast('Google 登入失敗');
  }

  void _toast(String message) {
    if (!mounted) return;
    showToast(context, message, error: true);
  }

  Future<void> _authenticate() async {
    try {
      await GoogleSignIn.instance.authenticate();
    } catch (e) {
      _onError(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = ref.watch(authStateProvider.select((s) => s.isLoading));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        Row(
          children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                '或',
                style: context.text.labelMedium?.copyWith(color: context.sonara.subtle),
              ),
            ),
            const Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: 20),
        FutureBuilder<void>(
          future: _ready,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const SizedBox(height: 44);
            }
            if (snap.hasError) {
              return Text(
                'Google 登入目前無法使用',
                textAlign: TextAlign.center,
                style: context.text.bodySmall?.copyWith(color: context.sonara.muted),
              );
            }
            return LayoutBuilder(
              builder: (context, constraints) {
                final webButton = platform.renderGoogleButton(constraints.maxWidth);
                if (webButton != null) {
                  return Center(child: SizedBox(height: 44, child: webButton));
                }
                return OutlinedButton.icon(
                  onPressed: busy ? null : _authenticate,
                  icon: const Icon(Icons.account_circle_outlined, size: 20),
                  label: const Text('使用 Google 帳號繼續'),
                );
              },
            );
          },
        ),
      ],
    );
  }
}
