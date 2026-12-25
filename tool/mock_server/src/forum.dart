import 'http.dart';
import 'users.dart';
import 'world.dart';

/// A post, as `Post.scala`.
class ForumPost({
  required final String id,
  required final int number,

  /// Null when it was erased, or when the author was never a user.
  required final User? user,
  final String? author,
  required var String text,
  required final DateTime createdAt,
  var DateTime? updatedAt,
  final bool isErased = false,
}) {
  static const reactionKeys = ['+1', '-1', 'laugh', 'thinking', 'heart', 'bigsby'];

  /// The ids of the users, by reaction.
  final reactions = <String, Set<String>>{};

  Json get reactionsJson => {
    for (final MapEntry(:key, :value) in reactions.entries)
      if (value.isNotEmpty) key: value.toList(),
  };

  bool canBeEditedBy(User? user) =>
      user != null &&
      user == this.user &&
      createdAt.isAfter(DateTime.now().subtract(const Duration(hours: 3)));
}

class ForumTopic({
  required final String id,
  required final String slug,
  required final String name,
  required final User op,
  final bool isClosed = false,
  final bool isSticky = false,
}) {
  final posts = <ForumPost>[];

  bool get isArchived =>
      posts.last.createdAt.isBefore(DateTime.now().subtract(const Duration(days: 61)));
}

class ForumCateg({
  required final String slug,
  required final String name,
  required final String desc,
  final String? team,
}) {
  final topics = <ForumTopic>[];

  List<ForumTopic> get byLastPost =>
      topics.toList()..sort((a, b) => b.posts.last.createdAt.compareTo(a.posts.last.createdAt));
}

/// The forum, in the shapes asked for in `SERVER_ENDPOINTS.md`.
class Forum(final World world) {
  this {
    _seed();
  }

  static const postsPerPage = 10;
  static const teamId = 'mock-climbing-silver';

  final categs = <ForumCateg>[
    ForumCateg(
      slug: 'general-shogi-discussion',
      name: 'General Shogi Discussion',
      desc: 'The place to discuss general shogi topics',
    ),
    ForumCateg(
      slug: 'game-analysis',
      name: 'Game Analysis',
      desc: 'Show your game and analyse it with the community',
    ),
    ForumCateg(
      slug: 'lishogi-feedback',
      name: 'Lishogi Feedback',
      desc: 'Bug reports, feature requests, suggestions',
    ),
    ForumCateg(
      slug: 'off-topic-discussion',
      name: 'Off-Topic Discussion',
      desc: 'Everything that is not related to shogi',
    ),
    ForumCateg(slug: 'articles', name: 'Articles', desc: 'Discussions of the articles'),
    ForumCateg(
      slug: 'team-$teamId',
      name: 'Climbing Silver Club',
      desc: 'Forum of the team Climbing Silver Club',
      team: teamId,
    ),
  ];

  ForumCateg? categ(String slug) => categs.where((categ) => categ.slug == slug).firstOrNull;

  ForumTopic? topic(String categSlug, String slug) =>
      categ(categSlug)?.topics.where((topic) => topic.slug == slug).firstOrNull;

  (ForumCateg, ForumTopic, ForumPost)? find(String postId) {
    for (final categ in categs) {
      for (final topic in categ.topics) {
        for (final post in topic.posts) {
          if (post.id == postId) return (categ, topic, post);
        }
      }
    }
    return null;
  }

  // JSON

  static Json pager<T>(List<T> all, int page, Json Function(T item) json, {int perPage = 10}) {
    final nbPages = (all.length / perPage).ceil();
    return {
      'currentPage': page,
      'maxPerPage': perPage,
      'currentPageResults': [
        for (final item in all.skip((page - 1) * perPage).take(perPage)) json(item),
      ],
      'nbResults': all.length,
      'previousPage': page > 1 ? page - 1 : null,
      'nextPage': page < nbPages ? page + 1 : null,
      'nbPages': nbPages,
    };
  }

