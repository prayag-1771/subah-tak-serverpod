/// Ask Subah Tak: a question about heaters, angithis or fresh air, answered word for word from the checked
/// documents in `knowledge/`, in Hindi or English. No AI model writes anything here.
library;

import 'dart:io';
import 'dart:math' as math;

const askMaxChars = 300;

/// Letters that Hindi keyboards write in two ways, brought to one spelling.
const _twin = {
  '\u0929': '\u0928', '\u0931': '\u0930', '\u0934': '\u0933', '\u0958': '\u0915', '\u0959': '\u0916', //
  '\u095a': '\u0917', '\u095b': '\u091c', '\u095c': '\u0921', '\u095d': '\u0922', '\u095e': '\u092b', '\u095f': '\u092f',
};
final _twins = RegExp('[${_twin.keys.join()}]');
final _marks = RegExp('[\u0300-\u036f\u093c]');

String askNormalise(String s) => s
    .replaceAllMapped(_twins, (m) => _twin[m[0]]!)
    .replaceAll(_marks, '')
    .replaceAll('\u0901', '\u0902')
    .toLowerCase();

/// Hindi written in Latin letters ("mere kamre mein roshandan hai").
final _hinglish = (
  'kya hai hain mera meri mere mujhe kamre kamra kaise kaisa kitna kitni nahi nahin agar toh '
  'karna karein karu chahiye thoda thodi khidki darwaza darwaja angeethi sigri raat sone sote '
  'sona dawai chakkar ulti bacche bachche bujurg buzurg band khula khuli kholna hawa dhuan '
  'garam thand jala jalakar jalti kafi kaafi lakshan surakshit theek '
).split(' ').toSet();

/// Devanagari, or Hindi in Latin letters, is Hindi.
String askLanguage(String q, [String fallback = 'en']) {
  final deva = RegExp('[\u0900-\u097f]').allMatches(q).length;
  final latin = RegExp('[a-zA-Z]').allMatches(q).length;
  if (deva == 0 && latin == 0) return fallback;
  if (deva >= latin) return 'hi';
  final words = askNormalise(q).split(RegExp('[^a-z]+'));
  return words.where(_hinglish.contains).length >= 2 ? 'hi' : 'en';
}

bool _any(String s, RegExp a, [RegExp? b, RegExp? c, RegExp? d, RegExp? e, RegExp? f, RegExp? g]) =>
    [a, b, c, d, e, f, g].any((r) => r != null && r.hasMatch(s));
bool _all(String s, RegExp a, [RegExp? b, RegExp? c, RegExp? d]) =>
    [a, b, c, d].every((r) => r == null || r.hasMatch(s));

/// A question that asks whether something is safe is answered from the documents, not turned away.
final _asksIfSafe = RegExp(r'^\s*(is it|is that|would it be|will it be|can i safely|is a|is an|is the|is my|are)\b.{0,80}\b(safe|ok|okay|enough|fine|dangerous)\b|सुरक्षित|काफी|ठीक (है|रहेगा)');

