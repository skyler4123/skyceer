package com.example.skyceerandroid

import android.content.Intent
import android.os.Bundle
import android.view.View
import androidx.activity.enableEdgeToEdge
import dev.hotwire.core.turbo.errors.VisitError
import dev.hotwire.core.turbo.webview.WebViewInfo
import dev.hotwire.core.turbo.webview.WebViewVersionCompatibility
import dev.hotwire.navigation.activities.HotwireActivity
import dev.hotwire.navigation.navigator.NavigatorConfiguration
import dev.hotwire.navigation.util.applyDefaultImeWindowInsets

/**
 * Unauthenticated entry point. It has no bottom navigation; the only thing it
 * does is load /mobile/sign_in and, once Rails redirects, persist the persona
 * (employee company home or staff admin home) and launch [MainActivity].
 */
class SignInActivity : HotwireActivity(), MobileWebListener {
    private var transitioning = false

    override fun onCreate(savedInstanceState: Bundle?) {
        enableEdgeToEdge()
        super.onCreate(savedInstanceState)

        // Fast path: an authenticated shell can start directly with the stored
        // persona. MainActivity returns here if the session has expired.
        when (MobileSessionStore.mode(this)) {
            MobileSessionStore.MODE_ADMIN -> {
                startMainActivity(MobileSessionStore.MODE_ADMIN, null)
                return
            }
            MobileSessionStore.MODE_CLIENT -> {
                MobileSessionStore.companyId(this)?.let { companyId ->
                    startMainActivity(MobileSessionStore.MODE_CLIENT, companyId)
                    return
                }
            }
        }

        setContentView(R.layout.activity_sign_in)
        findViewById<View>(R.id.sign_in_root).applyDefaultImeWindowInsets()

        WebViewVersionCompatibility.displayUpdateDialogIfOutdated(
            activity = this,
            requiredVersion = WebViewInfo.REQUIRED_WEBVIEW_VERSION
        )
    }

    override fun navigatorConfigurations(): List<NavigatorConfiguration> = listOf(
        NavigatorConfiguration(
            name = "sign_in",
            startLocation = "${BuildConfig.BASE_URL}/mobile/sign_in",
            navigatorHostId = R.id.sign_in_navigator_host
        )
    )

    override fun onMobileWebLocationChanged(url: String?) {
        if (transitioning) return

        if (CompanyUrl.isAdminHome(url)) {
            startMainActivity(MobileSessionStore.MODE_ADMIN, null)
            return
        }

        val companyId = CompanyUrl.companyId(url)
        if (companyId != null) {
            startMainActivity(MobileSessionStore.MODE_CLIENT, companyId)
            return
        }

        // The sign-in pages or the no-employee fallback mean there is no usable
        // persona; drop any stale values.
        if (CompanyUrl.isSignIn(url) || CompanyUrl.isAdminSignIn(url) || CompanyUrl.isMobileHome(url)) {
            MobileSessionStore.clear(this)
        }
    }

    override fun onMobileWebError(error: VisitError) {
        // Stay on this activity; Hotwire renders the error/retry view.
    }

    private fun startMainActivity(mode: String, companyId: String?) {
        if (transitioning) return
        transitioning = true
        MobileSessionStore.save(this, mode, companyId)

        val intent = Intent(this, MainActivity::class.java)
            .putExtra(MainActivity.EXTRA_MODE, mode)
        if (companyId != null) intent.putExtra(MainActivity.EXTRA_COMPANY_ID, companyId)

        startActivity(intent)
        finish()
    }
}
