# 📦 بستهٔ محتوایی ۹.۰ — فهرست و قراردادها

> فایل مرجع برای کسی که بعداً محتوا اضافه می‌کند: چه فایلی، چه قالبی، چه
> قفلی. (خلاصهٔ عددی در `docs/CONTENT_GAP_AUDIT_9_0_FA.md` و
> `RELEASE_NOTES.md` است.)

## ۱) نقشهٔ فایل‌ها

| مجموعه | فایل | شناسهٔ مجموعه برای قفل |
|---|---|---|
| قصهٔ مصور/تعاملی | `lib/core/learning_content/children_stories_data.dart` | `ContentAccessPolicy.isStoryFree(id)` |
| خواندنیِ کلاس اول | `lib/core/literacy/decodable_stories.dart` | همان `isStoryFree` (با پیشوند `decodable-`) |
| شعر | `lib/core/learning_content/poems_data.dart` | `isPoemFree(id)` |
| لالایی | `lib/core/learning_content/lullabies_data.dart` | `isLullabyFree(id)` |
| قرآن کودک | `lib/core/learning_content/quran_data.dart` | `isSurahFree(id)` — همیشه true |
| مهارت زندگی | `lib/core/growth/life_skills_data.dart` | `isLifeSkillFree(id)` |
| کارت آموزشی (۹ دنیا) | `lib/core/learning_content/learning_topics.dart` | `isTopicCardFree(topic, cardId)` |
| احساسات (هاب SEL) | `lib/features/sel/sel_hub_screen.dart` | `isFreeHalfItem(id, …)` |
| شمارش محتوا برای فروش | `lib/core/content_inventory.dart` | — |

## ۲) قانون نصف/نصف، یک‌بار برای همیشه

`ContentAccessPolicy` دو مدل دارد:

1. **ثابتِ دستی** (`freeStoryCount`, `freePoemCount`, `freeLullabyCount`,
   `freeCartoonCount`, `freeLifeSkillCount`, `freeAlphabetBundleCount`, …)
   که باید **دقیقاً** `length ~/ 2` باشد. تست
   `test/core/half_free_rule_test.dart` همین را از خودِ داده حساب می‌کند؛
   اگر فهرست را بلند کنید و ثابت را فراموش کنید، تست قرمز می‌شود.
2. **قاعدهٔ خودکار** `isFreeHalfItem(id, orderedIds)` که نیمه را از طولِ
   فهرست می‌گیرد (کارت‌های آموزشی، احساسات، خواندنی‌ها). اینجا افزودنِ
   محتوا به هیچ ثابتی نیاز ندارد.

**ترتیب، «ترتیب کتاب» است، نه ترتیب نمایش.** به همین دلیل:
- آیتم تازه را **انتهای** فهرست اضافه کنید (نیمهٔ رایگان جابه‌جا نشود).
- جست‌وجو/فیلتر/کاروسل نباید تصمیمِ دسترسی بگیرد؛ همیشه `id` را با
  ترتیبِ کانونی بسنجید.
- `id` ناشناخته = قفل (fail-closed).

## ۳) قواعد محتوایی (همان «قفل معلم کلاس اول»)

تست `test/core/educational_content_integrity_test.dart` +
`test/core/content_drop_v9_test.dart` این‌ها را می‌پاید:

- اعداد ۱ تا ۲۰ فقط **خودِ رقم فارسی** را نشان می‌دهند (نه سیب و کیک).
- ریاضی: جمع و تفریق تا ۲۰، **هیچ ضرب**، هیچ عدد بالای ۲۰؛ ارزش مکانی
  به سبک کتاب («ده و سه»).
- حیوان‌ها: واقعیت باید درست باشد؛ پلنگ ≠ ببر، گربه «میو» می‌گوید، و دستهٔ
  زیست‌شناختی (پستاندار/پرنده/خزنده/آبزی/دوزیست/بندپا) اشتباه نباشد.
- خواندنیِ کلاس اول: فقط نشانه‌هایی که تا آن درس تدریس شده، هر صفحه ≤ ۵
  واژه، کل متن < ۱۲ واژه (`tools/check_decodable.py`).
- شعر/قصه/لالایی: متن اورجینال (بازنویسی اثر دارای حق نشر نه)، بدون
  نویسهٔ لاتین/چینی جاافتاده (`tools/check_content_packs.py`).
- هر سؤال چهارگزینه‌ای: ۴ گزینهٔ یکتا، یک پاسخ درست، نکته و واژه.
- رقم نمایشی همه‌جا فارسی (`PersianDigits.toFa`).

## ۴) صوت: سه الگو، یک رفتار

| الگو | کجا | اگر فایل نبود |
|---|---|---|
| فایل + fallback TTS | قصه (`StoryAudioService`)، شعر | متن با TTS فارسی خوانده می‌شود |
| فقط فایل | لالایی (پلیر فایل‌محور) | پخش بی‌صدا می‌ماند → **قبل از افزودن آیتم، فایل لازم است** |
| فایل، بدون TTS عامدانه | قرآن کودک | دکمهٔ صدا «به‌زودی» (تلفظ خودکار عربی مجاز نیست) |

نام‌گذاری فایل‌ها:
```
assets/audio/stories/<storyId>_page<n>.mp3
assets/audio/poems/poem_<poemId>.mp3
assets/audio/quran/quran_<surahId>.mp3
assets/audio/lullabies/<lullabyId>.mp3
```

## ۵) صفحهٔ خرید هرگز نباید عدد دستی داشته باشد

`ContentInventory.paywallBenefits()` تنها منبع متن‌های عدددارِ پی‌وال است.
اگر مجموعهٔ تازه‌ای ساختید که پولی است، یک ورودی به همین فهرست اضافه
کنید و عدد را در فایل‌های بازار (`store/**`) هم به‌روز کنید؛ تست
`content_drop_v9_test.dart` اگر عددِ متن با داده نخواند، قرمز می‌شود.

## ۶) چک‌پیش از commit

```bash
python3 tools/check_content_packs.py
python3 tools/check_decodable.py
flutter analyze && flutter test
```
