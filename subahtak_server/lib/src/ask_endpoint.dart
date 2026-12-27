import 'dart:convert';
import 'dart:io';

import 'package:serverpod/serverpod.dart';

import 'engine/ask.dart';

/// Questions about heaters, angithis and fresh air, answered word for word from the checked documents.
class AskEndpoint extends Endpoint {
  static final _knowledge = Knowledge.read(Directory('web/knowledge'));

  /// The answer with its sources, as JSON. `lang` is `hi` or `en`, or null to follow the question.
  Future<String> ask(Session session, String question, String? lang) async =>
      jsonEncode(_knowledge.answer(question, lang));
}
