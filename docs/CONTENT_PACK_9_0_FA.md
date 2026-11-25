# 📦 بستهٔ محتوایی ۹.۰ — فهرست فایل‌ها و قراردادها

> این فایل را بخوانید اگر می‌خواهید بعداً محتوای تازه اضافه کنید. قوانین
> پایین همان چیزی است که تست‌ها می‌پایند؛ نشستن روی آن‌ها یعنی شکست CI.

## ۱) هر مجموعه کجا زندگی می‌کند؟

| مجموعه | فایل | تابعِ دسترسی |
|---|---|---|
| قصهٔ تعاملی | `lib/core/learning_content/children_stories_data.dart` | `ContentAccessPolicy.isStoryFree(id)` |
| خواندنیِ کلاس اول | `lib/core/literacy/decodable_stories.dart` | همان `isStoryFree` (پیشوند `decodable-`) |
| شعر | `lib/core/learning_content/poems_data.dart` | `isPoemFree(id)` |
| لالایی | `lib/core/learning_content/lullabies_data.dart` | `isLullabyFree(id)` |
| قرآن کودک | `lib/core/learning_content/quran_data.dart` | `isSurahFree(id)` — عمداً همیشه true |
| مهارت زندگی | `lib/core/growth/life_skills_data.dart` | `isLifeSkillFree(id)` |
| کارت آموزشی | `lib/core/learning_content/learning_topics.dart` | `isTopicCardFree(topic, cardId)` |
| احساسات (هاب SEL) | `lib/features/sel/sel_hub_screen.dart` | `isFreeHalfItem(id, …)` |
| شمارش برای صفحهٔ خرید | `lib/core/content_inventory.dart` | — |

## ۲) دو مدل «نصف/نصف»

1. **ثابتِ دستی** در `ContentAccessPolicy`: `freeStoryCount`،
   `freePoemCount`، `freeLullabyCount`، `freeCartoonCount`،
   `freeLifeSkillCount`، `freeAlphabetBundleCount`.
   هرکدام باید **دقیقاً** `length ~/ 2` باشد؛
   `test/core/half_free_rule_test.dart` عدد را از خودِ داده حساب می‌کند، پس
   اگر فهرست را بلند کنید و ثابت را فراموش کنید، تست قرمز می‌شود.
2. **قاعدهٔ خودکار** `isFreeHalfItem(id, orderedIds)` — طول فهرست را می‌خواند
   و به هیچ ثابتی نیاز ندارد (کارت‌های آموزشی، احساسات، خواندنی‌ها).

**ترتیب = ترتیبِ کتاب، نه ترتیبِ نمایش.** پس:
- آیتم تازه را **انتهای** فهرست اضافه کنید تا نیمهٔ رایگان جابه‌جا نشود.
- فیلتر/جست‌وجو/کاروسل نباید تصمیمِ دسترسی بسازد؛ همیشه با `id` و ترتیب
  کانونی بسنجید.
- `id` ناشناخته = قفل (fail-closed). افزوده‌شدن محتوا نباید نشت بسازد.

## ۳) قواعد محتوایی (قفلِ معلمِ کلاس اول)

- اعداد ۱ تا ۲۰: فقط رقمِ فارسیِ همان عدد، نه میوه و نه کیک.
- ریاضی: جمع و تفریق تا ۲۰؛ **هیچ ضرب**؛ هیچ عددِ بالای ۲۰؛ ارزش مکانی به
  زبانیِ کتاب («ده و سه»، «دو بسته ده‌تایی»).
- حیوان‌ها: واقعیت علمی لازم است (پلنگ ≠ ببر، گربه «میو» می‌گوید، قورباغه
  دوزیست است، عنکبوت بندپا). دستهٔ دانشنامه را با هر حیوانِ تازه به‌روز کنید.
- خواندنیِ کلاس اول: فقط نشانه‌هایی که **تا همان درس** تدریس شده، هر صفحه
  ≤ ۵ واژه، کلِ خواندنی < ۱۲ واژه.
- شعر/قصه/لالایی: متن اورجینال (نه بازنویسی اثر دارای حق نشرِ دیگران).
- هر سؤال چهارگزینه‌ای: ۴ گزینهٔ یکتا، یک پاسخ درست، یک نکته، یک واژه.
- رقم در همهٔ متن‌های نمایشی: فارسی (`PersianDigits.toFa`).

## ۴) صوت: سه الگو، نباید قاطی شود

| الگو | کجا | اگر فایل نبود |
|---|---|---|
| فایل + fallback TTS | قصه (`StoryAudioService`)، شعر | متن با TTS فارسی خوانده می‌شود |
| فقط فایل | لالایی (پلیر فایل‌محور) | پخش بی‌صدامی‌ماند → **اول فایل، بعد آیتم تازه** |
| فایل، بدون TTS عامدانه | قرآن کودک | دکمهٔ صدا «به‌زودی»؛ تلفظِ خودکار عربی مجاز نیست |

قرارداد نام‌گذاری فایل:

```text
assets/audio/stories/<storyId>_page<n>.mp3
assets/audio/poems/poem_<poemId>.mp3
assets/audio/quran/quran_<surahId>.mp3
assets/audio/lullabies/<lullabyId>.mp3
```

## ۵) صفحهٔ خرید: هیچ عددِ دستی‌ای

`ContentInventory.paywallBenefits()` تنها منبعِ متن‌های عدددارِ پی‌وال است.
مجموعهٔ پولیِ تازه ساختید؟ یک ورودی به همین فهرست اضافه کنید و عددِ
`store/**` را هم به‌روز کنید؛ `test/core/content_drop_v9_test.dart` اگر متنِ
خرید با داده نخواند، قرمز می‌شود.

## ۶) پیش از commit

```bash
python3 tools/check_content_packs.py   # نویسۀ بیگانه، شناسۀ تکراری، رشته خالی، عبارت غیر-const
python3 tools/check_decodable.py       # نشانه‌ها، طول جمله، ترتیب درس
flutter analyze && flutter test
```
