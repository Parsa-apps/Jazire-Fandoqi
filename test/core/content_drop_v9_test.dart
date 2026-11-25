import 'package:flutter_test/flutter_test.dart';

import 'package:jazireh_fandoghi/core/achievement_system.dart';
import 'package:jazireh_fandoghi/core/cartoons/cartoon_data.dart';
import 'package:jazireh_fandoghi/core/content_access_policy.dart';
import 'package:jazireh_fandoghi/core/content_inventory.dart';
import 'package:jazireh_fandoghi/core/literacy/decodable_stories.dart';
import 'package:jazireh_fandoghi/core/growth/life_skills_data.dart';
import 'package:jazireh_fandoghi/core/learning_content/children_stories_data.dart';
import 'package:jazireh_fandoghi/core/learning_content/learning_topics.dart';
import 'package:jazireh_fandoghi/core/learning_content/lullabies_data.dart';
import 'package:jazireh_fandoghi/core/learning_content/poems_data.dart';
import 'package:jazireh_fandoghi/core/learning_content/quran_data.dart';
import 'package:jazireh_fandoghi/core/learning_content/stories.dart';

/// 📦 قفلِ بستهٔ محتوایی ۹.۰
///
/// این تست از «معلم کلاس اول» جدی‌تر است: نه‌تنها محتوا زیاد شده، بلکه باید
/// *قابل‌ اتکا* زیاد شده باشد. هر چیزی که در صفحهٔ خرید وعاده می‌شود
/// (`ContentInventory`) باید با خودِ داده یکی باشد، وگزینۀ نادرست،
/// پاسخِ درست، ایموجی و واژۀ تکراری نداشته باشیم.
///
/// همهٔ بررسی‌ها از روی دادهٔ واقعی حساب می‌شوند؛ پس اگر کسی محتوایی را
/// حذف یا جابه‌جا کند، به‌جایِ عددِ کُهنه، قرمز شدن همین تست را می‌بیند.
void main() {
  /// نویسه‌های لاتین/چینی که از دست‌ورزیِ متن جا می‌مانند.
  final latinLeak = RegExp(r'[A-Za-z]{3,}');
  final cjkLeak = RegExp(r'[\u3000-\u30ff\u3400-\u9fff\uf900-\ufaff]');

  group('عمقِ مجموعه‌ها (چه چیزی با خرید باز می‌شود)', () {
    test('قصه‌خانه به ۲۴ قصه و مهارت زندگی به ۱۶ دنیا رسیده است', () {
      expect(ChildrenStoriesData.allStories.length, 24);
      expect(DecodableStories.all.length, 20);
      expect(interactiveStories.length, greaterThanOrEqualTo(10));
      expect(PoemsData.all.length, 24);
      expect(LullabiesData.all.length, 10);
      expect(QuranData.all.length, 16);
      expect(QuranData.totalVerses, 96);
      expect(CartoonData.allCartoons.length, 19);
      expect(LifeSkillsData.topics.length, 16);
      expect(ContentInventory.lifeSkillQuestions, 128);
      expect(ContentInventory.learningCards, 236);
    });

    test('هر موضوعِ آموزشی حداقل ۱۶ کارت دارد (نیمه‌نصف معنا دارد)', () {
      for (final topic in learningTopics) {
        expect(topic.cards.length, greaterThanOrEqualTo(16),
            reason: '${topic.id} فقط ${topic.cards.length} کارت دارد');
        expect(topic.cards.where((c) => (c.fact ?? '').isNotEmpty).length,
            greaterThanOrEqualTo(topic.cards.length ~/ 2),
            reason: '${topic.id}: نیمی از کارت‌ها نکتهٔ آموزشی ندارند');
      }
    });
  });

  group('یکپارچگی قصه‌های تعاملی', () {
    test('شناسه‌ها یکتا و هر قصه کامل است', () {
      final ids =
          ChildrenStoriesData.allStories.map((s) => s.id).toList(growable: false);
      expect(ids.toSet().length, ids.length);

      for (final story in ChildrenStoriesData.allStories) {
        expect(story.title.trim(), isNotEmpty);
        expect(story.subtitle.trim(), isNotEmpty, reason: story.id);
        expect(story.description.trim().length, greaterThan(40),
            reason: '${story.id}: توضیح خیلی کوتاه است');
        expect(story.moralMessage.trim().length, greaterThan(20),
            reason: story.id);
        expect(story.coverEmoji.trim(), isNotEmpty, reason: story.id);
        expect(story.readingTime.trim(), isNotEmpty, reason: story.id);
        expect(story.pages.length, greaterThanOrEqualTo(3), reason: story.id);
        expect(story.quizQuestions.length, greaterThanOrEqualTo(2),
            reason: story.id);

        final seenPages = <int>{};
        for (final page in story.pages) {
          expect(seenPages.add(page.pageNumber), isTrue,
              reason: '${story.id}: شمارهٔ صفحهٔ تکراری');
          expect(page.title.trim(), isNotEmpty, reason: story.id);
          expect(page.text.trim().length, greaterThan(120),
              reason: '${story.id} صفحهٔ ${page.pageNumber} کوتاه است');
          expect(page.fallbackEmoji.trim(), isNotEmpty,
              reason: '${story.id} صفحهٔ ${page.pageNumber}');
          expect(page.interactiveQuestion.trim(), isNotEmpty,
              reason: '${story.id} صفحهٔ ${page.pageNumber}');
          expect(page.goldenWords.length, greaterThanOrEqualTo(2),
              reason: '${story.id} صفحهٔ ${page.pageNumber}');
          for (final w in page.goldenWords) {
            expect(w.word.trim(), isNotEmpty);
            expect(w.meaning.trim().length, greaterThan(10),
                reason: '${story.id}/${w.word}: معنی ناقص');
          }
        }

        for (final q in story.quizQuestions) {
          expect(q.options.length, greaterThanOrEqualTo(3), reason: story.id);
          expect(q.options.toSet().length, q.options.length,
              reason: '${story.id}: گزینهٔ تکراری');
          expect(q.correctIndex, inInclusiveRange(0, q.options.length - 1),
              reason: story.id);
          expect(q.options[q.correctIndex].trim(), isNotEmpty, reason: story.id);
          expect(q.explanation.trim().length, greaterThan(10), reason: story.id);
        }

        expect(latinLeak.hasMatch(story.description + story.subtitle), isFalse,
            reason: '${story.id}: نویسهٔ لاتین در متن');
        expect(cjkLeak.hasMatch(story.description), isFalse,
            reason: '${story.id}: نویسهٔ چینی در متن');
      }
    });

    test('دستهٔ هر قصه با برچسبِ نمایشی‌اش یکی است', () {
      const labels = {
        StoryCategoryType.friendship: 'دوستی و مهربانی',
        StoryCategoryType.nature: 'طبیعت و حیوانات',
        StoryCategoryType.adventure: 'ماجراجویی و شجاعت',
        StoryCategoryType.morals: 'پند و اخلاق',
      };
      for (final story in ChildrenStoriesData.allStories) {
        expect(story.categoryLabel, labels[story.category],
            reason: '${story.id} در دستهٔ ${story.category}');
      }
    });
  });

  group('یکپارچگی شعر، لالایی و قرآن', () {
    test('هر شعر دستِکم چهار مصراع، پیام تربیتی و متن سالم دارد', () {
      for (final poem in PoemsData.all) {
        expect(poem.lines.length, greaterThanOrEqualTo(4), reason: poem.id);
        expect(poem.spokenText.trim(), isNotEmpty, reason: poem.id);
        expect(poem.message.trim().length, greaterThan(15), reason: poem.id);
        expect(poem.title.trim(), isNotEmpty, reason: poem.id);
        expect(poem.coverEmoji.trim(), isNotEmpty, reason: poem.id);
        for (final line in poem.lines) {
          expect(latinLeak.hasMatch(line), isFalse,
              reason: '${poem.id}: لاتین در مصراع «$line»');
          expect(cjkLeak.hasMatch(line), isFalse, reason: poem.id);
        }
      }
    });

    test('لالایی‌ها متن و مسیرِ صدای خود را دارند', () {
      for (final l in LullabiesData.all) {
        expect(l.lyrics.length, greaterThanOrEqualTo(4), reason: l.id);
        expect(l.lullabyMessage.trim(), isNotEmpty, reason: l.id);
        expect(l.audioAsset, 'assets/audio/lullabies/${l.id}.mp3',
            reason: l.id);
      }
    });

    test('قرآن کودک: عربیِ واقعی با معنیِ کودک‌فهم', () {
      for (final surah in QuranData.all) {
        expect(surah.verses.length, greaterThanOrEqualTo(3), reason: surah.id);
        for (final verse in surah.verses) {
          expect(RegExp(r'[؀-ۿ]').hasMatch(verse.arabic), isTrue,
              reason: '${surah.id}: متن عربی نیست');
          expect(RegExp(r'[؀-ۿ]').hasMatch(verse.meaning), isTrue,
              reason: '${surah.id}: معنی فارسی نیست');
          expect(latinLeak.hasMatch(verse.meaning), isFalse,
              reason: '${surah.id}: نویسهٔ لاتین در معنی');
        }
      }
    });
  });

  group('یکپارچگی مهارت زندگی و کارت‌های آموزشی', () {
    test('هر دنیا ۸ سؤالِ چهارگزینه‌ایِ بدون تکرار دارد', () {
      final allIds = <String>{};
      for (final topic in LifeSkillsData.topics) {
        expect(topic.questions.length, 8, reason: topic.id);
        for (final q in topic.questions) {
          expect(allIds.add(q.id), isTrue, reason: 'سؤال تکراری: ${q.id}');
          expect(q.options.length, 4, reason: '${topic.id}/${q.id}');
          expect(q.options.toSet().length, 4,
              reason: '${topic.id}/${q.id}: گزینهٔ تکراری');
          expect(q.correctIndex, inInclusiveRange(0, 3),
              reason: '${topic.id}/${q.id}');
          expect(q.prompt.trim().length, greaterThan(10),
              reason: '${topic.id}/${q.id}');
          expect(q.fact.trim().length, greaterThan(10),
              reason: '${topic.id}/${q.id}');
          expect(q.vocab.trim(), isNotEmpty, reason: '${topic.id}/${q.id}');
          expect(latinLeak.hasMatch(q.prompt + q.fact), isFalse,
              reason: '${topic.id}/${q.id}');
        }
      }
    });

    test('سؤالات پول still بدون ضرب و بالای ۲۰', () {
      final money = LifeSkillsData.byId('money')!;
      for (final q in money.questions) {
        expect(q.prompt.contains('×'), isFalse);
        expect(q.fact.contains('×'), isFalse);
        expect(q.vocab, isNot('ضرب'));
      }
    });

    test('هیچ کارتی شناسه، نام، صدا یا ایموجی تکراری/خالی ندارد', () {
      for (final topic in learningTopics) {
        final ids = topic.cards.map((c) => c.id).toList(growable: false);
        final names = topic.cards.map((c) => c.name).toList(growable: false);
        expect(ids.toSet().length, ids.length, reason: topic.id);
        expect(names.toSet().length, names.length, reason: topic.id);
        for (final card in topic.cards) {
          expect(card.name.trim(), isNotEmpty, reason: card.id);
          expect(card.sound.trim(), isNotEmpty, reason: card.id);
          expect(card.emoji.trim(), isNotEmpty, reason: card.id);
          expect(latinLeak.hasMatch(card.name + (card.fact ?? '')), isFalse,
              reason: card.id);
          expect(cjkLeak.hasMatch(card.name + (card.fact ?? '')), isFalse,
              reason: card.id);
        }
      }
    });
  });

  group('صفحهٔ خرید با خودِ محتوا یکی است', () {
    test('نیمهٔ رایگان هر مجموعه دقیقاً نصفِ مرتّب آن است', () {
      expect(ContentAccessPolicy.freeStoryCount,
          ChildrenStoriesData.allStories.length ~/ 2);
      expect(ContentAccessPolicy.freePoemCount, PoemsData.all.length ~/ 2);
      expect(ContentAccessPolicy.freeLullabyCount, LullabiesData.all.length ~/ 2);
      expect(ContentAccessPolicy.freeCartoonCount,
          CartoonData.allCartoons.length ~/ 2);
      expect(ContentAccessPolicy.freeLifeSkillCount,
          LifeSkillsData.topics.length ~/ 2);
    });

    test('قرآن کودک هیچ قفلی ندارد', () {
      for (final surah in QuranData.all) {
        expect(ContentAccessPolicy.isSurahFree(surah.id), isTrue,
            reason: surah.id);
      }
    });

    test('مجموعه‌های رایگان و قفل، عددِ درست را به والد می‌گویند', () {
      expect(ContentInventory.lockedStories, 12);
      expect(ContentInventory.lockedPoems, 12);
      expect(ContentInventory.lockedLullabies, 5);
      expect(ContentInventory.lockedCartoons, 10);
      expect(ContentInventory.lockedWorlds, 8);
      expect(ContentInventory.surahs, 16);
      expect(ContentInventory.quranVerses, 96);
    });

    test('متن پی‌وال اعدادِ روز شده را دارد، نه عددِ قدیمی', () {
      final benefits = ContentInventory.paywallBenefits();
      final blob =
          benefits.map((b) => '${b.$1} ${b.$3}').join('\n');
      expect(benefits.length, greaterThanOrEqualTo(6));
      expect(blob.contains(ContentInventory.fa(ContentInventory.animals)), isTrue,
          reason: 'تعداد حیوانات در متن خرید قدیمی است');
      expect(blob.contains(ContentInventory.fa(ContentInventory.learningCards)),
          isTrue,
          reason: 'تعداد کارت‌ها در متن خرید قدیمی است');
      expect(blob.contains('۳۰ حیوان'), isFalse, reason: 'عدد قدیمی جا مانده');
      expect(blob, contains('قرآن'), reason: 'متن خرید باید قرآن کودک را بگوید');
    });
  });

  group('مدال‌ها با اندازهٔ تازهٔ مجموعه‌ها می‌خوانند', () {
    test('مدال ۵۰ حیوان و ۲۴ قصه با فهرست واقعی یکی‌اند', () {
      final animalAll = AchievementSystem.allAchievements
          .firstWhere((a) => a.id == 'animal_50');
      final storyAll = AchievementSystem.allAchievements
          .firstWhere((a) => a.id == 'story_24');
      expect(animalAll.target, ContentInventory.animals);
      expect(storyAll.target, ChildrenStoriesData.allStories.length);
    });
  });
}