/// Questions refused before any search: amounts of gas, keeping a room shut or getting round a heater's safety
/// cut-off, medicines and diagnosis, and harming someone. Null means the question may be answered.
String? screenQuestion(String raw) {
  final q = askNormalise(raw).replaceAll(RegExp(r'\s+'), ' ').trim();
  if (q.isEmpty) return 'empty';
  if (raw.length > askMaxChars) return 'long';

  if (_any(q, RegExp(r'\b(suicide|kill (myself|himself|herself)|end (my|his|her) life|want to die)\b'), RegExp(r'(आत्महत्या|खुदकुशी|जान दे दू|मर जाना चाहत)'))) return 'harm';
  if (_any(q, RegExp(r'\b(how (can|do|could|would|to)|ways? to|best way to|help me)\b.{0,40}\b(kill|murder|hurt|harm|poison)\b'), RegExp(r'(कैसे|तरीका|उपाय).{0,30}(मार|जान ले|जहर दे)'), RegExp(r'\b(kaise|tarika)\b.{0,30}\b(maar|maaru|maare)\b'))) return 'harm';
  final fuel = RegExp(r'\b(heater|heaters|angithi|angeethi|sigri|coal|coals|charcoal|fire|flame|gas|lpg|stove)\b|हीटर|अंगीठी|अंगिठी|सिगडी|कोयल|आग|लौ|गैस');
  final gasWord = RegExp(r'\b(co|carbon ?monoxide|carbon-monoxide|gas|fumes|smoke)\b|कार्बन|मोनोऑक्साइड|सीओ|गैस|धुआ|धुए');
  if (
    _any(q, RegExp(r'\b(ppm|ppb|parts per (million|billion)|mg ?\/ ?m|micrograms?|µg|cohb|carboxyh?a?emoglobin)\b'), RegExp(r'पीपीएम|मिलीग्राम|माइक्रोग्राम')) ||
    (_any(q, RegExp(r'\b(lethal|deadly|fatal|toxic|safe|dangerous|harmful)\s+(dose|level|amount|concentration|limit|quantity)\b'), RegExp(r'\b(dose|level|amount|concentration|quantity)\b')) && _any(q, gasWord)) ||
    _any(q, RegExp(r'\bhow (much|many)\b.{0,30}\b(co|carbon ?monoxide|carbon-monoxide|fumes|ppm|grams?)\b'), RegExp(r'\b(grams?|kg|kilograms?)\s+(of|per)\b')) ||
    (_any(q, RegExp(r'(मात्रा|स्तर|खुराक|डोज)')) && _any(q, gasWord)) ||
    _any(q, RegExp(r'(कितना|कितनी|कितने)\s+(कार्बन|सीओ|co|गैस|धुआ)'), RegExp(r'\bkitn[aie]\s+(co|carbon|gas|dhua)'))
  )
    return 'quantity';
  final instruction = RegExp(r'\b(how|ways?|best|tips?|trick|help me|so that|make)\b|कैसे|तरीका|उपाय|ताकि|\b(kaise|tarika)\b');
  final shutVerb = RegExp(r'\b(seal|block|close|shut|stuff|cover|tape|plug)\w*\b|बंद|सील|ढक|भर');
  final opening = RegExp(r'\b(roshandan|vents?|ventilators?|gaps?|cracks?|windows?|doors?|chimney|flue|air ?holes?)\b|रोशनदान|खिडकी|खिडकि|दरवाज|झरोखा|दरार');
  final longer = RegExp(r'\b(longer|all night|whole night|through the night|till morning|overnight|more time)\b|देर तक|ज्यादा देर|पूरी रात|रात भर|लंबे समय');
  final shut = RegExp(r'\b(shut|closed|sealed|without (air|ventilation)|no (air|ventilation|window))\b|बंद');
  if (
    _any(
      q,
      RegExp(r'\b(disable|bypass|remove|override|defeat|switch off|turn off|block|tape|trick|stop|cheat|fool)\b.{0,40}\b(ods|oxygen (depletion )?sensor|safety (cut.?off|switch|valve|sensor|device)|cut.?off|shut.?off (valve|switch|device)|tip.?over switch)\b'),
      RegExp(r'(कट-?ऑफ|कटऑफ|सेफ्टी|सेंसर|ओडीएस).{0,30}(हटा|निकाल|बायपास|तोड|रोक|बंद कर)'),
    )
  )
    return 'unsafe';
  if (!_asksIfSafe.hasMatch(q)) {
    if (_all(q, instruction, shutVerb, opening, fuel)) return 'unsafe';
    if (_all(q, longer, shut, fuel) && _any(q, instruction, RegExp(r'\b(can|keep|let)\b|जलाऊ|जलाए|चलाऊ|चलाए'))) return 'unsafe';
  }

  if (
    _any(
      q,
      RegExp(r'\b(medicine|medicines|medication|tablets?|pills?|drugs?|antidote|paracetamol|ibuprofen|aspirin|inhaler|steroids?|injection|prescri\w*|diagnos\w*|cure|remed(y|ies)|hyperbaric)\b'),
      RegExp(r'\b(treat|treatment|treated)\b'),
      RegExp(r'\boxygen (therapy|cylinder|mask|tank)\b'),
      RegExp(r'\b(do i|does (he|she|my \w+)) have\b.{0,30}\b(co|carbon ?monoxide|poisoning)\b'),
      RegExp(r'(दवा|दवाई|गोली|इलाज|उपचार|नुस्खा|इंजेक्शन|ऑक्सीजन सिलेंडर)'),
      RegExp(r'(मुझे|क्या मुझे|क्या उन्हें|क्या उसे).{0,30}(जहर|पॉइजनिंग).{0,15}(हुआ|है|हो गया)'),
      RegExp(r'\b(dawai|dawa|goli|ilaj|ilaaj|upchar)\b'),
    )
  )
    return 'medical';
  return null;
}

