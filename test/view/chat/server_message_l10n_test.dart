import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/l10n/l10n_en.dart';
import 'package:lichess_mobile/src/model/chat/chat_message.dart';
import 'package:lichess_mobile/src/view/chat/server_message_l10n.dart';

void main() {
  final l10n = AppLocalizationsEn();

  String translate(String text) => serverMessageL10n(l10n, ServerMessage.tryParse(text)!);

  test('translates the messages of the server', () {
    expect(translate('key:takebackPropositionAccepted::false'), 'Takeback accepted');
    expect(translate('key:rematchOfferSent:'), 'Rematch offer sent');
    expect(translate('key:xGetsNbMoreSeconds:sente:false:15'), 'Sente gets 15 more seconds');
    expect(translate('key:xGetsNbMoreSeconds:gote:true:15'), 'Uwate gets 15 more seconds');
    expect(translate('key:xGetsMoreTime:gote:false'), 'Gote gets more time');
  });

  test('makes an unknown key readable', () {
    expect(translate('key:gameResumed::false'), 'Game resumed');
  });

  test('leaves plain text alone', () {
    expect(ServerMessage.tryParse('Good game'), isNull);
  });
}
