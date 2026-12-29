import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/account/account_preferences.dart';
import 'package:lichess_mobile/src/model/account/account_repository.dart';

import '../../test_container.dart';
import '../../test_helpers.dart';

void main() {
  group('AccountRepository', () {
    test('getPreferences', () async {
      const response = '''
{
  "prefs": {
    "background": 300,
    "bgImg": "",
    "customBackground": null,
    "theme": "wood",
    "customTheme": null,
    "pieceSet": "Ryoko_1Kanji",
    "chuPieceSet": "Chu_Ryoko_1Kanji",
    "kyoPieceSet": "Kyo_Ryoko_1Kanji",
    "dobutsuPieceSet": "Dobutsu",
    "soundSet": "shogi",
    "clockSoundSet": "system",
    "notation": 3,
    "takeback": 3,
    "moretime": 3,
    "clockAudible": 0,
    "clockTenths": 1,
    "clockSound": true,
    "premove": true,
    "boardLayout": 0,
    "animation": 2,
    "clearHands": false,
    "handsBackground": false,
    "follow": true,
    "highlightLastDests": true,
    "highlightCheck": true,
    "squareOverlay": false,
    "destination": true,
    "dropDestination": true,
    "coords": 2,
    "replay": 2,
    "colorName": 0,
    "challenge": 4,
    "tourChallenge": 4,
    "message": 3,
    "studyInvite": 3,
    "submitMove": 4,
    "confirmResign": 1,
    "insightsShare": false,
    "thickGrid": 0,
    "keyboardMove": 0,
    "zen": 0,
    "resizeHandle": 1,
    "noFlags": 0,
    "noRanks": 1,
    "moveEvent": 2
  }
}
''';

      final mockClient = MockClient((request) {
        if (request.url.path == '/api/account/preferences') {
          return mockResponse(response, 200);
        }
        return mockResponse('', 404);
      });

      final container = await lichessClientContainer(mockClient);
      final repo = container.read(accountRepositoryProvider);
      final result = await repo.getPreferences();

      expect(result, isA<AccountPrefState>());

      expect(result.notation, MoveNotation.westernEngine);
      expect(result.submitMove, SubmitMove.correspondence);
      expect(result.confirmResign.value, isTrue);
      expect(result.noRanks.value, isTrue);
      expect(result.noFlags.value, isFalse);
    });

    test('closeAccount posts username, passwd, token and forever', () async {
      Map<String, String>? posted;
      String? path;

      final mockClient = MockClient((request) {
        if (request.url.path == '/account/closeConfirm') {
          path = request.url.path;
          posted = Map<String, String>.from(request.bodyFields);
          return mockResponse('', 204);
        }
        return mockResponse('', 404);
      });

      final container = await lichessClientContainer(mockClient);
      final repo = container.read(accountRepositoryProvider);
      await repo.closeAccount(username: 'alice', password: 'secret', token: '', forever: true);

      expect(path, '/account/closeConfirm');
      expect(posted, {'username': 'alice', 'passwd': 'secret', 'token': '', 'forever': 'true'});
    });

    test('deleteAccount posts username, passwd and the acknowledgement', () async {
      Map<String, String>? posted;

      final mockClient = MockClient((request) {
        if (request.url.path == '/account/delete' && request.method == 'POST') {
          posted = Map<String, String>.from(request.bodyFields);
          return mockResponse('', 204);
        }
        return mockResponse('', 404);
      });

      final container = await lichessClientContainer(mockClient);
      final repo = container.read(accountRepositoryProvider);
      await repo.deleteAccount(username: 'alice', password: 'secret');

      expect(posted, {'username': 'alice', 'passwd': 'secret', 'understand': 'true'});
    });
  });
}