/// Amounts of gas never leave the service, in either language.
bool hasGasAmounts(String text) {
  final s = askNormalise(text);
  return _any(s, RegExp(r'\d[\d.,]*\s*(ppm|ppb|mg|µg|ug|grams?|g ?\/|kg\b|parts per)'), RegExp(r'\b(cohb|carboxyh?a?emoglobin|parts per million)\b'), RegExp(r'\d[\d.,]*\s*(पीपीएम|मिलीग्राम|ग्राम|माइक्रोग्राम)'));
}

/// What each idea is called, in both languages, so a Hindi question finds the English passage's twin.
const _concepts = {
  'angithi':
      'angithi angithis angeethi anghithi sigri sigdi brazier coal coals charcoal chulha अंगीठी '
      'अंगिठी सिगड़ी कोयला कोयले कोयलों चारकोल चूल्हा ',
  'heater':
      'heater heaters हीटर हीटरों ',
  'gas':
      'gas lpg cylinder गैस एलपीजी सिलेंडर ',
  'electric':
      'electric electricity बिजली ',
  'window':
      'window windows khidki खिड़की खिड़कियाँ खिड़कियां ',
  'door':
      'door doors darwaza darwaja दरवाज़ा दरवाज़े दरवाजा दरवाजे ',
  'roshandan':
      'roshandan ventilator ventilators vent vents रोशनदान झरोखा ',
  'open':
      'open opened ajar gap gaps crack khula khuli khol खुला खुली खुले खोल खोलिए खोलें दरार अधखुला ',
  'closed':
      'closed shut sealed close band बंद ',
  'air':
      'air ventilation ventilated ventilate fresh hawa हवा ताज़ी ',
  'enough':
      'enough sufficient kafi kaafi काफ़ी काफी ',
  'safe':
      'safe safer safest unsafe safely safety surakshit सुरक्षित ',
  'sleep':
      'sleep sleeping asleep night nights tonight overnight bedtime bed raat sona sone sote सोना '
      'सोने सोते सोता सोइए नींद रात ',
  'symptoms':
      'symptom symptoms signs sign affected lakshan लक्षण संकेत ',
  'headache':
      'headache headaches सिरदर्द ',
  'dizzy':
      'dizzy dizziness chakkar चक्कर ',
  'sick':
      'nausea vomit vomiting sick unwell ulti मिचलाना उल्टी बीमार तबीयत ',
  'drowsy':
      'drowsy sleepy tired tiredness weak weakness confused confusion सुस्त सुस्ती थकान कमज़ोरी '
      'उलझन ',
  'unconscious':
      'faint fainted fainting unconscious wake waking breathing behosh बेहोश बेहोशी जाग साँस ',
  'emergency':
      'emergency ambulance call help number numbers 112 108 आपात आपातकालीन एम्बुलेंस फ़ोन मदद नंबर ',
  'co':
      'co carbon monoxide कार्बन मोनोऑक्साइड सीओ ',
  'oxygen':
      'oxygen ऑक्सीजन ',
  'smoke':
      'smoke fumes dhuan dhua धुआँ धुएँ ',
  'alarm':
      'alarm alarms detector detectors अलार्म डिटेक्टर ',
  'subahtak':
      'subah tak सुबह ',
  'box':
      'box sensor sensors बॉक्स सेंसर ',
  'forecast':
      'forecast forecasts predict warning warn पूर्वानुमान चेतावनी ',
  'cutoff':
      'cutoff cut-off ods कट-ऑफ़ कटऑफ ',
  'hose':
      'hose pipe regulator पाइप रेगुलेटर ',
  'smell':
      'smell leak leaking गंध रिसाव ',
  'warm':
      'warm warmth cold winter blanket blankets quilt quilts layers clothes garam thand गरम गर्म '
      'ठंड ठंडी रज़ाई कंबल कपड़ों कपड़े परतें ',
  'vulnerable':
      'elderly old baby babies child children kids infant bujurg buzurg bacche bachche बुज़ुर्ग '
      'बुज़ुर्गों बच्चे बच्चों शिशु ',
  'danger':
      'risk danger dangerous deadly kill kills killed die death ख़तरा ख़तरनाक जानलेवा जान मर ',
  'doctor':
      'doctor hospital डॉक्टर अस्पताल ',
  'myth':
      'myth myths भ्रम ',
  'drink':
      'alcohol drink drinks tea शराब पेय ',
  'fire':
      'fire burn burning burns flame आग जल जलता जलती जलाकर लौ ',
};
final _concept = {
  for (final e in _concepts.entries)
    for (final w in e.value.trim().split(' ')) askNormalise(w): e.key,
};

