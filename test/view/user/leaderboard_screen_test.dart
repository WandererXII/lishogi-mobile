import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/view/user/leaderboard_screen.dart';

import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

final client = MockClient((request) {
  if (request.url.path == '/player') {
    return mockResponse(leaderboardResponse, 200);
  }
  return mockResponse('', 404);
});

void main() {
  group('LeaderboardScreen', () {
    testWidgets('meets accessibility guidelines', (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();

      final app = await makeTestProviderScopeApp(
        tester,
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
        home: const LeaderboardScreen(),
      );

      await tester.pumpWidget(app);

      await tester.pump(const Duration(milliseconds: 200));

      // TODO find why it fails on android
      // await meetsTapTargetGuideline(tester);

      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      if (debugDefaultTargetPlatformOverride == TargetPlatform.android) {
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
      handle.dispose();
    }, variant: kPlatformVariant);
  });
}

const leaderboardResponse = '''
{"realTime":[{"id":"penguingim1","username":"penguingim1","perfs":{"realTime":{"rating":3302,"progress":10}},"title":"PRO","patron":true},{"id":"arm-777777","username":"ARM-777777","perfs":{"realTime":{"rating":3145,"progress":8}},"title":"PRO"},{"id":"hooligan64","username":"Hooligan64","perfs":{"realTime":{"rating":3131,"progress":7}},"title":"PRO"},{"id":"muisback","username":"muisback","perfs":{"realTime":{"rating":3123,"progress":28}},"title":"PRO","patron":true},{"id":"night-king96","username":"Night-King96","perfs":{"realTime":{"rating":3122,"progress":-14}},"title":"PRO","patron":true},{"id":"svodmevko","username":"SVODMEVKO","perfs":{"realTime":{"rating":3119,"progress":4}},"title":"PRO"},{"id":"shant7777777","username":"Shant7777777","perfs":{"realTime":{"rating":3100,"progress":17}},"title":"PRO"},{"id":"sparta299","username":"Sparta299","perfs":{"realTime":{"rating":3085,"progress":21}},"title":"PRO"},{"id":"ohanyaneminshogi","username":"OhanyanEminShogi","perfs":{"realTime":{"rating":3082,"progress":-50}},"title":"LP"},{"id":"watneg","username":"Watneg","perfs":{"realTime":{"rating":3080,"progress":14}},"title":"PRO"}],
"correspondence":[{"id":"may6enexttime","username":"may6enexttime","perfs":{"correspondence":{"rating":3015,"progress":26}},"title":"PRO","patron":true},{"id":"konevlad","username":"Konevlad","perfs":{"correspondence":{"rating":3002,"progress":-10}},"title":"PRO"},{"id":"howardxue","username":"HowardXue","perfs":{"correspondence":{"rating":2965,"progress":62}}},{"id":"a-liang","username":"A-Liang","perfs":{"correspondence":{"rating":2960,"progress":32}}},{"id":"avs2000","username":"AVS2000","perfs":{"correspondence":{"rating":2959,"progress":21}},"title":"PRO","online":true},{"id":"powerfulstorm","username":"Powerfulstorm","perfs":{"correspondence":{"rating":2959,"progress":-3}}},{"id":"kelevra317","username":"Kelevra317","perfs":{"correspondence":{"rating":2954,"progress":9}},"title":"PRO"},{"id":"arm-777777","username":"ARM-777777","perfs":{"correspondence":{"rating":2952,"progress":20}},"title":"PRO"},{"id":"shant7777777","username":"Shant7777777","perfs":{"correspondence":{"rating":2951,"progress":23}},"title":"PRO"},{"id":"arseniii_nesterov","username":"Arseniii_Nesterov","perfs":{"correspondence":{"rating":2951,"progress":6}},"title":"PRO"}],
"minishogi":[{"id":"drvitman","username":"Drvitman","perfs":{"minishogi":{"rating":3062,"progress":25}},"title":"PRO","patron":true},{"id":"realdavidnavara","username":"RealDavidNavara","perfs":{"minishogi":{"rating":2943,"progress":-13}},"title":"PRO","patron":true},{"id":"drawdenied_twitch","username":"DrawDenied_Twitch","perfs":{"minishogi":{"rating":2886,"progress":9}},"title":"PRO"},{"id":"ragadingdong","username":"Ragadingdong","perfs":{"minishogi":{"rating":2869,"progress":22}}},{"id":"rakhmanov_aleksandr","username":"Rakhmanov_Aleksandr","perfs":{"minishogi":{"rating":2861,"progress":62}},"title":"PRO","patron":true},{"id":"grxbullet","username":"GRXbullet","perfs":{"minishogi":{"rating":2818,"progress":-30}},"patron":true},{"id":"think_fast_move_fast","username":"Think_Fast_Move_Fast","perfs":{"minishogi":{"rating":2801,"progress":-15}}},{"id":"vvshogili","username":"vvshogili","perfs":{"minishogi":{"rating":2789,"progress":43}},"title":"LP"},{"id":"tusxkey","username":"tusxkey","perfs":{"minishogi":{"rating":2773,"progress":6}}},{"id":"lance5500","username":"Lance5500","perfs":{"minishogi":{"rating":2771,"progress":63}},"patron":true}],
"chushogi":[{"id":"mikolka1985","username":"mikolka1985","perfs":{"chushogi":{"rating":2599,"progress":36}},"title":"PRO","patron":true},{"id":"unkreativ3","username":"Unkreativ3","perfs":{"chushogi":{"rating":2583,"progress":23}},"patron":true},{"id":"injooker","username":"InjooKer","perfs":{"chushogi":{"rating":2564,"progress":22}}},{"id":"lance5500","username":"Lance5500","perfs":{"chushogi":{"rating":2526,"progress":6}},"patron":true},{"id":"noplex","username":"Noplex","perfs":{"chushogi":{"rating":2486,"progress":32}}},{"id":"billiejoe","username":"BillieJoe","perfs":{"chushogi":{"rating":2477,"progress":-45}}},{"id":"lewton","username":"Lewton","perfs":{"chushogi":{"rating":2462,"progress":15}}},{"id":"kc6","username":"kc6","perfs":{"chushogi":{"rating":2461,"progress":-25}},"title":"LP","online":true},{"id":"cheretand","username":"Cheretand","perfs":{"chushogi":{"rating":2459,"progress":20}}},{"id":"ragehunter","username":"Ragehunter","perfs":{"chushogi":{"rating":2453,"progress":9}}}],
"annanshogi":[{"id":"blazinq","username":"Blazinq","perfs":{"annanshogi":{"rating":2590,"progress":8}},"patron":true},{"id":"aaryan_varshney","username":"aaryan_varshney","perfs":{"annanshogi":{"rating":2582,"progress":15}},"patron":true},{"id":"ohanyaneminshogi","username":"OhanyanEminShogi","perfs":{"annanshogi":{"rating":2511,"progress":-52}},"title":"LP"},{"id":"ragehunter","username":"Ragehunter","perfs":{"annanshogi":{"rating":2507,"progress":12}}},{"id":"think_fast_move_fast","username":"Think_Fast_Move_Fast","perfs":{"annanshogi":{"rating":2501,"progress":24}}},{"id":"dotaislife","username":"dotaislife","perfs":{"annanshogi":{"rating":2496,"progress":-8}}},{"id":"iliketowin69","username":"iliketowin69","perfs":{"annanshogi":{"rating":2495,"progress":-25}}},{"id":"volleybot","username":"Volleybot","perfs":{"annanshogi":{"rating":2449,"progress":17}},"online":true},{"id":"tamojerry","username":"tamojerry","perfs":{"annanshogi":{"rating":2443,"progress":14}}},{"id":"roadtofm-l","username":"RoadToFM-L","perfs":{"annanshogi":{"rating":2430,"progress":-7}}}],
"kyotoshogi":[{"id":"variantsonly","username":"VariantsOnly","perfs":{"kyotoshogi":{"rating":2706,"progress":23}},"patron":true},{"id":"crazy_eight","username":"Crazy_Eight","perfs":{"kyotoshogi":{"rating":2680,"progress":-21}}},{"id":"grxbullet","username":"GRXbullet","perfs":{"kyotoshogi":{"rating":2655,"progress":27}},"patron":true},{"id":"legiondestroyer","username":"LegionDestroyer","perfs":{"kyotoshogi":{"rating":2641,"progress":-24}}},{"id":"craze","username":"Craze","perfs":{"kyotoshogi":{"rating":2617,"progress":-25}},"title":"PRO","patron":true},{"id":"oldhas-been","username":"OldHas-Been","perfs":{"kyotoshogi":{"rating":2607,"progress":16}},"patron":true},{"id":"sportsfanatic","username":"SportsFanatic","perfs":{"kyotoshogi":{"rating":2583,"progress":12}}},{"id":"mulder00","username":"mulder00","perfs":{"kyotoshogi":{"rating":2579,"progress":-18}}},{"id":"cammie_nator","username":"Cammie_Nator","perfs":{"kyotoshogi":{"rating":2576,"progress":-30}}},{"id":"greeen_beast","username":"greeen_beast","perfs":{"kyotoshogi":{"rating":2574,"progress":-13}}}],
"checkshogi":[{"id":"zhigalko_sergei","username":"Zhigalko_Sergei","perfs":{"checkshogi":{"rating":2735,"progress":8}},"title":"PRO","patron":true,"online":true},{"id":"zubrrr","username":"Zubrrr","perfs":{"checkshogi":{"rating":2605,"progress":13}},"title":"LP"},{"id":"cheerychocolate","username":"CheeryChocolate","perfs":{"checkshogi":{"rating":2601,"progress":26}},"online":true},{"id":"realdavidnavara","username":"RealDavidNavara","perfs":{"checkshogi":{"rating":2576,"progress":0}},"title":"PRO","patron":true},{"id":"ragehunter","username":"Ragehunter","perfs":{"checkshogi":{"rating":2570,"progress":14}}},{"id":"ragadingdong","username":"Ragadingdong","perfs":{"checkshogi":{"rating":2565,"progress":1}}},{"id":"aqua_blazing","username":"Aqua_Blazing","perfs":{"checkshogi":{"rating":2531,"progress":7}}},{"id":"andrey11976","username":"Andrey11976","perfs":{"checkshogi":{"rating":2523,"progress":28}},"patron":true},{"id":"goldbart","username":"Goldbart","perfs":{"checkshogi":{"rating":2515,"progress":21}}},{"id":"uncatchable_j0e","username":"uncatchable_j0e","perfs":{"checkshogi":{"rating":2512,"progress":15}}}],
"dobutsu":[{"id":"zhigalko_sergei","username":"Zhigalko_Sergei","perfs":{"dobutsu":{"rating":2612,"progress":21}},"title":"PRO","patron":true,"online":true},{"id":"zubrrr","username":"Zubrrr","perfs":{"dobutsu":{"rating":2515,"progress":2}},"title":"LP"},{"id":"homayooont","username":"HomayooonT","perfs":{"dobutsu":{"rating":2501,"progress":-2}},"title":"PRO"},{"id":"ragadingdong","username":"Ragadingdong","perfs":{"dobutsu":{"rating":2495,"progress":24}}},{"id":"ragehunter","username":"Ragehunter","perfs":{"dobutsu":{"rating":2486,"progress":28}}},{"id":"shogi_is_life23","username":"Shogi_Is_Life23","perfs":{"dobutsu":{"rating":2483,"progress":12}}},{"id":"lion2006-45","username":"lion2006-45","perfs":{"dobutsu":{"rating":2453,"progress":14}}},{"id":"aqua_blazing","username":"Aqua_Blazing","perfs":{"dobutsu":{"rating":2435,"progress":21}}},{"id":"andrey11976","username":"Andrey11976","perfs":{"dobutsu":{"rating":2432,"progress":20}},"patron":true},{"id":"zu_cho_chi","username":"Zu_Cho_Chi","perfs":{"dobutsu":{"rating":2429,"progress":7}},"patron":true}]}
''';
