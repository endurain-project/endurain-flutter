package com.endurain.endurain.watch

import android.app.Application
import com.google.android.gms.common.ConnectionResult
import com.google.android.gms.common.api.ApiException
import com.google.android.gms.common.api.CommonStatusCodes
import com.google.android.gms.common.api.Status
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import java.util.concurrent.ExecutionException
import java.util.concurrent.TimeoutException

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [35], application = Application::class)
class DataLayerWatchLinkTest {
    /** What a Play Services call throws when it cannot connect because of [connectionError]. */
    private fun notConnected(connectionError: Int): Exception =
        ExecutionException(
            ApiException(
                Status(ConnectionResult(connectionError), "API: Wearable.API", CommonStatusCodes.API_NOT_CONNECTED),
            ),
        )

    @Test
    fun tellsAMissingWearServiceFromAFailure() {
        val cases =
            mapOf(
                // No Wear OS companion app, or no usable Play Services.
                notConnected(ConnectionResult.API_UNAVAILABLE) to true,
                notConnected(ConnectionResult.SERVICE_MISSING) to true,
                notConnected(ConnectionResult.SERVICE_DISABLED) to true,
                notConnected(ConnectionResult.SERVICE_INVALID) to true,
                // The service is there and may still hold sessions.
                notConnected(ConnectionResult.SERVICE_UPDATING) to false,
                ExecutionException(ApiException(Status(CommonStatusCodes.INTERNAL_ERROR))) to false,
                TimeoutException() to false,
            )
        for ((error, missing) in cases) {
            assertEquals("$error", missing, DataLayerWatchLink.isWearServiceMissing(error))
        }
    }
}
