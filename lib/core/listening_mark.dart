import 'game_data.dart';
import 'learning_content/children_stories_data.dart';
import 'learning_content/poems_data.dart';
import 'learning_content/quran_data.dart';

/// One local checkpoint per child. Only routes from the bundled catalog resolve.
class ListeningMark {
  final String route;
  final int page;
  final Duration position;
  final String title;
  const ListeningMark._(this.route, this.page, this.position, this.title);

  static ListeningMark? get current => parse(GameData.listeningMark);
  static ListeningMark? parse(String value) {
    if (value.length > 160) return null;
    final parts = value.split('|');
    if (parts.length != 3) return null;
    final route = parts.first;
    final page = int.tryParse(parts[1]);
    final ms = int.tryParse(parts[2]);
    if (page == null || page < 0 || ms == null || ms < 1000 || ms > 3600000) {
      return null;
    }
    final id = route.split('/').last;
    String? title;
    if (route == '/story/$id') {
      final story = ChildrenStoriesData.getStoryById(id);
      if (story == null || page >= story.pages.length) return null;
      title = story.title;
    } else if (page == 0 && route == '/poem/$id') {
      title = PoemsData.byId(id)?.title;
    } else if (page == 0 && route == '/surah/$id') {
      title = QuranData.byId(id)?.persianName;
    }
    return title == null
        ? null
        : ListeningMark._(route, page, Duration(milliseconds: ms), title);
  }
}

class ListeningSession {
  ListeningSession(this.route, {this.page = 0});
  final String route;
  final int page;
  final int _generation = GameData.profileGeneration;
  Duration? _pending;
  Duration _saved = Duration.zero;
  bool _ended = false;

  bool _matches(ListeningMark? mark) =>
      mark?.route == route && mark?.page == page;
  Duration start(Duration? duration) {
    final mark = ListeningMark.current;
    if (mark == null || !_matches(mark)) return Duration.zero;
    if (duration != null &&
        duration > Duration.zero &&
        mark.position >= duration) {
      finish();
      return Duration.zero;
    }
    return mark.position;
  }

  void update(Duration position) {
    if (_generation != GameData.profileGeneration) return;
    _ended = false;
    _pending = position;
    if ((position - _saved).abs().inSeconds >= 5) flush();
  }

  void flush() {
    final pos = _pending;
    if (pos == null || _ended || _generation != GameData.profileGeneration) {
      return;
    }
    _saved = pos;
    _pending = null;
    if (pos.inSeconds < 1) {
      if (_matches(ListeningMark.current)) GameData.saveListeningMark('');
      return;
    }
    final encoded = '$route|$page|${pos.inMilliseconds}';
    if (ListeningMark.parse(encoded) != null) {
      GameData.saveListeningMark(encoded);
    }
  }

  void finish() {
    _ended = true;
    _pending = null;
    if (_generation == GameData.profileGeneration &&
        _matches(ListeningMark.current)) {
      GameData.saveListeningMark('');
    }
  }
}
