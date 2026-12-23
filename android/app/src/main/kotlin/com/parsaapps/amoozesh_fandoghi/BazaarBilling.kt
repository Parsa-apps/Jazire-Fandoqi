package com.parsaapps.amoozesh_fandoghi

import android.os.Handler
import android.os.Looper
import androidx.activity.result.ActivityResultRegistry
import io.flutter.embedding.android.FlutterFragmentActivity
import ir.cafebazaar.poolakey.Connection
import ir.cafebazaar.poolakey.Payment
import ir.cafebazaar.poolakey.callback.PurchaseCallback
import ir.cafebazaar.poolakey.config.PaymentConfiguration
import ir.cafebazaar.poolakey.config.SecurityCheck
import ir.cafebazaar.poolakey.request.PurchaseRequest

/**
 * 🏪 درگاه پرداخت کافه‌بازار (Poolakey).
 *
 * خرید release فقط بعد از تأیید امضای RSA توسط Poolakey پذیرفته می‌شود.
 */
class BazaarBilling(
    private val activity: FlutterFragmentActivity,
    publicKey: String,
) {
    private val receiptVerifier = StoreReceiptVerifier(
        activity.packageName, mapOf(StoreVendor.BAZAAR to publicKey),
    )
    private val key = publicKey
    private val handler = Handler(Looper.getMainLooper())
    private var connection: Connection? = null
    private var timeout: Runnable? = null
    private val gate = BillingConnectionGate<Payment>(::startAttempt)

    val isConfigured: Boolean get() = key.isNotBlank()

    fun connect() {
        if (isConfigured) gate.connect()
    }

    private fun cancelTimeout() {
        timeout?.let { handler.removeCallbacks(it) }
        timeout = null
    }

    private fun disconnectOld() {
        val old = connection
        connection = null
        runCatching { old?.disconnect() }
    }

    private fun failAttempt(attempt: Long, message: String) {
        if (!gate.isCurrent(attempt)) return
        cancelTimeout()
        gate.fail(attempt, message)
        disconnectOld()
    }

    private fun startAttempt(attempt: Long) {
        cancelTimeout()
        disconnectOld()
        if (!StoreVendor.isInstalled(activity, StoreVendor.BAZAAR_PACKAGE)) {
            gate.fail(attempt, "برای خرید، ابتدا برنامه رسمی کافه‌بازار را نصب کنید")
            return
        }
        val timer = Runnable {
            failAttempt(attempt, "ارتباط با بازار طول کشید؛ اینترنت و نسخه بازار را بررسی کنید")
        }
        timeout = timer
        handler.postDelayed(timer, 12_000)
        try {
            // A fresh Payment instance is used for reconnects. Poolakey disposes
            // its internal background thread when an earlier connection is closed.
            val client = Payment(
                activity,
                PaymentConfiguration(localSecurityCheck = SecurityCheck.Enable(key)),
            )
            connection = client.connect {
                connectionSucceed {
                    // Always post, even for a synchronous SDK callback; assignment
                    // of the Connection handle must finish before invoking a purchase.
                    handler.post {
                        if (gate.isCurrent(attempt)) {
                            cancelTimeout()
                            gate.succeed(attempt, client)
                        }
                    }
                }
                connectionFailed { _ ->
                    handler.post {
                        failAttempt(attempt, "ارتباط با بازار برقرار نشد؛ بازار را به‌روز کنید و دوباره تلاش کنید")
                    }
                }
                disconnected {
                    handler.post {
                        failAttempt(attempt, "ارتباط با بازار قطع شد؛ دوباره تلاش کنید")
                    }
                }
            }
        } catch (_: Exception) {
            failAttempt(attempt, "آماده‌سازی پرداخت بازار انجام نشد")
        }
    }

    private fun withPayment(callback: (BillingOutcome) -> Unit, action: (Payment) -> Unit) {
        if (!isConfigured) {
            callback(BillingOutcome.failure("کلید عمومی فروشگاه پیکربندی نشده است"))
            return
        }
        gate.use(
            ready = { client ->
                try {
                    action(client)
                } catch (_: Exception) {
                    callback(BillingOutcome.failure("شروع عملیات پرداخت بازار ممکن نیست"))
                }
            },
            failed = { message -> callback(BillingOutcome.failure(message)) },
        )
    }

    fun purchase(
        registry: ActivityResultRegistry,
        productId: String,
        payload: String,
        callback: (BillingOutcome) -> Unit,
    ) {
        withPayment(callback) { client ->
            val request = PurchaseRequest(productId = productId, payload = payload)
            val poolakeyCallback: PurchaseCallback.() -> Unit = {
                purchaseSucceed { info ->
                    if (info.productId != productId) {
                        callback(BillingOutcome.failure("شناسه محصول با رسید فروشگاه هم‌خوان نیست"))
                    } else {
                        callback(
                            receiptVerifier.verify(
                                StoreVendor.BAZAAR,
                                info.originalJson,
                                info.dataSignature,
                                productId,
                            )
                        )
                    }
                }
                purchaseCanceled { callback(BillingOutcome.failure("پرداخت لغو شد")) }
                purchaseFailed { callback(BillingOutcome.failure("پرداخت توسط فروشگاه تأیید نشد")) }
                failedToBeginFlow { callback(BillingOutcome.failure("شروع پرداخت ممکن نیست")) }
            }
            client.purchaseProduct(registry, request, poolakeyCallback)
        }
    }

    fun restore(productId: String, callback: (BillingOutcome) -> Unit) {
        withPayment(callback) { client ->
            client.getPurchasedProducts {
                querySucceed { purchases ->
                    val active = purchases.firstOrNull { it.productId == productId }
                    if (active == null) {
                        callback(BillingOutcome.notOwned())
                    } else {
                        callback(
                            receiptVerifier.verify(
                                StoreVendor.BAZAAR,
                                active.originalJson,
                                active.dataSignature,
                                productId,
                            )
                        )
                    }
                }
                queryFailed { callback(BillingOutcome.failure("بازیابی خرید از فروشگاه انجام نشد")) }
            }
        }
    }

    fun consume(purchaseToken: String, callback: (BillingOutcome) -> Unit) {
        withPayment(callback) { client ->
            client.consumeProduct(purchaseToken) {
                consumeSucceed { callback(BillingOutcome.success(message = "خرید مصرف شد")) }
                consumeFailed { callback(BillingOutcome.failure("مصرف خرید تأیید نشد")) }
            }
        }
    }

    fun dispose() {
        cancelTimeout()
        gate.close()
        disconnectOld()
    }
}