  static int pageOf(ForumTopic topic, ForumPost post) =>
      topic.posts.indexOf(post) ~/ postsPerPage + 1;

  static Json categJson(ForumCateg categ) =>
      compact({'slug': categ.slug, 'name': categ.name, 'desc': categ.desc, 'team': categ.team});

  static Json _lastPostJson(ForumTopic topic) {
    final post = topic.posts.last;
    return compact({
      'id': post.id,
      'number': post.number,
      'page': pageOf(topic, post),
      'createdAt': post.createdAt.millisecondsSinceEpoch,
      'user': post.user?.light,
    });
  }

  static Json topicJson(ForumTopic topic) => compact({
    'id': topic.id,
    'slug': topic.slug,
    'name': topic.name,
    'nbReplies': topic.posts.length - 1,
    'closed': topic.isClosed,
    'sticky': topic.isSticky,
    'lastPost': _lastPostJson(topic),
  });

  static Json postJson(ForumTopic topic, ForumPost post, User? viewer) => compact({
    'id': post.id,
    'number': post.number,
    'user': post.user?.light,
    'author': post.user == null ? post.author ?? 'Anonymous' : null,
    'text': post.text,
    'createdAt': post.createdAt.millisecondsSinceEpoch,
    'updatedAt': post.updatedAt?.millisecondsSinceEpoch,
    'erased': post.isErased,
    'canEdit': !topic.isClosed && post.canBeEditedBy(viewer),
    'reactions': post.reactionsJson.isEmpty ? null : post.reactionsJson,
  });

  Json indexJson(User? viewer) => {
    'categs': [
      for (final categ in categs)
        if (categ.team == null || viewer != null)
          {
            ...categJson(categ),
            'nbTopics': categ.topics.length,
            'nbPosts': categ.topics.fold(0, (count, topic) => count + topic.posts.length),
            if (categ.byLastPost.firstOrNull case final topic?)
              'lastPost': {
                ..._lastPostJson(topic),
                'topicSlug': topic.slug,
                'topicName': topic.name,
              },
          },
    ],
  };

  List<(ForumCateg, ForumTopic, ForumPost)> search(String text) {
    final terms = text.toLowerCase().split(' ').where((term) => term.isNotEmpty);
    return [
      for (final categ in categs)
        for (final topic in categ.topics)
          for (final post in topic.posts)
            if (!post.isErased &&
                terms.every('${topic.name} ${post.text} ${post.user?.id}'.toLowerCase().contains))
              (categ, topic, post),
    ]..sort((a, b) => b.$3.createdAt.compareTo(a.$3.createdAt));
  }

  // Changes

