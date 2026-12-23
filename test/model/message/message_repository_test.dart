import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/message/message_repository.dart';

import '../../test_container.dart';
import '../../test_helpers.dart';

void main() {
  group('MessageRepository', () {
    test('loadContacts parses /inbox JSON correctly', () async {
      const inboxJson = '''
      {
        "me":{"name":"veloce","patron":true,"id":"veloce"},
        "contacts":[
          {"user":{"name":"chabrot","patron":true},"lastMsg":{"text":"https://github.com/veloce/lichobile/issues/1659","user":"veloce","date":1621533013388,"read":true}},
          {"user":{"name":"thibault","patron":true},"lastMsg":{"text":"https://lishogi.org/study/CTKRc8Lj","user":"thibault","date":1462036409297,"read":true}}
        ]
      }
      ''';

      final mockClient = MockClient((request) {
        if (request.url.path == '/inbox') {
          return mockResponse(inboxJson, 200);
        }
        return mockResponse('Not found', 404);
      });

      final container = await lichessClientContainer(mockClient);

      final repo = container.read(messageRepositoryProvider);

      final data = await repo.loadContacts();
      final contacts = data.contacts;

      expect(contacts.length, 2);
      expect(contacts.first.user.name, 'chabrot');
      expect(contacts.first.lastMessage.text, 'https://github.com/veloce/lichobile/issues/1659');
      expect(contacts[1].user.name, 'thibault');
      expect(contacts[1].lastMessage.userId.value, 'thibault');
    });
  });
}
