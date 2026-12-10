import 'package:shared_preferences/shared_preferences.dart';

class TopicLastOpened {
  const TopicLastOpened({required this.topicId, required this.openedAt});

  final String topicId;
  final DateTime openedAt;
}

class TopicStudyRepository {
  TopicStudyRepository(this._prefs);

  static const _prefix = 'topic_studied_';
  static const _lastOpenedTopicKey = 'topic_last_opened_id';
  static const _lastOpenedAtKey = 'topic_last_opened_at';

  final SharedPreferences _prefs;

  TopicLastOpened? get lastOpened {
    final topicId = _prefs.getString(_lastOpenedTopicKey);
    final openedAtMs = _prefs.getInt(_lastOpenedAtKey);
    if (topicId == null || openedAtMs == null) return null;
    return TopicLastOpened(
      topicId: topicId,
      openedAt: DateTime.fromMillisecondsSinceEpoch(openedAtMs),
    );
  }

  Future<void> recordLastOpened(String topicId) async {
    await _prefs.setString(_lastOpenedTopicKey, topicId);
    await _prefs.setInt(
      _lastOpenedAtKey,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  bool isStudied(String topicId) => _prefs.getBool('$_prefix$topicId') ?? false;

  Future<void> markStudied(String topicId) async {
    await _prefs.setBool('$_prefix$topicId', true);
  }

  Future<void> unmarkStudied(String topicId) async {
    await _prefs.remove('$_prefix$topicId');
  }

  List<String> studiedTopicIds() {
    return _prefs
        .getKeys()
        .where((k) => k.startsWith(_prefix) && (_prefs.getBool(k) ?? false))
        .map((k) => k.substring(_prefix.length))
        .toList();
  }
}
