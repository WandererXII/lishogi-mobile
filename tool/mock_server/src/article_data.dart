import 'articles.dart';

typedef ArticleSeed = ({
  String author,
  List<String> categories,
  bool hasCover,
  Map<String, ArticleContent> translations,
});

/// The made-up articles, newest first. The first one has all of the markdown.
final List<ArticleSeed> articleSeeds = [
  (
    author: 'minori',
    categories: ['guides', 'analysis', 'official'],
    hasCover: true,
    translations: {
      'en': const ArticleContent(
        title: 'How to study a professional game',
        intro:
            'You do not need to understand every move. Four questions are enough to learn something '
            'from each game you replay.',
        body: _markdownTour,
      ),
      'ja': const ArticleContent(
        title: 'プロの棋譜の並べ方',
        intro: 'すべての手を理解する必要はありません。四つの問いを持って並べるだけで、一局ごとに学びがあります。',
        body: _studyJa,
        translator: 'Tsubaki',
      ),
      'de': const ArticleContent(
        title: 'Wie man eine Profipartie studiert',
        intro:
            'Man muss nicht jeden Zug verstehen. Vier Fragen genügen, um aus jeder Partie etwas zu '
            'lernen.',
        body: _studyDe,
        translator: 'Tsubaki',
      ),
    },
  ),
  (
    author: 'tsubaki',
    categories: ['analysis'],
    hasCover: true,
    translations: {
      'en': _article(
        'Ranging rook after thirty moves',
        'The opening is over, the castles are up. What now?',
        ['Count the tempi', 'Open the right file', 'When to trade bishops'],
      ),
      'ja': const ArticleContent(
        title: '振り飛車、三十手からの考え方',
        intro: '駒組みが終わり、囲いも完成しました。さて、次の一手は？',
        body: _shortJa,
      ),
    },
  ),
  (
    author: 'hayato',
    categories: ['culture'],
    hasCover: false,
    translations: {
      'en': _article(
        'The carver who signs under the king',
        'A visit to a small workshop where pieces are still cut by hand.',
        ['Choosing the wood', 'Forty pieces, one month', 'A signature nobody sees'],
      ),
    },
  ),
  (
    author: 'kaede',
    categories: ['guides'],
    hasCover: true,
    translations: {
      'en': _article(
        'My first hundred games by correspondence',
        'What three days per move taught me about patience.',
        ['Write your plans down', 'Do not move at midnight', 'Losing slowly is still losing'],
      ),
    },
  ),
  (
    author: 'sora',
    categories: ['events'],
    hasCover: true,
    translations: {
      'en': _article(
        'Twelve hours of shogi in a library',
        'Forty players, nine boards and far too much tea: a report from our autumn meetup.',
        ['The morning round', 'A handicap lesson', 'Next time'],
      ),
      'de': const ArticleContent(
        title: 'Zwölf Stunden Shogi in der Bibliothek',
        intro: 'Vierzig Spieler, neun Bretter und viel zu viel Tee: ein Bericht vom Herbsttreffen.',
        body: _shortDe,
      ),
    },
  ),
  _seed('minori', ['analysis'], true, 'The silver that never came back', 'One retreat decided it.'),
  _seed('botan', ['variants'], true, 'Minishogi is not a small game', 'Five files, no quiet move.'),
  _seed('tsubaki', ['guides'], false, 'Five mates to know by heart', 'Small patterns, big wins.'),
  _seed('hayato', ['software'], true, 'Reading an engine without believing it', 'Numbers lie.'),
  _seed('sora', ['lishogi'], true, 'Ten things hidden in the analysis board', 'Try the arrows.'),
  (
    author: 'hayato',
    categories: ['culture', 'events'],
    hasCover: true,
    translations: {
      'ja': const ArticleContent(
        title: '町の将棋道場をたずねて',
        intro: '開店から四十年。席主に聞いた、変わったことと変わらないこと。',
        body: _shortJa,
      ),
    },
  ),
  _seed('minori', ['guides'], true, 'Dropping pawns with a purpose', 'A pawn in hand is a plan.'),
  _seed('botan', ['culture'], false, 'Why the promoted pawn is red', 'And why it is not always.'),
  _seed('tsubaki', ['analysis'], true, 'Climbing silver, honestly', 'It works until it does not.'),
  _seed(
    'sora',
    ['events'],
    true,
    'Organizing an arena for beginners',
    'Short clocks scare people.',
  ),
  _seed('hayato', ['guides'], true, 'Byoyomi without panic', 'Thirty seconds is a long time.'),
  _seed('minori', ['variants'], true, 'A weekend with chushogi', 'Bring a friend and a lunch.'),
  _seed('botan', ['software'], false, 'Printing diagrams at home', 'From KIF to paper.'),
  _seed(
    'tsubaki',
    ['guides', 'analysis'],
    true,
    'Defending the corner',
    'The lance comes at last.',
  ),
  _seed('sora', ['lishogi'], true, 'How puzzles are chosen', 'From games to a rated position.'),
  _seed('hayato', ['culture'], true, 'The names of the castles', 'Boats, badgers and one mino.'),
  _seed('minori', ['analysis'], false, 'Giving the bishop for two generals', 'A question of time.'),
  _seed(
    'botan',
    ['guides'],
    true,
    'Playing with a handicap',
    'What the stronger side should teach.',
  ),
  _seed('tsubaki', ['events', 'official'], true, 'The winter team battle', 'Rules and dates.'),
  _seed('sora', ['variants'], true, 'Checkshogi in ten minutes', 'The first check wins.'),
  _seed('hayato', ['guides'], true, 'Impasse: count your points', 'When both kings have entered.'),
  _seed(
    'minori',
    ['software', 'lishogi'],
    false,
    'Everything there is to know about importing, tagging, annotating and sharing your old games '
        'without losing the comments you once wrote in the margins',
    'A title so long that it has to be cut.',
  ),
  _seed('botan', ['culture'], true, 'A letter from a slow player', 'In praise of the long think.'),
];