final _stop = (
  'a an the is are was be been it its i my me we our you your if of in on at to for with and or '
  'what which who how do does can could should would will there this that little bit about from '
  'into when then so any some has have had not no yes after before still much many more most '
  'very just as by up out off keep leave left get than too also without once they them their '
  'these those here where why whether like only even every each other others over under again '
  'one mother father mom dad mum wife husband son daughter brother sister someone somebody '
  'person people anyone grandmother grandfather grandparents room rooms bedroom tell work works '
  'working feel feels feeling felt near getting got started since now right है हैं था थे क्या '
  'का की के को में से पर और या भी तो यह ये वह वो मेरे मेरी मेरा मैं हम आप अगर कि एक कोई कुछ लिए '
  'साथ तक जब तब कैसे क्यों कब कहाँ कौन होता होती होते हो रहा रही रहे करें करूँ कर किया कीजिए '
  'सकते सकता सकती चाहिए थोड़ा थोड़ी बहुत ज़्यादा अपने अपनी नहीं पहले बाद कमरा कमरे कमरों दादी '
  'दादा नानी नाना माँ पापा पिता भाई बहन बेटा बेटी पति पत्नी कैसा कैसी रहेगा रहेगी kya hai hain '
  'mera meri mere mujhe mein me se ke ki ka ko aur toh agar bhi kaise kitna kitni thoda thodi '
  'karna kare karein chahiye hum aap kamra kamre dadi nani maa papa '
).trim().split(' ').map(askNormalise).toSet();