  ForumTopic createTopic(ForumCateg categ, User user, String name, String text) {
    var slug = name.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '-');
    slug = slug.replaceAll(RegExp(r'^-+|-+$'), '');
    if (slug.length <= name.length / 2) slug = world.ids.next(8);
    if (topic(categ.slug, slug) != null) slug = world.ids.next(8);
    final created = ForumTopic(id: world.ids.next(8), slug: slug, name: name, op: user);
    addPost(created, user, text);
    categ.topics.add(created);
    return created;
  }

  ForumPost addPost(ForumTopic topic, User? user, String text, {DateTime? date}) {
    final post = ForumPost(
      id: world.ids.next(8),
      number: (topic.posts.lastOrNull?.number ?? 0) + 1,
      user: user,
      text: text,
      createdAt: date ?? DateTime.now(),
    );
    topic.posts.add(post);
    return post;
  }

  // Seeds

  void _seed() {
    final now = DateTime.now();
    User user(String id) => world.users[id]!;

    ForumTopic add(
      String categSlug,
      String slug,
      String name,
      List<(String user, String text)> posts, {
      required Duration age,
      Duration step = const Duration(minutes: 47),
      bool isClosed = false,
      bool isSticky = false,
    }) {
      final topic = ForumTopic(
        id: world.ids.next(8),
        slug: slug,
        name: name,
        op: user(posts.first.$1),
        isClosed: isClosed,
        isSticky: isSticky,
      );
      // The last post is as old as [age].
      for (final (i, (author, text)) in posts.indexed) {
        addPost(topic, user(author), text, date: now.subtract(age + step * (posts.length - 1 - i)));
      }
      categ(categSlug)!.topics.add(topic);
      return topic;
    }

    const general = 'general-shogi-discussion';

    add(
      general,
      'welcome-to-the-forum',
      'Welcome! Please read before posting',
      [
        (
          'minori',
          'Be kind, stay on topic, and use the report form rather than the forum when a player '
              'behaves badly.\n\nThe rules of the game are at https://lishogi.org/learn',
        ),
      ],
      age: const Duration(days: 20),
      isSticky: true,
    );

    final castles = add(
      general,
      'which-castle-for-beginners',
      'Which castle should I learn first?',
      [
        (
          'sora',
          'I know how the pieces move and I lose most games because my king is caught in the '
              'middle of the board. Which castle should I learn first?',
        ),
        ('hayato', '@Sora With a ranging rook, Mino. It takes few moves and is hard to break.'),
        ('minori', 'Mino or Funagakoi. Both are quick, and you learn when to stop building.'),
        ('botan', 'Yagura is beautiful, but it takes long to build.'),
        (
          'kaede',
          'I started with Mino too, this study helped me: https://lishogi.org/study/mockStu1',
        ),
        (
          'tsubaki',
          'Whatever you choose, look at how it is attacked, not only at how it is built.',
        ),
        ('hayato', '美濃囲いがおすすめです。手数が少なくて、横からの攻めに強いですよ。'),
        ('sora', 'Thank you all! 美濃囲い it is.'),
        for (var i = 0; i < 30; i++)
          (
            const ['hayato', 'tsubaki', 'sora', 'botan', 'minori'][i % 5],
            const [
              'The edge pawn matters more than it seems: it gives the king a way out.',
              'High Mino holds better against attacks from above.',
              'I played it today and won! The gold on 5b did all the work.',
              'And against a fast silver? I never know when to stop castling.',
              'Answer the threat first. A castle that is half built can still hold.',
              'Count the moves of both sides, then decide.',
            ][i % 6],
          ),
      ],
      age: const Duration(hours: 5),
    );
    castles.posts[1]
      ..reactions['+1'] = {'sora', 'kaede', 'minori'}
      ..reactions['heart'] = {'sora'};
    castles.posts[3]
      ..updatedAt = castles.posts[3].createdAt.add(const Duration(minutes: 9))
      ..text = 'Yagura is beautiful, but it takes long to build. Edit: and it is weak at the side.';
    castles.posts[6].reactions['bigsby'] = {'botan', 'tsubaki'};
    final erased = castles.posts[8];
    castles.posts[8] = ForumPost(
      id: erased.id,
      number: erased.number,
      user: null,
      author: 'Anonymous',
      text: '',
      createdAt: erased.createdAt,
      isErased: true,
    );

    add(general, 'n-jp-meijin', '今年の名人戦について語りましょう', [
      ('tsubaki', '第一局、すごい終盤でしたね。皆さんはどの一手が印象に残りましたか？'),
      ('hayato', '飛車を見捨てて金を打ったところです。あれは指せません。'),
      ('minori', '解説を聞くまで意味が分かりませんでした。'),
    ], age: const Duration(days: 1));

    final long = add(
      general,
      'how-i-reached-2000',
      'How I got from 1200 to 2000 in two years',
      [
        (
          'tsubaki',
          'Many asked me for this, so here is all I did, good and bad.\n\n'
              'First, tsume. Ten a day, short ones, of one and three moves, until I saw them at once. '
              'I tried hard ones of eleven moves before, and learnt nothing from them but patience.\n\n'
              'Second, one opening. I played fourth file rook with both sides for a year. I lost to '
              'the same tricks again and again, and then I did not lose to them any more. Whoever '
              'changes their opening each week begins from zero each week.\n\n'
              'Third, my own games. After each loss I looked for the move where it went wrong, without '
              'the computer. Then with it. It was often ten moves earlier than I thought.\n\n'
              'What did not help: watching fast games all evening, and playing when tired. I lost 200 '
              'points in one night like that.\n\n'
              'And last, slow games. Two a week, with byoyomi of at least 30 seconds. One learns to '
              'read by reading.',
        ),
        ('kaede', 'Thank you for writing this down! The part about the opening is so true.'),
      ],
      age: const Duration(minutes: 35),
      step: const Duration(minutes: 20),
    );
    long.posts.first
      ..reactions['heart'] = {
        'kaede', 'sora', 'hayato', 'minori', 'botan', 'akane', 'daichi', 'emi', 'fuyuki', //
        'genta', 'hinata',
      }
      ..reactions['thinking'] = {'botan'};

    add(
      general,
      'resigning-etiquette',
      'When should one resign?',
      [
        ('akane', 'Is it rude to play on when I am sure to lose?'),
        ('minori', 'Play until you see the mate. This was asked many times, so I close it.'),
      ],
      age: const Duration(days: 9),
      isClosed: true,
    );

    add(general, 'old-notation-thread', 'Which notation do you prefer?', [
      ('daichi', 'I grew up with P-7f and cannot get used to numbers only.'),
      ('emi', 'Japanese notation, once you know the kanji.'),
    ], age: const Duration(days: 300));

    for (final (i, name) in const [
      'Looking for a sparring partner',
      'Shogi clubs in Europe',
      'Handicap games: do you like them?',
      'Books for players around 1500',
      'How do you train your endgame?',
      'Wooden sets for a small budget',
      'Static rook against a bear in the hole',
      'Funniest way you ever lost',
      'Do you play better in the morning?',
      'Entering king: how do the points work?',
      'What is your favourite proverb?',
      'Slow tournaments this winter',
    ].indexed) {
      add(general, 'mock-topic-${i + 1}', name, [
        ('riku', 'What do you think?'),
        ('shiori', 'Good question. I would like to know as well.'),
      ], age: Duration(days: 2 + i));
    }

    add('game-analysis', 'did-i-miss-a-mate', 'Did I miss a mate here?', [
      ('kaede', 'I had a gold and two pawns in hand, and played on the wrong side I think.'),
      (
        'hayato',
        '> I had a gold and two pawns in hand\n\nThen it was mate in five, beginning with the '
            'drop behind the king. http://localhost:9999/study/mockStu2',
      ),
    ], age: const Duration(hours: 9));

    add('lishogi-feedback', 'dark-board', 'A darker board for the night', [
      ('botan', 'The wooden board is bright in the evening. https://i.imgur.com/mockimg.png'),
      ('sora', 'www.example.com has some nice ones, maybe they can be used?'),
    ], age: const Duration(days: 3));

    add('off-topic-discussion', 'tea-or-coffee', 'Tea or coffee during a game?', [
      ('emi', 'Tea. Always.'),
      ('genta', 'Coffee, and then I blunder faster.'),
    ], age: const Duration(days: 4)).posts.last.reactions['laugh'] = {
      'emi',
      'kaede',
    };

    // Each article has its topic since it was published. Their slug is the id of the article.
    for (final article in world.articles.all) {
      add('articles', article.id, article.translations[article.resolveLang('en')]!.title, [
        ('minori', 'Comments on http://localhost:9999/article/${article.id}'),
        if (article.id case 'mockArt1' || 'mockArt2') ('sora', 'I liked it, thank you!'),
      ], age: now.difference(article.publishedAt));
    }

    add('team-$teamId', 'monthly-meeting', 'Our monthly meeting', [
      ('hayato', 'Saturday at 18:00, as always. Who comes?'),
      ('kaede', 'I do!'),
    ], age: const Duration(hours: 30));
  }
}
