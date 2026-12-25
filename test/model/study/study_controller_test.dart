import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/chat/chat.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/study/study_controller.dart';
import 'package:lichess_mobile/src/model/study/study_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../network/fake_websocket_channel.dart';
import '../../test_container.dart';
import '../../view/study/study_screen_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the chat gets the new messages, and stays when going to another chapter', () async {
    final repository = MockStudyRepository();
    const second = StudyChapterId('2');
    final chat = (
      lines: [const ChatMessage(username: 'sora', message: 'Hello', troll: false, deleted: false)]
          .lock,
      writeable: true,
    );
    final study = makeStudy().copyWith(chat: chat);
    when(() => repository.getStudy(id: testId))
        .thenAnswer((_) async => makeStudyData(study, '7g7f'));
    when(() => repository.getStudy(id: testId, chapterId: second)).thenAnswer(
      (_) async => makeStudyData(study.copyWith(chapter: makeChapter(id: second)), '2g2f'),
    );
    final container = await makeContainer(
      overrides: {
        studyRepositoryProvider: studyRepositoryProvider.overrideWith((ref) => repository),
      },
    );
    final provider = studyControllerProvider((id: testId, initialChapter: null));
    container.listen(provider, (_, _) {});
    await container.read(provider.future);
    // The chat comes after the chapter.
    for (var i = 0; i < 100 && container.read(provider).requireValue.chatState == null; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    final before = container.read(provider).requireValue.chatState;
    expect(before?.messages, hasLength(1));

    sendServerSocketMessages(Uri(path: '/study/$testId/socket/v6'), [
      '{"t": "message", "d": {"u": "hayato", "t": "Welcome"}}',
    ]);
    await pumpEventQueue();
    expect(container.read(provider).requireValue.chatState?.messages.last.message, 'Welcome');

    await container.read(provider.notifier).goToChapter(second);

    final state = container.read(provider).requireValue;
    expect(state.study.chapter.id, second);
    expect(state.chatState?.messages, hasLength(2));
  });
}
