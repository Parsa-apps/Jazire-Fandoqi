import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jazireh_fandoghi/core/learning_content/children_stories_data.dart';
import 'package:jazireh_fandoghi/core/learning_content/poems_data.dart';
import 'package:jazireh_fandoghi/core/learning_content/quran_data.dart';
import 'package:jazireh_fandoghi/core/story_audio_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Every page, poem and surah ships with a separate recording', () async {
    final paths = [
      for (final story in ChildrenStoriesData.allStories)
        for (final page in story.pages)
          StoryAudioService.assetPathFor(story.id, page.pageNumber),
      for (final poem in PoemsData.all) poem.audioAsset,
      for (final surah in QuranData.all) surah.audioAsset,
    ];
    expect(paths.length, greaterThanOrEqualTo(112));
    expect(paths.toSet(), hasLength(paths.length));
    final assets = (await AssetManifest.loadFromAssetBundle(rootBundle))
        .listAssets()
        .toSet();
    expect(paths.where((path) => !assets.contains(path)), isEmpty);
  });
}
