import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_theme.dart';

/// 顯示 Markdown：標題、清單、粗體、引用都照格式顯示。關係摘要和陪聊回覆都是 Markdown。
///
/// [style] 是內文的字型與顏色，標題和引用都從它推出來，放在有底色的泡泡裡時傳入泡泡的文字顏色。
class MarkdownText extends StatelessWidget {
  final String data;
  final TextStyle? style;
  final bool selectable;

  const MarkdownText(this.data, {super.key, this.style, this.selectable = false});

  @override
  Widget build(BuildContext context) {
    return MarkdownBody(
      data: data,
      selectable: selectable,
      // AI 常用單一換行分段，照原樣換行
      softLineBreak: true,
      styleSheet: _styleSheet(context),
      onTapLink: (_, href, __) {
        final uri = href == null ? null : Uri.tryParse(href);
        if (uri != null) launchUrl(uri, mode: LaunchMode.externalApplication);
      },
    );
  }

  MarkdownStyleSheet _styleSheet(BuildContext context) {
    final base = style ?? context.text.bodyMedium ?? const TextStyle();
    final size = base.fontSize ?? 14;
    final heading = base.copyWith(fontWeight: FontWeight.w700, height: 1.4);
    final quoteLine = (base.color ?? context.colors.onSurface).withValues(alpha: 0.35);

    return MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
      p: base,
      listBullet: base,
      strong: const TextStyle(fontWeight: FontWeight.w700),
      em: const TextStyle(fontStyle: FontStyle.italic),
      h1: heading.copyWith(fontSize: size + 4),
      h2: heading.copyWith(fontSize: size + 2),
      h3: heading.copyWith(fontSize: size + 1),
      h4: heading,
      h5: heading,
      h6: heading,
      h1Padding: const EdgeInsets.only(top: 8),
      h2Padding: const EdgeInsets.only(top: 8),
      h3Padding: const EdgeInsets.only(top: 6),
      blockSpacing: 10,
      blockquote: base,
      blockquotePadding: const EdgeInsets.only(left: 12, top: 2, bottom: 2),
      blockquoteDecoration: BoxDecoration(
        border: Border(left: BorderSide(color: quoteLine, width: 3)),
      ),
      horizontalRuleDecoration: BoxDecoration(
        border: Border(top: BorderSide(color: quoteLine)),
      ),
    );
  }
}

/// 把 Markdown 換成一行純文字，給清單裡只顯示一兩行的預覽用。
String markdownPreview(String markdown) => markdown
    .split('\n')
    .map((line) => line.replaceFirst(RegExp(r'^\s{0,3}(#{1,6}\s+|>\s?|[-*+]\s+|\d+[.、]\s*)'), ''))
    .join(' ')
    .replaceAll(RegExp(r'\*\*|__|`|~~'), '')
    .replaceAll(RegExp(r'(?<!\w)[*_](?!\s)|(?<!\s)[*_](?!\w)'), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();