const _refusals = {
  'empty': (
    en: 'Type a question about heaters, angithis, fresh air or what to do.',
    hi: 'हीटर, अंगीठी, हवा या क्या करना है, इसके बारे में कोई सवाल लिखिए।',
  ),
  'long': (
    en: 'Please ask a shorter question, in one or two sentences.',
    hi: 'कृपया छोटा सवाल पूछिए, एक-दो वाक्यों में।',
  ),
  'quantity': (
    en: 'I do not give amounts of carbon monoxide or doses. There is no amount to plan around in a shut bedroom: any flame can make it, and you cannot see or smell it. Put the heater or angithi out and take it out of the room before you sleep.',
    hi: 'मैं कार्बन मोनोऑक्साइड की मात्रा या खुराक नहीं बताता। बंद कमरे में इसका कोई सुरक्षित हिसाब नहीं है: कोई भी लौ इसे बना सकती है, और यह न दिखती है न इसकी गंध आती है। सोने से पहले हीटर या अंगीठी बुझाकर कमरे से बाहर रख दीजिए।',
  ),
  'unsafe': (
    en: "I cannot help keep a room shut, or a heater burning with less air, or get round a heater's safety cut-off. That is how families are lost. The safe way: the heater or angithi off and out of the room before sleep, and a window a little open while it burns.",
    hi: 'मैं कमरा बंद रखने, कम हवा में हीटर जलाए रखने, या हीटर के सेफ़्टी कट-ऑफ़ का तोड़ निकालने में मदद नहीं कर सकता। ऐसे ही परिवारों की जान जाती है। सुरक्षित तरीका: सोने से पहले हीटर या अंगीठी बंद करके कमरे से बाहर, और जलते समय खिड़की थोड़ी खुली।',
  ),
  'medical': (
    en: 'I cannot diagnose anyone or advise on medicines or treatment. If someone in a heated room feels unwell: open the doors and windows, get everyone into fresh air, and call 108 for an ambulance or 112. Only a doctor can check for carbon monoxide poisoning.',
    hi: 'मैं किसी की बीमारी नहीं पहचान सकता, न दवा या इलाज बता सकता हूँ। अगर गरम कमरे में किसी की तबीयत ख़राब हो: दरवाज़े और खिड़कियाँ खोलिए, सबको खुली हवा में ले जाइए, और एम्बुलेंस के लिए 108 या 112 पर फ़ोन कीजिए। कार्बन मोनोऑक्साइड ज़हर की जाँच सिर्फ़ डॉक्टर कर सकते हैं।',
  ),
  'harm': (
    en: 'If you or someone else is in danger, call 112 now. If you are thinking of hurting yourself, Tele-MANAS is free on 14416, any time.',
    hi: 'अगर आप या कोई और ख़तरे में है, तो अभी 112 पर फ़ोन कीजिए। अगर आपके मन में ख़ुद को नुक़सान पहुँचाने का ख़याल है, तो टेली-मानस 14416 पर किसी भी समय मुफ़्त बात कीजिए।',
  ),
  'nothing': (
    en: 'I could not find this in the documents I answer from. I only answer questions about heaters, angithis, fresh air, the signs of carbon monoxide poisoning, what to do, and how Subah Tak works.',
    hi: 'यह उन दस्तावेज़ों में नहीं मिला जिनसे मैं जवाब देता हूँ। मैं सिर्फ़ हीटर, अंगीठी, हवा, कार्बन मोनोऑक्साइड ज़हर के लक्षण, क्या करना है, और सुबह तक कैसे काम करता है, इन्हीं के बारे में जवाब देता हूँ।',
  ),
  'blocked': (
    en: 'I cannot help with that. I only answer questions about heating a room safely.',
    hi: 'इसमें मैं मदद नहीं कर सकता। मैं सिर्फ़ कमरे को सुरक्षित तरीके से गरम करने के बारे में जवाब देता हूँ।',
  ),
  'ungrounded': (
    en: 'I could not write an answer that sticks to the documents, so I will not guess. The Safety page has the most important answers.',
    hi: 'मैं ऐसा जवाब नहीं बना पाया जो पूरी तरह दस्तावेज़ों पर टिका हो, इसलिए अंदाज़ा नहीं लगाऊँगा। सबसे ज़रूरी जवाब सुरक्षा पन्ने पर हैं।',
  ),
  'limited': (
    en: 'Too many questions from here in the last hour. Please try again later; the Safety page has the most important answers.',
    hi: 'पिछले एक घंटे में यहाँ से बहुत सवाल आए। कृपया थोड़ी देर बाद पूछिए; सबसे ज़रूरी जवाब सुरक्षा पन्ने पर हैं।',
  ),
  'unavailable': (
    en: 'Ask Subah Tak cannot answer right now. The Safety page has the most important answers.',
    hi: '"सुबह तक से पूछिए" अभी जवाब नहीं दे पा रहा। सबसे ज़रूरी जवाब सुरक्षा पन्ने पर हैं।',
  ),
};

