package com.parsaapps.amoozesh_fandoghi

import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.net.Uri
import android.view.WindowManager
import androidx.activity.result.contract.ActivityResultContracts
import java.io.File
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.plugin.platform.PlatformViewFactory
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.common.StandardMessageCodec
import android.webkit.WebView
import android.webkit.WebSettings
import android.view.View
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.UUID

/** Production-only Myket billing. Legacy store links are kept for support,
 * but no alternate store, debug/profile APK or unsigned verification build
 * can purchase, restore or validate an offline full-version entitlement.
 */
class MainActivity : FlutterFragmentActivity() {
    private val channelName = "kudake_iran/billing"
    private val backupChannelName = "kudake_iran/backup"
    private val fullVersionProductId = ProductionBillingPolicy.FULL_VERSION_PRODUCT_ID
    private val receiptVerifier by lazy(LazyThreadSafetyMode.NONE) {
        StoreReceiptVerifier(
            applicationContext.packageName,
            mapOf(
                StoreVendor.MYKET to BuildConfig.MYKET_RSA_PUBLIC_KEY,
            ),
        )
    }
    private var purchaseInProgress = false
    private var pendingBackupResult: MethodChannel.Result? = null

    /**
     * فروشگاهِ این بیلد؛ یک‌بار محاسبه و کش می‌شود.
     *
     * منبعِ قطعی کانال ساخت (`BuildConfig.STORE_CHANNEL`) است: هر قطعهٔ
     * ارسالی به یک فروشگاه مشخص می‌رود (APKهای flavor «myket» → مایکت،
     * AABهای flavor «bazaar» → کافه‌بازار)، پس تشخیص زمان‌اجرا فقط به
     * عنوان fallback نگه داشته می‌شود. این کار جلوی مسدودشدن خرید را در
     * مواردی می‌گیرد که تشخیص نصب‌کننده مبهم می‌شود (مثلاً نصب از سوی
     * مکانیزمی که `installingPackageName` دقیقاً بستهٔ فروشگاه نیست، یا
     * دستگاهی که هر دو اپِ بازار و مایکت را دارد).
     */
    private val vendor: StoreVendor by lazy(LazyThreadSafetyMode.NONE) {
        StoreVendor.fromChannel(BuildConfig.STORE_CHANNEL)
            ?: StoreVendor.resolve(applicationContext)
    }

