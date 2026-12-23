import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/view/user/user_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../model/auth/fake_auth_storage.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

final client = MockClient((request) {
  if (request.url.path == '/api/mobile/profile/$testUserId') {
    return mockResponse(userProfileResponse, 200);
  }
  return mockResponse('', 404);
});

final clientCannotChallenge = MockClient((request) {
  if (request.url.path == '/api/mobile/profile/$testUserId') {
    return mockResponse(userProfileResponseCannotChallenge, 200);
  }
  return mockResponse('', 404);
});

void main() {
  group('UserScreen', () {
    testWidgets('should see activity and recent games', (WidgetTester tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const UserScreen(user: testUser),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
      );

      await tester.pumpWidget(app);

      // wait for user request
      await tester.pump(const Duration(milliseconds: 50));

      // full name at the top
      expect(find.text('John Doe'), findsOneWidget);

      // wait for recent games and activity
      await tester.pump(const Duration(milliseconds: 50));

      // below the profile, stats and perf cards
      await tester.scrollUntilVisible(
        find.text('Activity').hitTestable(),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Activity'), findsOneWidget);
    }, variant: kPlatformVariant);

    testWidgets('Challenge action is hidden when canChallenge is null (own profile case)', (
      WidgetTester tester,
    ) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const UserScreen(user: testUser),
        authUser: fakeAuthUser,
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
      );

      await tester.pumpWidget(app);
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Challenge to a game'), findsNothing);
    });

    testWidgets(
      'Challenge action is visible but shows a toast when the user does not accept challenges',
      (WidgetTester tester) async {
        final app = await makeTestProviderScopeApp(
          tester,
          home: const UserScreen(user: testUser),
          authUser: fakeAuthUser,
          overrides: {
            lichessClientProvider: lichessClientProvider.overrideWith(
              (ref) => LichessClient(clientCannotChallenge, ref),
            ),
          },
        );

        await tester.pumpWidget(app);
        await tester.pump(const Duration(milliseconds: 100));

        // Button stays visible (web parity) so the reason can be explained.
        await tester.scrollUntilVisible(
          find.text('Challenge to a game').hitTestable(),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Challenge to a game'), findsOneWidget);

        await tester.tap(find.text('Challenge to a game'));
        await tester.pump();

        expect(
          find.descendant(
            of: find.byType(SnackBar),
            matching: find.text('$testUserName does not accept challenges.'),
          ),
          findsOneWidget,
        );
      },
    );
  });
}

