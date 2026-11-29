import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sonara/presentation/widgets/markdown_text.dart';

void main() {
  test('清單預覽把 Markdown 符號拿掉，接成一行', () {
    const md = '### 一、關係定性\n- **大學室友**，最近比較少聯絡\n> 這是推測\n1. 回覆變慢';
    expect(markdownPreview(md), '一、關係定性 大學室友，最近比較少聯絡 這是推測 回覆變慢');
  });

  testWidgets('AI 的文字照 Markdown 顯示，不會出現星號和井號', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: MarkdownText('### 標題\n**重點** 內容')),
    ));
    expect(find.textContaining('###'), findsNothing);
    expect(find.textContaining('**'), findsNothing);
    expect(find.textContaining('標題'), findsOneWidget);
    expect(find.textContaining('重點', findRichText: true), findsOneWidget);
  });
}