ArticleSeed _seed(
  String author,
  List<String> categories,
  bool hasCover,
  String title,
  String intro,
) => (
  author: author,
  categories: categories,
  hasCover: hasCover,
  translations: {
    'en': _article(title, intro, ['The position', 'Two plans', 'What to remember']),
  },
);

ArticleContent _article(String title, String intro, List<String> headings) => ArticleContent(
  title: title,
  intro: intro,
  body: [
    for (final (i, heading) in headings.indexed) ...['## $heading', _paragraphs[i % 3]],
    'Questions? Ask @Minori, or open the [analysis board](/analysis).',
  ].join('\n\n'),
);

const _paragraphs = [
  '''
Set the position up on a real board if you have one. Look at the kings first, then at the pieces in hand, and only then at the clock.

- Which castle is one move from being complete?
- Which piece has not moved yet?''',
  '''
There are always at least two plans, and the slower one is usually **better**. Ask what your opponent would do with two moves in a row: that is the threat to respect.

> A plan that needs the opponent's help is a wish.''',
  '''
1. Start from the king.
2. Count what is in hand.
3. Move the piece that does the least.''',
];

const _markdownTour = '''
# The four questions

Replay the game **twice**: once *quickly*, then with a board. Do not use an engine ~~at first~~ before you have your own answers.
This line comes right after a single line break,
and so does this one.

1. Which castle did each side choose?
2. Where did the first trade happen?
   - Was it forced?
   - Who gained a tempo?
     1. Count the moves.
     2. Count again.
3. Which move surprised you?
4. When was the game decided?

## A quote to keep

> The threat is only as strong as the move behind it.
>
> > And the move behind it is only as strong as the *castle*.

---

## Tables

| Piece | Value |
| :-- | --: |
| Pawn | 1 |
| Rook | 10 |

A wide one scrolls sideways:

| Opening | Idea | First moves | Typical castle | Difficulty | Remark |
| --- | :-: | --- | --- | --: | --- |
| Climbing silver | Direct attack | `2g2f 8c8d 2f2e` | None, or a quick boat | 2 | Everyone should lose to it once, then learn the defence, then stop being afraid of it. |
| Fourth file rook | Counter-attack | `7g7f 3c3d 6g6f` | Mino | 3 | Solid. |
| Bishop exchange | Pieces in hand | `7g7f 8c8d 2g2f` | Fortress | 5 | **Sharp** |

### Code

The first moves are `7g7f 3c3d`. In a file they look like this:

```
position startpos moves 7g7f 3c3d 2g2f 8c8d 2f2e 8d8e 6i7h 4a3b 2e2d 2c2d 2h2d 8e8f 8g8f 8b8f
info depth 24 score cp 38 pv P*2c 2d3d
```

### Images

![Pieces on a coloured board]({origin}/image/article/tour.png "A picture")

This one cannot be loaded: ![A diagram that is missing]({origin}/image/article/missing.png)

### Links

- An article: [Ranging rook after thirty moves](/article/mockArt2)
- The same with a language: [auf Deutsch](/article/mockArt5/de)
- A study: [Variations](/study/mockStu1)
- A user: [Hayato](/@/Hayato), or a mention: @Sora
- Another site: [Example](https://example.com/shogi?utm_source=lishogi&page=2)
- A bare address: https://example.com/shogi/openings, and www.example.com
- A mail address: shogi@example.com
- A part of the page: [Tables](#tables)
- A script, that does nothing: [do not tap](javascript:alert(1))

#### Raw html

<div class="big">This <b>html</b> is shown as it is written.</div>

A pawn &amp; a lance, 10~20 moves, 30~40 minutes, and <kbd>Enter</kbd>.

##### The end

Thank you for reading!
''';

const _studyJa = '''
## 四つの問い

まずは**一度**、手を止めずに最後まで並べてみましょう。

1. それぞれどんな囲いを選びましたか。
2. 最初の駒交換はどこで起きましたか。
3. 驚いた手はどれですか。
4. 勝敗が決まったのはいつですか。

> 狙いは、その次の一手があってこそ生きる。

| 駒 | 価値 |
| :-- | --: |
| 歩 | 1 |
| 飛 | 10 |

質問は @Minori まで。
''';

const _studyDe = '''
## Die vier Fragen

Spiele die Partie **zweimal** nach: einmal schnell, dann mit einem Brett.

1. Welche Burg hat jede Seite gewählt?
2. Wo wurde zuerst getauscht?
3. Welcher Zug hat dich überrascht?
4. Wann war die Partie entschieden?

> Eine Drohung ist nur so stark wie der Zug dahinter.

Fragen? Schreib @Minori.
''';

const _shortJa = '''
## はじめに

盤の前に座ると、時間の流れが少しゆっくりになります。

- 玉の位置を見る
- 持ち駒を数える
- 働いていない駒を探す

続きは[検討盤](/analysis)でどうぞ。
''';

const _shortDe = '''
## Der Morgen

Um neun Uhr standen die ersten Bretter. Um zehn waren alle besetzt.

- Fünf Runden mit Bedenkzeit
- Eine Lektion mit Vorgabe
- Kuchen

Danke an @Hayato für die Fotos!
''';
