import 'package:flutter/widgets.dart';
import 'package:google_sign_in_web/web_only.dart' as web;

/// 網頁版只能用 Google 自己畫的按鈕登入，登入結果從 GoogleSignIn.authenticationEvents 回來。
Widget? renderGoogleButton(double width) => web.renderButton(
      configuration: web.GSIButtonConfiguration(
        theme: web.GSIButtonTheme.filledBlack,
        size: web.GSIButtonSize.large,
        text: web.GSIButtonText.continueWith,
        shape: web.GSIButtonShape.pill,
        locale: 'zh-TW',
        minimumWidth: width.clamp(200, 400).toDouble(),
      ),
    );
