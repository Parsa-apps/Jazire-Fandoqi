# 🔐 کلید انتشار (release keystore) —rules

## کجا هست و کجا نیست
- **در مخزن نیست.** `android/release.keystore` و `android/key.properties` از مخزن بیرون آورده شده‌اند و در `.gitignore` هم ثبت‌اند.
- **بیلد رسمی (GitHub Actions):** از Secrets خوانده و در رانر ساخته می‌شود — در `.github/workflows/build-apk.yml` مرحلۀ `Configure release signing`:
  `KEYSTORE_B64` → `android/release.keystore` و `KEYSTORE_PASSWORD` → `android/key.properties` (alias ثابت: `fandoghi`).
  اگر این دو secret نباشد، job عمداً fail می‌شود؛ هیچ APK آزمایشی جایگزین ساخته نمی‌شود.
- **بیلد محلی:** دو فایل را از پشتیبان آفلاین در پوشۀ `android/` بگذار، بعد `./build.sh`.

## اثر انگشت کلید (برای راستی‌آزمایی)
هر بیلد انتشار باید همین گواهی را داشته باشد:

```
Certificate SHA-256: f34f0f6ba20fc3ad188d953c0f4ba85db82cfff1ec2d5c24e3f21281f9eb067b
Subject: C=IR, ST=Tehran, L=Tehran, O=ParsaApps, OU=ParsaApps, CN=Fandoghi
```

بررسی سریع:
```bash
# از روی APK
apksigner verify --print-certs app.apk
# یا از روی خودش
keytool -list -v -keystore android/release.keystore -alias fandoghi | grep SHA256
```

## چرا نباید همین‌طوری کلید را عوض کرد
تا وقتی همین کلید استفاده می‌شود، کاربرانِ نسخۀ مایکت (8.0.0 با `versionCode 31` و نسخه‌های بعدی) با **بروزرسانی درجا** همه‌چیز را نگه می‌دارند: خریدها (رسید مایکت به همان package و حساب کاربر گره خورده) و پیشرفت محلی (SharedPrefs/Hive).
اگر کلید چرخش شود، APK جدید روی نصب قبلی نصب **نمی‌شود** (`INSTALL_FAILED_UPDATE_INCOMPATIBLE`) و کاربر باید uninstall/reinstall کند → پیشرفت محلی می‌پرد و برای فروشگاه هم نیاز به درخواست رسمی تغییر کلید دارد. پس چرخش فقط با پنجرۀ زمانی و اطلاع‌رسانی.

## نکات امنیتی
1. پشتیبان آفلاین از `release.keystore` + رمز آن (داخل `key.properties`) را در حداقل دو جای مستقل نگه دار.
2. برای حساب‌های فروشگاه (مایکت/کافه‌بازار) ۲FA روشن باشد؛ رمزها عوض شوند؛ چون هر کسی که به این کلید دسترسی داشته باشد می‌تواند APK با امضای «رسمی» تو بسازد.
3. SHA-256 هر فایلی که آپلود می‌کنی را یادداشت کن تا در بررسی‌های بعدی قابل‌مقایسه باشد.
