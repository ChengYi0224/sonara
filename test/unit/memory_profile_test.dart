import 'package:flutter_test/flutter_test.dart';
import 'package:sonara/data/models/memory_profile_model.dart';
import 'package:sonara/domain/entities/memory_profile.dart';

void main() {
  test('個人檔案依標題切段，空段落也保留', () {
    const profile = MemoryProfile(content: '''## 習慣與偏好
- 不吃辣
- 晚上一點後才睡

## 希望怎麼被對待
（還不知道）

## 在意的人
- 小美：室友''');

    final sections = profile.sections;
    expect(sections.map((s) => s.title), ['習慣與偏好', '希望怎麼被對待', '在意的人']);
    expect(sections[0].items, ['不吃辣', '晚上一點後才睡']);
    expect(sections[1].items, isEmpty);
    expect(sections[2].items, ['小美：室友']);
  });

  test('後端還沒有檔案時是空的', () {
    final model = MemoryProfileModel.fromJson({'content': '', 'updated_at': null, 'edited_by_user': false});
    expect(model.toDomain().isEmpty, isTrue);
  });
}