    private val productionBillingAllowed by lazy(LazyThreadSafetyMode.NONE) {
        val flags = applicationInfo.flags
        ProductionBillingPolicy.allowsBilling(
            channel = BuildConfig.STORE_CHANNEL,
            buildType = BuildConfig.BUILD_TYPE,
            debuggable = BuildConfig.DEBUG || (flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0,
            testOnly = (flags and ApplicationInfo.FLAG_TEST_ONLY) != 0,
            expectedSigner = BuildConfig.EXPECTED_SIGNING_SHA256,
            actualSigner = SecurityModule(applicationContext).signingCertificateSha256(),
            myketKeyConfigured = BuildConfig.MYKET_RSA_PUBLIC_KEY.isNotBlank(),
        )
    }
    private val billingMethods = setOf("purchase", "consume", "restore", "verifyReceipt")
    private val myketClient = lazy(LazyThreadSafetyMode.NONE) {
        MyketBilling(applicationContext, BuildConfig.MYKET_RSA_PUBLIC_KEY)
    }
    private val myket: MyketBilling by myketClient

    private val backupPicker = registerForActivityResult(
        ActivityResultContracts.OpenDocument(),
    ) { uri ->
        val result = pendingBackupResult
        pendingBackupResult = null
        if (result != null) {
            if (uri == null) {
                result.success(null)
            } else {
                try {
                    val target = File(cacheDir, "kudake_import_${System.currentTimeMillis()}.parsa")
                    val input = contentResolver.openInputStream(uri)
                        ?: throw IllegalStateException("Unable to read selected backup")
                    input.use { stream ->
                        target.outputStream().use { output -> stream.copyTo(output) }
                    }
                    result.success(target.absolutePath)
                } catch (_: Exception) {
                    result.success(null)
                }
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // 🌐 نمایش فایل‌های HTML پیوست‌شده (لایو والپیپر و اپ جادویی) داخل اپ
        flutterEngine.platformViewsController.registry
            .registerViewFactory("html_webview", HtmlWebViewFactory(applicationContext))
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                if (call.method in billingMethods && !productionBillingAllowed) {
                    result.success(BillingOutcome.untrustedBuild().toMap())
                    return@setMethodCallHandler
                }
                when (call.method) {
                    "purchase" -> purchase(call.arguments as? Map<*, *>, result)
                    "consume" -> consume(call.arguments as? Map<*, *>, result)
                    "restore" -> restore(result)
                    "verifyReceipt" -> {
                        val requestedStore = StoreVendor.fromChannel(call.argument<String>("store"))
                        val outcome = if (requestedStore == vendor) {
                            receiptVerifier.verify(
                                vendor,
                                call.argument<String>("signedData"),
                                call.argument<String>("signature"),
                                fullVersionProductId,
                            )
                        } else {
                            BillingOutcome.invalidReceipt()
                        }
                        result.success(ProductionBillingPolicy.protect(
                            outcome, productionBillingAllowed,
                        ).toMap())
                    }
                    // Flutter از این برای انتخاب متن/رفتار مناسب استفاده می‌کند.
                    "installerPackage" -> result.success(StoreVendor.installerPackage(applicationContext))
                    "storeVendor" -> result.success(vendor.name.lowercase())
                    "openStoreReview" -> openStoreReview(result)
                    // نام قدیمی، برای سازگاری با نسخه‌های قبلی Dart.
                    "openBazaarReview" -> openStoreReview(result)
                    "openStoreDetails" -> openStoreDetails(result)
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, backupChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "pickBackupFile" -> {
                        if (pendingBackupResult != null) {
                            result.error("backup_busy", "یک انتخاب فایل دیگر در حال انجام است", null)
                        } else {
                            pendingBackupResult = result
                            backupPicker.launch(arrayOf("application/octet-stream", "application/json", "*/*"))
                        }
                    }
                    else -> result.notImplemented()
                }
            }
        // 🔐 Anti-tamper / anti-instrumentation bridge (root, Frida, Xposed,
        // emulator, debugger, APK signature). Consumed by
        // SecurityHardeningService at startup in release builds.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kudake_iran/security")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "snapshot" -> result.success(SecurityModule(applicationContext).snapshot())
                    else -> result.notImplemented()
                }
            }
        // 🔐 Keystore-backed storage for high-value values (premium grant,
        // parent PIN hash). Consumed by lib/core/security/secure_store.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kudake_iran/secure_store")
            .setMethodCallHandler { call, result ->
                val store = SecureStore(applicationContext)
                when (call.method) {
                    "write" -> {
                        val key = call.argument<String>("key") ?: ""
                        val value = call.argument<String>("value") ?: ""
                        if (store.write(key, value)) {
                            result.success(null)
                        } else {
                            result.error("secure_write_failed", "Secure storage write failed", null)
                        }
                    }
                    "read" -> {
                        val key = call.argument<String>("key") ?: ""
                        result.success(store.read(key))
                    }
                    "delete" -> {
                        val key = call.argument<String>("key") ?: ""
                        if (store.delete(key)) {
                            result.success(null)
                        } else {
                            result.error("secure_delete_failed", "Secure storage deletion failed", null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
        // 🛡️ FLAG_SECURE window protection for parent PIN / paywall / backup
        // screens: no screenshots, no screen recording, blank recents preview.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kudake_iran/privacy")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setSecureWindow" -> {
                        val secure = call.argument<Boolean>("secure") == true
                        if (secure) {
                            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        } else {
                            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    // نکته: درگاه مایکت برخلاف TrivialDrive گوگل، requestCode و
    // handleActivityResult ندارد؛ نتیجهٔ خرید را SDK خودش با یک
    // ResultReceiver داخلی به listener می‌رساند، پس نیازی به
    // override کردن onActivityResult نیست. (Poolakey/کافه‌بازار هم از
    // ActivityResultRegistry خودش استفاده می‌کند.)
    private fun purchase(arguments: Map<*, *>?, result: MethodChannel.Result) {
        val productId = arguments?.get("productId") as? String
        if (productId.isNullOrBlank()) {
            result.success(failure("شناسه محصول نامعتبر است"))
            return
        }
        if (purchaseInProgress) {
            result.success(failure("یک پرداخت دیگر در حال انجام است"))
            return
        }
        // نکته: پرچم `consumable` عمداً روی نوع آیتم اثر ندارد. در هر دو
        // فروشگاه، آیتم مصرف‌شدنی هم با همان ITEM_TYPE_INAPP خریداری و بعداً
        // با فراخوانی جداگانهٔ `consume` مصرف می‌شود. (رفتار قبلی هم همین بود.)
        val payload = UUID.randomUUID().toString()
        purchaseInProgress = true
        // پاسخ فقط یک‌بار به Flutter برمی‌گردد، حتی اگر SDK دوبار callback بزند.
        val reply = singleReply(result) { purchaseInProgress = false }
        myket.purchase(this, productId, payload, reply)
    }

    private fun consume(arguments: Map<*, *>?, result: MethodChannel.Result) {
        val token = arguments?.get("purchaseToken") as? String
        if (token.isNullOrBlank()) {
            result.success(failure("توکن خرید نامعتبر است"))
            return
        }
        val reply = singleReply(result)
        myket.consume(token, reply)
    }

    private fun restore(result: MethodChannel.Result) {
        val reply = singleReply(result)
        myket.restore(fullVersionProductId, reply)
    }

    /**
     * SDKهای فروشگاه گاهی بیش از یک callback می‌زنند (مثلاً cancel بعد از
     * failure). MethodChannel.Result دوبار پاسخ‌دادن را با استثنا رد می‌کند،
     * پس فقط اولین پاسخ عبور داده می‌شود.
     */
    private fun singleReply(
        result: MethodChannel.Result,
        onFirst: () -> Unit = {},
    ): (BillingOutcome) -> Unit {
        var replied = false
        return { outcome ->
            if (!replied) {
                replied = true
                onFirst()
                runOnUiThread {
                    result.success(ProductionBillingPolicy.protect(
                        outcome, productionBillingAllowed,
                    ).toMap())
                }
            }
        }
    }

    /** صفحهٔ امتیازدهی همان فروشگاهی که اپ از آن نصب شده است. */
    private fun openStoreReview(result: MethodChannel.Result) {
        val opened = when (vendor) {
            StoreVendor.BAZAAR -> openStoreIntent(
                deepLink = "bazaar://details?id=$packageName",
                storePackage = StoreVendor.BAZAAR_PACKAGE,
                webUrl = "https://cafebazaar.ir/app/$packageName",
                action = Intent.ACTION_EDIT,
            )
            StoreVendor.MYKET -> openStoreIntent(
                deepLink = "myket://comment?id=$packageName",
                storePackage = StoreVendor.MYKET_PACKAGE,
                webUrl = "https://myket.ir/app/$packageName",
                action = Intent.ACTION_EDIT,
            )
            StoreVendor.UNKNOWN -> false
        }
        result.success(opened)
    }

    /**
     * صفحهٔ اطلاعات برنامه در فروشگاه این بیلد.
     *
     * مایکت برای برنامه‌های درون‌پرداخت اجازهٔ لینک به وب‌سایت ناشر را
     * نمی‌دهد و اینتنت رسمی `myket://details?id=` را می‌خواهد:
     * https://myket.ir/kb/pages/open-application-page-in-myket/
     */
    private fun openStoreDetails(result: MethodChannel.Result) {
        val opened = when (vendor) {
            StoreVendor.BAZAAR -> openStoreIntent(
                deepLink = "bazaar://details?id=$packageName",
                storePackage = StoreVendor.BAZAAR_PACKAGE,
                webUrl = "https://cafebazaar.ir/app/$packageName",
                action = Intent.ACTION_VIEW,
            )
            StoreVendor.MYKET -> openStoreIntent(
                deepLink = "myket://details?id=$packageName",
                storePackage = StoreVendor.MYKET_PACKAGE,
                webUrl = "https://myket.ir/app/$packageName",
                action = Intent.ACTION_VIEW,
            )
            StoreVendor.UNKNOWN -> false
        }
        result.success(opened)
    }

    private fun openStoreIntent(
        deepLink: String,
        storePackage: String,
        webUrl: String,
        action: String = Intent.ACTION_EDIT,
    ): Boolean {
        return try {
            startActivity(
                Intent(action, Uri.parse(deepLink)).apply {
                    setPackage(storePackage)
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                }
            )
            true
        } catch (_: Exception) {
            try {
                startActivity(
                    Intent(Intent.ACTION_VIEW, Uri.parse(webUrl)).apply {
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    }
                )
                true
            } catch (_: Exception) {
                false
            }
        }
    }

    private fun failure(message: String) = mapOf("success" to false, "message" to message)

    override fun onDestroy() {
        if (myketClient.isInitialized()) myket.dispose()
        super.onDestroy()
    }
}


/**
 * یک PlatformView ساده که یک فایل HTML داخل assets فلاتر را در یک
 * WebView اندرویدی نمایش می‌دهد (لایو والپیپر و اپ جادویی). کلاس‌ها
 * عمداً همین‌جا کنار MainActivity هستند تا مرجعِ بین‌فایلیِ اضافه
 * در سِت سورسِ کاتلین باقی نماند.
 */
class HtmlWebViewFactory(private val appContext: Context) :
    PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    override fun create(context: Context, viewId: Int, args: Any?): PlatformView {
        val params = args as? Map<*, *>
        val assetPath = params?.get("assetPath") as? String ?: ""
        return HtmlWebView(context, appContext, assetPath)
    }
}

class HtmlWebView(
    context: Context,
    appContext: Context,
    private val assetPath: String,
) : PlatformView {
    private val webView: WebView? = runCatching {
        WebView(context).apply {
            settings.javaScriptEnabled = true
            settings.domStorageEnabled = true
            settings.allowFileAccess = true
            settings.allowContentAccess = false
            settings.blockNetworkLoads = true
            settings.loadsImagesAutomatically = true
            settings.cacheMode = WebSettings.LOAD_NO_CACHE
            setBackgroundColor(android.graphics.Color.TRANSPARENT)
            val safePath = assetPath.trim()
            if (safePath.startsWith("assets/web/") && !safePath.contains("..")) {
                loadUrl("file:///android_asset/flutter_assets/$safePath")
            }
        }
    }.getOrNull()

    private val fallbackView: View by lazy {
        View(appContext).apply {
            setBackgroundColor(android.graphics.Color.TRANSPARENT)
        }
    }

    override fun getView(): View = webView ?: fallbackView

    override fun dispose() {
        webView?.stopLoading()
        webView?.destroy()
    }
}
