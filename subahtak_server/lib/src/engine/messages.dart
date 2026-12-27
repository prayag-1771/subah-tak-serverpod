/// Every sentence Subah Tak speaks or shows, in Hindi and English. Fixed templates: no AI model writes them.
library;

typedef Message = ({String hi, String en});

const _ist = 19800000; // India has one clock, five and a half hours ahead, all year

/// Rounded to five minutes: the forecast is an estimate, so it never pretends to the minute.
({int h, int m}) _clock(num ms) {
  const step = 5 * 60000;
  final d = DateTime.fromMillisecondsSinceEpoch(((ms / step) + 0.5).floor() * step + _ist, isUtc: true);
  return (h: d.hour, m: d.minute);
}

String clockEn(num ms) {
  final (:h, :m) = _clock(ms);
  return '${h % 12 == 0 ? 12 : h % 12}:${'$m'.padLeft(2, '0')} ${h < 12 ? 'AM' : 'PM'}';
}

String clockHi(num ms) {
  final (:h, :m) = _clock(ms);
  final part = switch (h) {
    < 4 => 'रात',
    < 12 => 'सुबह',
    < 16 => 'दोपहर',
    < 19 => 'शाम',
    _ => 'रात',
  };
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return m == 0 ? '$part $h12 बजे' : '$part $h12 बजकर $m मिनट';
}

const _heaterHi = {'gas-heater': 'गैस हीटर', 'angithi': 'अंगीठी', 'off': 'हीटर'};
const _heaterEn = {'gas-heater': 'gas heater', 'angithi': 'angithi', 'off': 'heater'};

abstract final class Say {
  static Message bedtime(num at, String heater, String cause) => cause == 'oxygen'
      ? (
          hi: 'आज रात इस बंद कमरे में ${clockHi(at)} से ही ऑक्सीजन ख़तरनाक हद तक कम हो सकती है। सोने से पहले खिड़की थोड़ी खोल दीजिए, या ${_heaterHi[heater]} बंद करके कमरे से बाहर रख दीजिए।',
          en: 'Tonight, with this room shut, its oxygen could fall to a dangerous level as early as ${clockEn(at)}. Before you sleep, open the window a little, or switch the ${_heaterEn[heater]} off and keep it outside the room.',
        )
      : (
          hi: 'इस कमरे की हवा आज लगभग ${clockHi(at)} तक ज़हरीली हो सकती है। सोने से पहले खिड़की थोड़ी खोल दीजिए, या ${_heaterHi[heater]} बंद करके कमरे से बाहर रख दीजिए।',
          en: "Tonight this room's air could turn poisonous by about ${clockEn(at)}. Before you sleep, open the window a little, or switch the ${_heaterEn[heater]} off and keep it outside the room.",
        );

  static const Message safeTonight = (
    hi: 'अच्छी ख़बर: अभी के हिसाब से आज रात यह कमरा सुरक्षित रहना चाहिए। फिर भी हीटर जलाकर कमरा पूरी तरह बंद मत कीजिए।',
    en: 'Good news: as things stand, this room should stay safe tonight. Still, never seal the room completely with a heater on.',
  );

  static Message alarm(String heater) => (
    hi: 'जागिए! कमरे की हवा ख़तरनाक हो गई है। अभी खिड़की और दरवाज़ा खोलिए, ${_heaterHi[heater]} बंद कीजिए और कमरे से बाहर निकलिए।',
    en: 'Wake up! The air in this room has turned dangerous. Open the window and door now, switch off the ${_heaterEn[heater]} and get out of the room.',
  );

  static Message family(String person) => (
    hi: '$person के कमरे की हवा ख़तरनाक स्तर पर पहुँच गई है और कमरे से अभी तक कोई जवाब नहीं आया। कृपया उन्हें तुरंत फ़ोन कीजिए।',
    en: "The air in $person's room has reached a dangerous level and nobody in the room has responded yet. Please call them right now.",
  );

  static Message neighbour(String person) => (
    hi: 'कृपया अभी $person का दरवाज़ा खटखटाइए। उनके कमरे की हवा ख़राब हो गई है और वे जवाब नहीं दे रहे।',
    en: "Please knock on $person's door right now. The air in their room has turned bad and they are not responding.",
  );

  static Message allClear(String person) => (
    hi: 'राहत की बात: $person के कमरे की हवा फिर से साफ़ है।',
    en: "Relief: the air in $person's room is clean again.",
  );
}
