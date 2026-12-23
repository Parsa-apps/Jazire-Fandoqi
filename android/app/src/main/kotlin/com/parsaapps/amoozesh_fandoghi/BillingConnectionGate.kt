package com.parsaapps.amoozesh_fandoghi

/**
 * Main-thread state machine for the asynchronous store handshake.
 * Each attempt has an epoch, so late callbacks from an old service cannot start a purchase.
 */
internal class BillingConnectionGate<T : Any>(
    private val begin: (Long) -> Unit,
) {
    private data class Waiting<T>(
        val ready: (T) -> Unit,
        val failed: (String) -> Unit,
    )
    private var epoch = 0L
    private var connecting = false
    private var connected: T? = null
    private var closed = false
    private val waiting = mutableListOf<Waiting<T>>()

    fun connect() {
        if (closed || connecting || connected != null) return
        connecting = true
        begin(++epoch)
    }

    fun use(ready: (T) -> Unit, failed: (String) -> Unit) {
        if (closed) {
            failed("پرداخت در این صفحه دیگر در دسترس نیست")
            return
        }
        connected?.let {
            ready(it)
            return
        }
        waiting.add(Waiting(ready, failed))
        connect()
    }

    fun isCurrent(attempt: Long): Boolean =
        !closed && epoch == attempt && (connecting || connected != null)

    fun succeed(attempt: Long, client: T) {
        if (!isCurrent(attempt) || !connecting) return
        connecting = false
        connected = client
        val pending = waiting.toList()
        waiting.clear()
        pending.forEach { it.ready(client) }
    }

    fun fail(attempt: Long, message: String) {
        if (!isCurrent(attempt)) return
        epoch++
        connecting = false
        connected = null
        val pending = waiting.toList()
        waiting.clear()
        pending.forEach { it.failed(message) }
    }

    fun close() {
        if (closed) return
        closed = true
        epoch++
        connecting = false
        connected = null
        val pending = waiting.toList()
        waiting.clear()
        pending.forEach { it.failed("ارتباط پرداخت بسته شد") }
    }
}
