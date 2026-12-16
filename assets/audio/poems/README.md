# ضبط‌های خوانش شعر (Poem Recordings)

خوانش همهٔ ۲۴ شعر جزیره فندقی به‌صورت آفلاین داخل اپ باندل شده است.

## نام‌گذاری (الزامی)

```
assets/audio/poems/poem_<id>.mp3
```

`<id>` همان `id` هر شعر در
`lib/core/learning_content/poems_data.dart` است:

| id | نام شعر | فایل |
|----|---------|------|
| ball | توپ قلقلی | `poem_ball.mp3` |
| rain | باران بهاری | `poem_rain.mp3` |
| cat | گربه کوچولو | `poem_cat.mp3` |
| mother | دست‌های مادر | `poem_mother.mp3` |
| star | ستاره‌ها | `poem_star.mp3` |
| spring | بهار آمد | `poem_spring.mp3` |
| butterfly | پروانه رنگی | `poem_butterfly.mp3` |
| fandoghi | فندقی شاد | `poem_fandoghi.mp3` |
| morning | صبح بخیر | `poem_morning.mp3` |
| toothbrush | مسواک قشنگ | `poem_toothbrush.mp3` |
| water | قطرهٔ آب | `poem_water.mp3` |
| tree | درخت مهربان | `poem_tree.mp3` |
| book | کتاب دوست من | `poem_book.mp3` |
| numbers | عددهای شاد | `poem_numbers.mp3` |
| rainbow | رنگین‌کمان | `poem_rainbow.mp3` |
| iran | ایران زیبا | `poem_iran.mp3` |
| teacher | معلم مهربان | `poem_teacher.mp3` |
| father | دست‌های پدر | `poem_father.mp3` |
| friendship | دوست خوب | `poem_friendship.mp3` |
| snowman | آدم‌برفی | `poem_snowman.mp3` |
| seasons | چهار فصل | `poem_seasons.mp3` |
| kindwords | حرف‌های قشنگ | `poem_kindwords.mp3` |
| tidying | جمع‌وجور کردن | `poem_tidying.mp3` |
| animalsound | صدای حیوان‌ها | `poem_animalsound.mp3` |

## مشخصات فایل‌ها

- خوانش فارسی با صدای زنانهٔ گرم و لحن کودکانه (پیچ کمی بالاتر و آهسته‌تر)
- MP3، مونو، ۲۴kHz، ۳۲kbps
- تولیدشده با سرویس رایگان edge-tts و پردازش صدا با ffmpeg (بدون وابستگی آنلاین)
- بدون موسیقی پس‌زمینه (زنگ شروع در خود صفحهٔ شعر پخش می‌شود)

## رفتار صفحهٔ شعر

صفحهٔ شعر (`PoemReaderScreen`) اول فایل ضبط‌شدهٔ داخل اپ را پخش می‌کند.
اگر فایلی نبود، متن را با TTS فارسیِ دستگاه می‌خواند تا شعر بی‌صدا نماند.
