import 'dart:convert';

import 'package:dartshogi/dartshogi.dart';
import 'package:fake_async/fake_async.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' show ClientException;
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/chat/chat.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/study/study.dart';
import 'package:lichess_mobile/src/model/study/study_controller.dart';
import 'package:lichess_mobile/src/model/study/study_repository.dart';
import 'package:lichess_mobile/src/model/ui_events.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:mocktail/mocktail.dart';

import '../../network/fake_websocket_channel.dart';
import '../../test_container.dart';
import '../../view/study/study_screen_test.dart';

const _me = LightUser(id: UserId('sora'), name: 'sora');
const _first = StudyChapterId('1');
const _second = StudyChapterId('2');
final _socketRoute = Uri(path: '/study/$testId/socket/v6');

/// A study that the user has open, with a chapter `1` that is empty and a chapter `2`.
class _OpenStudy(final FakeAsync async, {final String role = 'w', final bool gamebook = false}) {
  this {
    when(
      () => repository.getStudy(
        id: testId,
        chapterId: any(named: 'chapterId'),
      ),
    ).thenAnswer((invocation) async {
      final chapterId = invocation.namedArguments[#chapterId] as StudyChapterId? ?? _first;
      requests++;
      if (requestError case final error?) throw error;
      return makeStudyData(
        makeStudy(
          chapter: makeChapter(id: chapterId, gamebook: gamebook),
          chapters: const IListConst([
            StudyChapterMeta(id: _first, name: ''),
            StudyChapterMeta(id: _second, name: ''),
          ]),
          members: IMap({_me.id: StudyMember(user: _me, role: role)}),
        ).copyWith(socketVersion: serverVersion),
        serverTree,
      );
    });
    makeContainer(
      authUser: const AuthUser(user: _me, token: 'token'),
      overrides: {
        studyRepositoryProvider: studyRepositoryProvider.overrideWith((ref) => repository),
        webSocketChannelFactoryProvider: webSocketChannelFactoryProvider.overrideWith(
          (ref) => FakeWebSocketChannelFactory((uri) {
            if (isOffline) throw const FormatException('offline');
            final channel = FakeWebSocketChannel(uri);
            if (channel.route == _socketRoute) {
              this.channel = channel;
              channel.sentMessagesExceptPing.listen((message) => sent.add(message as String));
            }
            return channel;
          }),
        ),
      },
    ).then((container) {
      this.container = container;
      screen = container.listen(provider, (_, _) {});
      container.read(uiEventBusProvider).stream.listen(warnings.add);
    });
    async.elapse(const Duration(seconds: 1));
    requests = 0;
  }

  final repository = MockStudyRepository();
  final provider = studyControllerProvider((id: testId, initialChapter: null));
  final warnings = <UiEvent>[];
  final sent = <String>[];
  late ProviderContainer container;

  /// What the screen listens to.
  late ProviderSubscription<AsyncValue<StudyState>> screen;
  late FakeWebSocketChannel channel;

  /// What the server answers to a request of a chapter, and how many it got.
  String serverTree = '';
  int serverVersion = 0;
  Exception? requestError;
  int requests = 0;

  bool isOffline = false;

  StudyController get controller => container.read(provider.notifier);
  StudyState get state => container.read(provider).requireValue;

  /// Plays a move, and returns the event with which the server confirms it.
  Map<String, Object?> play(String usi) {
    final path = state.currentPath;
    final chapterId = state.currentChapter.id;
    controller.onUserMove(MoveOrDrop.parse(usi)!);
    return {
      't': 'addNode',
      'v': ++serverVersion,
      'd': {
        'n': {'ply': 1, 'sfen': '', 'id': state.currentPath.last.toString(), 'usi': usi},
        'p': {'chapterId': chapterId.value, 'path': path.value},
        // The sri is not the one that the app sent.
        'w': {'u': 'sora', 's': '0123456789abcdef01234567'},
        's': true,
      },
    };
  }

  void receive(Map<String, Object?> event) {
    sendServerSocketMessages(_socketRoute, [jsonEncode(event)]);
    async.flushMicrotasks();
  }

  void refuse({String? chapterId = '1'}) => receive({
    't': 'reload',
    'd': chapterId == null ? null : {'chapterId': chapterId},
  });
}

void main() {
  setUpAll(() => registerFallbackValue(_first));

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

  group('a move that the server', () {
    test('confirms gives no warning', () {
      fakeAsync((async) {
        final study = _OpenStudy(async);
        final confirmations = [
          for (final usi in ['7g7f', '3c3d', '2g2f']) study.play(usi),
        ];
        async.flushMicrotasks();
        expect(study.sent.where((message) => message.contains('anaUsi')), hasLength(3));
        confirmations.forEach(study.receive);

        async.elapse(const Duration(minutes: 1));
        expect(study.warnings, isEmpty);
        expect(study.requests, 0);
      });
    });

    test('does not save gives one warning for all, and stays on the board', () {
      fakeAsync((async) {
        final study = _OpenStudy(async);
        study.play('7g7f');
        async.elapse(const Duration(seconds: 6));
        study.play('3c3d');
        async.elapse(const Duration(seconds: 3));
        expect(study.warnings, isEmpty);

        async.elapse(const Duration(seconds: 2));
        expect(study.warnings, [isA<ShowErrorEvent>()]);
        expect(study.state.currentPath.size, 2);

        study.play('2g2f');
        async.elapse(const Duration(minutes: 1));
        expect(study.warnings, hasLength(1));
      });
    });

    test('does not save gives a new warning once others were saved', () {
      fakeAsync((async) {
        final study = _OpenStudy(async);
        study.play('7g7f');
        async.elapse(const Duration(seconds: 11));
        study.serverVersion = 0;
        study.controller.reset();
        study.receive(study.play('2g2f'));
        study.play('3c3d');
        async.elapse(const Duration(seconds: 11));
        expect(study.warnings, hasLength(2));
      });
    });

    test('refuses gives one warning at once', () {
      fakeAsync((async) {
        final study = _OpenStudy(async);
        study.play('7g7f');
        study.play('3c3d');
        study.refuse();
        study.refuse();
        expect(study.warnings, hasLength(1));

        study.play('2g2f');
        study.refuse();
        async.elapse(const Duration(minutes: 1));
        expect(study.warnings, hasLength(1));
        expect(study.state.currentPath.size, 3);
      });
    });

    test('saves without the app hearing of it gives no warning', () {
      fakeAsync((async) {
        final study = _OpenStudy(async);
        study.play('7g7f');
        study
          ..serverTree = '7g7f'
          ..serverVersion = 5;
        async.elapse(const Duration(seconds: 11));
        expect(study.requests, 1);

        // The socket goes on from the version of the server.
        study.receive(study.play('3c3d'));
        async.elapse(const Duration(minutes: 1));
        expect(study.warnings, isEmpty);
        expect(study.requests, 1);
      });
    });

    test('does not save in the previous chapter gives a warning', () {
      fakeAsync((async) {
        final study = _OpenStudy(async);
        study.play('7g7f');
        study.controller.goToChapter(_second);
        async.elapse(const Duration(seconds: 11));
        expect(study.state.currentChapter.id, _second);
        expect(study.warnings, hasLength(1));
      });
    });

    test('confirms after a change of chapter gives no warning', () {
      fakeAsync((async) {
        final study = _OpenStudy(async);
        final confirmation = study.play('7g7f');
        study.controller.goToChapter(_second);
        async.flushMicrotasks();
        study.receive(confirmation);
        async.elapse(const Duration(minutes: 1));
        expect(study.warnings, isEmpty);
      });
    });
  });

  test('a move of the same squares in another chapter confirms nothing', () {
    fakeAsync((async) {
      final study = _OpenStudy(async);
      final confirmation = study.play('7g7f');
      ((confirmation['d']! as Map)['p'] as Map)['chapterId'] = '2';
      study.receive(confirmation);
      async.elapse(const Duration(seconds: 11));
      expect(study.warnings, hasLength(1));
    });
  });

  test('a reload that is not about a move gives no warning', () {
    fakeAsync((async) {
      final study = _OpenStudy(async);
      study.refuse();
      final confirmation = study.play('7g7f');
      study.refuse(chapterId: null);
      study.refuse(chapterId: '2');
      study.receive(confirmation);
      study.refuse();
      async.elapse(const Duration(minutes: 1));
      expect(study.warnings, isEmpty);
      expect(study.requests, 0);
    });
  });

  test('a move made without connection is only expected once it is sent', () {
    fakeAsync((async) {
      final study = _OpenStudy(async);
      study
        ..isOffline = true
        ..channel.closeFromServer();
      async.flushMicrotasks();
      final confirmation = study.play('7g7f');
      async.elapse(const Duration(minutes: 1));
      expect(study.sent.where((message) => message.contains('anaUsi')), isEmpty);
      expect(study.requests, 0);

      study.isOffline = false;
      while (!study.sent.any((message) => message.contains('anaUsi'))) {
        async.elapse(const Duration(seconds: 1));
      }
      async.elapse(const Duration(seconds: 8));
      expect(study.requests, 0);
      study.receive(confirmation);
      async.elapse(const Duration(minutes: 1));
      expect(study.warnings, isEmpty);
    });
  });

  test('checks a move again when the network fails, not when the server refuses', () {
    fakeAsync((async) {
      final study = _OpenStudy(async)..requestError = ClientException('no network');
      study.play('7g7f');
      async.elapse(const Duration(seconds: 25));
      expect(study.requests, 2);
      expect(study.warnings, isEmpty);

      study.requestError = ServerException(404, 'Not found', Uri(path: '/study'), null);
      async.elapse(const Duration(seconds: 10));
      expect(study.warnings, hasLength(1));
      async.elapse(const Duration(minutes: 1));
      expect(study.requests, 3);
    });
  });

  test('a move that is known, or deleted at once, is not expected', () {
    fakeAsync((async) {
      final study = _OpenStudy(async);
      study.receive(study.play('7g7f'));
      study.controller.reset();
      study.play('7g7f');
      study.play('3c3d');
      study.controller.deleteFromHere(study.state.currentPath);
      async.elapse(const Duration(minutes: 1));
      expect(study.warnings, isEmpty);
      expect(study.requests, 0);
    });
  });

  for (final (name, role, gamebook) in [
    ('a study that the user may only read', 'r', false),
    ('a lesson', 'w', true),
  ]) {
    test('nothing is sent nor expected in $name', () {
      fakeAsync((async) {
        final study = _OpenStudy(async, role: role, gamebook: gamebook);
        study.play('7g7f');
        async.elapse(const Duration(minutes: 1));
        expect(study.sent.where((message) => message.contains('anaUsi')), isEmpty);
        expect(study.warnings, isEmpty);
        expect(study.requests, 0);
      });
    });
  }

  test('leaving the study gives no warning', () {
    fakeAsync((async) {
      final study = _OpenStudy(async);
      study.play('7g7f');
      study.screen.close();
      async.elapse(const Duration(minutes: 1));
      expect(study.requests, 0);
      expect(study.warnings, isEmpty);
    });
  });
}