const testUserName = 'FakeUserName';
const testUserId = UserId('fakeusername');
const testUser = LightUser(id: testUserId, name: testUserName);
const userProfileResponse =
    '''
{
    "activity": [
        {
            "games": {
                "realTime": {
                    "draw": 1,
                    "loss": 5,
                    "rp": {
                        "after": 1382,
                        "before": 1379
                    },
                    "win": 3
                },
                "realTime": {
                    "draw": 0,
                    "loss": 1,
                    "rp": {
                        "after": 1599,
                        "before": 1612
                    },
                    "win": 4
                },
                "realTime": {
                    "draw": 1,
                    "loss": 1,
                    "rp": {
                        "after": 1504,
                        "before": 1499
                    },
                    "win": 4
                }
            },
            "interval": {
                "end": 1756425600000,
                "start": 1756339200000
            }
        },
        {
            "follows": {
                "in": {
                    "ids": [
                        "chabrot",
                        "punuworldchamp",
                        "evans_chess_club",
                        "sackel",
                        "carlos2030",
                        "furkankrmblc_5300",
                        "raypenvar",
                        "hado99",
                        "littleeagle789"
                    ]
                }
            },
            "games": {
                "realTime": {
                    "draw": 40,
                    "loss": 280,
                    "rp": {
                        "after": 1385,
                        "before": 1411
                    },
                    "win": 396
                },
                "realTime": {
                    "draw": 12,
                    "loss": 72,
                    "rp": {
                        "after": 1592,
                        "before": 1616
                    },
                    "win": 192
                },
                "realTime": {
                    "draw": 12,
                    "loss": 59,
                    "rp": {
                        "after": 1607,
                        "before": 1550
                    },
                    "win": 291
                },
                "realTime": {
                    "draw": 69,
                    "loss": 424,
                    "rp": {
                        "after": 1499,
                        "before": 1494
                    },
                    "win": 955
                }
            },
            "interval": {
                "end": 1756339200000,
                "start": 1756252800000
            }
        },
        {
            "follows": {
                "in": {
                    "ids": [
                        "kernen",
                        "messironaldopelemara",
                        "samarth_gupta",
                        "adrixxkudr",
                        "thomasnew156"
                    ]
                }
            },
            "games": {
                "realTime": {
                    "draw": 65,
                    "loss": 241,
                    "rp": {
                        "after": 1411,
                        "before": 1406
                    },
                    "win": 395
                },
                "realTime": {
                    "draw": 21,
                    "loss": 67,
                    "rp": {
                        "after": 1616,
                        "before": 1630
                    },
                    "win": 153
                },
                "realTime": {
                    "draw": 11,
                    "loss": 64,
                    "rp": {
                        "after": 1550,
                        "before": 1564
                    },
                    "win": 229
                },
                "realTime": {
                    "draw": 76,
                    "loss": 411,
                    "rp": {
                        "after": 1495,
                        "before": 1471
                    },
                    "win": 877
                }
            },
            "interval": {
                "end": 1756252800000,
                "start": 1756166400000
            }
        },
        {
            "follows": {
                "in": {
                    "ids": [
                        "adrixxkudr",
                        "chermgkim",
                        "methbaba",
                        "rusty342",
                        "powermetalwarrior",
                        "hulcamanic",
                        "evan2017abc",
                        "kernen",
                        "rogerzanoni"
                    ]
                }
            },
            "games": {
                "realTime": {
                    "draw": 47,
                    "loss": 245,
                    "rp": {
                        "after": 1406,
                        "before": 1367
                    },
                    "win": 403
                },
                "realTime": {
                    "draw": 13,
                    "loss": 96,
                    "rp": {
                        "after": 1630,
                        "before": 1627
                    },
                    "win": 188
                },
                "realTime": {
                    "draw": 15,
                    "loss": 68,
                    "rp": {
                        "after": 1561,
                        "before": 1553
                    },
                    "win": 224
                },
                "realTime": {
                    "draw": 73,
                    "loss": 399,
                    "rp": {
                        "after": 1468,
                        "before": 1495
                    },
                    "win": 850
                }
            },
            "interval": {
                "end": 1756166400000,
                "start": 1756080000000
            }
        },
        {
            "follows": {
                "in": {
                    "ids": [
                        "joebananass",
                        "badredinne47",
                        "melu_manolo",
                        "muqqhh",
                        "eloiblt",
                        "evan2017abc",
                        "advik-the-star",
                        "jkh0208",
                        "canary_gambit",
                        "queen888c6"
                    ]
                }
            },
            "games": {
                "realTime": {
                    "draw": 11,
                    "loss": 62,
                    "rp": {
                        "after": 1359,
                        "before": 1366
                    },
                    "win": 118
                },
                "realTime": {
                    "draw": 2,
                    "loss": 12,
                    "rp": {
                        "after": 1627,
                        "before": 1619
                    },
                    "win": 45
                },
                "realTime": {
                    "draw": 6,
                    "loss": 18,
                    "rp": {
                        "after": 1553,
                        "before": 1559
                    },
                    "win": 53
                },
                "realTime": {
                    "draw": 17,
                    "loss": 81,
                    "rp": {
                        "after": 1495,
                        "before": 1464
                    },
                    "win": 184
                }
            },
            "interval": {
                "end": 1756080000000,
                "start": 1755993600000
            }
        },
        {
            "follows": {
                "in": {
                    "ids": [
                        "lezepo",
                        "victorcagatay",
                        "prajan2929",
                        "jv2080",
                        "anselborge06",
                        "brothpigeon"
                    ]
                }
            },
            "games": {
                "realTime": {
                    "draw": 50,
                    "loss": 249,
                    "rp": {
                        "after": 1366,
                        "before": 1414
                    },
                    "win": 455
                },
                "realTime": {
                    "draw": 16,
                    "loss": 66,
                    "rp": {
                        "after": 1619,
                        "before": 1678
                    },
                    "win": 128
                },
                "realTime": {
                    "draw": 18,
                    "loss": 95,
                    "rp": {
                        "after": 1558,
                        "before": 1602
                    },
                    "win": 293
                },
                "realTime": {
                    "draw": 85,
                    "loss": 380,
                    "rp": {
                        "after": 1465,
                        "before": 1495
                    },
                    "win": 859
                }
            },
            "interval": {
                "end": 1755993600000,
                "start": 1755907200000
            }
        },
        {
            "follows": {
                "in": {
                    "ids": [
                        "robofresh",
                        "adrixxkudr",
                        "kotverteiler1",
                        "quadro_blunder",
                        "hanseo33",
                        "dlclal",
                        "t1za"
                    ]
                }
            },
            "games": {
                "realTime": {
                    "draw": 4,
                    "loss": 29,
                    "rp": {
                        "after": 1414,
                        "before": 1420
                    },
                    "win": 33
                },
                "realTime": {
                    "draw": 2,
                    "loss": 6,
                    "rp": {
                        "after": 1678,
                        "before": 1668
                    },
                    "win": 3
                },
                "realTime": {
                    "draw": 1,
                    "loss": 3,
                    "rp": {
                        "after": 1606,
                        "before": 1581
                    },
                    "win": 12
                },
                "realTime": {
                    "draw": 4,
                    "loss": 38,
                    "rp": {
                        "after": 1490,
                        "before": 1494
                    },
                    "win": 57
                }
            },
            "interval": {
                "end": 1755907200000,
                "start": 1755820800000
            }
        }
    ],
    "games": [
        {
            "clock": {
                "increment": 2,
                "initial": 180,
                "totalTime": 260
            },
            "createdAt": 1756339538812,
            "id": "qH0luj6N",
            "lastSfen": "3gk2n1/3r3sl/1s2ppbgp/lppp2pp1/p4P2P/1P2+n1PP1/P1P3N1L/SB1G4G/LN1RK1S2 b 2p 71",
            "lastMove": "3b6b",
            "lastMoveAt": 1756339722085,
            "perf": "realTime",
            "players": {
                "gote": {
                    "provisional": true,
                    "rating": 1500,
                    "user": {
                        "id": "fewsa",
                        "name": "fewsa"
                    }
                },
                "sente": {
                    "rating": 1385,
                    "user": {
                        "id": "maia1",
                        "name": "maia1",
                        "title": "BOT"
                    }
                }
            },
            "rated": false,
            "source": "friend",
            "status": "mate",
            "variant": "standard",
            "winner": "gote"
        },
        {
            "clock": {
                "increment": 2,
                "initial": 180,
                "totalTime": 260
            },
            "createdAt": 1756339512962,
            "id": "udkY0LyI",
            "lastSfen": "3gk2n1/3r3sl/4ppbgp/lpsp2pp1/p1p1+nP2P/1P4PPL/P1P3N2/1BS1GS3/LN1RK3G w 2p 82",
            "lastMove": "8g7h",
            "lastMoveAt": 1756339530512,
            "perf": "realTime",
            "players": {
                "gote": {
                    "rating": 1385,
                    "user": {
                        "id": "maia1",
                        "name": "maia1",
                        "title": "BOT"
                    }
                },
                "sente": {
                    "provisional": true,
                    "rating": 1500,
                    "user": {
                        "id": "fewsa",
                        "name": "fewsa"
                    }
                }
            },
            "rated": false,
            "source": "friend",
            "status": "mate",
            "variant": "standard",
            "winner": "sente"
        },
        {
            "clock": {
                "increment": 0,
                "initial": 600,
                "totalTime": 600
            },
            "createdAt": 1756339499082,
            "id": "D5up0PCS",
            "lastSfen": "l2gk1sn1/6g1l/1rnsppb1p/1ppp2pp1/p4P3/1PS1P1PPP/P1PP4S/RB4G2/LN1GK2NL w - 34",
            "lastMove": "4f4e",
            "lastMoveAt": 1756339534858,
            "perf": "realTime",
            "players": {
                "gote": {
                    "provisional": true,
                    "rating": 1500,
                    "user": {
                        "id": "whatisanight",
                        "name": "WhatIsANight"
                    }
                },
                "sente": {
                    "rating": 1512,
                    "user": {
                        "id": "maia1",
                        "name": "maia1",
                        "title": "BOT"
                    }
                }
            },
            "rated": false,
            "source": "friend",
            "status": "resign",
            "variant": "standard",
            "winner": "sente"
        },
        {
            "clock": {
                "increment": 10,
                "initial": 1800,
                "totalTime": 2200
            },
            "createdAt": 1756339485316,
            "id": "bngnwGpX",
            "lastSfen": "ls1gk2n1/6gsl/2r1ppb1p/1ppp2pp1/p4P2P/1P2P1PP1/PSP+n3GL/R6S1/LNBGK2N1 w p 48",
            "lastMove": "3g2g",
            "lastMoveAt": 1756339586570,
            "perf": "realTime",
            "players": {
                "gote": {
                    "rating": 1610,
                    "ratingDiff": -11,
                    "user": {
                        "id": "maia1",
                        "name": "maia1",
                        "title": "BOT"
                    }
                },
                "sente": {
                    "rating": 1152,
                    "ratingDiff": 8,
                    "user": {
                        "id": "msg1988",
                        "name": "msg1988"
                    }
                }
            },
            "rated": true,
            "source": "friend",
            "status": "mate",
            "variant": "standard",
            "winner": "sente"
        },
        {
            "clock": {
                "increment": 3,
                "initial": 300,
                "totalTime": 420
            },
            "createdAt": 1756339462883,
            "id": "GDRtseGM",
            "lastSfen": "2g1k2n1/6rsl/1s2ppbgp/lppp2pp1/p4P2P/1P2+n1PP1/P1P3N1L/SB1G3G1/LNR1K1S2 b 2p 67",
            "lastMove": "9a9d",
            "lastMoveAt": 1756339737681,
            "perf": "realTime",
            "players": {
                "gote": {
                    "rating": 1575,
                    "ratingDiff": 2,
                    "user": {
                        "id": "dwnwrdhvnwrd",
                        "name": "dwnwrdhvnwrd"
                    }
                },
                "sente": {
                    "rating": 1385,
                    "ratingDiff": -3,
                    "user": {
                        "id": "maia1",
                        "name": "maia1",
                        "title": "BOT"
                    }
                }
            },
            "rated": true,
            "source": "friend",
            "status": "mate",
            "variant": "standard",
            "winner": "gote"
        },
        {
            "clock": {
                "increment": 0,
                "initial": 600,
                "totalTime": 600
            },
            "createdAt": 1756339435408,
            "id": "DSpG8iAB",
            "lastSfen": "3gk2n1/7sl/1s1rppbgp/lp1p2pp1/p1p2P2P/1P2+n1PPL/P1P3N2/SB1G1S3/LN1RK3G w 2p 76",
            "lastMove": "1h1i",
            "lastMoveAt": 1756339496735,
            "perf": "realTime",
            "players": {
                "gote": {
                    "rating": 1512,
                    "user": {
                        "id": "maia1",
                        "name": "maia1",
                        "title": "BOT"
                    }
                },
                "sente": {
                    "provisional": true,
                    "rating": 1500,
                    "user": {
                        "id": "whatisanight",
                        "name": "WhatIsANight"
                    }
                }
            },
            "rated": false,
            "source": "friend",
            "status": "mate",
            "variant": "standard",
            "winner": "sente"
        },
        {
            "clock": {
                "increment": 0,
                "initial": 300,
                "totalTime": 300
            },
            "createdAt": 1756339419231,
            "id": "9kcJo8OX",
            "lastSfen": "l2gk1sn1/2s3g1l/1rn1ppb1p/1ppp2pp1/p4P3/1PS1P1PPP/P1PP4S/RB4G2/LN1GK2NL b - 35",
            "lastMove": "6c7b",
            "lastMoveAt": 1756339732310,
            "perf": "realTime",
            "players": {
                "gote": {
                    "rating": 1366,
                    "ratingDiff": 3,
                    "user": {
                        "id": "zekaaaaaaa",
                        "name": "zekaaaaaaa"
                    }
                },
                "sente": {
                    "rating": 1385,
                    "ratingDiff": -6,
                    "user": {
                        "id": "maia1",
                        "name": "maia1",
                        "title": "BOT"
                    }
                }
            },
            "rated": true,
            "source": "friend",
            "status": "mate",
            "variant": "standard",
            "winner": "gote"
        },
        {
            "clock": {
                "increment": 10,
                "initial": 1800,
                "totalTime": 2200
            },
            "createdAt": 1756339413189,
            "id": "p0cvGF7m",
            "lastSfen": "ls1gk2n1/6gsl/2r1ppb1p/1ppp2pp1/p4P2P/1P1+nP1PP1/PSP4GL/R6S1/LNBGK2N1 b p 49",
            "lastMove": "6g6f",
            "lastMoveAt": 1756339480532,
            "perf": "realTime",
            "players": {
                "gote": {
                    "rating": 1609,
                    "ratingDiff": 1,
                    "user": {
                        "id": "maia1",
                        "name": "maia1",
                        "title": "BOT"
                    }
                },
                "sente": {
                    "rating": 1153,
                    "ratingDiff": -1,
                    "user": {
                        "id": "msg1988",
                        "name": "msg1988"
                    }
                }
            },
            "rated": true,
            "source": "friend",
            "status": "mate",
            "variant": "standard",
            "winner": "gote"
        },
        {
            "clock": {
                "increment": 0,
                "initial": 420,
                "totalTime": 420
            },
            "createdAt": 1756339261062,
            "id": "H5U34b4K",
            "lastSfen": "l1g1k2n1/1s4gsl/2r1ppb1p/1ppp2pp1/p4P2P/1P2+n1PP1/PSP3NGL/2RG3S1/LNB1K4 w 2p 56",
            "lastMove": "2i3g",
            "lastMoveAt": 1756339465267,
            "perf": "realTime",
            "players": {
                "gote": {
                    "rating": 1391,
                    "user": {
                        "id": "maia1",
                        "name": "maia1",
                        "title": "BOT"
                    }
                },
                "sente": {
                    "rating": 1004,
                    "user": {
                        "id": "alejocediel",
                        "name": "alejocediel"
                    }
                }
            },
            "rated": false,
            "source": "friend",
            "status": "resign",
            "variant": "standard",
            "winner": "gote"
        },
        {
            "clock": {
                "increment": 0,
                "initial": 600,
                "totalTime": 600
            },
            "createdAt": 1756339241909,
            "id": "TXUvOubU",
            "lastSfen": "3gk2n1/3r3sl/1s2ppbgp/lp1p2pp1/p1p2P2P/1P2+n1PPL/P1P3N2/SB1G1S3/LN1RK3G b 2p 77",
            "lastMove": "6c6b",
            "lastMoveAt": 1756339603855,
            "perf": "realTime",
            "players": {
                "gote": {
                    "rating": 1504,
                    "user": {
                        "id": "maia1",
                        "name": "maia1",
                        "title": "BOT"
                    }
                },
                "sente": {
                    "provisional": true,
                    "rating": 1500,
                    "user": {
                        "id": "knboak",
                        "name": "knboak"
                    }
                }
            },
            "rated": false,
            "source": "friend",
            "status": "resign",
            "variant": "standard",
            "winner": "gote"
        }
    ],
    "profile": {
        "count": {
            "ai": 4,
            "all": 2777418,
            "bookmark": 0,
            "draw": 185052,
            "drawH": 185052,
            "import": 0,
            "loss": 1071305,
            "lossH": 1071301,
            "me": 0,
            "playing": 7,
            "rated": 1084756,
            "win": 1521061,
            "winH": 1521061
        },
        "createdAt": 1582579972726,
        "id": "$testUserId",
        "perfs": {
            "realTime": {
                "games": 349199,
                "prog": -7,
                "rating": 1376,
                "rd": 45
            },
            "realTime": {
                "games": 190385,
                "prog": -34,
                "rating": 1592,
                "rd": 45
            },
            "realTime": {
                "games": 115988,
                "prog": 2,
                "rating": 1600,
                "rd": 45
            },
            "correspondence": {
                "games": 265,
                "prog": -18,
                "prov": true,
                "rating": 1527,
                "rd": 204
            },
            "realTime": {
                "games": 393719,
                "prog": 31,
                "rating": 1512,
                "rd": 45
            }
        },
        "playTime": {
            "total": 1058750639,
            "tv": 3015709
        },
        "playing": "https://lishogi.org/game/TQu312e7/gote",
        "profile": {
            "firstName": "John",
            "lastName": "Doe"
        },
        "seenAt": 1756339410758,
        "url": "https://lishogi.org/@/$testUserId",
        "username": "$testUserName",
        "verified": true
    },
    "status": {
        "online": true,
        "playing": {
            "clock": {
                "increment": 0,
                "initial": 720,
                "totalTime": 720
            },
            "clocks": [
                72000,
                72000,
                71757,
                71976,
                71521,
                71774,
                70960,
                71761,
                70170,
                71547,
                70033,
                71229,
                69678,
                70997
            ],
            "createdAt": 1756339822726,
            "id": "RXfOEm1k",
            "lastMoveAt": 1756339863198,
            "moves": "g3 e6 Nh3 d5 Bg2 Nf6 Ng5 h6 Nh3 Nc6 b3 Bd6 Bb2 O-O",
            "perf": "realTime",
            "players": {
                "gote": {
                    "rating": 1512,
                    "user": {
                        "id": "maia1",
                        "name": "maia1",
                        "title": "BOT"
                    }
                },
                "sente": {
                    "provisional": true,
                    "rating": 1500,
                    "user": {
                        "id": "zeyad4874896",
                        "name": "zeyad4874896"
                    }
                }
            },
            "rated": false,
            "source": "friend",
            "status": "started",
            "variant": "standard"
        }
    }
}
''';

/// Same as [userProfileResponse] but with the user's `canChallenge` flag set
/// to `false`, as the server returns for users who have opted out of
/// receiving challenges (e.g. accept challenges only from friends).
final userProfileResponseCannotChallenge = userProfileResponse.replaceFirst(
  '"verified": true',
  '"verified": true,\n        "canChallenge": false',
);