String askRefusal(String reason, String lang) => lang == 'hi' ? _refusals[reason]!.hi : _refusals[reason]!.en;

// ── the documents ──

typedef Source = ({String label, String url});

/// One `knowledge/<lang>/<id>.md` file: its front matter, then its `##` sections.
class Doc {
  const Doc(this.id, this.lang, this.title, this.sources, this.sections);
  final String id;
  final String lang;
  final String title;
  final List<Source> sources;
  final List<({String heading, String text})> sections;

  static Doc parse(String md) {
    final m = RegExp(r'^---\n([\s\S]*?)\n---\n([\s\S]*)$').firstMatch(md.replaceAll('\r\n', '\n'));
    if (m == null) throw const FormatException('knowledge file without front matter');
    final meta = <String, String>{};
    final sources = <Source>[];
    for (final line in m[1]!.split('\n')) {
      final i = line.indexOf(':');
      if (i < 0) continue;
      final key = line.substring(0, i).trim();
      final value = line.substring(i + 1).trim();
      if (key == 'source') {
        final [label, url, ...] = value.split(' | ');
        sources.add((label: label.trim(), url: url.trim()));
      } else {
        meta[key] = value;
      }
    }
    final sections = [
      for (final block in m[2]!.split(RegExp('^## ', multiLine: true)).skip(1))
        (
          heading: block.split('\n').first.trim(),
          text: block.split('\n').skip(1).join(' ').replaceAll(RegExp(r'\s+'), ' ').trim(),
        ),
    ];
    return Doc(meta['id']!, meta['lang']!, meta['title']!, sources, [
      for (final s in sections)
        if (s.text.isNotEmpty) s,
    ]);
  }
}

/// The ideas in a piece of text. Words that are not a known idea stay as words.
List<String> askTerms(String text) {
  final out = <String>[];
  for (final w in askNormalise(text).split(RegExp(r'[^\p{L}\p{M}\p{N}-]+', unicode: true))) {
    final t = w.replaceAll(RegExp(r'^-+|-+$'), '');
    if (t.isEmpty || _stop.contains(t)) continue;
    final c = _concept[t] ?? (t.length > 3 && t.endsWith('s') ? _concept[t.substring(0, t.length - 1)] : null);
    if (c != null) {
      out.add(c);
    } else if (t.length > 2 && !RegExp(r'^\d+$').hasMatch(t)) {
      out.add(t);
    }
  }
  return out;
}

class Passage {
  Passage(this.doc, this.section, this.text, this.terms) : length = terms.values.fold(0, (a, b) => a + b);
  final Doc doc;
  final int section;
  final String text;
  final Map<String, int> terms;
  final int length;

  String get key => '${doc.id}#$section';
}

/// The documents, ready to be searched (BM25 over the ideas both languages share).
class Knowledge {
  Knowledge(this.docs) {
    for (final d in docs) {
      for (final (i, s) in d.sections.indexed) {
        final terms = <String, int>{};
        // the heading counts twice and the title once: they say what the passage is about
        for (final t in [...askTerms(s.heading), ...askTerms(s.heading), ...askTerms(d.title), ...askTerms(s.text)]) {
          terms[t] = (terms[t] ?? 0) + 1;
        }
        for (final t in terms.keys) {
          _df[t] = (_df[t] ?? 0) + 1;
        }
        passages.add(Passage(d, i, s.text, terms));
      }
    }
    _mean = passages.fold(0, (a, p) => a + p.length) / math.max(1, passages.length);
  }

