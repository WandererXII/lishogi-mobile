import 'dart:async';
import 'dart:convert';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartshogi/dartshogi.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderScope;
import 'package:flutter_riverpod/misc.dart' show Override, ProviderOrFamily;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/account/account_preferences.dart' hide Challenge;
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/challenge/challenge.dart';
import 'package:lichess_mobile/src/model/clock/side_clock.dart';
import 'package:lichess_mobile/src/model/common/clock_config.dart';
import 'package:lichess_mobile/src/model/common/game.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/shogi.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/game_controller.dart';
import 'package:lichess_mobile/src/model/game/game_live_activity.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/game/playable_game.dart';
import 'package:lichess_mobile/src/model/lobby/game_seek.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:lichess_mobile/src/service/create_game_service.dart';
import 'package:lichess_mobile/src/service/sound_service.dart';
import 'package:lichess_mobile/src/styles/lichess_icons.dart';
import 'package:lichess_mobile/src/view/chat/chat_screen.dart';
import 'package:lichess_mobile/src/view/game/correspondence_clock_widget.dart';
import 'package:lichess_mobile/src/view/game/game_body.dart';
import 'package:lichess_mobile/src/view/game/game_player.dart';
import 'package:lichess_mobile/src/view/game/game_result_dialog.dart';
import 'package:lichess_mobile/src/view/game/game_screen.dart';
import 'package:lichess_mobile/src/view/game/game_screen_providers.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:lichess_mobile/src/widgets/clock.dart';
import 'package:lichess_mobile/src/widgets/game_layout.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shogiground/shogiground.dart';
import 'package:wakelock_plus_platform_interface/messages.g.dart';

import '../../example_data.dart';
import '../../model/game/fake_game_live_activity_channel.dart';
import '../../model/game/round_example_data.dart';
import '../../network/fake_websocket_channel.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

const testGameFullId = GameFullId('qVChCOTcHSeW');
final testGameSocketUri = GameController.socketUri(testGameFullId);

/// The round the server has for the test game, see [createTestGame] and [reloadTestGame].
String testRound = '';

final client = MockClient((request) {
  if (request.url.path == '/setup/hook/test-sri') {
    return mockResponse('ok', 200);
  } else if (request.url.path == '/$testGameFullId') {
    return mockResponse(testRound, 200);
  } else if (request.url.path == '/$_rematchFullId' ||
      request.url.path == '/${_rematchFullId.gameId}') {
    return mockResponse(_rematchRound, 200);
  } else if (request.url.path == '/$_finishedGameFullId') {
    return mockResponse(_finishedRound, 200);
  } else if (request.url.path == '/game/export/${_finishedGameFullId.gameId}') {
    return mockResponse(_finishedGameExport, 200);
  } else if (request.url.path.startsWith('/api/account/preferences/')) {
    return mockResponse('ok', 200);
  }
  return mockResponse('', 404);
});

class MockSoundService() extends Mock implements SoundService;

class MockCreateGameService() extends Mock implements CreateGameService;

