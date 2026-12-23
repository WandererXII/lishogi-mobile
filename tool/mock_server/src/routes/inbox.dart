import '../http.dart';
import '../users.dart';
import '../world.dart';

/// The private messages. They are sent by socket.
void addInboxRoutes(Router router, World world) {
  User contactOf(MockRequest request) =>
      world.users[request.param('user').toLowerCase()] ?? (throw Reply.notFound);

  router
    ..get('/inbox', (request) => Reply.json(world.inbox.json(request.me)))
    ..get('/inbox/unread-count', (request) => Reply.json(world.inbox.unreadCount(request.me)))
    ..get('/inbox/search', (request) {
      return Reply.json(world.inbox.search(request.me, request.query['q'] ?? ''));
    })
    ..get('/inbox/:user', (request) {
      final before = request.queryInt('before');
      return Reply.json(
        world.inbox.convoJson(
          request.me,
          contactOf(request),
          before: before == null ? null : DateTime.fromMillisecondsSinceEpoch(before),
        ),
      );
    })
    ..delete('/inbox/:user', (request) {
      world.inbox.delete(request.me, contactOf(request));
      return Reply.json(world.inbox.json(request.me));
    });
}