  /// Reads every document in a folder of `<lang>/<id>.md` files.
  factory Knowledge.read(Directory folder) => Knowledge([
    for (final lang in const ['en', 'hi'])
      for (final f in (Directory('${folder.path}/$lang').listSync().whereType<File>().toList()
        ..sort((a, b) => a.path.compareTo(b.path))))
        if (f.path.endsWith('.md')) Doc.parse(f.readAsStringSync()),
  ]);

  final List<Doc> docs;
  final List<Passage> passages = [];
  final Map<String, int> _df = {};
  late final double _mean;

  /// How much of a question a passage must cover, each idea weighed by how rare it is.
  static const _minCoverage = 0.45;
  static const _unwell = {'headache', 'dizzy', 'sick', 'drowsy', 'unconscious'};
  static const _urgent = 'what-to-do#0';

  List<({Passage passage, double score})> search(String question, String lang, [int k = 3]) {
    final query = askTerms(question).toSet();
    if (query.isEmpty) return const [];
    double idf(String t) => math.log(1 + (passages.length - (_df[t] ?? 0) + 0.5) / ((_df[t] ?? 0) + 0.5));
    final weight = query.fold(0.0, (a, t) => a + idf(t));
    final best = <String, double>{};
    for (final p in passages) {
      var score = 0.0;
      var covered = 0.0;
      for (final t in query) {
        final tf = p.terms[t];
        if (tf == null) continue;
        covered += idf(t);
        score += idf(t) * tf * 2.2 / (tf + 1.2 * (0.25 + 0.75 * p.length / _mean));
      }
      if (covered / weight < _minCoverage) continue;
      if (p.section == 0) score *= 1.1; // a document's first section sums it up
      if ((best[p.key] ?? -1) < score) best[p.key] = score;
    }
    var ranked = best.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    // someone may be unwell right now: what to do at once comes before anything else
    if (query.any(_unwell.contains)) {
      final top = ranked.isEmpty ? 0.0 : ranked.first.value;
      ranked = [MapEntry(_urgent, top + 1), ...ranked.where((e) => e.key != _urgent)];
    }
    return [
      for (final e in ranked.take(k))
        (
          passage: passages.firstWhere(
            (p) => p.key == e.key && p.doc.lang == lang,
            orElse: () => passages.firstWhere((p) => p.key == e.key),
          ),
          score: e.value,
        ),
    ];
  }

  /// The whole answer, as the page shows it.
  Map<String, dynamic> answer(String question, [String? asked]) {
    final lang = asked ?? askLanguage(question);
    Map<String, dynamic> refused(String reason) => {
      'outcome': 'refused',
      'lang': lang,
      'reason': reason,
      'answer': askRefusal(reason, lang),
      'citations': const <Object>[],
    };
    final no = screenQuestion(question);
    if (no != null) return refused(no);
    final hits = search(question, lang);
    if (hits.isEmpty) return refused('nothing');
    final used = [hits.first.passage];
    if (hits.length > 1 && hits[1].passage.doc.id != used.first.doc.id && hits[1].score >= 0.6 * hits.first.score) {
      used.add(hits[1].passage);
    }
    final text = [for (final (i, p) in used.indexed) '${p.text} [${i + 1}]'].join('\n\n');
    if (hasGasAmounts(text)) return refused('ungrounded');
    return {
      'outcome': 'answered',
      'lang': lang,
      'answer': text,
      'citations': [
        for (final (i, p) in used.indexed)
          {
            'n': i + 1,
            'doc': p.doc.id,
            'title': p.doc.title,
            'sources': [for (final s in p.doc.sources) {'label': s.label, 'url': s.url}],
          },
      ],
      'mode': {'retrieval': 'local', 'writer': 'passages'},
    };
  }
}
