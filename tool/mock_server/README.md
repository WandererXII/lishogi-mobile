# Mock server

A small imitation of the lishogi server, to run the app without lishogi. It answers what lishogi sends, or what
`docs/port/SERVER_ENDPOINTS.md` asks for where lishogi lacks something. The rules come from dartshogi, everything is kept
in memory and begins again, the same, at each start.

## Run it

```bash
dart run tool/mock_server/main.dart            # or --port 8000

adb reverse tcp:9999 tcp:9999
flutter run --dart-define=LISHOGI_HOST=localhost:9999 --dart-define=LISHOGI_WS_HOST=localhost:9999
```

It only listens on this machine, and prints each request, the messages of the sockets, and `NOT MOCKED` for what it does
not know. When done: `adb reverse --remove tcp:9999`.

*Sign in* opens a page with one button. All the users are made up: the app is `Kaede`, the mock plays the others. A token
stays good when the mock starts again.

## What happens by itself

- The lobby has games to join. A real time seek is answered after 6 seconds, one by correspondence
  after 8. Challenges are accepted after 3.
- Opponents move after 0.9 seconds, with legal moves. They accept takebacks and rematches, and answer in the chat.
- The server keeps the clocks: increment, byoyomi and periods, flags, lag. A game whose first moves do not come is aborted.
- Two games are always on TV.
- A computer analysis takes 6 seconds. Its evaluations are invented.
- Sora answers messages. In a running arena, the others play, and the user is paired soon after joining.

## Make things happen

Routes of the mock only, all `GET`. `:id` is the id of a game, or `last` for the last one of the user.

```bash
curl 'localhost:9999/mock/games/last'
```

| Route | Effect |
| --- | --- |
| `/mock/games/:id` | How the game stands. |
| `/mock/games/:id/play?usi=7g7f,3c3d` | Plays moves, of whoever is to move. |
| `/mock/games/:id/{resign,takeback,rematch,moretime}` | The opponent does it. |
| `/mock/games/:id/{leave,return}` | The opponent is gone, victory can be claimed after 15 seconds. |
| `/mock/games/:id/say?text=Hello` | The opponent writes in the chat. |
| `/mock/games/:id/clock?seconds=5&periods=0&side=sente` | Sets what a player has left, the user without `side`. |
| `/mock/games/:id/abort`, `/finish?status=impasse27&winner=gote` | Ends the game, with any status. |
| `/mock/bots?delay=900&idle=true&declines=true` | How the opponents behave: slow, not moving, refusing everything. |
| `/mock/challenge?from=hayato&clock=300%2B0\|10(1)&color=random&rated=false&variant=standard&sfen=` | A challenge for the user. `days=3` instead of `clock` for one by correspondence. |
| `/mock/challenge/:id/cancel` | The challenger gives up. |
| `/mock/network?drop=true` | Closes the sockets. |
| `/mock/network?offline=10` | No answer to anything for 10 seconds. |
| `/mock/network?delay=500` | Holds back each answer, in milliseconds. |
| `/mock/network?fail=/api/account&status=500&times=1` | The next requests for a path fail. |
| `/mock/tournament/:id/{start,finish,pair}` | Starts or ends a tournament, or begins the next game of the user. |
| `/mock/tournament/:id/challenge?from=sora` | A player of a round-robin or organized one wants to play their game with the user. |
| `/mock/tournament/:id/suggest?from=sora&hours=24` | The same player suggests a time. |
| `/mock/tournament/:id/{accept,deny}` | Answers the players who asked to join. |
| `/mock/tournament/:id/say?text=Hello` | Someone writes in the chat. |
| `/mock/message?from=sora&text=Hello` | A private message for the user. `typing=true` instead of `text`: is typing. |
| `/mock/tv/next?channel=standard` | Another game on TV. |
| `/mock/oauth?alone=true` | The sign in page goes back to the app without a tap. |

A game from a position, for example a mate in one: `/mock/challenge` with an `sfen`, spaces as `%20`.

## What is there

- Tournaments: `mockTou1` a running arena, `2` to come, `3` finished, `4` refused for its rating limit, `5` with the password
  `shogi`, `6` a team battle, `7` a round-robin with the user in it, `8` an organized one, where one asks to join,
  `9` one organized by the user. Opponents accept a suggested time, or suggest another with `declines=true`.
- Studies: `mockStu1` has variations, a gamebook, a game and drawn shapes, `mockStu2` mates. The rest fill the lists.
- Puzzles: 34, with their ratings, of both kinds of lishogi. After a change of `src/puzzle_data.dart`, run
  `dart run tool/mock_server/check_puzzles.dart`: it plays the solutions and tells which ones are wrong.
- Articles: 28, some in Japanese and German too. `mockArt1` has all of the markdown, `mockArt3` is liked, `mockArt4` is by the
  user.
- Forum: `/forum/general-shogi-discussion/which-castle-for-beginners` has 38 posts, others are sticky, closed, archived.
  Whatever is posted with the word `fail` is refused.
- Messages: Sora (unread), Hayato (230, for the paging), Minori (a link). One with the word `fail` is refused.

## Files

- `src/server.dart`: HTTP and sockets on one port. `src/http.dart`: routes, requests and answers.
- `src/world.dart`: all there is, with its seeds. `src/users.dart`, `src/challenge.dart`, `src/analysis.dart`.
- `src/puzzles.dart` and `src/puzzle_data.dart`, `src/studies.dart` and `src/study.dart`, `src/tournaments.dart` and
  `src/tournament.dart`, `src/inbox.dart`, `src/articles.dart` and `src/article_data.dart`,
  `src/forum.dart`: the other areas.
- `src/game.dart`: the state of a game and its JSON. `src/clock.dart`. `src/round.dart`: its players, sockets and bots.
- `src/sockets.dart`: channels whose events have versions. `src/network.dart`: troubles on demand.
- `src/routes/`: one file per area. A new area is a new file, with an `add...Routes` called in `src/server.dart`.
