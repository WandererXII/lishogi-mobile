import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/relation/relation_repository.dart';
import 'package:lichess_mobile/src/model/user/user.dart';

import '../../test_container.dart';
import '../../test_helpers.dart';

void main() {
  group('RelationRepository.getFollowing', () {
    test('json read, minimal example', () async {
      const testRelationResponseMinimal = '''
{"id":"georges","username":"Georges","createdAt":1290415680000,"seenAt":1290415680000,"perfs":{}}
{"id":"georges","username":"Georges","createdAt":1290415680000,"seenAt":1290415680000,"perfs":{}}
''';
      final mockClient = MockClient((request) {
        if (request.url.path == '/api/user/georges/following') {
          return mockResponse(testRelationResponseMinimal, 200);
        }
        return mockResponse('', 404);
      });

      final container = await lichessClientContainer(mockClient);
      final repo = container.read(relationRepositoryProvider);
      final result = await repo.getAllFollowing(const UserId('georges'));

      expect(result, isA<IList<User>>());
    });

    test('json read, full example', () async {
      const testRelationResponse = '''
{"id":"georges","username":"Georges","createdAt":1290415680000,"seenAt":1290415680000,"title":"GM","patron":true,"perfs":{"minishogi":{"games":2945,"rating":1609,"rd":60,"prog":-22,"prov":true},"chushogi":{"games":2945,"rating":1609,"rd":60,"prog":-22,"prov":true},"annanshogi":{"games":2945,"rating":1609,"rd":60,"prog":-22,"prov":true},"realTime":{"games":2945,"rating":1609,"rd":60,"prog":-22,"prov":true},"kyotoshogi":{"games":2945,"rating":1609,"rd":60,"prog":-22,"prov":true},"checkshogi":{"games":2945,"rating":1609,"rd":60,"prog":-22,"prov":true},"dobutsu":{"games":2945,"rating":1609,"rd":60,"prog":-22,"prov":true},"correspondence":{"games":2945,"rating":1609,"rd":60,"prog":-22,"prov":true},"puzzle":{"games":2945,"rating":1609,"rd":60,"prog":-22,"prov":true},"storm":{"runs":44,"score":61},"racer":{"runs":44,"score":61},"streak":{"runs":44,"score":61}},"profile":{"country":"France","location":"Lille","bio":"test bio","firstName":"John","lastName":"Doe","fideRating":1800,"links":"http://test.com"}}
''';
      final mockClient = MockClient((request) {
        if (request.url.path == '/api/user/georges/following') {
          return mockResponse(testRelationResponse, 200);
        }
        return mockResponse('', 404);
      });

      final container = await lichessClientContainer(mockClient);
      final repo = container.read(relationRepositoryProvider);
      final result = await repo.getAllFollowing(const UserId('georges'));

      expect(result, isA<IList<User>>());
    });
  });
}