void main() {
  setUp(() {
    testRound = makeRoundJson(
      testGameFullId.gameId,
      '',
      senteUserName: 'Peter',
      goteUserName: 'Steven',
      youAre: Side.sente,
    );
  });

  setUpAll(() {
    registerFallbackValue(Variant.standard);
    registerFallbackValue(Sound.error);
    registerFallbackValue(const GameSeek(clock: ClockConfig(180, increment: 2), rated: false));
    registerFallbackValue(
      const ChallengeRequest(
        variant: Variant.standard,
        timeControl: ChallengeTimeControlType.clock,
        rated: false,
        sideChoice: SideChoice.random,
      ),
    );
    registerFallbackValue(
      const Challenge(
        id: ChallengeId('challeng'),
        status: ChallengeStatus.created,
        variant: Variant.standard,
        timeControl: ChallengeTimeControlType.clock,
        rated: false,
        sideChoice: SideChoice.random,
      ),
    );
  });

  group('Loading', () {
    testWidgets('a game directly with initialGameId', (WidgetTester tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const GameScreen(source: ExistingGameSource(testGameFullId)),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
      );
      await tester.pumpWidget(app);

      // while loading, displays an empty board
      expect(find.byType(Shogiboard), findsOneWidget);
      expect(getBoardPieces(tester), isEmpty);

      final initialBoardPosition = tester.getTopLeft(find.byType(Shogiboard));

      // now the game controller is loading and screen doesn't have changed yet
      await tester.pump(const Duration(milliseconds: 10));
      expect(find.byType(Shogiboard), findsOneWidget);
      expect(getBoardPieces(tester), isEmpty);
      expect(
        tester.getTopLeft(find.byType(Shogiboard)),
        initialBoardPosition,
        reason: 'board position should not change',
      );

      await tester.pump(kFakeWebSocketConnectionLag);

      expect(getBoardPieces(tester).length, 40);
      expect(find.text('Peter'), findsOneWidget);
      expect(find.text('Steven'), findsOneWidget);
      expect(
        tester.getTopLeft(find.byType(Shogiboard)),
        initialBoardPosition,
        reason: 'board position should not change',
      );
    }, variant: kPlatformVariant);

    testWidgets('a game from the pool with a seek', (WidgetTester tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const GameScreen(
          source: LobbySource(GameSeek(clock: ClockConfig(180, increment: 2), rated: true)),
        ),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
      );
      await tester.pumpWidget(app);

      expect(find.byType(Shogiboard), findsOneWidget);
      expect(getBoardPieces(tester), isEmpty);
      expect(find.text('Waiting for opponent to join...'), findsOneWidget);
      expect(find.text('3+2'), findsOneWidget);
      expect(find.widgetWithText(BottomBarButton, 'Cancel'), findsOneWidget);

      final initialBoardPosition = tester.getTopLeft(find.byType(Shogiboard));

      // waiting for the game
      await tester.pump(const Duration(seconds: 2));

      // when a seek is accepted, server lobby sends a 'redirect' message with game id
      sendServerSocketMessages(Uri(path: '/lobby/socket/v5'), [
        '{"t": "redirect", "d": {"id": "qVChCOTcHSeW" }, "v": 1}',
      ]);
      // wait for socket message handling
      await tester.pump(const Duration(milliseconds: 1));

      // now the game controller is loading
      expect(find.byType(Shogiboard), findsOneWidget);
      expect(getBoardPieces(tester), isEmpty);
      expect(find.text('Waiting for opponent to join...'), findsNothing);
      expect(find.text('3+2'), findsNothing);
      expect(find.widgetWithText(BottomBarButton, 'Cancel'), findsNothing);
      expect(
        tester.getTopLeft(find.byType(Shogiboard)),
        initialBoardPosition,
        reason: 'board position should not change',
      );

      // wait for the game
      await tester.pump(const Duration(milliseconds: 10));
      await tester.pump(kFakeWebSocketConnectionLag);

      expect(getBoardPieces(tester).length, 40);
      expect(find.text('Peter'), findsOneWidget);
      expect(find.text('Steven'), findsOneWidget);
      expect(find.text('Waiting for opponent to join...'), findsNothing);
      expect(find.text('3+2'), findsNothing);
      expect(
        tester.getTopLeft(find.byType(Shogiboard)),
        initialBoardPosition,
        reason: 'board position should not change',
      );
    }, variant: kPlatformVariant);

    for (final authUser in [
      null,
      AuthUser(
        user: LightUser(id: UserId.fromUserName('John'), name: 'John'),
        token: 'test-token',
      ),
    ]) {
      testWidgets('displays game link for open challenge, logged in: ${authUser != null}', (
        WidgetTester tester,
      ) async {
        const challengeRequest = ChallengeRequest(
          destUser: null,
          variant: Variant.standard,
          timeControl: ChallengeTimeControlType.clock,
          rated: true,
          sideChoice: SideChoice.sente,
        );
        final challenge = Challenge(
          sideChoice: challengeRequest.sideChoice,
          id: const ChallengeId('challengeId'),
          variant: challengeRequest.variant,
          timeControl: challengeRequest.timeControl,
          rated: challengeRequest.rated,
          status: ChallengeStatus.created,
        );

        final createGameService = MockCreateGameService();
        when(() => createGameService.newOpenOrRealTimeChallenge(challengeRequest))
            .thenAnswer((_) async => challenge);
        when(() => createGameService.waitForChallengeResponse(challenge))
            .thenAnswer((_) => Completer<ChallengeResponse>().future);

        final app = await makeTestProviderScopeApp(
          tester,
          home: const GameScreen(source: UserChallengeSource(challengeRequest)),
          authUser: authUser,
          overrides: {
            createGameServiceProvider: createGameServiceProvider.overrideWith(
              (_) => createGameService,
            ),
          },
        );
        await tester.pumpWidget(app);

        await tester.pumpAndSettle();

        expect(find.byType(Shogiboard), findsOneWidget);
        expect(getBoardPieces(tester), isEmpty);
        expect(find.text('To invite someone to play, give this URL'), findsOneWidget);
        expect(find.text('Or let your opponent scan this QR code'), findsOneWidget);
        expect(find.byType(QrImageView), findsOneWidget);
        expect(find.textContaining('https://$kLichessHost/${challenge.id.value}'), findsOneWidget);
        expect(
          find.text('Or invite a Lishogi user'),
          authUser == null ? findsNothing : findsOneWidget,
        );
      }, variant: kPlatformVariant);
    }

    testWidgets('anchors the open challenge share sheet to the share button', (
      WidgetTester tester,
    ) async {
      const challengeRequest = ChallengeRequest(
        destUser: null,
        variant: Variant.standard,
        timeControl: ChallengeTimeControlType.clock,
        rated: true,
        sideChoice: SideChoice.sente,
      );
      final challenge = Challenge(
        sideChoice: challengeRequest.sideChoice,
        id: const ChallengeId('challengeId'),
        variant: challengeRequest.variant,
        timeControl: challengeRequest.timeControl,
        rated: challengeRequest.rated,
        status: ChallengeStatus.created,
      );

      final createGameService = MockCreateGameService();
      when(() => createGameService.newOpenOrRealTimeChallenge(challengeRequest))
          .thenAnswer((_) async => challenge);
      when(() => createGameService.waitForChallengeResponse(challenge))
          .thenAnswer((_) => Completer<ChallengeResponse>().future);

      Rect? shareOrigin;
      const shareChannel = MethodChannel('dev.fluttercommunity.plus/share');
      final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(shareChannel, (methodCall) async {
        final arguments = methodCall.arguments as Map<Object?, Object?>;
        shareOrigin = Rect.fromLTWH(
          arguments['originX']! as double,
          arguments['originY']! as double,
          arguments['originWidth']! as double,
          arguments['originHeight']! as double,
        );
        return 'dev.fluttercommunity.plus/share/unavailable';
      });
      addTearDown(() => messenger.setMockMethodCallHandler(shareChannel, null));

      final app = await makeTestProviderScopeApp(
        tester,
        home: const GameScreen(source: UserChallengeSource(challengeRequest)),
        overrides: {
          createGameServiceProvider: createGameServiceProvider.overrideWith(
            (_) => createGameService,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      final shareButton = find.widgetWithText(BottomBarButton, 'Share challenge URL');
      await tester.tap(shareButton);
      await tester.pump();

      expect(shareOrigin, tester.getRect(shareButton));
    }, variant: kPlatformVariant);
  });

  group('Reconnecting title', () {
    testWidgets('shows Reconnecting when socket has no ping response during a real-time game', (
      WidgetTester tester,
    ) async {
      final noPongFactory = ListenableFakeWebSocketChannelFactory((route) {
        final channel = createDefaultFakeWebSocketChannel(route);
        channel.shouldSendPong = false;
        return channel;
      });

      await createTestGame(tester, socketFactory: noPongFactory);
      // Wait for _isRealTimePlayableGameProvider to resolve so monitorSocket becomes true.
      await tester.pump();

      // averageLag stays at Duration.zero (no pong ever received), so rating == 0.
      expect(find.text('Reconnecting'), findsOneWidget);
    }, variant: kPlatformVariant);

    testWidgets('shows normal game title when socket ping is established', (
      WidgetTester tester,
    ) async {
      await createTestGame(tester);
      // Wait for _isRealTimePlayableGameProvider to resolve.
      await tester.pump();

      // createTestGame pumps 10ms, during which the immediate pong is received
      // (connectionLag = 5ms), so averageLag > 0 and rating > 0.
      expect(find.text('Reconnecting'), findsNothing);
    }, variant: kPlatformVariant);
  });

  group('AppBar title', () {
    testWidgets('active real-time game shows time control and mode', (WidgetTester tester) async {
      await createTestGame(tester);
      // Wait for _isRealTimePlayableGameProvider to resolve.
      await tester.pump();

      expect(find.text('3+2 • Casual'), findsOneWidget);
    }, variant: kPlatformVariant);

    testWidgets('lobby loading shows seek time control and mode', (WidgetTester tester) async {
      const seek = GameSeek(clock: ClockConfig(180, increment: 2), rated: true);
      final createGameService = MockCreateGameService();
      when(() => createGameService.newLobbyGame(any()))
          .thenAnswer((_) => Completer<GameSeekResponse>().future);

      final app = await makeTestProviderScopeApp(
        tester,
        home: const GameScreen(source: LobbySource(seek)),
        overrides: {
          createGameServiceProvider: createGameServiceProvider.overrideWith(
            (_) => createGameService,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pump(kFakeWebSocketConnectionLag);
      await tester.pump();

      expect(find.text('3+2 • Rated'), findsOneWidget);
    }, variant: kPlatformVariant);

    testWidgets('seek cancelled shows seek time control and mode', (WidgetTester tester) async {
      const seek = GameSeek(clock: ClockConfig(180, increment: 2), rated: true);
      final createGameService = MockCreateGameService();
      when(() => createGameService.newLobbyGame(any()))
          .thenAnswer((_) async => const GameSeekCancelled());

      final app = await makeTestProviderScopeApp(
        tester,
        home: const GameScreen(source: LobbySource(seek)),
        overrides: {
          createGameServiceProvider: createGameServiceProvider.overrideWith(
            (_) => createGameService,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pump();

      expect(find.text('3+2 • Rated'), findsOneWidget);
    }, variant: kPlatformVariant);

    testWidgets('challenge loading with destUser shows challenge time control and mode', (
      WidgetTester tester,
    ) async {
      final challengeRequest = ChallengeRequest(
        destUser: LightUser(id: UserId.fromUserName('bob'), name: 'Bob'),
        variant: Variant.standard,
        timeControl: ChallengeTimeControlType.clock,
        clock: const ClockConfig(180, increment: 2),
        rated: true,
        sideChoice: .random,
      );
      final createGameService = MockCreateGameService();
      when(() => createGameService.newOpenOrRealTimeChallenge(any()))
          .thenAnswer((_) => Completer<Challenge>().future);

      final app = await makeTestProviderScopeApp(
        tester,
        home: GameScreen(source: UserChallengeSource(challengeRequest)),
        overrides: {
          createGameServiceProvider: createGameServiceProvider.overrideWith(
            (_) => createGameService,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pump(kFakeWebSocketConnectionLag);
      await tester.pump();

      expect(find.text('3+2 • Rated'), findsOneWidget);
    }, variant: kPlatformVariant);

    testWidgets('challenge cancelled shows challenge time control and mode', (
      WidgetTester tester,
    ) async {
      final challengeRequest = ChallengeRequest(
        destUser: LightUser(id: UserId.fromUserName('bob'), name: 'Bob'),
        variant: Variant.standard,
        timeControl: ChallengeTimeControlType.clock,
        clock: const ClockConfig(180, increment: 2),
        rated: true,
        sideChoice: .random,
      );
      final challenge = Challenge(
        id: const ChallengeId('challeng'),
        status: ChallengeStatus.canceled,
        variant: Variant.standard,
        timeControl: ChallengeTimeControlType.clock,
        clock: const ClockConfig(180, increment: 2),
        rated: true,
        sideChoice: .random,
        destUser: (
          user: LightUser(id: UserId.fromUserName('bob'), name: 'Bob'),
          rating: null,
          provisionalRating: null,
          lagRating: null,
        ),
      );
      final createGameService = MockCreateGameService();
      when(() => createGameService.newOpenOrRealTimeChallenge(any()))
          .thenAnswer((_) async => challenge);
      when(() => createGameService.waitForChallengeResponse(any()))
          .thenAnswer((_) async => const ChallengeResponseCancelled());

      final app = await makeTestProviderScopeApp(
        tester,
        home: GameScreen(source: UserChallengeSource(challengeRequest)),
        overrides: {
          createGameServiceProvider: createGameServiceProvider.overrideWith(
            (_) => createGameService,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.text('3+2 • Rated'), findsOneWidget);
    }, variant: kPlatformVariant);

    testWidgets('challenge declined shows challenge time control and mode', (
      WidgetTester tester,
    ) async {
      final challengeRequest = ChallengeRequest(
        destUser: LightUser(id: UserId.fromUserName('bob'), name: 'Bob'),
        variant: Variant.standard,
        timeControl: ChallengeTimeControlType.clock,
        clock: const ClockConfig(180, increment: 2),
        rated: true,
        sideChoice: .random,
      );
      final challenge = Challenge(
        id: const ChallengeId('challeng'),
        status: ChallengeStatus.declined,
        variant: Variant.standard,
        timeControl: ChallengeTimeControlType.clock,
        clock: const ClockConfig(180, increment: 2),
        rated: true,
        sideChoice: .random,
        destUser: (
          user: LightUser(id: UserId.fromUserName('bob'), name: 'Bob'),
          rating: null,
          provisionalRating: null,
          lagRating: null,
        ),
      );
      final createGameService = MockCreateGameService();
      when(() => createGameService.newOpenOrRealTimeChallenge(any()))
          .thenAnswer((_) async => challenge);
      when(() => createGameService.waitForChallengeResponse(any())).thenAnswer(
        (_) async => ChallengeResponseDeclined(challenge: challenge, declineReason: null),
      );

      final app = await makeTestProviderScopeApp(
        tester,
        home: GameScreen(source: UserChallengeSource(challengeRequest)),
        overrides: {
          createGameServiceProvider: createGameServiceProvider.overrideWith(
            (_) => createGameService,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.text('3+2 • Rated'), findsOneWidget);
    }, variant: kPlatformVariant);

    testWidgets('open challenge shows challenge time control and mode', (
      WidgetTester tester,
    ) async {
      const challengeRequest = ChallengeRequest(
        variant: Variant.standard,
        timeControl: ChallengeTimeControlType.clock,
        clock: ClockConfig(180, increment: 2),
        rated: true,
        sideChoice: .random,
      );
      const challenge = Challenge(
        id: ChallengeId('challeng'),
        status: ChallengeStatus.created,
        variant: Variant.standard,
        timeControl: ChallengeTimeControlType.clock,
        clock: ClockConfig(180, increment: 2),
        rated: true,
        sideChoice: .random,
      );
      final createGameService = MockCreateGameService();
      when(() => createGameService.newOpenOrRealTimeChallenge(any()))
          .thenAnswer((_) async => challenge);
      when(() => createGameService.waitForChallengeResponse(any()))
          .thenAnswer((_) => Completer<ChallengeResponse>().future);

      final app = await makeTestProviderScopeApp(
        tester,
        home: const GameScreen(source: UserChallengeSource(challengeRequest)),
        overrides: {
          createGameServiceProvider: createGameServiceProvider.overrideWith(
            (_) => createGameService,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pump(); // challenge created, state = OpenChallengeCreatedState
      await tester.pump(kFakeWebSocketConnectionLag); // wait for socket pong
      await tester.pump();

      expect(find.text('3+2 • Rated'), findsOneWidget);
    }, variant: kPlatformVariant);

    testWidgets('finished game shows time control and mode', (WidgetTester tester) async {
      await loadFinishedTestGame(tester);
      // Pump 500ms to let the game-over popup timer fire and resolve _gameMetaProvider.
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('2+1 • Rated'), findsOneWidget);
    }, variant: kPlatformVariant);
  });

  group('Plays sound for', () {
    testWidgets('move', (WidgetTester tester) async {
      final mockSoundService = MockSoundService();
      when(() => mockSoundService.play(any())).thenAnswer((_) async {});

      await createTestGame(
        tester,
        moves: '7g7f 3c3d',
        overrides: {
          soundServiceProvider: soundServiceProvider.overrideWith((_) => mockSoundService),
        },
      );

      await playMove(tester, '2g', '2f');
      await tester.pumpAndSettle();

      verify(() => mockSoundService.play(Sound.move));
    }, variant: kPlatformVariant);

    testWidgets('captures', (WidgetTester tester) async {
      final mockSoundService = MockSoundService();
      when(() => mockSoundService.play(any())).thenAnswer((_) async {});

      await createTestGame(
        tester,
        moves: '7g7f 7c7d 7f7e 3c3d',
        overrides: {
          soundServiceProvider: soundServiceProvider.overrideWith((_) => mockSoundService),
        },
      );

      await playMove(tester, '7e', '7d');

      verify(() => mockSoundService.play(Sound.capture));
    }, variant: kPlatformVariant);
  });

  group('Game actions', () {
    testWidgets('promotion with move confirmation closes promotion picker after piece selection', (
      WidgetTester tester,
    ) async {
      await createTestGame(
        tester,
        initialSfen: '4k4/9/9/7P1/9/9/9/9/4K4 b - 1',
        serverPrefs: _confirmMovePrefs,
      );

      await playMove(tester, '2d', '2c');

      final container = ProviderScope.containerOf(tester.element(find.byType(GameScreen)));
      final ctrlProvider = gameControllerProvider(testGameFullId);

      expect(container.read(ctrlProvider).requireValue.moveToConfirm, isNull);

      await choosePromotion(tester, '2c', promote: true);

      expect(container.read(ctrlProvider).requireValue.moveToConfirm, MoveOrDrop.parse('2d2c+'));
      expect(hasPiece(tester, '2c', .sente, .tokin), isTrue);
    }, variant: kPlatformVariant);

    testWidgets('move confirmation', (WidgetTester tester) async {
      final mockSoundService = MockSoundService();
      when(() => mockSoundService.play(any())).thenAnswer((_) async {});

      await createTestGame(
        tester,
        moves: '7g7f 3c3d',
        clock: roundTestClock(
          const ClockConfig(60),
          running: true,
          emerg: const Duration(seconds: 10),
          sente: const Duration(seconds: 58),
          gote: const Duration(seconds: 54),
        ),
        serverPrefs: const ServerGamePrefs(
          enablePremove: true,
          confirmResign: true,
          submitMove: true,
          zenMode: Zen.no,
        ),
        overrides: {
          soundServiceProvider: soundServiceProvider.overrideWith((_) => mockSoundService),
        },
      );
      expect(find.byType(Shogiboard), findsOneWidget);
      expect(getBoardPieces(tester).length, 40);

      await playMove(tester, '3i', '4h');

      // see confirmation dialog
      expect(find.text('Confirm move'), findsOneWidget);
      // move is shown on board
      expect(hasPiece(tester, '4h', .sente, .silver), isTrue);
      // move is not yet played so it doesn't appear in the move list
      expect(find.text('S-48'), findsNothing);
      verify(() => mockSoundService.play(.move)).called(1);
      verifyNever(() => mockSoundService.play(.confirmation));

      // confirm the move
      await tester.tap(find.byIcon(CupertinoIcons.checkmark_rectangle_fill));
      await tester.pump();

      // move still shown on board
      expect(hasPiece(tester, '4h', .sente, .silver), isTrue);
      // move appears in move list
      expect(find.text('S-48'), findsOneWidget);
      verify(() => mockSoundService.play(.confirmation)).called(1);
      verifyNever(() => mockSoundService.play(.move));
    }, variant: kPlatformVariant);

    testWidgets('the confirmation of a move fits in the bar of the player', (tester) async {
      await createTestGame(
        tester,
        moves: '7g7f 3c3d',
        serverPrefs: _confirmMovePrefs,
        surfaceSize: const Size(360, 720),
      );
      await playMove(tester, '3i', '4h');

      expect(tester.getSize(find.byType(ConfirmMove)).height, lessThan(46));
    }, variant: kPlatformVariant);

    testWidgets('a piece can be moved without promoting it', (tester) async {
      final socketFactory = ListenableFakeWebSocketChannelFactory(
        createDefaultFakeWebSocketChannel,
      );
      await createTestGame(
        tester,
        initialSfen: '4k4/9/9/7P1/9/9/9/9/4K4 b - 1',
        socketFactory: socketFactory,
      );
      final sent = listenToMoves(socketFactory);

      await playMove(tester, '2d', '2c');
      expect(sent, isEmpty);
      await choosePromotion(tester, '2c', promote: false);
      await tester.pump();

      expect(hasPiece(tester, '2c', .sente, .pawn), isTrue);
      expect(sent, ['2d2c']);
    }, variant: kPlatformVariant);

    testWidgets('a piece in hand can be dropped, after a confirmation', (tester) async {
      final socketFactory = ListenableFakeWebSocketChannelFactory(
        createDefaultFakeWebSocketChannel,
      );
      await createTestGame(
        tester,
        moves: '7g7f 3c3d 8h2b+ 3a2b',
        serverPrefs: _confirmMovePrefs,
        socketFactory: socketFactory,
      );
      final sent = listenToMoves(socketFactory);

      await playDrop(tester, .sente, .bishop, '5e');
      expect(find.text('Confirm move'), findsOneWidget);
      expect(hasPiece(tester, '5e', .sente, .bishop), isTrue);
      expect(sent, isEmpty);

      await tester.tap(find.byIcon(CupertinoIcons.checkmark_rectangle_fill));
      await tester.pump();
      expect(find.text('B*55'), findsOneWidget);
      expect(sent, ['B*5e']);

      // the opponent drops the other bishop
      sendServerSocketMessages(testGameSocketUri, [
        moveEvent('7g7f 3c3d 8h2b+ 3a2b B*5e', v: 1),
        moveEvent('7g7f 3c3d 8h2b+ 3a2b B*5e B*3c', v: 2),
      ]);
      await tester.pump(const Duration(milliseconds: 500));
      expect(hasPiece(tester, '3c', .gote, .bishop), isTrue);
      expect(find.text('B*33'), findsOneWidget);
    }, variant: kPlatformVariant);

    testWidgets('moves are shown in the preferred notation', (tester) async {
      await createTestGame(tester, moves: '7g7f 3c3d');
      expect(find.text('P-76'), findsOneWidget);

      final container = ProviderScope.containerOf(tester.element(find.byType(GameScreen)));
      await container.read(accountPreferencesProvider.notifier).setNotation(MoveNotation.japanese);
      await tester.pump();

      expect(find.text('P-76'), findsNothing);
      expect(find.text('７六歩'), findsOneWidget);
      expect(find.text('３四歩'), findsOneWidget);
    }, variant: kPlatformVariant);

    testWidgets('a draw cannot be offered, except in chushogi within 20 plies of another offer', (
      WidgetTester tester,
    ) async {
      await createTestGame(tester, moves: '7g7f 3c3d 3i4h 7a6b');

      await tester.tap(find.byIcon(Icons.menu));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Flip board'), findsOneWidget);
      expect(find.text('Offer draw'), findsNothing);
      expect(find.text('Resign'), findsNothing);
      expect(
        tester
            .widget<BottomBarButton>(find.widgetWithIcon(BottomBarButton, Icons.flag_outlined))
            .onTap,
        isNotNull,
      );

      final container = ProviderScope.containerOf(tester.element(find.byType(GameScreen)));
      GameState chushogiState() => container
          .read(gameControllerProvider(testGameFullId))
          .requireValue
          .copyWith
          .game
          .meta(variant: Variant.chushogi);
      expect(chushogiState().canOfferDraw, isTrue);

      // sente offers a draw at ply 4, gote declines
      sendServerSocketMessages(testGameSocketUri, [
        '{"t":"drawOffer","v":1,"d":"sente"}',
        '{"t":"drawOffer","v":2,"d":null}',
      ]);
      await tester.pump(const Duration(milliseconds: 1));
      expect(chushogiState().canOfferDraw, isFalse);

      // the kings go back and forth
      var moves = '7g7f 3c3d 3i4h 7a6b';
      var version = 2;
      Future<void> playNext(String usi) async {
        moves += ' $usi';
        sendServerSocketMessages(testGameSocketUri, [moveEvent(moves, v: ++version)]);
        await tester.pump(const Duration(milliseconds: 1));
      }

      for (final usi in [
        for (var i = 0; i < 2; i++) ...['5i5h', '5a5b', '5h5i', '5b5a'],
        for (final file in [1, 9]) ...['${file}g${file}f', '${file}c${file}d'],
        for (var i = 0; i < 2; i++) ...['5i5h', '5a5b', '5h5i', '5b5a'],
      ]) {
        await playNext(usi);
      }
      expect(moves.split(' '), hasLength(24));
      expect(chushogiState().canOfferDraw, isFalse);

      await playNext('5i5h');
      expect(chushogiState().canOfferDraw, isTrue);
    });

    testWidgets('a game is paused and resumed after both players agree', (tester) async {
      final socketFactory = ListenableFakeWebSocketChannelFactory(
        createDefaultFakeWebSocketChannel,
      );
      await createTestGame(tester, moves: '7g7f 3c3d', socketFactory: socketFactory);
      final sent = <Object?>[];
      final subscription = socketFactory.outgoingMessages(testGameSocketUri).listen(sent.add);
      addTearDown(subscription.cancel);

      final container = ProviderScope.containerOf(tester.element(find.byType(GameScreen)));
      final ctrlProvider = gameControllerProvider(testGameFullId);
      PlayableGame game() => container.read(ctrlProvider).requireValue.game;

      sendServerSocketMessages(testGameSocketUri, ['{"t":"pauseOffer","v":1,"d":"gote"}']);
      await tester.pump();
      expect(game().opponent?.offeringPause, isTrue);
      expect(game().me?.offeringPause, isNot(true));

      container.read(ctrlProvider.notifier).cancelOrDeclinePause();
      sendServerSocketMessages(testGameSocketUri, ['{"t":"pauseOffer","v":2,"d":null}']);
      await tester.pump();
      expect(sent, contains('{"t":"pause-no"}'));
      expect(game().opponent?.offeringPause, isNot(true));

      container.read(ctrlProvider.notifier).offerOrAcceptPause();
      await tester.pump();
      expect(sent, contains('{"t":"pause-yes"}'));

      await reloadTestGame(
        tester,
        makeRoundJson(
          testGameFullId.gameId,
          '7g7f 3c3d',
          senteUserName: 'Peter',
          goteUserName: 'Steven',
          youAre: Side.sente,
          socketVersion: 2,
          status: .paused,
        ),
      );
      expect(game().status, GameStatus.paused);
      expect(game().playable, isFalse);
      expect(game().finished, isFalse);
      // the game goes on later: its result is not shown
      await tester.pump(kGameEndDialogDelay);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(GameResultDialog), findsNothing);
      expect(tester.widgetList<Clock>(find.byType(Clock)).where((clock) => clock.active), isEmpty);

      container.read(ctrlProvider.notifier).offerOrAcceptResume();
      sendServerSocketMessages(testGameSocketUri, ['{"t":"resumeOffer","v":3,"d":"sente"}']);
      await tester.pump();
      expect(sent, contains('{"t":"resume-yes"}'));
      expect(game().me?.offeringResume, isTrue);
    }, variant: kPlatformVariant);

    // The user plays sente.
    for (final (status, winner, headline, reason) in [
      (GameStatus.mate, 'sente', 'Victory', 'Checkmate'),
      (GameStatus.stalemate, 'gote', 'Defeat', 'Stalemate'),
      (GameStatus.repetition, null, 'Draw', 'Repetition'),
      (GameStatus.perpetualCheck, 'gote', 'Defeat', 'Perpetual check'),
      (GameStatus.impasse27, 'sente', 'Victory', 'Impasse'),
      (GameStatus.illegalMove, 'gote', 'Defeat', 'Illegal move'),
      (GameStatus.timeout, 'sente', 'Victory', 'Gote left the game'),
    ]) {
      testWidgets('tells how the game ended: ${status.name}', (tester) async {
        await createTestGame(tester, moves: '7g7f 3c3d');
        sendServerSocketMessages(testGameSocketUri, [
          jsonEncode({
            't': 'endData',
            'v': 1,
            'd': {
              'winner': winner,
              'status': {'id': status.value, 'name': status.name},
              'clock': {'sc': 17800, 'gc': 17000, 'sp': 0, 'gp': 0},
            },
          }),
        ]);
        await tester.pump();
        await tester.pump(kGameEndDialogDelay);
        await tester.pump(const Duration(seconds: 1));

        expect(find.text(headline), findsOneWidget);
        expect(find.text(reason), findsOneWidget);
      });
    }

    testWidgets('uwate starts in a handicap game', (tester) async {
      await createTestGame(
        tester,
        initialSfen: 'lnsgkgsn1/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL w - 1',
      );
      expect(getBoardPieces(tester).length, 39);

      // the first move is that of the opponent: sente can only premove
      await playMove(tester, '7g', '7f');
      expect(hasPiece(tester, '7f', .sente, .pawn), isFalse);
      expect(boardHasPremove(tester, MoveOrDrop.parse('7g7f')!), isTrue);

      sendServerSocketMessages(testGameSocketUri, [
        moveEvent(
          '3c3d',
          v: 1,
          initialSfen: 'lnsgkgsn1/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL w - 1',
        ),
      ]);
      await tester.pump(const Duration(milliseconds: 500));
      expect(hasPiece(tester, '3d', .gote, .pawn), isTrue);

      await tester.pump();
      expect(hasPiece(tester, '7f', .sente, .pawn), isTrue);

      sendServerSocketMessages(testGameSocketUri, [
        '{"t":"endData","d":{"status":{"id":31,"name":"resign"},"winner":"gote"}}',
      ]);
      await tester.pump(kGameEndDialogDelay);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Defeat'), findsOneWidget);
      expect(find.text('Shitate resigned'), findsOneWidget);
    });

    group('Premoves', () {
      testWidgets('premove is applied after opponent move', (WidgetTester tester) async {
        // After P-76 it's gote's turn, sente can premove
        await createTestGame(
          tester,
          moves: '7g7f',
          clock: roundTestClock(
            const ClockConfig(60),
            running: true,
            emerg: const Duration(seconds: 10),
            sente: const Duration(seconds: 58),
            gote: const Duration(seconds: 58),
          ),
          serverPrefs: const ServerGamePrefs(
            enablePremove: true,
            confirmResign: true,
            submitMove: false,
            zenMode: .no,
          ),
        );

        expect(find.byType(Shogiboard), findsOneWidget);

        // sente premoves P-26
        await playMove(tester, '2g', '2f');

        // premove indicator should be visible
        expect(boardHasPremove(tester, MoveOrDrop.parse('2g2f')!), isTrue);

        // opponent plays P-34 (ply 2)
        sendServerSocketMessages(testGameSocketUri, [
          moveEvent('7g7f 3c3d', v: 1, sente: 58, gote: 56),
        ]);
        await tester.pump();

        // let the premove microtask run
        await tester.pump(const Duration(milliseconds: 1));
        // let the board rebuild from userMove
        await tester.pump();

        // premove should have been played
        expect(boardHasPremove(tester, MoveOrDrop.parse('2g2f')!), isFalse);
        expect(hasPiece(tester, '2f', .sente, .pawn), isTrue);
      }, variant: kPlatformVariant);

      // Non-regression test for https://github.com/lichess-org/mobile/issues/2130:
      // an auto-fired premove that the server never confirmed (because the player
      // flagged) must be rolled back when the game ends, so the final position —
      // and the result text derived from it — matches the server's state.
      testWidgets('unconfirmed premove is rolled back when the game ends on time', (
        WidgetTester tester,
      ) async {
        final mockSoundService = MockSoundService();
        when(() => mockSoundService.play(any())).thenAnswer((_) async {});
        // After P-76 it's gote's turn; sente (us) is down to the last fraction of a
        // second with a premove set.
        await createTestGame(
          tester,
          moves: '7g7f',
          clock: roundTestClock(
            const ClockConfig(60),
            running: true,
            emerg: const Duration(seconds: 10),
            sente: const Duration(milliseconds: 300),
            gote: const Duration(seconds: 27),
          ),
          serverPrefs: const ServerGamePrefs(
            enablePremove: true,
            confirmResign: true,
            submitMove: false,
            zenMode: .no,
          ),
          overrides: {
            soundServiceProvider: soundServiceProvider.overrideWith((_) => mockSoundService),
          },
        );

        // sente premoves P-26
        await playMove(tester, '2g', '2f');
        expect(boardHasPremove(tester, MoveOrDrop.parse('2g2f')!), isTrue);

        // opponent plays P-34 (ply 2): sente's premove auto-fires and is applied
        // optimistically, advancing the local turn to gote.
        sendServerSocketMessages(testGameSocketUri, [
          moveEvent('7g7f 3c3d', v: 1, sente: 0.3, gote: 27),
        ]);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 1));
        await tester.pump();
        expect(hasPiece(tester, '2f', .sente, .pawn), isTrue);

        // The server never confirms the premove: sente flagged.
        sendServerSocketMessages(testGameSocketUri, [
          '{"t":"endData","d":{"status":{"id":35,"name":"outoftime"},"winner":"gote","clock":{"sc":0,"gc":2700,"sp":0,"gp":0}}}',
        ]);
        await tester.pump(const Duration(milliseconds: 10));

        // The unconfirmed premove has been rolled back: the pawn is back on 2g
        // and it is sente to move again.
        expect(hasPiece(tester, '2f', .sente, .pawn), isFalse);
        expect(hasPiece(tester, '2g', .sente, .pawn), isTrue);
        expect(hasPiece(tester, '3d', .gote, .pawn), isTrue);

        // Let the game-end dialog appear and check it names the side that actually
        // flagged (sente), not the side to move in the corrupted local position.
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump();
        expect(find.text('Defeat'), findsOneWidget);
        expect(find.text('Time out'), findsOneWidget);
        expect(find.text('Victory'), findsNothing);

        // wait for the sound of the result
        await tester.pump(const Duration(seconds: 500));
        verify(() => mockSoundService.play(Sound.defeat)).called(1);
      }, variant: kPlatformVariant);

      testWidgets('illegal premove is cancelled after opponent move with move confirmation', (
        WidgetTester tester,
      ) async {
        await createTestGame(tester, moves: '7g7f 3c3d', serverPrefs: _confirmMovePrefs);
        expect(getBoardPieces(tester).length, 40);

        // sente plays 2f with confirmation
        await playMove(tester, '2g', '2f');
        expect(find.text('Confirm move'), findsOneWidget);
        expect(hasPiece(tester, '2f', .sente, .pawn), isTrue);

        // sente premoves the bishop to 5e
        await playMove(tester, '8h', '5e');
        await tester.pump();

        // premove indicators should be visible
        expect(boardHasPremove(tester, MoveOrDrop.parse('8h5e')!), isTrue);

        // confirm the move
        await tester.tap(find.byIcon(CupertinoIcons.checkmark_rectangle_fill));
        await tester.pump();

        // premove indicators should still be visible after confirmation
        expect(boardHasPremove(tester, MoveOrDrop.parse('8h5e')!), isTrue);

        // server acknowledges the move of sente (ply 3)
        sendServerSocketMessages(testGameSocketUri, [
          moveEvent('7g7f 3c3d 2g2f', v: 1, sente: 57, gote: 54),
        ]);
        await tester.pump();

        // the opponent takes the bishop (ply 4)
        sendServerSocketMessages(testGameSocketUri, [
          moveEvent('7g7f 3c3d 2g2f 2b8h+', v: 2, sente: 57, gote: 52),
        ]);
        await tester.pump();

        // let the premove microtask run
        await tester.pump(const Duration(milliseconds: 1));

        // premove should be cancelled since there is no bishop anymore
        expect(boardHasPremove(tester, MoveOrDrop.parse('8h5e')!), isFalse);

        expect(hasPiece(tester, '8h', .gote, .horse), isTrue);
        expect(getBoardPieces(tester)[Square.parse('5e')!], isNull);
        expect(hasPiece(tester, '2f', .sente, .pawn), isTrue);
      }, variant: kPlatformVariant);

      // Regression test for https://github.com/lichess-org/mobile/issues/3124:
      // an invalidated premove was being played a couple of moves later.
      testWidgets('invalidated premove is not replayed on a later move (move confirmation)', (
        WidgetTester tester,
      ) async {
        await createTestGame(tester, moves: '7g7f 3c3d', serverPrefs: _confirmMovePrefs);

        // sente plays 2f with confirmation
        await playMove(tester, '2g', '2f');
        expect(find.text('Confirm move'), findsOneWidget);

        // sente premoves the pawn further
        await playMove(tester, '2f', '2e');
        await tester.pump();
        expect(boardHasPremove(tester, MoveOrDrop.parse('2f2e')!), isTrue);

        // confirm the move
        await tester.tap(find.byIcon(CupertinoIcons.checkmark_rectangle_fill));
        await tester.pump();

        // server acknowledges the move of sente (ply 3)
        sendServerSocketMessages(testGameSocketUri, [moveEvent('7g7f 3c3d 2g2f', v: 1)]);
        await tester.pump();

        // the opponent gives check (ply 4), which makes the premove illegal: it must be discarded
        sendServerSocketMessages(testGameSocketUri, [moveEvent('7g7f 3c3d 2g2f 2b7g+', v: 2)]);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 1));
        await tester.pump();

        expect(boardHasPremove(tester, MoveOrDrop.parse('2f2e')!), isFalse);
        expect(hasPiece(tester, '2f', .sente, .pawn), isTrue);
        expect(hasPiece(tester, '7g', .gote, .horse), isTrue);

        // Now play two more plies and make sure the stale premove never resurfaces, once it is
        // legal again.
        await playMove(tester, '8h', '7g');
        await tester.tap(find.byIcon(CupertinoIcons.checkmark_rectangle_fill));
        await tester.pump();
        sendServerSocketMessages(testGameSocketUri, [moveEvent('7g7f 3c3d 2g2f 2b7g+ 8h7g', v: 3)]);
        await tester.pump();
        sendServerSocketMessages(testGameSocketUri, [
          moveEvent('7g7f 3c3d 2g2f 2b7g+ 8h7g 8c8d', v: 4),
        ]);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 1));
        await tester.pump();

        expect(hasPiece(tester, '8d', .gote, .pawn), isTrue);
        expect(hasPiece(tester, '2f', .sente, .pawn), isTrue);
        expect(hasPiece(tester, '2e', .sente, .pawn), isFalse);
      }, variant: kPlatformVariant);

      testWidgets('a drop can be premoved', (tester) async {
        final socketFactory = ListenableFakeWebSocketChannelFactory(
          createDefaultFakeWebSocketChannel,
        );
        const moves = '7g7f 3c3d 8h2b+ 3a2b 2g2f';
        await createTestGame(tester, moves: moves, socketFactory: socketFactory);
        final sent = listenToMoves(socketFactory);

        await playDrop(tester, .sente, .bishop, '5e');
        expect(boardHasPremove(tester, MoveOrDrop.parse('B*5e')!), isTrue);
        expect(sent, isEmpty);

        sendServerSocketMessages(testGameSocketUri, [moveEvent('$moves 8c8d', v: 1)]);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 1));
        await tester.pump();

        expect(sent, ['B*5e']);
        expect(hasPiece(tester, '5e', .sente, .bishop), isTrue);
        expect(boardHasPremove(tester, MoveOrDrop.parse('B*5e')!), isFalse);
      }, variant: kPlatformVariant);

      testWidgets('a predrop on a square the opponent took is cancelled', (tester) async {
        final socketFactory = ListenableFakeWebSocketChannelFactory(
          createDefaultFakeWebSocketChannel,
        );
        const moves = '7g7f 3c3d 8h2b+ 3a2b 2g2f';
        await createTestGame(tester, moves: moves, socketFactory: socketFactory);
        final sent = listenToMoves(socketFactory);

        await playDrop(tester, .sente, .bishop, '5e');
        sendServerSocketMessages(testGameSocketUri, [moveEvent('$moves B*5e', v: 1)]);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 1));
        await tester.pump();

        expect(sent, isEmpty);
        expect(hasPiece(tester, '5e', .gote, .bishop), isTrue);
        expect(boardHasPremove(tester, MoveOrDrop.parse('B*5e')!), isFalse);
      }, variant: kPlatformVariant);

      testWidgets('premove is cleared, not played, after a takeback', (WidgetTester tester) async {
        // After P-76 it's gote's turn, sente can premove.
        await createTestGame(
          tester,
          moves: '7g7f',
          clock: roundTestClock(
            const ClockConfig(60),
            running: true,
            emerg: const Duration(seconds: 10),
            sente: const Duration(seconds: 58),
            gote: const Duration(seconds: 58),
          ),
          serverPrefs: const ServerGamePrefs(
            enablePremove: true,
            confirmResign: true,
            submitMove: false,
            zenMode: .no,
          ),
        );

        // sente premoves P-26
        await playMove(tester, '2g', '2f');
        expect(boardHasPremove(tester, MoveOrDrop.parse('2g2f')!), isTrue);

        // A takeback rolls P-76 back: the app fetches the
        // game again, at the starting position — where P-26 would be legal.
        await reloadTestGame(
          tester,
          makeRoundJson(
            const GameId('qVChCOTc'),
            '',
            senteUserName: 'Peter',
            goteUserName: 'Steven',
            youAre: Side.sente,
            socketVersion: 1,
            clock: roundTestClock(
              const ClockConfig(60),
              running: true,
              emerg: const Duration(seconds: 10),
              sente: const Duration(seconds: 58),
              gote: const Duration(seconds: 58),
            ),
            serverPrefs: const ServerGamePrefs(
              enablePremove: true,
              confirmResign: true,
              submitMove: false,
              zenMode: .no,
            ),
          ),
        );
        await tester.pump();
        // give any (incorrectly) scheduled premove microtask a chance to run
        await tester.pump(const Duration(milliseconds: 1));
        await tester.pump();

        // the premove must NOT have been played
        expect(hasPiece(tester, '2f', .sente, .pawn), isFalse);
        // the board is back to the starting position
        expect(hasPiece(tester, '2g', .sente, .pawn), isTrue);
        expect(hasPiece(tester, '7g', .sente, .pawn), isTrue);
        expect(hasPiece(tester, '7f', .sente, .pawn), isFalse);
        expect(getBoardPieces(tester).length, 40);
      }, variant: kPlatformVariant);

      testWidgets('premove is played after reconnect when the opponent has moved', (
        WidgetTester tester,
      ) async {
        // After P-76 it's gote's turn, sente can premove.
        await createTestGame(
          tester,
          moves: '7g7f',
          clock: roundTestClock(
            const ClockConfig(60),
            running: true,
            emerg: const Duration(seconds: 10),
            sente: const Duration(seconds: 58),
            gote: const Duration(seconds: 58),
          ),
          serverPrefs: const ServerGamePrefs(
            enablePremove: true,
            confirmResign: true,
            submitMove: false,
            zenMode: .no,
          ),
        );

        // sente premoves P-26
        await playMove(tester, '2g', '2f');
        expect(boardHasPremove(tester, MoveOrDrop.parse('2g2f')!), isTrue);

        // The game is fetched again with the opponent's reply already played
        // (P-34). The line has grown, so the
        // queued premove should now be played.
        await reloadTestGame(
          tester,
          makeRoundJson(
            const GameId('qVChCOTc'),
            '7g7f 3c3d',
            senteUserName: 'Peter',
            goteUserName: 'Steven',
            youAre: Side.sente,
            socketVersion: 1,
            clock: roundTestClock(
              const ClockConfig(60),
              running: true,
              emerg: const Duration(seconds: 10),
              sente: const Duration(seconds: 58),
              gote: const Duration(seconds: 56),
            ),
            serverPrefs: const ServerGamePrefs(
              enablePremove: true,
              confirmResign: true,
              submitMove: false,
              zenMode: .no,
            ),
          ),
        );
        await tester.pump();
        // let the premove microtask run, then the board rebuild from userMove
        await tester.pump(const Duration(milliseconds: 1));
        await tester.pump();

        // the premove has been played
        expect(boardHasPremove(tester, MoveOrDrop.parse('2g2f')!), isFalse);
        expect(hasPiece(tester, '2f', .sente, .pawn), isTrue);
        // the opponent's move is on the board
        expect(hasPiece(tester, '3d', .gote, .pawn), isTrue);
        expect(hasPiece(tester, '2g', .sente, .pawn), isFalse);
      }, variant: kPlatformVariant);

      // The premove must only be played when the opponent just moved (it is now
      // our turn). A forward line change that lands on the opponent's turn — e.g.
      // a reconnect that resyncs us further along — must keep the premove queued,
      // not validate it against a position where it isn't our move and discard it.
      testWidgets('queued premove is kept when a reconnect resyncs to the opponent turn', (
        WidgetTester tester,
      ) async {
        // After P-76 it's gote's turn; sente queues a premove.
        await createTestGame(
          tester,
          moves: '7g7f',
          clock: roundTestClock(
            const ClockConfig(60),
            running: true,
            emerg: const Duration(seconds: 10),
            sente: const Duration(seconds: 58),
            gote: const Duration(seconds: 58),
          ),
          serverPrefs: const ServerGamePrefs(
            enablePremove: true,
            confirmResign: true,
            submitMove: false,
            zenMode: .no,
          ),
        );

        await playMove(tester, '2g', '2f');
        expect(boardHasPremove(tester, MoveOrDrop.parse('2g2f')!), isTrue);

        // A reconnect resyncs the game further along, but it is still gote (the
        // opponent) to move. The premove is not ours to play yet.
        await reloadTestGame(
          tester,
          makeRoundJson(
            const GameId('qVChCOTc'),
            '7g7f 3c3d 3i4h',
            senteUserName: 'Peter',
            goteUserName: 'Steven',
            youAre: Side.sente,
            socketVersion: 1,
            clock: roundTestClock(
              const ClockConfig(60),
              running: true,
              emerg: const Duration(seconds: 10),
              sente: const Duration(seconds: 58),
              gote: const Duration(seconds: 56),
            ),
            serverPrefs: const ServerGamePrefs(
              enablePremove: true,
              confirmResign: true,
              submitMove: false,
              zenMode: .no,
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 1));
        await tester.pump();

        // premove preserved and the pawn has not moved (still gote to move)
        expect(boardHasPremove(tester, MoveOrDrop.parse('2g2f')!), isTrue);
        expect(hasPiece(tester, '2g', .sente, .pawn), isTrue);
        expect(hasPiece(tester, '2f', .sente, .pawn), isFalse);

        // once the opponent actually moves, it becomes our turn and the premove plays
        sendServerSocketMessages(testGameSocketUri, [
          moveEvent('7g7f 3c3d 3i4h 7a6b', v: 2, sente: 58, gote: 54),
        ]);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 1));
        await tester.pump();

        expect(boardHasPremove(tester, MoveOrDrop.parse('2g2f')!), isFalse);
        expect(hasPiece(tester, '2f', .sente, .pawn), isTrue);
      }, variant: kPlatformVariant);
    });

    testWidgets('a resync that undoes a move stops retries of that move', (tester) async {
      final socketFactory = ListenableFakeWebSocketChannelFactory(
        createDefaultFakeWebSocketChannel,
      );
      await createTestGame(tester, moves: '7g7f 3c3d', socketFactory: socketFactory);
      final sent = listenToMoves(socketFactory);

      await playMove(tester, '3i', '4h');
      // The connection drops before S-48 reaches the server. The board rolls back on reconnect.
      final container = ProviderScope.containerOf(tester.element(find.byType(GameScreen)));
      await container.read(socketPoolProvider).currentClient.connect();
      await reloadTestGame(
        tester,
        makeRoundJson(
          testGameFullId.gameId,
          '7g7f 3c3d',
          senteUserName: 'Peter',
          goteUserName: 'Steven',
          youAre: .sente,
        ),
      );
      await tester.pump();
      expect(hasPiece(tester, '3i', .sente, .silver), isTrue);
      // The board shows S-48 undone: it is not retried while the player thinks about another move.
      await tester.pump(const Duration(seconds: 3));
      expect(sent, ['3i4h']);

      await playMove(tester, '2g', '2f');
      sendServerSocketMessages(testGameSocketUri, [
        '{"t":"ack","d":2}',
        moveEvent('7g7f 3c3d 2g2f', v: 1),
        moveEvent('7g7f 3c3d 2g2f 8c8d', v: 2),
      ]);
      await tester.pump();
      expect(hasPiece(tester, '8d', .gote, .pawn), isTrue);
      // S-48 would be legal again now.
      await tester.pump(const Duration(seconds: 3));
      expect(sent, ['3i4h', '2g2f']);
    }, variant: kPlatformVariant);

    testWidgets('a move the server played after a resync undid it, under another move, reloads', (
      tester,
    ) async {
      final socketFactory = ListenableFakeWebSocketChannelFactory(
        createDefaultFakeWebSocketChannel,
      );
      await createTestGame(tester, moves: '7g7f 3c3d', socketFactory: socketFactory);
      final sent = listenToMoves(socketFactory);

      await playMove(tester, '3i', '4h');
      // The socket reconnects and the resync, computed before S-48 sent on open reached the server,
      // undoes it.
      final container = ProviderScope.containerOf(tester.element(find.byType(GameScreen)));
      await container.read(socketPoolProvider).currentClient.connect();
      await reloadTestGame(
        tester,
        makeRoundJson(
          testGameFullId.gameId,
          '7g7f 3c3d',
          senteUserName: 'Peter',
          goteUserName: 'Steven',
          youAre: .sente,
        ),
      );
      await tester.pump();
      expect(hasPiece(tester, '3i', .sente, .silver), isTrue);

      // The player moves again before the server plays the S-48 it got on open. The ack of P-26 does
      // not come back, so P-26 is still pending, and old enough to be resent when a socket opens.
      await playMove(tester, '2g', '2f');
      await tester.pump(const Duration(seconds: 3));
      sent.clear();
      testRound = makeRoundJson(
        testGameFullId.gameId,
        '7g7f 3c3d 3i4h',
        senteUserName: 'Peter',
        goteUserName: 'Steven',
        youAre: .sente,
        socketVersion: 1,
      );
      sendServerSocketMessages(testGameSocketUri, [moveEvent('7g7f 3c3d 3i4h', v: 1)]);
      await pumpReload(tester);

      // P-26 was made in a position the server never had: it is not sent again, not even by a
      // reconnect, where it could be played once it is sente's turn.
      await container.read(socketPoolProvider).currentClient.connect();
      await tester.pump(kFakeWebSocketConnectionLag);
      await tester.pump(const Duration(seconds: 3));
      expect(sent, isEmpty);
      expect(hasPiece(tester, '4h', .sente, .silver), isTrue);
      expect(hasPiece(tester, '2g', .sente, .pawn), isTrue);
    }, variant: kPlatformVariant);

    for (final (name, data) in [
      ('its full id', '"id":"$_rematchFullId"'),
      ('its id, for a signed in user', '"id":"${_rematchFullId.gameId}"'),
      (
        'its id and a cookie, for an anonymous user',
        '"id":"${_rematchFullId.gameId}","cookie":{"name":"rk2","value":"HSeW","maxAge":1}',
      ),
    ]) {
      testWidgets('goes to the rematch, given $name', (tester) async {
        await createTestGame(tester, moves: '7g7f 3c3d');
        expect(hasPiece(tester, '3d', .gote, .pawn), isTrue);

        sendServerSocketMessages(testGameSocketUri, ['{"t":"redirect","v":1,"d":{$data}}']);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(kFakeWebSocketConnectionLag);
        await tester.pump();

        expect(tester.widget<GameBody>(find.byType(GameBody)).gameId, _rematchFullId);
        expect(hasPiece(tester, '3d', .gote, .pawn), isFalse);
      }, variant: kPlatformVariant);
    }

    testWidgets('resigning is in the menu when the bottom bar has no button for it', (
      tester,
    ) async {
      final socketFactory = ListenableFakeWebSocketChannelFactory(
        createDefaultFakeWebSocketChannel,
      );
      await createTestGame(
        tester,
        moves: '7g7f 3c3d',
        clock: null,
        correspondenceClock: (
          daysPerTurn: 3,
          sente: const Duration(days: 3),
          gote: const Duration(days: 3),
        ),
        socketFactory: socketFactory,
      );
      final sent = <Object?>[];
      final subscription = socketFactory.outgoingMessages(testGameSocketUri).listen(sent.add);
      addTearDown(subscription.cancel);
      expect(find.widgetWithIcon(BottomBarButton, Icons.flag_outlined), findsNothing);

      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Resign'));
      await tester.tap(find.text('Resign'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yes'));
      await tester.pumpAndSettle();
      expect(sent, contains('{"t":"resign"}'));
    }, variant: kPlatformVariant);

    testWidgets('victory can be claimed once the opponent has left', (tester) async {
      await createTestGame(tester, moves: '7g7f 3c3d 2g2f', surfaceSize: const Size(360, 720));

      sendServerSocketMessages(testGameSocketUri, [
        '{"t":"gone","d":true}',
        '{"t":"goneIn","d":0}',
      ]);
      await tester.pump();
      await tester.pump();

      // A phone only has room for the buttons.
      expect(find.textContaining('Your opponent left the game.'), findsNothing);
      expect(find.text('Claim victory'), findsOneWidget);
      expect(find.text('Call draw'), findsOneWidget);
    }, variant: kPlatformVariant);

    testWidgets('takeback', (WidgetTester tester) async {
      await createTestGame(
        tester,
        moves: '7g7f 3c3d 3i4h',
        clock: roundTestClock(
          const ClockConfig(60),
          running: true,
          emerg: const Duration(seconds: 10),
          sente: const Duration(seconds: 58),
          gote: const Duration(seconds: 54),
        ),
      );
      expect(find.byType(Shogiboard), findsOneWidget);
      expect(getBoardPieces(tester).length, 40);

      // gote plays
      sendServerSocketMessages(testGameSocketUri, [
        moveEvent('7g7f 3c3d 3i4h 7a6b', v: 1, sente: 58, gote: 52),
      ]);
      await tester.pump(const Duration(milliseconds: 500));
      expect(hasPiece(tester, '6b', .gote, .silver), isTrue);
      expect(
        tester.widgetList<Clock>(find.byType(Clock)).last.active,
        true,
        reason: 'sente clock is active',
      );
      // sente clock ticking
      await tester.pump(const Duration(seconds: 1));
      expect(findClockWithTime(Side.sente, '0:56'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(findClockWithTime(Side.sente, '0:55'), findsOneWidget);

      // gote asks for takeback
      sendServerSocketMessages(testGameSocketUri, [
        '{"t":"takebackOffers","v":2,"d":{"gote":true}}',
      ]);
      await tester.pump(const Duration(milliseconds: 1));

      // see takeback button
      expect(find.byIcon(CupertinoIcons.arrowshape_turn_up_left), findsOneWidget);
      await tester.tap(find.byIcon(CupertinoIcons.arrowshape_turn_up_left));
      // wait for the popup to show (cannot use pumpAndSettle because of clocks)
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Accept'));
      await tester.pump(const Duration(milliseconds: 10));
      // server acknowledges the takeback and ask client to reload
      testRound = makeRoundJson(
        testGameFullId.gameId,
        '7g7f 3c3d 3i4h',
        senteUserName: 'Peter',
        goteUserName: 'Steven',
        youAre: Side.sente,
        socketVersion: 4,
        clock: roundTestClock(
          const ClockConfig(60),
          running: true,
          emerg: const Duration(seconds: 10),
          sente: const Duration(seconds: 55),
          gote: const Duration(seconds: 53),
        ),
      );
      sendServerSocketMessages(testGameSocketUri, ['{"v": 3}', '{"t":"reload","v":4,"d":null}']);
      await pumpReload(tester);

      // gote move is cancelled
      expect(hasPiece(tester, '6b', .gote, .silver), isFalse);
      expect(hasPiece(tester, '7a', .gote, .silver), isTrue);
      expect(tester.widget<Clock>(findClock(Side.gote)).active, true);
      expect(tester.widget<Clock>(findClock(Side.sente)).active, false);
      // gote clock is ticking
      await tester.pump(const Duration(seconds: 1));
      expect(findClockWithTime(Side.gote, '0:52'), findsOneWidget);
      expect(findClockWithTime(Side.sente, '0:55'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(findClockWithTime(Side.gote, '0:51'), findsOneWidget);
      expect(findClockWithTime(Side.sente, '0:55'), findsOneWidget);
    }, variant: kPlatformVariant);

    testWidgets('a reload after takeback clamps an out-of-bounds replay cursor', (
      WidgetTester tester,
    ) async {
      // 6 plies -> 7 steps (indices 0..6), live cursor at 6.
      await createTestGame(
        tester,
        moves: '7g7f 3c3d 3i4h 7a6b 2g2f 8c8d',
        clock: roundTestClock(
          const ClockConfig(60),
          running: true,
          emerg: const Duration(seconds: 10),
          sente: const Duration(seconds: 58),
          gote: const Duration(seconds: 54),
        ),
      );
      expect(getBoardPieces(tester).length, 40);

      final container = ProviderScope.containerOf(tester.element(find.byType(GameScreen)));
      final ctrlProvider = gameControllerProvider(testGameFullId);

      // The user browses back to an earlier move: the controller is now replaying.
      container.read(ctrlProvider.notifier).cursorAt(5);
      await tester.pump();
      expect(container.read(ctrlProvider).requireValue.isReplaying, isTrue);

      // A takeback rolls the game back to '7g7f 3c3d 3i4h' (4 steps, indices 0..3).
      // The app fetches the shortened game.
      // The replay cursor (5) now points past the last available step (3).
      await reloadTestGame(
        tester,
        makeRoundJson(
          const GameId('qVChCOTc'),
          '7g7f 3c3d 3i4h',
          senteUserName: 'Peter',
          goteUserName: 'Steven',
          youAre: Side.sente,
          socketVersion: 1,
          clock: roundTestClock(
            const ClockConfig(60),
            running: true,
            emerg: const Duration(seconds: 10),
            sente: const Duration(seconds: 55),
            gote: const Duration(seconds: 53),
          ),
        ),
      );
      // Without the clamp the cursor would stay at 5 and rendering the board
      // position (or calling cursorForward) would throw a RangeError here.
      await tester.pump();

      final state = container.read(ctrlProvider).requireValue;
      // The cursor is clamped to the last available step.
      expect(state.stepCursor, state.game.steps.length - 1);
      expect(state.stepCursor, 3);

      // The board renders the shortened game without throwing.
      expect(hasPiece(tester, '4h', .sente, .silver), isTrue);
      expect(hasPiece(tester, '6b', .gote, .silver), isFalse);
      expect(hasPiece(tester, '2f', .sente, .pawn), isFalse);
      expect(getBoardPieces(tester).length, 40);

      // cursorForward() must be safe to call (the bug this clamp guards against).
      container.read(ctrlProvider.notifier).cursorForward();
      await tester.pump();
      expect(container.read(ctrlProvider).requireValue.stepCursor, 3);
    }, variant: kPlatformVariant);

    testWidgets('a reload keeps the replay cursor instead of jumping to the live position', (
      WidgetTester tester,
    ) async {
      // 4 plies -> 5 steps (indices 0..4), live cursor at 4.
      await createTestGame(
        tester,
        moves: '7g7f 3c3d 3i4h 7a6b',
        clock: roundTestClock(
          const ClockConfig(60),
          running: true,
          emerg: const Duration(seconds: 10),
          sente: const Duration(seconds: 58),
          gote: const Duration(seconds: 54),
        ),
      );

      final container = ProviderScope.containerOf(tester.element(find.byType(GameScreen)));
      final ctrlProvider = gameControllerProvider(testGameFullId);

      // The user browses back to the position after P-34: now replaying at step 2.
      container.read(ctrlProvider.notifier).cursorAt(2);
      await tester.pump();
      expect(container.read(ctrlProvider).requireValue.isReplaying, isTrue);
      expect(hasPiece(tester, '4h', .sente, .silver), isFalse);

      // The game is reloaded with the game grown by one move
      // (a 5th ply). The step count changed,
      // but the browse cursor (2) is still within bounds.
      //
      // Pre-PR behaviour: the cursor jumped to the live end (step 5).
      // PR behaviour: the browse cursor is preserved (step 2).
      await reloadTestGame(
        tester,
        makeRoundJson(
          const GameId('qVChCOTc'),
          '7g7f 3c3d 3i4h 7a6b 2g2f',
          senteUserName: 'Peter',
          goteUserName: 'Steven',
          youAre: Side.sente,
          socketVersion: 1,
          clock: roundTestClock(
            const ClockConfig(60),
            running: true,
            emerg: const Duration(seconds: 10),
            sente: const Duration(seconds: 57),
            gote: const Duration(seconds: 54),
          ),
        ),
      );
      await tester.pump();

      final state = container.read(ctrlProvider).requireValue;
      // The game grew, but the user's browsing position is kept.
      expect(state.game.steps.length, 6);
      expect(state.stepCursor, 2);
      expect(state.isReplaying, isTrue);
      // Board still shows the position after P-34 (S-48 not yet played at this cursor).
      expect(hasPiece(tester, '4h', .sente, .silver), isFalse);
      expect(hasPiece(tester, '7f', .sente, .pawn), isTrue);
      expect(hasPiece(tester, '3d', .gote, .pawn), isTrue);
    }, variant: kPlatformVariant);

    testWidgets('a reload clears a pending move-to-confirm when the server position changed', (
      WidgetTester tester,
    ) async {
      // Sente to move after 2...P-84, with move confirmation enabled.
      await createTestGame(
        tester,
        moves: '7g7f 3c3d 2g2f 8c8d',
        clock: roundTestClock(
          const ClockConfig(60),
          running: true,
          emerg: const Duration(seconds: 10),
          sente: const Duration(seconds: 58),
          gote: const Duration(seconds: 54),
        ),
        serverPrefs: const ServerGamePrefs(
          enablePremove: true,
          confirmResign: true,
          submitMove: true,
          zenMode: Zen.no,
        ),
      );

      final container = ProviderScope.containerOf(tester.element(find.byType(GameScreen)));
      final ctrlProvider = gameControllerProvider(testGameFullId);

      // Sente selects P-25 but has not confirmed it yet: the pawn is shown on 2e (via
      // currentPosition) and 2f is vacated.
      await playMove(tester, '2f', '2e');
      expect(container.read(ctrlProvider).requireValue.moveToConfirm, isNotNull);
      expect(hasPiece(tester, '2e', .sente, .pawn), isTrue);

      // A takeback is resynced by a reload, rolling the game back to '7g7f 3c3d':
      // the knight is back on g1 and f3 is empty. The pending Nf3-g5 now refers to
      // a square (f3) that no longer holds a piece. Keeping it would make
      // currentPosition play an illegal move on the new position.
      await reloadTestGame(
        tester,
        makeRoundJson(
          const GameId('qVChCOTc'),
          '7g7f 3c3d',
          senteUserName: 'Peter',
          goteUserName: 'Steven',
          youAre: Side.sente,
          socketVersion: 1,
          clock: roundTestClock(
            const ClockConfig(60),
            running: true,
            emerg: const Duration(seconds: 10),
            sente: const Duration(seconds: 57),
            gote: const Duration(seconds: 54),
          ),
        ),
      );
      await tester.pump();

      final state = container.read(ctrlProvider).requireValue;
      // The stale pending move must be dropped...
      expect(state.moveToConfirm, isNull);
      // ...and the board renders the resynced position (pawn back on 2g).
      expect(hasPiece(tester, '2g', .sente, .pawn), isTrue);
      expect(hasPiece(tester, '2e', .sente, .pawn), isFalse);
      expect(hasPiece(tester, '2f', .sente, .pawn), isFalse);
      expect(getBoardPieces(tester).length, 40);
    }, variant: kPlatformVariant);

    testWidgets('a reload keeps a pending move-to-confirm when the position is unchanged', (
      WidgetTester tester,
    ) async {
      await createTestGame(
        tester,
        moves: '7g7f 3c3d 2g2f 8c8d',
        clock: roundTestClock(
          const ClockConfig(60),
          running: true,
          emerg: const Duration(seconds: 10),
          sente: const Duration(seconds: 58),
          gote: const Duration(seconds: 54),
        ),
        serverPrefs: const ServerGamePrefs(
          enablePremove: true,
          confirmResign: true,
          submitMove: true,
          zenMode: Zen.no,
        ),
      );

      final container = ProviderScope.containerOf(tester.element(find.byType(GameScreen)));
      final ctrlProvider = gameControllerProvider(testGameFullId);

      await playMove(tester, '2f', '2e');
      expect(container.read(ctrlProvider).requireValue.moveToConfirm, isNotNull);
      expect(hasPiece(tester, '2e', .sente, .pawn), isTrue);

      // A transient reconnect resends the same game state ('7g7f 3c3d 2g2f 8c8d'): the
      // position the move was selected for is unchanged, so the pending move (and
      // its confirmation dialog) must survive.
      await reloadTestGame(
        tester,
        makeRoundJson(
          const GameId('qVChCOTc'),
          '7g7f 3c3d 2g2f 8c8d',
          senteUserName: 'Peter',
          goteUserName: 'Steven',
          youAre: Side.sente,
          socketVersion: 1,
          clock: roundTestClock(
            const ClockConfig(60),
            running: true,
            emerg: const Duration(seconds: 10),
            sente: const Duration(seconds: 58),
            gote: const Duration(seconds: 54),
          ),
        ),
      );
      await tester.pump();

      expect(container.read(ctrlProvider).requireValue.moveToConfirm, isNotNull);
      expect(hasPiece(tester, '2e', .sente, .pawn), isTrue);
    }, variant: kPlatformVariant);
  });

  group('Live Activity', () {
    LiveActivityCall lastCall(FakeGameLiveActivityChannel channel) => channel.calls.last;

    testWidgets('starts when the game loads, then follows moves and clocks', (tester) async {
      final channel = FakeGameLiveActivityChannel();
      await createTestGame(
        tester,
        moves: '7g7f 3c3d',
        overrides: {
          gameLiveActivityChannelProvider: gameLiveActivityChannelProvider.overrideWithValue(
            channel,
          ),
        },
      );
      await tester.pump();

      expect(channel.calls, hasLength(1));
      final start = channel.calls.single;
      expect(start.method, 'start');
      expect(start.attributes!.gameFullId, testGameFullId);
      expect(start.attributes!.myColor, Side.sente);
      expect(start.attributes!.sente.name, 'Peter');
      expect(start.attributes!.gote.name, 'Steven');
      expect(start.state!.turn, Side.sente);
      expect(start.state!.lastMove, '3c3d');
      expect(start.state!.lastMoveText, 'P-34');
      expect(start.state!.claimable, isTrue);
      expect(start.state!.clockRunning, isTrue);
      // fast game: warns as soon as the app stops running
      expect(start.state!.leftWarningDelay, isNull);
      expect(start.state!.result, isNull);

      // our move, played on the board
      await playMove(tester, '2g', '2f');
      await tester.pump();
      expect(lastCall(channel).method, 'update');
      expect(lastCall(channel).id, start.id);
      expect(lastCall(channel).state!.turn, Side.gote);
      expect(lastCall(channel).state!.lastMoveText, 'P-26');

      // the server acknowledges it with new clock times
      sendServerSocketMessages(testGameSocketUri, [
        moveEvent('7g7f 3c3d 2g2f', v: 1, sente: 170, gote: 180),
      ]);
      await tester.pump();
      expect(lastCall(channel).state!.senteClock, const Duration(seconds: 170));

      // opponent move
      sendServerSocketMessages(testGameSocketUri, [
        moveEvent('7g7f 3c3d 2g2f 8c8d', v: 2, sente: 170, gote: 175),
      ]);
      await tester.pump();
      expect(lastCall(channel).method, 'update');
      expect(lastCall(channel).state!.turn, Side.sente);
      expect(lastCall(channel).state!.lastMove, '8c8d');
      expect(lastCall(channel).state!.goteClock, const Duration(seconds: 175));
    }, variant: kPlatformVariant);

    testWidgets('follows the time given to a player', (tester) async {
      final channel = FakeGameLiveActivityChannel();
      await createTestGame(
        tester,
        moves: '7g7f 3c3d',
        overrides: {
          gameLiveActivityChannelProvider: gameLiveActivityChannelProvider.overrideWithValue(
            channel,
          ),
        },
      );
      await tester.pump();

      // the user gives 15 s to the opponent
      sendServerSocketMessages(testGameSocketUri, [
        '{"t": "clockInc", "v": 1, "d": {"color": "gote", "time": 1500, "periods": 0}}',
      ]);
      await tester.pump();
      expect(lastCall(channel).method, 'update');
      expect(lastCall(channel).state!.goteClock, const Duration(seconds: 195));
    }, variant: kPlatformVariant);

    testWidgets('reports the game socket connection state', (tester) async {
      final channel = FakeGameLiveActivityChannel();
      FakeWebSocketChannel? gameSocket;
      final socketFactory = ListenableFakeWebSocketChannelFactory((route) {
        final socket = createDefaultFakeWebSocketChannel(route);
        if (route == testGameSocketUri) gameSocket = socket;
        return socket;
      });
      await createTestGame(
        tester,
        moves: '7g7f 3c3d',
        socketFactory: socketFactory,
        overrides: {
          gameLiveActivityChannelProvider: gameLiveActivityChannelProvider.overrideWithValue(
            channel,
          ),
        },
      );
      // the first pong
      await tester.pump(kFakeWebSocketConnectionLag);
      expect(channel.connectedCalls.last, isTrue);

      gameSocket!.closeFromServer();
      await tester.pump();
      expect(channel.connectedCalls.last, isFalse);

      // the socket reconnects after its backoff
      await tester.pump(const Duration(seconds: 10));
      expect(channel.connectedCalls.last, isTrue);
    }, variant: kPlatformVariant);

    testWidgets('warns half-way through the grace in a slow game', (tester) async {
      final channel = FakeGameLiveActivityChannel();
      await createTestGame(
        tester,
        moves: '7g7f 3c3d',
        clock: roundTestClock(
          const ClockConfig(600),
          running: false,
          emerg: const Duration(seconds: 30),
          sente: const Duration(minutes: 10),
          gote: const Duration(minutes: 10),
        ),
        overrides: {
          gameLiveActivityChannelProvider: gameLiveActivityChannelProvider.overrideWithValue(
            channel,
          ),
        },
      );
      await tester.pump();

      // half the 80 s grace of a game of this length
      expect(channel.calls.single.state!.leftWarningDelay, const Duration(seconds: 40));
    }, variant: kPlatformVariant);

    testWidgets('warns as soon as the app stops running in a fast game', (tester) async {
      final channel = FakeGameLiveActivityChannel();
      await createTestGame(
        tester,
        moves: '7g7f 3c3d',
        clock: roundTestClock(
          const ClockConfig(60),
          running: false,
          emerg: const Duration(seconds: 10),
          sente: const Duration(minutes: 1),
          gote: const Duration(minutes: 1),
        ),
        overrides: {
          gameLiveActivityChannelProvider: gameLiveActivityChannelProvider.overrideWithValue(
            channel,
          ),
        },
      );
      await tester.pump();

      expect(channel.calls.single.state!.claimable, isTrue);
      expect(channel.calls.single.state!.leftWarningDelay, isNull);
    }, variant: kPlatformVariant);

    testWidgets('ends with the result when the game is over', (tester) async {
      final channel = FakeGameLiveActivityChannel();
      await createTestGame(
        tester,
        moves: '7g7f 3c3d',
        overrides: {
          gameLiveActivityChannelProvider: gameLiveActivityChannelProvider.overrideWithValue(
            channel,
          ),
        },
      );
      await tester.pump();

      sendServerSocketMessages(testGameSocketUri, [
        '{"t":"endData","d":{"status":{"id":31,"name":"resign"},"winner":"sente","clock":{"sc":17800,"gc":17000,"sp":0,"gp":0}}}',
      ]);
      await tester.pump();

      final end = lastCall(channel);
      expect(end.method, 'end');
      expect(end.state!.result, GameLiveActivityResult.senteWins);
      expect(end.state!.clockRunning, isFalse);
      expect(end.dismissAfter, const Duration(seconds: 15));

      // let the game-over popup and the sound of the result play
      await tester.pump(const Duration(seconds: 1));
      final nbCalls = channel.calls.length;

      // leaving the screen doesn't end it again
      await tester.pumpWidget(const SizedBox.shrink());
      expect(channel.calls, hasLength(nbCalls));
    }, variant: kPlatformVariant);

    testWidgets('stops updating once the user dismisses it', (tester) async {
      final channel = FakeGameLiveActivityChannel();
      await createTestGame(
        tester,
        moves: '7g7f 3c3d',
        overrides: {
          gameLiveActivityChannelProvider: gameLiveActivityChannelProvider.overrideWithValue(
            channel,
          ),
        },
      );
      await tester.pump();

      channel.emitState(channel.calls.single.id!, LiveActivityState.dismissed);
      await tester.pump();

      await playMove(tester, '2g', '2f');
      await tester.pump();
      expect(channel.calls, hasLength(1));

      await tester.pumpWidget(const SizedBox.shrink());
      expect(channel.calls, hasLength(1));
    }, variant: kPlatformVariant);

    testWidgets('is not started against the computer', (tester) async {
      final channel = FakeGameLiveActivityChannel();
      await createTestGame(
        tester,
        moves: '7g7f 3c3d',
        gote: {'user': null, 'ai': 3},
        overrides: {
          gameLiveActivityChannelProvider: gameLiveActivityChannelProvider.overrideWithValue(
            channel,
          ),
        },
      );
      await tester.pump();

      expect(channel.calls, isEmpty);
    }, variant: kPlatformVariant);

    testWidgets('is not started for a correspondence game', (tester) async {
      final channel = FakeGameLiveActivityChannel();
      await createTestGame(
        tester,
        moves: '7g7f 3c3d',
        clock: null,
        correspondenceClock: (
          daysPerTurn: 3,
          sente: const Duration(days: 3),
          gote: const Duration(days: 2, hours: 23),
        ),
        overrides: {
          gameLiveActivityChannelProvider: gameLiveActivityChannelProvider.overrideWithValue(
            channel,
          ),
        },
      );
      await tester.pump();

      expect(channel.calls, isEmpty);
    }, variant: kPlatformVariant);
  });

  group('Tournament Game', () {
    TournamentMeta makeTournament() => TournamentMeta(
      id: const TournamentId('id'),
      name: 'Test Tournament',
      format: TournamentFormat.arena,
      clock: (timeLeft: const Duration(minutes: 10), at: DateTime.now()),
      berserkable: true,
      ranks: (sente: 42, gote: 24),
    );

    testWidgets('displays tournament info', (WidgetTester tester) async {
      await createTestGame(tester, tournament: makeTournament());

      // Should display tournament info
      expect(find.text('Peter'), findsOneWidget);
      expect(find.text('Steven'), findsOneWidget);
      expect(find.text('Test Tournament'), findsOneWidget);
      expect(find.textContaining('#42'), findsOneWidget);
      expect(find.textContaining('#24'), findsOneWidget);
    }, variant: kPlatformVariant);

    testWidgets('supports berserking', (WidgetTester tester) async {
      await createTestGame(tester, tournament: makeTournament());

      // Nobody has berserked yet.
      // The widget we're finding is our own berserk button.
      expect(find.byIcon(LichessIcons.berserk), findsOneWidget);

      // we berserk
      await tester.tap(find.byIcon(LichessIcons.berserk));
      await tester.pump(const Duration(milliseconds: 10));

      // No server response yet, so should not yet show the berserk icon next to our name.
      expect(find.byIcon(LichessIcons.berserk), findsOneWidget);

      sendServerSocketMessages(testGameSocketUri, ['''{"t": "berserk", "d": "sente"}''']);
      // wait for socket message handling (on iOS, the berserk state lands after the first frame)
      await tester.pump();
      await tester.pump();

      // We have berserked, which caused the berserk icon appear next to our name.
      // Also, the berserk button is still there (but disabled).
      expect(find.byIcon(LichessIcons.berserk), findsNWidgets(2));

      // opponent berserks
      sendServerSocketMessages(testGameSocketUri, ['''{"t": "berserk", "d": "gote"}''']);
      // wait for socket message handling (on iOS, the berserk state lands after the first frame)
      await tester.pump();
      await tester.pump();

      expect(find.byIcon(LichessIcons.berserk), findsNWidgets(3));
    }, variant: kPlatformVariant);
  });

  group('Clock', () {
    testWidgets('loads on game start', (WidgetTester tester) async {
      await createTestGame(tester);
      expect(findClockWithTime(Side.sente, '3:00'), findsOneWidget);
      expect(findClockWithTime(Side.gote, '3:00'), findsOneWidget);
      expect(
        tester
            .widgetList<Clock>(find.byType(Clock))
            .where((widget) => widget.active == false)
            .length,
        2,
        reason: 'clocks are not active yet',
      );
    }, variant: kPlatformVariant);

    testWidgets('ticks after the first full move', (WidgetTester tester) async {
      await createTestGame(tester);
      expect(findClockWithTime(Side.sente, '3:00'), findsOneWidget);
      expect(findClockWithTime(Side.gote, '3:00'), findsOneWidget);
      await playMove(tester, '7g', '7f');
      // at that point clock is not yet started
      expect(
        tester
            .widgetList<Clock>(find.byType(Clock))
            .where((widget) => widget.active == false)
            .length,
        2,
        reason: 'clocks are not active yet',
      );
      sendServerSocketMessages(testGameSocketUri, [
        moveEvent('7g7f', v: 1, sente: 180, gote: 180),
        moveEvent('7g7f 3c3d', v: 2, sente: 180, gote: 180),
      ]);
      await tester.pump(const Duration(milliseconds: 10));
      expect(tester.widget<Clock>(findClock(Side.sente)).active, true);
      await tester.pump(const Duration(seconds: 1));
      expect(findClockWithTime(Side.sente, '2:59'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(findClockWithTime(Side.sente, '2:58'), findsOneWidget);
    }, variant: kPlatformVariant);

    testWidgets('ticks immediately when resuming game', (WidgetTester tester) async {
      await createTestGame(
        tester,
        moves: '7g7f 3c3d 3i4h',
        clock: roundTestClock(
          const ClockConfig(180, increment: 2),
          running: true,
          emerg: const Duration(seconds: 30),
          sente: const Duration(minutes: 2, seconds: 58),
          gote: const Duration(minutes: 2, seconds: 54),
        ),
      );
      expect(tester.widget<Clock>(findClock(Side.gote)).active, true);
      expect(findClockWithTime(Side.sente, '2:58'), findsOneWidget);
      expect(findClockWithTime(Side.gote, '2:54'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(findClockWithTime(Side.gote, '2:53'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(findClockWithTime(Side.gote, '2:52'), findsOneWidget);
    }, variant: kPlatformVariant);

    testWidgets('switch timer side after a move', (WidgetTester tester) async {
      await createTestGame(
        tester,
        moves: '7g7f 3c3d',
        clock: roundTestClock(
          const ClockConfig(180, increment: 2),
          running: true,
          emerg: const Duration(seconds: 30),
          sente: const Duration(minutes: 2, seconds: 58),
          gote: const Duration(minutes: 3),
        ),
      );
      expect(tester.widget<Clock>(findClock(Side.sente)).active, true);
      // simulates think time of 3s, a bit of which went by while the socket connected
      await tester.pump(const Duration(milliseconds: 2900));
      await playMove(tester, '3i', '4h');
      expect(findClockWithTime(Side.sente, '2:55'), findsOneWidget);
      expect(
        tester.widget<Clock>(findClock(Side.sente)).active,
        false,
        reason: 'sente clock is stopped while waiting for server ack',
      );
      expect(
        tester.widget<Clock>(findClock(Side.gote)).active,
        true,
        reason: 'gote clock is now active but not yet ticking',
      );
      expect(findClockWithTime(Side.gote, '3:00'), findsOneWidget);
      // simulates a long lag just to show the clock is not running yet
      await tester.pump(const Duration(milliseconds: 200));
      expect(findClockWithTime(Side.gote, '3:00'), findsOneWidget);
      // server ack having the sente clock updated with the increment
      sendServerSocketMessages(testGameSocketUri, [
        moveEvent('7g7f 3c3d 3i4h', v: 1, sente: 177, gote: 180),
      ]);
      await tester.pump(const Duration(milliseconds: 10));
      // we see now the sente clock has got its increment
      expect(findClockWithTime(Side.sente, '2:57'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 100));
      // gote clock is ticking
      expect(findClockWithTime(Side.gote, '2:59'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(findClockWithTime(Side.sente, '2:57'), findsOneWidget);
      expect(findClockWithTime(Side.gote, '2:58'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(findClockWithTime(Side.sente, '2:57'), findsOneWidget);
      expect(findClockWithTime(Side.gote, '2:57'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(findClockWithTime(Side.sente, '2:57'), findsOneWidget);
      expect(findClockWithTime(Side.gote, '2:56'), findsOneWidget);
    }, variant: kPlatformVariant);

    testWidgets('goes on with the byoyomi periods once the main time is used up', (tester) async {
      final mockSoundService = MockSoundService();
      when(() => mockSoundService.play(any(), volume: any(named: 'volume')))
          .thenAnswer((_) async {});
      when(
        () => mockSoundService.playCountdown(
          secondsLeft: any(named: 'secondsLeft'),
          period: any(named: 'period'),
        ),
      ).thenAnswer((_) async {});
      final socketFactory = ListenableFakeWebSocketChannelFactory(
        createDefaultFakeWebSocketChannel,
      );
      await createTestGame(
        tester,
        moves: '7g7f 3c3d',
        clock: roundTestClock(
          const ClockConfig(60, byoyomi: 10, periods: 2),
          running: true,
          sente: const Duration(seconds: 2),
          gote: const Duration(seconds: 50),
        ),
        socketFactory: socketFactory,
        overrides: {
          soundServiceProvider: soundServiceProvider.overrideWith((_) => mockSoundService),
        },
      );
      final sent = <Object?>[];
      final subscription = socketFactory.outgoingMessages(testGameSocketUri).listen(sent.add);
      addTearDown(subscription.cancel);
      SideClock senteClock() =>
          ProviderScope.containerOf(tester.element(find.byType(GameScreen)))
              .read(gameControllerProvider(testGameFullId))
              .requireValue
              .liveClock!
              .sente
              .value;

      Finder findPeriods(String text) => find.descendant(
        of: findClock(Side.sente),
        matching: find.textContaining(text, findRichText: true),
      );

      expect(senteClock().spentPeriods, 0);
      expect(findPeriods('|10s(2x)'), findsOneWidget);

      // the main time runs out
      await tester.pump(const Duration(seconds: 3));
      expect(senteClock().spentPeriods, 1);
      expect(senteClock().timeLeft, lessThanOrEqualTo(const Duration(seconds: 9)));
      expect(senteClock().timeLeft, greaterThan(const Duration(seconds: 8)));
      expect(findPeriods('|10s(2x)'), findsNothing);
      expect(findPeriods('|10s'), findsOneWidget);
      verify(() => mockSoundService.play(Sound.byoyomi)).called(1);

      // then the first period
      await tester.pump(const Duration(seconds: 10));
      expect(senteClock().spentPeriods, 2);
      expect(sent.where((message) => '$message'.contains('flag')), isEmpty);
      verify(() => mockSoundService.play(Sound.byoyomi)).called(1);
      verify(() => mockSoundService.playCountdown(secondsLeft: 3, period: 10)).called(1);
      verifyNever(() => mockSoundService.play(Sound.lowTime));

      // the server gives a full period back after a move
      sendServerSocketMessages(testGameSocketUri, [
        moveEvent('7g7f 3c3d 3i4h', v: 1, sente: 10, gote: 50, sentePeriods: 2),
      ]);
      await tester.pump(const Duration(milliseconds: 10));
      expect(senteClock(), const SideClock(timeLeft: Duration(seconds: 10), spentPeriods: 2));

      // and the last period runs out
      sendServerSocketMessages(testGameSocketUri, [
        moveEvent('7g7f 3c3d 3i4h 7a6b', v: 2, sente: 10, gote: 48, sentePeriods: 2),
      ]);
      await tester.pump(const Duration(milliseconds: 10));
      await tester.pump(const Duration(seconds: 11));
      expect(sent.where((message) => '$message'.contains('flag')), isNotEmpty);
    }, variant: kPlatformVariant);

    testWidgets('has no periods after a reload that shows a missed berserk', (tester) async {
      final socketFactory = ListenableFakeWebSocketChannelFactory(
        createDefaultFakeWebSocketChannel,
      );
      final clock = roundTestClock(
        const ClockConfig(60, byoyomi: 10, periods: 2),
        running: true,
        sente: const Duration(seconds: 2),
        gote: const Duration(seconds: 50),
      );
      await createTestGame(tester, moves: '7g7f 3c3d', clock: clock, socketFactory: socketFactory);
      final sent = <Object?>[];
      final subscription = socketFactory.outgoingMessages(testGameSocketUri).listen(sent.add);
      addTearDown(subscription.cancel);

      await reloadTestGame(
        tester,
        makeRoundJson(
          testGameFullId.gameId,
          '7g7f 3c3d',
          senteUserName: 'Peter',
          goteUserName: 'Steven',
          youAre: Side.sente,
          clock: clock,
          sente: {'berserk': true},
        ),
      );
      await tester.pump(const Duration(seconds: 3));
      expect(sent.where((message) => '$message'.contains('flag')), isNotEmpty);
    }, variant: kPlatformVariant);

    testWidgets('compensates opponent lag', (WidgetTester tester) async {
      int socketVersion = 0;
      await createTestGame(
        tester,
        moves: '7g7f 3c3d 3i4h 7a6b',
        clock: roundTestClock(
          const ClockConfig(60),
          running: true,
          emerg: const Duration(seconds: 10),
          sente: const Duration(seconds: 58),
          gote: const Duration(seconds: 54),
        ),
        socketVersion: socketVersion,
      );
      await tester.pump(const Duration(seconds: 3));
      await playMoveWithServerAck(
        tester,
        '7g7f 3c3d 3i4h 7a6b 2g2f',
        clockAck: (
          sente: const Duration(seconds: 55),
          gote: const Duration(seconds: 54),
          lag: const Duration(milliseconds: 250),
        ),
        socketVersion: ++socketVersion,
      );
      // gote clock is active
      expect(tester.widget<Clock>(findClock(Side.gote)).active, true);
      expect(findClockWithTime(Side.gote, '0:54'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 250));
      // lag is 250ms, so clock will only start after that delay
      expect(findClockWithTime(Side.gote, '0:54'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 100));
      expect(findClockWithTime(Side.gote, '0:53'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(findClockWithTime(Side.gote, '0:52'), findsOneWidget);
    }, variant: kPlatformVariant);

    testWidgets('onEmergency uses the threshold of the server', (WidgetTester tester) async {
      final mockSoundService = MockSoundService();
      when(() => mockSoundService.play(any())).thenAnswer((_) async {});
      await createTestGame(
        tester,
        moves: '7g7f 3c3d',
        clock: roundTestClock(
          const ClockConfig(15),
          running: true,
          emerg: const Duration(seconds: 3),
          sente: const Duration(seconds: 15),
          gote: const Duration(seconds: 15),
        ),
        overrides: {
          soundServiceProvider: soundServiceProvider.overrideWith((_) => mockSoundService),
        },
      );
      expect(
        tester.widget<Clock>(findClockWithTime(Side.sente, '0:15')).emergencyThreshold,
        const Duration(seconds: 3),
      );
      await tester.pump(const Duration(seconds: 11));
      expect(findClockWithTime(Side.sente, '0:04.0'), findsOneWidget);
      verifyNever(() => mockSoundService.play(Sound.lowTime));
      await tester.pump(const Duration(seconds: 1));
      expect(findClockWithTime(Side.sente, '0:03.0'), findsOneWidget);
      verify(() => mockSoundService.play(Sound.lowTime)).called(1);

      await playMoveWithServerAck(
        tester,
        '7g7f 3c3d 3i4h',
        clockAck: (
          sente: const Duration(seconds: 30),
          gote: const Duration(seconds: 13),
          lag: null,
        ),
        socketVersion: 1,
      );

      final opponentClockContainer = find.descendant(
        of: findClock(.gote),
        matching: find.byType(Container),
      );
      final normalBackground =
          tester.widget<Container>(opponentClockContainer).decoration! as BoxDecoration;

      await tester.pump(const Duration(seconds: 11));

      final emergencyBackground =
          tester.widget<Container>(opponentClockContainer).decoration! as BoxDecoration;
      expect(emergencyBackground.color, isNot(normalBackground.color));
      verifyNever(() => mockSoundService.play(.lowTime));
    }, variant: kPlatformVariant);

    testWidgets('shows the time that the server gives for the opponent who moved', (tester) async {
      await createTestGame(
        tester,
        moves: '7g7f 3c3d 3i4h',
        clock: roundTestClock(
          const ClockConfig(180),
          running: true,
          emerg: const Duration(seconds: 30),
          sente: const Duration(minutes: 3),
          gote: const Duration(minutes: 3),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      sendServerSocketMessages(testGameSocketUri, [
        moveEvent('7g7f 3c3d 3i4h 8c8d', v: 1, sente: 180, gote: 179),
      ]);
      await tester.pump(const Duration(milliseconds: 10));

      expect(findClockWithTime(Side.gote, '2:59'), findsOneWidget);
    }, variant: kPlatformVariant);

    testWidgets('flags', (WidgetTester tester) async {
      final socketFactory = ListenableFakeWebSocketChannelFactory(
        createDefaultFakeWebSocketChannel,
      );
      await createTestGame(
        tester,
        socketFactory: socketFactory,
        moves: '7g7f 3c3d 3i4h',
        clock: roundTestClock(
          const ClockConfig(180, increment: 2),
          running: true,
          emerg: const Duration(seconds: 30),
          sente: const Duration(minutes: 2, seconds: 58),
          gote: const Duration(minutes: 2, seconds: 54),
        ),
      );
      expect(tester.widget<Clock>(findClock(Side.gote)).active, true);

      expect(findClockWithTime(Side.sente, '2:58'), findsOneWidget);
      expect(findClockWithTime(Side.gote, '2:54'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(findClockWithTime(Side.gote, '2:53'), findsOneWidget);
      await tester.pump(const Duration(minutes: 2, seconds: 53));
      expect(findClockWithTime(Side.sente, '2:58'), findsOneWidget);
      expect(findClockWithTime(Side.gote, '0:00.0'), findsOneWidget);

      expect(
        tester.widgetList<Clock>(find.byType(Clock)).first.active,
        true,
        reason:
            'gote clock is still active after flag (as long as we have not received server ack)',
      );

      // flag messages are throttled with 500ms delay
      // we'll simulate an anormally long server response of 1s to check 2
      // flag messages are sent
      expectLater(
        socketFactory.outgoingMessages(testGameSocketUri),
        emitsInOrder(['{"t":"flag","d":"gote"}', '{"t":"flag","d":"gote"}']),
      );
      await tester.pump(const Duration(seconds: 1));
      sendServerSocketMessages(testGameSocketUri, [
        '{"t":"endData","d":{"status":{"id":35,"name":"outoftime"},"winner":"sente","clock":{"sc":17800,"gc":0,"sp":0,"gp":0}}}',
      ]);
      await tester.pump(const Duration(milliseconds: 10));

      expect(
        tester
            .widgetList<Clock>(find.byType(Clock))
            .where((widget) => widget.active == false)
            .length,
        2,
        reason: 'both clocks are now inactive',
      );
      expect(findClockWithTime(Side.sente, '2:58'), findsOneWidget);
      expect(findClockWithTime(Side.gote, '0:00.00'), findsOneWidget);

      // wait for the sound of the result
      await tester.pump(const Duration(seconds: 500));
    }, variant: kPlatformVariant);

    testWidgets('ticks before the first move when the server clock runs', (
      WidgetTester tester,
    ) async {
      // e.g. a tournament game whose clock was started because sente did not move in time
      await createTestGame(
        tester,
        clock: roundTestClock(
          const ClockConfig(180, increment: 2),
          running: true,
          emerg: const Duration(seconds: 30),
          sente: const Duration(minutes: 3),
          gote: const Duration(minutes: 3),
        ),
      );
      expect(tester.widget<Clock>(findClock(Side.sente)).active, true);
      await tester.pump(const Duration(seconds: 1));
      expect(findClockWithTime(Side.sente, '2:59'), findsOneWidget);
      expect(findClockWithTime(Side.gote, '3:00'), findsOneWidget);
    }, variant: kPlatformVariant);
  });

  group('Move time', () {
    final runningClock = roundTestClock(
      const ClockConfig(180, increment: 2),
      running: true,
      emerg: const Duration(seconds: 30),
      sente: const Duration(minutes: 2, seconds: 58),
      gote: const Duration(minutes: 2, seconds: 54),
    );

    testWidgets('first move after loading the game is sent with the lag, not the think time', (
      WidgetTester tester,
    ) async {
      final socketFactory = ListenableFakeWebSocketChannelFactory(
        createDefaultFakeWebSocketChannel,
      );
      await createTestGame(
        tester,
        moves: '7g7f 3c3d',
        clock: runningClock,
        socketFactory: socketFactory,
      );

      // the local clock started when the game was loaded, so it misses the time the server clock
      // ran before: its think time must not be sent
      final sent = <Object?>[];
      socketFactory.outgoingMessages(testGameSocketUri).listen(sent.add);
      await tester.pump(const Duration(seconds: 2));
      await playMove(tester, '3i', '4h');
      await tester.pump();
      // the average lag (any value), without a move time
      expect(
        sent,
        contains(matches(RegExp(r'^\{"t":"usi","d":\{"u":"3i4h","p":2,"a":1,"l":\d+\}\}$'))),
      );
    }, variant: kPlatformVariant);

    testWidgets('move is sent with the think time once a move event has set the clock', (
      WidgetTester tester,
    ) async {
      final socketFactory = ListenableFakeWebSocketChannelFactory(
        createDefaultFakeWebSocketChannel,
      );
      await createTestGame(
        tester,
        moves: '7g7f 3c3d 3i4h',
        clock: runningClock,
        socketFactory: socketFactory,
      );
      sendServerSocketMessages(testGameSocketUri, [
        moveEvent('7g7f 3c3d 3i4h 7a6b', v: 1, sente: 178, gote: 172),
      ]);
      await tester.pump();

      final sent = <Object?>[];
      socketFactory.outgoingMessages(testGameSocketUri).listen(sent.add);
      await tester.pump(const Duration(seconds: 2));
      await playMove(tester, '2g', '2f');
      // 200 centiseconds, in base 36
      await tester.pump();
      expect(sent, contains('{"t":"usi","d":{"u":"2g2f","p":4,"s":"5k","a":1}}'));
    }, variant: kPlatformVariant);

    testWidgets('premove is sent with a zero move time', (WidgetTester tester) async {
      final socketFactory = ListenableFakeWebSocketChannelFactory(
        createDefaultFakeWebSocketChannel,
      );
      await createTestGame(
        tester,
        moves: '7g7f 3c3d 3i4h',
        clock: runningClock,
        socketFactory: socketFactory,
        serverPrefs: const ServerGamePrefs(
          enablePremove: true,
          confirmResign: true,
          submitMove: false,
          zenMode: .no,
        ),
      );

      final sent = <Object?>[];
      socketFactory.outgoingMessages(testGameSocketUri).listen(sent.add);
      await playMove(tester, '2g', '2f');
      sendServerSocketMessages(testGameSocketUri, [
        moveEvent('7g7f 3c3d 3i4h 7a6b', v: 1, sente: 178, gote: 172),
      ]);
      await tester.pump();
      // let the premove microtask run
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump();
      expect(sent, contains('{"t":"usi","d":{"u":"2g2f","p":4,"s":"0","a":1}}'));
    }, variant: kPlatformVariant);
  });

  group('Correspondence Clock', () {
    // Retrieves the CorrespondenceClock widget that contains the given displayed time.
    CorrespondenceClock correspondenceClockWithTime(WidgetTester tester, String time) {
      return tester.widget<CorrespondenceClock>(
        find.ancestor(
          of: find.text(time, findRichText: true),
          matching: find.byType(CorrespondenceClock),
        ),
      );
    }

    testWidgets('shows correspondence clocks, not regular clocks', (tester) async {
      await createTestGame(
        tester,
        clock: null,
        moves: '7g7f 3c3d',
        correspondenceClock: (
          sente: const Duration(hours: 20, minutes: 5),
          gote: const Duration(days: 1),
          daysPerTurn: 1,
        ),
      );

      expect(find.byType(Clock), findsNothing);
      expect(find.byType(CorrespondenceClock), findsNWidgets(2));
      expect(find.text('One day', findRichText: true), findsOneWidget);
      expect(find.text('20:05', findRichText: true), findsOneWidget);
    }, variant: kPlatformVariant);

    testWidgets("active clock is sente's when it is sente's turn", (tester) async {
      // pgn '7g7f 3c3d': fullmoves = 2, sente to move → sente active
      await createTestGame(
        tester,
        clock: null,
        moves: '7g7f 3c3d',
        correspondenceClock: (
          sente: const Duration(hours: 20, minutes: 5),
          gote: const Duration(days: 1),
          daysPerTurn: 1,
        ),
      );

      expect(correspondenceClockWithTime(tester, '20:05').active, isTrue);
      expect(correspondenceClockWithTime(tester, 'One day').active, isFalse);

      await tester.pump(const Duration(minutes: 2));

      expect(find.text('20:05', findRichText: true), findsNothing);
      expect(find.text('20:03', findRichText: true), findsOneWidget);
      expect(find.text('One day', findRichText: true), findsOneWidget);
    }, variant: kPlatformVariant);

    testWidgets('fits on one line', (tester) async {
      await createTestGame(
        tester,
        clock: null,
        moves: '7g7f 3c3d 3i4h 8c8d',
        surfaceSize: const Size(360, 720),
        correspondenceClock: (
          sente: const Duration(days: 6, hours: 23),
          gote: const Duration(days: 7),
          daysPerTurn: 7,
        ),
      );

      final height = tester.getSize(find.byType(CorrespondenceClock).last).height;
      expect(find.text('6 days 23 hours', findRichText: true), findsOneWidget);
      expect(height, lessThan(36));
    }, variant: kPlatformVariant);

    testWidgets("active clock is gote's when it is gote's turn", (tester) async {
      // pgn '7g7f 3c3d 3i4h': gote to move → gote active
      await createTestGame(
        tester,
        clock: null,
        moves: '7g7f 3c3d 3i4h',
        correspondenceClock: (
          sente: const Duration(days: 1),
          gote: const Duration(hours: 19, minutes: 59),
          daysPerTurn: 1,
        ),
      );

      expect(correspondenceClockWithTime(tester, '19:59').active, isTrue);
      expect(correspondenceClockWithTime(tester, 'One day').active, isFalse);

      await tester.pump(const Duration(minutes: 5));

      expect(find.text('19:59', findRichText: true), findsNothing);
      expect(find.text('19:54', findRichText: true), findsOneWidget);
      expect(find.text('One day', findRichText: true), findsOneWidget);
    }, variant: kPlatformVariant);

    testWidgets('clock values and active side update after opponent move', (tester) async {
      await createTestGame(
        tester,
        clock: null,
        moves: '7g7f 3c3d 3i4h', // gote to move → gote active
        correspondenceClock: (
          sente: const Duration(days: 1),
          gote: const Duration(hours: 10, minutes: 3),
          daysPerTurn: 1,
        ),
      );

      expect(correspondenceClockWithTime(tester, '10:03').active, isTrue);

      await tester.pump(const Duration(minutes: 3));
      expect(find.text('10:00', findRichText: true), findsOneWidget);

      // server sends gote's move with updated clock values
      sendServerSocketMessages(testGameSocketUri, [
        moveEvent('7g7f 3c3d 3i4h 7a6b', v: 1, sente: 86400, gote: 86400),
      ]);
      await tester.pump(const Duration(milliseconds: 10));

      // both clocks reset to server's authoritative values
      expect(find.text('One day', findRichText: true), findsNWidgets(2));

      await tester.pump(const Duration(seconds: 2));

      // sente is now active
      expect(correspondenceClockWithTime(tester, '23:59').active, isTrue);
      expect(correspondenceClockWithTime(tester, 'One day').active, isFalse);
    }, variant: kPlatformVariant);
  });

  group('Opening analysis', () {
    testWidgets('is not possible for an unfinished real time game', (WidgetTester tester) async {
      await createTestGame(tester, moves: kYaguraMoves, socketVersion: 0);
      expect(find.byType(Shogiboard), findsOneWidget);
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pump(const Duration(milliseconds: 500));
      // The game menu is a Material dialog on Android and a Cupertino popup on iOS: check for an
      // action that is always present instead of the containing widget.
      expect(find.text('Flip board'), findsOneWidget);
      expect(find.text('Analysis board'), findsNothing);
    }, variant: kPlatformVariant);

    testWidgets('for an unfinished correspondence game', (WidgetTester tester) async {
      await createTestGame(
        tester,
        moves: kYaguraMoves,
        clock: null,
        correspondenceClock: (
          daysPerTurn: 3,
          sente: const Duration(days: 3),
          gote: const Duration(days: 2, hours: 22, minutes: 49, seconds: 59),
        ),
      );

      expect(find.byType(Shogiboard), findsOneWidget);
      expect(hasPiece(tester, '6i', .sente, .king), isTrue);
      expect(getBoardLastMove(tester), MoveOrDrop.parse('5i6i'));
      await tester.tap(find.widgetWithIcon(BottomBarButton, Icons.biotech));
      await tester.pumpAndSettle(); // wait for analysis screen to open
      expect(
        find.widgetWithText(PlatformAppBar, 'Analysis board'),
        findsOneWidget,
      ); // analysis screen is now open
      expect(hasPiece(tester, '7g', .sente, .silver), isTrue);
      expect(hasPiece(tester, '6i', .sente, .king), isTrue);
      expect(getBoardLastMove(tester), MoveOrDrop.parse('5i6i'));
      expect(find.bySemanticsLabel(RegExp('Moves played')), findsOneWidget);
      // computer analysis is not available when game is not finished
      expect(find.bySemanticsLabel(RegExp('Computer analysis')), findsNothing);
    }, variant: kPlatformVariant);

    testWidgets('for a finished game', (WidgetTester tester) async {
      await loadFinishedTestGame(tester);
      expect(find.byType(Shogiboard), findsOneWidget);
      expect(hasPiece(tester, '6i', .sente, .king), isTrue);
      expect(getBoardLastMove(tester), MoveOrDrop.parse('5i6i'));
      await tester.pump(const Duration(milliseconds: 500)); // wait for popup
      await tester.tap(find.text('Analysis board'));
      await tester.pumpAndSettle(); // wait for analysis screen to open
      expect(
        find.descendant(of: find.byType(PlatformAppBar), matching: find.text('2+1 • Rated')),
        findsOneWidget,
      );
      expect(find.byType(Shogiboard), findsOneWidget);
      expect(hasPiece(tester, '6i', .sente, .king), isTrue);
      expect(getBoardLastMove(tester), MoveOrDrop.parse('5i6i'));
      expect(find.bySemanticsLabel(RegExp('Moves played')), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('Computer analysis')),
        findsOneWidget,
      ); // computer analysis is available
    }, variant: kPlatformVariant);
  });

  group('Chat', () {
    group('Enabled', () {
      testWidgets('onNewMessage', (WidgetTester tester) async {
        final mockSoundService = MockSoundService();
        when(() => mockSoundService.play(Sound.confirmation, volume: any(named: 'volume')))
            .thenAnswer((_) async {});
        await createTestGame(
          tester,
          moves: '7g7f 3c3d',
          overrides: {
            soundServiceProvider: soundServiceProvider.overrideWith((_) => mockSoundService),
          },
        );
        sendServerSocketMessages(testGameSocketUri, [
          '{"t":"message","d":{"u":"Steven","t":"Hello!"}}',
        ]);
        await tester.pump();
        verify(() => mockSoundService.play(Sound.confirmation, volume: any(named: 'volume')))
            .called(1);
      }, variant: kPlatformVariant);

      testWidgets('chat messages do not disappear when game state changes', (
        WidgetTester tester,
      ) async {
        await createTestGame(tester, moves: '7g7f 3c3d');
        sendServerSocketMessages(testGameSocketUri, [
          '{"t":"message","d":{"u":"Steven","t":"Hello!"}}',
        ]);
        await tester.pump();

        // Play a move to update the GameController's state.
        // There used to be a bug where this would make chat messages disappear.
        await playMove(tester, '3i', '4h');

        await tester.tap(find.byType(ChatBottomBarButton));
        await tester.pumpAndSettle(); // wait for chat to open

        expect(find.text('Hello!'), findsOneWidget);
      }, variant: kPlatformVariant);
    });

    group('Disabled', () {
      testWidgets('onNewMessage', (WidgetTester tester) async {
        final mockSoundService = MockSoundService();
        when(() => mockSoundService.play(Sound.confirmation)).thenAnswer((_) async {});
        await createTestGame(
          tester,
          moves: '7g7f 3c3d',
          defaultPreferences: {PrefCategory.game.storageKey: '{"enableChat": false}'},
          overrides: {
            soundServiceProvider: soundServiceProvider.overrideWith((_) => mockSoundService),
          },
        );
        sendServerSocketMessages(testGameSocketUri, [
          '{"t":"message","d":{"u":"Steven","t":"Hello!"}}',
        ]);
        await tester.pump();
        verifyNever(() => mockSoundService.play(Sound.confirmation));
      }, variant: kPlatformVariant);
    });
  });

  group('Widget rebuilds', () {
    // These tests guard the GameScreen performance optimization: a move must
    // update the board through the ShogiboardController WITHOUT rebuilding the
    // expensive ancestors (GameScreen/GameBody, the GameLayout shell, the board).
    // Only the leaf widgets that depend on the move (e.g. the player tables) may
    // rebuild. The rebuild probe is widget-instance identity: if an ancestor does
    // not rebuild, the child widget instance found in the tree is unchanged.

    testWidgets('a local move does not rebuild GameBody, GameLayout or the board', (tester) async {
      await createTestGame(tester, moves: '7g7f 3c3d'); // sente (us) to move
      // Flush the one-time load rebuilds (e.g. the real-time-playable future resolving).
      await tester.pump(const Duration(milliseconds: 50));

      final gameBodyBefore = tester.widget<GameBody>(find.byType(GameBody));
      final gameLayoutBefore = tester.widget<GameLayout>(find.byType(GameLayout));
      final boardBefore = tester.widget<Shogiboard>(find.byType(Shogiboard));
      final playerBefore = tester.widgetList<GamePlayer>(find.byType(GamePlayer)).first;
      final bottomBarBefore = tester.widget<BottomBar>(find.byType(BottomBar));

      await playMove(tester, '3i', '4h');
      await tester.pump();

      // The move reached the board (controller-driven repaint)…
      expect(hasPiece(tester, '4h', .sente, .silver), isTrue);

      // …but the expensive ancestors were not rebuilt.
      expect(
        identical(tester.widget<GameBody>(find.byType(GameBody)), gameBodyBefore),
        isTrue,
        reason: 'GameScreen must not rebuild GameBody on a move',
      );
      expect(
        identical(tester.widget<GameLayout>(find.byType(GameLayout)), gameLayoutBefore),
        isTrue,
        reason: 'the GameLayout shell must not rebuild on a move',
      );
      expect(
        identical(tester.widget<Shogiboard>(find.byType(Shogiboard)), boardBefore),
        isTrue,
        reason: 'the board must not rebuild on a move (the controller drives the repaint)',
      );

      // The player table (material diff) is a contained, necessary rebuild.
      expect(
        identical(tester.widgetList<GamePlayer>(find.byType(GamePlayer)).first, playerBefore),
        isFalse,
        reason: 'the player table should rebuild on a move',
      );

      // The bottom bar (minus the isolated prev/next nav buttons) watches only
      // discrete flags that don't change on a plain move, so it must not rebuild.
      expect(
        identical(tester.widget<BottomBar>(find.byType(BottomBar)), bottomBarBefore),
        isTrue,
        reason: 'the bottom bar must not rebuild on a move',
      );
    }, variant: kPlatformVariant);

    testWidgets('an opponent move does not rebuild GameBody, GameLayout or the board', (
      tester,
    ) async {
      await createTestGame(tester, moves: '7g7f 3c3d 3i4h'); // gote (opponent) to move
      await tester.pump(const Duration(milliseconds: 50));

      final gameBodyBefore = tester.widget<GameBody>(find.byType(GameBody));
      final gameLayoutBefore = tester.widget<GameLayout>(find.byType(GameLayout));
      final boardBefore = tester.widget<Shogiboard>(find.byType(Shogiboard));
      final bottomBarBefore = tester.widget<BottomBar>(find.byType(BottomBar));

      // Opponent (gote) plays Nf6, received from the server.
      sendServerSocketMessages(testGameSocketUri, [
        moveEvent('7g7f 3c3d 3i4h 7a6b', v: 1, sente: 180, gote: 180),
      ]);
      await tester.pump(const Duration(milliseconds: 10));

      expect(hasPiece(tester, '6b', .gote, .silver), isTrue);

      expect(
        identical(tester.widget<GameBody>(find.byType(GameBody)), gameBodyBefore),
        isTrue,
        reason: 'GameScreen must not rebuild GameBody on an opponent move',
      );
      expect(
        identical(tester.widget<GameLayout>(find.byType(GameLayout)), gameLayoutBefore),
        isTrue,
        reason: 'the GameLayout shell must not rebuild on an opponent move',
      );
      expect(
        identical(tester.widget<Shogiboard>(find.byType(Shogiboard)), boardBefore),
        isTrue,
        reason: 'the board must not rebuild on an opponent move',
      );
      expect(
        identical(tester.widget<BottomBar>(find.byType(BottomBar)), bottomBarBefore),
        isTrue,
        reason: 'the bottom bar must not rebuild on an opponent move',
      );
    }, variant: kPlatformVariant);

    testWidgets(
      'a chat message does not rebuild GameBody, GameLayout, the board or the bottom bar',
      (tester) async {
        await createTestGame(tester, moves: '7g7f 3c3d');
        await tester.pump(const Duration(milliseconds: 50));

        final gameBodyBefore = tester.widget<GameBody>(find.byType(GameBody));
        final gameLayoutBefore = tester.widget<GameLayout>(find.byType(GameLayout));
        final boardBefore = tester.widget<Shogiboard>(find.byType(Shogiboard));
        final bottomBarBefore = tester.widget<BottomBar>(find.byType(BottomBar));

        // A spectator/opponent chat message arrives from the server.
        sendServerSocketMessages(testGameSocketUri, [
          '{"t":"message","d":{"u":"Steven","t":"Hello!"}}',
        ]);
        await tester.pump();

        // The chat state lives in the GameController, but receiving a message must
        // not rebuild the expensive game widgets — only the isolated chat button
        // (which renders the unread badge) is allowed to rebuild.
        expect(
          identical(tester.widget<GameBody>(find.byType(GameBody)), gameBodyBefore),
          isTrue,
          reason: 'GameScreen must not rebuild GameBody on a chat message',
        );
        expect(
          identical(tester.widget<GameLayout>(find.byType(GameLayout)), gameLayoutBefore),
          isTrue,
          reason: 'the GameLayout shell must not rebuild on a chat message',
        );
        expect(
          identical(tester.widget<Shogiboard>(find.byType(Shogiboard)), boardBefore),
          isTrue,
          reason: 'the board must not rebuild on a chat message',
        );
        expect(
          identical(tester.widget<BottomBar>(find.byType(BottomBar)), bottomBarBefore),
          isTrue,
          reason: 'the bottom bar must not rebuild on a chat message',
        );

        // Sanity check that the message was actually delivered (so the test is not
        // vacuously passing because the message never arrived): opening the chat
        // shows it. The chat state lives in the GameController and was updated
        // without rebuilding any of the game widgets asserted above.
        await tester.tap(find.byType(ChatBottomBarButton));
        await tester.pumpAndSettle();
        expect(find.text('Hello!'), findsOneWidget);
      },
      variant: kPlatformVariant,
    );
  });

  group('Wakelock', () {
    for (final gameStatus in GameStatus.values) {
      final gameIsFinished = gameStatus != GameStatus.started && gameStatus != GameStatus.created;
      testWidgets(
        '${gameIsFinished ? 'disables' : 'does not disable'} when game status is ${gameStatus.name}',
        (tester) async {
          final List<ToggleMessage> messages = <ToggleMessage>[];
          const pigeonCodec = _PigeonCodec();

          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMessageHandler(
            'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
            (ByteData? data) async {
              final decodedMessages = (pigeonCodec.decodeMessage(data) as List)
                  .cast<ToggleMessage>();
              messages.add(decodedMessages.single);
              return data;
            },
          );

          addTearDown(() {
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMessageHandler(
              'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
              null,
            );
          });

          await createTestGame(
            tester,
            moves: '7g7f 3c3d',
            defaultPreferences: {PrefCategory.game.storageKey: '{"enableChat": false}'},
          );

          sendServerSocketMessages(testGameSocketUri, [
            '{"t":"endData","d":{"status":{"id":${gameStatus.value},"name":"${gameStatus.name}"},"winner":"sente","clock":{"sc":17800,"gc":0,"sp":0,"gp":0}}}',
          ]);

          await tester.pump();

          await tester.pump(const Duration(seconds: 500));
          expect(messages.last.enable, gameIsFinished ? isFalse : isTrue);
        },
        variant: kPlatformVariant,
      );
    }
  });

  group('Claim win', () {
    testWidgets('shows the countdown when the opponent leaves and claims victory', (
      WidgetTester tester,
    ) async {
      final socketFactory = ListenableFakeWebSocketChannelFactory(
        createDefaultFakeWebSocketChannel,
      );
      await createTestGame(
        tester,
        socketFactory: socketFactory,
        // fullmoves >= 2 so the game is resignable (not abortable), and it is the
        // opponent's turn so the claim-win countdown is allowed to show.
        moves: '7g7f 3c3d 3i4h',
        clock: roundTestClock(
          const ClockConfig(180, increment: 2),
          running: true,
          emerg: const Duration(seconds: 30),
          sente: const Duration(minutes: 2, seconds: 58),
          gote: const Duration(minutes: 2, seconds: 54),
        ),
      );

      // No countdown until the opponent leaves.
      expect(find.byType(CountdownClockBuilder), findsNothing);

      // The player clock is displayed before the opponent leaves.
      expect(find.byKey(const ValueKey('sente-clock')), findsOneWidget);

      // 'goneIn' announces the opponent left and starts the claim-win countdown,
      // shown inline in the player table (not as a dialog). The countdown takes
      // over the table, so the player's clock is hidden.
      sendServerSocketMessages(testGameSocketUri, ['{"t": "goneIn", "v": 1, "d": 30}']);
      await tester.pump();
      await tester.pump();
      expect(find.textContaining('claim victory in 30 seconds'), findsOneWidget);
      expect(find.byKey(const ValueKey('sente-clock')), findsNothing);

      // Victory is not claimable until the 'gone' threshold is reached, so the
      // claim choices are not shown yet.
      expect(find.text('Claim victory'), findsNothing);
      expect(find.text('Call draw'), findsNothing);

      // 'gone' confirms the opponent has been gone long enough to claim.
      sendServerSocketMessages(testGameSocketUri, ['{"t": "gone", "v": 2, "d": true}']);
      await tester.pump();
      await tester.pump();

      // The two claim choices now appear inline in the player table.
      expect(find.text('Claim victory'), findsOneWidget);
      expect(find.text('Call draw'), findsOneWidget);

      // Claiming victory sends the force-resign message.
      expectLater(socketFactory.outgoingMessages(testGameSocketUri), emits('{"t":"resign-force"}'));
      await tester.tap(find.text('Claim victory'));
      await tester.pump();
    }, variant: kPlatformVariant);
  });

  group('Zen mode', () {
    GameState readState(WidgetTester tester) =>
        ProviderScope.containerOf(tester.element(find.byType(GameScreen)))
            .read(gameControllerProvider(testGameFullId))
            .requireValue;

    testWidgets('Zen.no does not activate zen', (tester) async {
      await createTestGame(tester, defaultPreferences: _preferencesWithZen(.no));

      expect(readState(tester).isZenModeActive, isFalse);
      expect(find.text('Peter'), findsOneWidget);
    }, variant: kPlatformVariant);

    testWidgets('Zen.yes activates zen', (tester) async {
      await createTestGame(tester, defaultPreferences: _preferencesWithZen(.yes));

      expect(readState(tester).isZenModeActive, isTrue);
      expect(find.text('Peter'), findsNothing);
    }, variant: kPlatformVariant);

    testWidgets('Zen.yes keeps zen active when game finishes', (tester) async {
      await createTestGame(tester, defaultPreferences: _preferencesWithZen(.yes));
      expect(readState(tester).isZenModeActive, isTrue);

      sendServerSocketMessages(testGameSocketUri, [
        '{"t":"endData","d":{"status":{"id":30,"name":"mate"},"winner":"sente","clock":{"sc":17800,"gc":0,"sp":0,"gp":0}}}',
      ]);
      await tester.pump(const Duration(milliseconds: 500));

      expect(readState(tester).isZenModeActive, isTrue);
    }, variant: kPlatformVariant);

    testWidgets('toggleZenMode switches zen off and on', (tester) async {
      await createTestGame(tester, defaultPreferences: _preferencesWithZen(.yes));
      final controller = ProviderScope.containerOf(tester.element(find.byType(GameScreen)))
          .read(gameControllerProvider(testGameFullId).notifier);

      expect(readState(tester).isZenModeActive, isTrue);

      controller.toggleZenMode();
      await tester.pump(const Duration(milliseconds: 300));

      expect(readState(tester).isZenModeActive, isFalse);

      controller.toggleZenMode();
      await tester.pump(const Duration(milliseconds: 300));

      expect(readState(tester).isZenModeActive, isTrue);
    }, variant: kPlatformVariant);
  });
}

/// Finds the clock on the specified [side].
Finder findClock(Side side, {bool skipOffstage = true}) {
  return find.byKey(ValueKey('${side.name}-clock'), skipOffstage: skipOffstage);
}

/// Finds the clock with the given [text] on the specified [side].
Finder findClockWithTime(Side side, String text, {bool skipOffstage = true}) {
  return find.ancestor(
    of: find.text(text, findRichText: true, skipOffstage: skipOffstage),
    matching: find.byKey(ValueKey('${side.name}-clock'), skipOffstage: skipOffstage),
  );
}

/// Whether there is a [role] of [side] on [square].
bool hasPiece(WidgetTester tester, String square, Side side, Role role) =>
    boardHasPiece(tester, Square.parse(square)!, Piece(side: side, role: role));

/// The event the server sends after the last of the [moves] of a game, with the time left to each
/// player in seconds, and [lag] in centiseconds.
String moveEvent(
  String moves, {
  required int v,
  String? initialSfen,
  num? sente,
  num? gote,
  int sentePeriods = 0,
  int gotePeriods = 0,
  int? lag,
}) {
  final last = makeStepsFrom(initialSfen ?? kInitialSfen, moves).last;
  return jsonEncode({
    't': 'usi',
    'v': v,
    'd': {
      'usi': last.playedMove!.move.usi,
      'sfen': last.position.sfen.split(' ').take(3).join(' '),
      'ply': last.position.ply,
      if (sente != null)
        'clock': {
          'sente': sente,
          'gote': gote,
          'sPer': sentePeriods,
          'gPer': gotePeriods,
          'lag': ?lag,
        },
      'check': last.position.isCheck(),
    },
  });
}

/// The moves sent to the server for the test game from now on, in USI.
List<String> listenToMoves(ListenableFakeWebSocketChannelFactory socketFactory) {
  final sent = <String>[];
  final subscription = socketFactory.outgoingMessages(testGameSocketUri).listen((raw) {
    final message = jsonDecode(raw as String) as Map<String, dynamic>;
    if (message case {'t': 'usi', 'd': {'u': final String usi}}) sent.add(usi);
  });
  addTearDown(subscription.cancel);
  return sent;
}

/// Lets the app fetch the game again.
Future<void> pumpReload(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 1));
  }
}

/// Makes the server give [round] for the test game from now on, and tells the app to fetch it.
Future<void> reloadTestGame(WidgetTester tester, String round) async {
  testRound = round;
  sendServerSocketMessages(testGameSocketUri, ['{"t":"resync"}']);
  await pumpReload(tester);
}

/// Simulates playing the last of the [moves] of the game, and getting the ack from the server after
/// [elapsedTime].
Future<void> playMoveWithServerAck(
  WidgetTester tester,
  String moves, {
  required ({Duration sente, Duration gote, Duration? lag}) clockAck,
  required int socketVersion,
  Duration elapsedTime = const Duration(milliseconds: 10),
}) async {
  final usi = moves.split(' ').last;
  await playMove(tester, usi.substring(0, 2), usi.substring(2));
  await tester.pump(elapsedTime - const Duration(milliseconds: 1));
  sendServerSocketMessages(testGameSocketUri, [
    moveEvent(
      moves,
      v: socketVersion,
      sente: clockAck.sente.inMilliseconds / 1000,
      gote: clockAck.gote.inMilliseconds / 1000,
      lag: clockAck.lag != null ? (clockAck.lag!.inMilliseconds / 10).round() : null,
    ),
  ]);
  await tester.pump();
}

Map<String, Object> _preferencesWithZen(Zen zenMode) => {
  PrefCategory.account.storageKey: jsonEncode(
    defaultAccountPreferences.copyWith(zenMode: zenMode).toJson(),
  ),
};

const _confirmMovePrefs = ServerGamePrefs(
  enablePremove: true,
  confirmResign: true,
  submitMove: true,
  zenMode: Zen.no,
);

const RoundTestClock _defaultClock = (
  running: false,
  config: ClockConfig(180, increment: 2),
  emerg: Duration(seconds: 30),
  sente: Duration(minutes: 3),
  gote: Duration(minutes: 3),
  sentePeriods: 0,
  gotePeriods: 0,
);

/// Convenient function to start a new test game
Future<void> createTestGame(
  WidgetTester tester, {
  String? initialSfen,
  String? moves,
  int socketVersion = 0,
  RoundTestClock? clock = _defaultClock,
  RoundTestCorrespondenceClock? correspondenceClock,
  Map<String, Object>? defaultPreferences,
  Map<ProviderOrFamily, Override>? overrides,
  TournamentMeta? tournament,
  ServerGamePrefs? serverPrefs,

  /// Entries to add to the data of the opponent.
  Map<String, dynamic> gote = const {},

  /// An optional listenable fake web socket channel factory to use in place of the default one if
  /// we need to listen to the sent messages.
  ListenableFakeWebSocketChannelFactory? socketFactory,

  /// An optional text scaler, to simulate the user's text size setting.
  TextScaler? textScaler,

  Size surfaceSize = kTestSurfaceSize,
}) async {
  testRound = makeRoundJson(
    testGameFullId.gameId,
    moves ?? '',
    initialSfen: initialSfen,
    senteUserName: 'Peter',
    goteUserName: 'Steven',
    youAre: Side.sente,
    socketVersion: socketVersion,
    clock: clock,
    correspondenceClock: correspondenceClock,
    tournament: tournament,
    serverPrefs: serverPrefs,
    gote: gote,
  );
  const gameScreen = GameScreen(source: ExistingGameSource(testGameFullId));
  final app = await makeTestProviderScopeApp(
    tester,
    home: textScaler != null
        ? Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: textScaler),
              child: gameScreen,
            ),
          )
        : gameScreen,
    surfaceSize: surfaceSize,
    defaultPreferences: defaultPreferences,
    overrides: {
      lichessClientProvider: lichessClientProvider.overrideWith(
        (ref) => LichessClient(client, ref),
      ),
      if (socketFactory != null)
        webSocketChannelFactoryProvider: webSocketChannelFactoryProvider.overrideWith((ref) {
          ref.onDispose(socketFactory.dispose);
          return socketFactory;
        }),
      ...?overrides,
    },
  );
  await tester.pumpWidget(app);
  await tester.pump(const Duration(milliseconds: 10));
  await tester.pump(kFakeWebSocketConnectionLag);
  await tester.pump();
}

Future<void> loadFinishedTestGame(WidgetTester tester) async {
  final app = await makeTestProviderScopeApp(
    tester,
    home: const GameScreen(source: ExistingGameSource(_finishedGameFullId)),
    overrides: {
      lichessClientProvider: lichessClientProvider.overrideWith(
        (ref) => LichessClient(client, ref),
      ),
    },
  );
  await tester.pumpWidget(app);
  await tester.pump(const Duration(milliseconds: 10));
  // wait for socket
  await tester.pump(kFakeWebSocketConnectionLag);
  await tester.pump();
}

const _finishedGameFullId = GameFullId('CCW6EErutest');

const _rematchFullId = GameFullId('abcdEFGHHSeW');

final _rematchRound = makeRoundJson(
  _rematchFullId.gameId,
  '7g7f',
  senteUserName: 'Steven',
  goteUserName: 'Peter',
  youAre: Side.gote,
);

final _finishedRound = makeRoundJson(
  _finishedGameFullId.gameId,
  kYaguraMoves,
  senteUserName: 'veloce',
  goteUserName: 'chabrot',
  youAre: Side.sente,
  rated: true,
  status: .resign,
  winner: Side.sente,
  clock: roundTestClock(
    const ClockConfig(120, increment: 1),
    emerg: const Duration(seconds: 15),
    sente: const Duration(milliseconds: 31200),
    gote: const Duration(milliseconds: 27420),
  ),
);

final _finishedGameExport = jsonEncode({
  'id': _finishedGameFullId.gameId.value,
  'rated': true,
  'source': 'lobby',
  'variant': 'standard',
  'perf': 'realTime',
  'createdAt': 1706185945680,
  'lastMoveAt': 1706186170504,
  'status': 'resign',
  'players': {
    'sente': {
      'user': {'name': 'veloce', 'id': 'veloce'},
      'rating': 1789,
      'ratingDiff': 9,
    },
    'gote': {
      'user': {'name': 'chabrot', 'id': 'chabrot'},
      'rating': 1810,
      'ratingDiff': -9,
    },
  },
  'winner': 'sente',
  'moves': kYaguraMoves,
  'clocks': [for (var ply = 0; ply < kYaguraMoves.split(' ').length; ply++) 12000 - ply * 100],
  'clock': {'initial': 120, 'increment': 1, 'byoyomi': 0, 'periods': 0, 'totalTime': 160},
});

/// Necessary to mock wakelock_plus method calls
/// See: https://github.com/fluttercommunity/wakelock_plus/blob/0c74e5bbc6aefac57b6c96bb7ef987705ed559ec/wakelock_plus_platform_interface/lib/messages.g.dart#L127-L156
class const _PigeonCodec() extends StandardMessageCodec {
  @override
  void writeValue(WriteBuffer buffer, Object? value) {
    if (value is int) {
      buffer.putUint8(4);
      buffer.putInt64(value);
    } else if (value is ToggleMessage) {
      buffer.putUint8(129);
      writeValue(buffer, value.encode());
    } else if (value is IsEnabledMessage) {
      buffer.putUint8(130);
      writeValue(buffer, value.encode());
    } else {
      super.writeValue(buffer, value);
    }
  }

  @override
  Object? readValueOfType(int type, ReadBuffer buffer) {
    switch (type) {
      case 129:
        return ToggleMessage.decode(readValue(buffer)!);
      case 130:
        return IsEnabledMessage.decode(readValue(buffer)!);
      default:
        return super.readValueOfType(type, buffer);
    }
  }
}
