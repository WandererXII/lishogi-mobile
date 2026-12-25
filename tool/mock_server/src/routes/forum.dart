import '../captcha.dart';
import '../forum.dart';
import '../http.dart';
import '../users.dart';
import '../world.dart';

/// The forum. A post with the word `fail` is refused, to see what the app does.
void addForumRoutes(Router router, World world) {
  final forum = world.forum;
  final captchas = Captchas();

  void checkCaptcha(MockRequest request, {String prefix = ''}) {
    if (!captchas.isValid(request.form['${prefix}gameId'], request.form['${prefix}move'])) {
      throw const Reply.error(400, 'Please solve the shogi captcha.');
    }
  }

  int pageOf(MockRequest request) => request.queryInt('page') ?? 1;

  ForumCateg categOf(MockRequest request) =>
      forum.categ(request.param('categ')) ?? (throw Reply.notFound);

  ForumTopic topicOf(MockRequest request) =>
      forum.topic(request.param('categ'), request.param('topic')) ?? (throw Reply.notFound);

  (ForumCateg, ForumTopic, ForumPost) postOf(MockRequest request) =>
      forum.find(request.param('id')) ?? (throw Reply.notFound);

  String checked(MockRequest request, String field, {int maxLength = 10000}) {
    final text = (request.form[field] ?? '').trim();
    if (text.length < 3 || text.length > maxLength) {
      throw Reply.error(400, 'A post must have between 3 and $maxLength characters.');
    }
    if (text.split(RegExp(r'\s')).contains('fail')) {
      throw const Reply.error(429, 'You have posted too much, try again in a few minutes.');
    }
    return text;
  }

  // Everybody but the anonymous writes everywhere: the user is in the team.
  bool canWrite(User? user) => user != null;

  router
    ..get('/captcha', (request) => Reply.json(captchas.next().json))
    ..get('/captcha/:id', (request) {
      final isValid = captchas.isValid(request.param('id'), request.query['solution']);
      return Reply.text(isValid ? '1' : '0');
    })
    ..get('/forum', (request) => Reply.json(forum.indexJson(request.user)))
    ..get('/forum/search', (request) {
      return Reply.json({
        'posts': Forum.pager(forum.search(request.query['text'] ?? ''), pageOf(request), (found) {
          final (categ, topic, post) = found;
          return {
            'post': Forum.postJson(topic, post, request.user),
            'categ': {'slug': categ.slug, 'name': categ.name},
            'topic': {'slug': topic.slug, 'name': topic.name},
            'page': Forum.pageOf(topic, post),
          };
        }),
      });
    })
    ..get('/forum/redirect/post/:id', (request) {
      final (categ, topic, post) = postOf(request);
      return Reply.json({
        'categ': categ.slug,
        'topic': topic.slug,
        'page': Forum.pageOf(topic, post),
        'number': post.number,
      });
    })
    ..get('/forum/:categ', (request) {
      final categ = categOf(request);
      final page = pageOf(request);
      final topics = categ.byLastPost;
      return Reply.json({
        'categ': Forum.categJson(categ),
        'canWrite': canWrite(request.user) && categ.slug != 'articles',
        'sticky': [
          if (page == 1)
            for (final topic in topics)
              if (topic.isSticky) Forum.topicJson(topic),
        ],
        'topics': Forum.pager(
          topics.where((topic) => !topic.isSticky).toList(),
          page,
          Forum.topicJson,
        ),
      });
    })
    ..get('/forum/:categ/:topic', (request) {
      final topic = topicOf(request);
      return Reply.json({
        'categ': Forum.categJson(categOf(request)),
        'topic': {
          ...Forum.topicJson(topic),
          if (topic.isArchived) 'archived': true,
          'opId': topic.op.id,
        },
        'posts': Forum.pager(
          topic.posts,
          pageOf(request),
          (post) => Forum.postJson(topic, post, request.user),
        ),
        'canWrite': canWrite(request.user),
        'canReact': canWrite(request.user),
      });
    })
    ..post('/forum/post/:id', (request) {
      final (_, topic, post) = postOf(request);
      if (request.me != post.user) {
        return const Reply.error(400, 'You are not authorized to edit this post');
      }
      if (topic.isClosed) return const Reply.error(400, 'This topic is now closed.');
      if (!post.canBeEditedBy(request.me)) {
        return const Reply.error(400, 'Post can no longer be edited');
      }
      post
        ..text = checked(request, 'changes')
        ..updatedAt = DateTime.now();
      return Reply.json({'post': Forum.postJson(topic, post, request.user)});
    })
    ..post('/forum/post/:id/react/:reaction/:v', (request) {
      final (_, _, post) = postOf(request);
      final reaction = request.param('reaction');
      if (!ForumPost.reactionKeys.contains(reaction) || post.isErased) return Reply.notFound;
      final users = post.reactions.putIfAbsent(reaction, () => {});
      if (request.param('v') == 'true') {
        users.add(request.me.id);
      } else {
        users.remove(request.me.id);
      }
      return Reply.json({'reactions': post.reactionsJson});
    })
    ..post('/forum/:categ/new', (request) {
      final categ = categOf(request);
      final me = request.me;
      if (categ.slug == 'articles') {
        return const Reply.error(403, 'You cannot post to this category');
      }
      checkCaptcha(request, prefix: 'post.');
      final name = checked(request, 'name', maxLength: 100);
      final topic = forum.createTopic(categ, me, name, checked(request, 'post.text'));
      return Reply.json({'categ': categ.slug, 'topic': topic.slug});
    })
    ..post('/forum/:categ/:topic/new', (request) {
      final topic = topicOf(request);
      final me = request.me;
      if (topic.isClosed) return const Reply.error(400, 'This topic is now closed.');
      if (topic.isArchived) {
        return const Reply.error(
          400,
          'This topic has been archived and can no longer be replied to.',
        );
      }
      checkCaptcha(request);
      final post = forum.addPost(topic, me, checked(request, 'text'));
      return Reply.json({
        'post': Forum.postJson(topic, post, me),
        'page': Forum.pageOf(topic, post),
      });
    });
}
