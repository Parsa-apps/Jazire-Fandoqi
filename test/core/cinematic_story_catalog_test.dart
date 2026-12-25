import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jazireh_fandoghi/core/content_access_policy.dart';
import 'package:jazireh_fandoghi/core/learning_content/children_stories_data.dart';
import 'package:jazireh_fandoghi/features/stories/cinematic_story_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Exactly the original 24 story IDs map to distinct offline MP4s', () {
    final ids = ChildrenStoriesData.allStories.map((s) => s.id).toList();
    expect(ids.length, 24);
    expect(CinematicStoryCatalog.files.keys.toList(), ids);
    expect(CinematicStoryCatalog.files.values.toSet().length, 24);
    expect(CinematicStoryCatalog.assetFor('unknown'), isNull);
    for (var i = 0; i < ids.length; i++) {
      expect(ContentAccessPolicy.isStoryFree(ids[i]), i < 12);
      expect(CinematicStoryCatalog.assetFor(ids[i]),
        'assets/cinematic_stories/${(i + 1).toString().padLeft(2, '0')}.mp4');
    }
  });

  test('Every cinematic story asset is actually packaged', () async {
    for (final id in CinematicStoryCatalog.files.keys) {
      final bytes = await rootBundle.load(CinematicStoryCatalog.assetFor(id)!);
      expect(bytes.lengthInBytes, greaterThan(100000));
      expect(String.fromCharCodes(bytes.buffer.asUint8List(bytes.offsetInBytes + 4, 4)), 'ftyp');
    }
  });
}
