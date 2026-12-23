package com.parsaapps.amoozesh_fandoghi

import org.junit.Assert.*
import org.junit.Test

class BillingConnectionGateTest {
    @Test fun startupAndEarlyPurchaseShareOneAttempt() {
        val attempts = mutableListOf<Long>()
        val ready = mutableListOf<String>()
        val failures = mutableListOf<String>()
        val gate = BillingConnectionGate<String> { attempts.add(it) }
        gate.connect()
        gate.use({ ready.add("purchase:$it") }, { failures.add(it) })
        gate.use({ ready.add("restore:$it") }, { failures.add(it) })
        assertEquals(1, attempts.size)
        assertTrue(ready.isEmpty())
        assertTrue(failures.isEmpty())
        gate.succeed(attempts.single(), "market")
        assertEquals(listOf("purchase:market", "restore:market"), ready)
        assertTrue(failures.isEmpty())
        gate.succeed(attempts.single(), "duplicate")
        assertEquals(2, ready.size)
        gate.use({ ready.add("next:$it") }, { failures.add(it) })
        assertEquals("next:market", ready.last())
        assertEquals(1, attempts.size)
    }

    @Test fun failureAllowsRetryAndIgnoresOldCallbacks() {
        val attempts = mutableListOf<Long>()
        val ready = mutableListOf<String>()
        val failures = mutableListOf<String>()
        val gate = BillingConnectionGate<String> { attempts.add(it) }
        gate.use({ ready.add(it) }, { failures.add(it) })
        val old = attempts.single()
        gate.fail(old, "timeout")
        assertEquals(listOf("timeout"), failures)
        gate.use({ ready.add(it) }, { failures.add(it) })
        val new = attempts.last()
        assertNotEquals(old, new)
        gate.succeed(old, "stale")
        gate.fail(old, "stale-error")
        assertTrue(ready.isEmpty())
        gate.succeed(new, "fresh")
        assertEquals(listOf("fresh"), ready)
        assertEquals(listOf("timeout"), failures)
    }

    @Test fun storeDisconnectReopensConnectionOnlyOnNextRequest() {
        val attempts = mutableListOf<Long>()
        val gate = BillingConnectionGate<Int> { attempts.add(it) }
        val results = mutableListOf<Int>()
        gate.use({ results.add(it) }, { fail(it) })
        gate.succeed(attempts.single(), 1)
        gate.fail(attempts.single(), "disconnected")
        assertEquals(1, attempts.size)
        gate.use({ results.add(it) }, { fail(it) })
        assertEquals(2, attempts.size)
        gate.succeed(attempts.last(), 2)
        assertEquals(listOf(1, 2), results)
    }

    @Test fun disposedActivityCannotLaunchQueuedCheckout() {
        val attempts = mutableListOf<Long>()
        val ready = mutableListOf<String>()
        val failed = mutableListOf<String>()
        val gate = BillingConnectionGate<String> { attempts.add(it) }
        gate.use({ ready.add(it) }, { failed.add(it) })
        gate.close()
        gate.succeed(attempts.single(), "late")
        gate.use({ ready.add(it) }, { failed.add(it) })
        assertTrue(ready.isEmpty())
        assertEquals(2, failed.size)
        assertEquals(1, attempts.size)
    }
}
