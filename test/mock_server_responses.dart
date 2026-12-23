/// Mock server response for /api/account endpoint.
String mockApiAccountResponse(String username) =>
    '''
{
  "id": "${username.toLowerCase()}",
  "username": "$username",
  "createdAt": 1290415680000,
  "seenAt": 1290415680000,
  "title": "GM",
  "patron": true,
  "perfs": {
    "realTime": {
      "games": 2340,
      "rating": 1681,
      "rd": 30,
      "prog": 10
    },
    "correspondence": {
      "games": 2340,
      "rating": 1618,
      "rd": 30,
      "prog": 10
    }
  },
  "profile": {
    "country": "FR",
    "location": "Lille",
    "bio": "test bio",
    "firstName": "John",
    "lastName": "Doe",
    "links": "http://test.com"
  }
}
''';

String mockUserRecentGameResponse(String username) =>
    '''
{"id":"Huk88k3D","rated":false,"variant":"standard","perf":"realTime","createdAt":1673716450321,"lastMoveAt":1673716450321,"status":"noStart","players":{"sente":{"user":{"name":"MightyNanook","id":"mightynanook"},"rating":1116,"provisional":true},"gote":{"user":{"name":"$username","patron":true,"id":"${username.toLowerCase()}"},"rating":1772}},"initialSfen":"lnsgkgsnl/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL b - 1","winner":"gote","tournament":"ZZQ9tunK","clock":{"initial":300,"increment":0,"byoyomi":0,"periods":1,"totalTime":300},"lastSfen":"lnsgkgsnl/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL b - 1"}
{"id":"g2bzFol8","rated":true,"variant":"standard","perf":"realTime","createdAt":1673553626465,"lastMoveAt":1673553936657,"status":"resign","players":{"sente":{"user":{"name":"SchallUndRausch","id":"schallundrausch"},"rating":1751,"ratingDiff":-5},"gote":{"user":{"name":"$username","patron":true,"id":"${username.toLowerCase()}"},"rating":1767,"ratingDiff":5}},"winner":"gote","clock":{"initial":180,"increment":2,"byoyomi":0,"periods":1,"totalTime":260},"lastSfen":"l2gk1sn1/6g1l/1rnsppb1p/1ppp2pp1/p8/1PS1PPPPP/P1PP4S/RB4G2/LN1GK2NL b - 33"}
{"id":"9WLmxmiB","rated":true,"variant":"standard","perf":"realTime","createdAt":1673553299064,"lastMoveAt":1673553615438,"status":"resign","players":{"sente":{"user":{"name":"Dr-Alaakour","id":"dr-alaakour"},"rating":1806,"ratingDiff":5},"gote":{"user":{"name":"$username","patron":true,"id":"${username.toLowerCase()}"},"rating":1772,"ratingDiff":-5}},"winner":"sente","clock":{"initial":180,"increment":0,"byoyomi":0,"periods":1,"totalTime":180},"lastSfen":"ls1gk2n1/6gsl/1r2ppb1p/1ppp2pp1/p4P2P/1P2P1PP1/PSP+n2G1L/R6S1/LNBGK2N1 w p 46"}
''';

String mockAccountOngoingGamesResponse() => '''
{
  "nowPlaying": [
    {
      "gameId": "rCRw1AuO",
      "fullId": "rCRw1AuOvonq",
      "color": "gote",
      "sfen": "l1g1k2n1/1s1r3sl/4ppbgp/1ppp2pp1/p4P2P/1P2+n1PP1/P1P3NGL/SBRG3S1/LN2K4 b 2p 61",
      "hasMoved": true,
      "isMyTurn": false,
      "lastMove": "1f1e",
      "opponent": {
        "id": "philippe",
        "rating": 1790,
        "username": "Philippe"
      },
      "perf": "correspondence",
      "rated": false,
      "secondsLeft": 1209600,
      "source": "friend",
      "variant": {
        "key": "standard",
        "name": "Standard"
      }
    }
  ]
}
''';

/// Mock server response for /tournament/featured endpoint.
const mockFeaturedTournamentsResponse = '''
{
  "featured": [
    {
      "id": "AbCdEfGh",
      "fullName": "Hourly Blitz Arena",
      "clock": {"limit": 300, "increment": 0, "byoyomi": 0, "periods": 1},
      "rated": true,
      "createdBy": "lishogi",
      "system": "arena",
      "minutes": 57,
      "perf": {"key": "realTime", "name": "Shogi", "icon": "C"},
      "schedule": {"freq": "hourly", "speed": "blitz"},
      "variant": {"key": "standard", "name": "Standard"},
      "startsAt": 1700000000000,
      "finishesAt": 1700003420000,
      "nbPlayers": 100,
      "status": 20
    }
  ]
}
''';
