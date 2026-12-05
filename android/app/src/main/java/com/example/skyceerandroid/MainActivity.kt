package com.example.skyceerandroid

import android.content.Intent
import android.os.Bundle
import android.view.View
import androidx.activity.enableEdgeToEdge
import androidx.activity.viewModels
import dev.hotwire.core.turbo.errors.HttpError
import dev.hotwire.core.turbo.errors.VisitError
import dev.hotwire.core.turbo.webview.WebViewInfo
import dev.hotwire.core.turbo.webview.WebViewVersionCompatibility
import dev.hotwire.navigation.activities.HotwireActivity
import dev.hotwire.navigation.navigator.Navigator
import dev.hotwire.navigation.navigator.NavigatorConfiguration
import dev.hotwire.navigation.tabs.HotwireBottomNavigationController
import dev.hotwire.navigation.tabs.HotwireBottomTab
import dev.hotwire.navigation.util.applyDefaultImeWindowInsets

/**
 * Authenticated shell with two personas:
 *  - client: 5 employee tabs rooted at /mobile/companies/<company_id>
 *  - admin:  3 staff tabs rooted at /mobile/admin
 * The persona and company id are routing hints stored at sign-in; the server
 * authorizes every page. A 404 or either sign-in page returns to sign-in.
 */
class MainActivity : HotwireActivity(), MobileWebListener {
    private val viewModel: MainActivityViewModel by viewModels()
    private lateinit var bottomNavigationController: HotwireBottomNavigationController
    private var mode: String = MobileSessionStore.MODE_CLIENT
    private var companyId: String? = null
    private var transitioning = false

    override fun onCreate(savedInstanceState: Bundle?) {
        mode = intent.getStringExtra(EXTRA_MODE)
            ?: MobileSessionStore.mode(this)
            ?: MobileSessionStore.MODE_CLIENT
        companyId = intent.getStringExtra(EXTRA_COMPANY_ID)
            ?: MobileSessionStore.companyId(this)

        if (mode != MobileSessionStore.MODE_CLIENT && mode != MobileSessionStore.MODE_ADMIN) {
            super.onCreate(savedInstanceState)
            startSignInActivity()
            return
        }

        if (isClientMode() && companyId == null) {
            super.onCreate(savedInstanceState)
            startSignInActivity()
            return
        }

        enableEdgeToEdge()
        super.onCreate(savedInstanceState)

        setContentView(R.layout.activity_main)
        findViewById<View>(R.id.root).applyDefaultImeWindowInsets()

        bottomNavigationController = HotwireBottomNavigationController(
            activity = this,
            view = findViewById(R.id.bottom_nav),
            lazyLoadTabs = true,
            initialVisibility = HotwireBottomNavigationController.Visibility.HIDDEN
        )
        // Hide immediately; the first authenticated visit will reveal it.
        bottomNavigationController.view.visibility = View.GONE
        val initialTabIndex = viewModel.selectedTabIndex
            .coerceIn(0, (buildTabs().size - 1).coerceAtLeast(0))
        bottomNavigationController.load(buildTabs(), initialTabIndex)
        bottomNavigationController.setOnTabSelectedListener { index, _ ->
            if (isClientMode() &&
                viewModel.selectedTabIndex == CLIENT_PROFILE_TAB_INDEX &&
                index != CLIENT_PROFILE_TAB_INDEX
            ) {
                clearProfileStack()
            }
            viewModel.selectedTabIndex = index
        }

        WebViewVersionCompatibility.displayUpdateDialogIfOutdated(
            activity = this,
            requiredVersion = WebViewInfo.REQUIRED_WEBVIEW_VERSION
        )
    }

    override fun navigatorConfigurations(): List<NavigatorConfiguration> {
        if (isClientMode() && companyId == null) {
            return listOf(
                NavigatorConfiguration(
                    name = "sign_in",
                    startLocation = "${BuildConfig.BASE_URL}/mobile/sign_in",
                    navigatorHostId = R.id.home_navigator_host
                )
            )
        }

        return buildTabs().map { it.configuration }
    }

    override fun onNavigatorReady(navigator: Navigator) {
        val webView = navigator.session.webView
        webView.addJavascriptInterface(SkyceerMobileBridge(this, webView), "SkyceerMobile")

        if (::bottomNavigationController.isInitialized) {
            updateTabsVisibility(webView.url)
        }
    }

    override fun onMobileWebLocationChanged(url: String?) {
        if (transitioning) return

        if (CompanyUrl.isSignIn(url) || CompanyUrl.isAdminSignIn(url) || CompanyUrl.isMobileHome(url)) {
            hideTabs()
            startSignInActivity()
            return
        }

        if (CompanyUrl.isAdminPath(url)) {
            if (mode != MobileSessionStore.MODE_ADMIN) {
                switchMode(MobileSessionStore.MODE_ADMIN, null)
            } else {
                showTabs()
            }
            return
        }

        val id = CompanyUrl.companyId(url) ?: return

        if (mode != MobileSessionStore.MODE_CLIENT || id != companyId) {
            switchMode(MobileSessionStore.MODE_CLIENT, id)
        } else {
            showTabs()
        }
    }

    override fun onMobileWebError(error: VisitError) {
        if (error is HttpError && error.statusCode == 404) {
            hideTabs()
            startSignInActivity()
        }
    }

    override fun onStop() {
        // Payroll lives inside the client Profile tab. Do not leave it visible
        // when the app goes to the background or another employee picks up the
        // device. The staff workspace has no gated stack to clear.
        if (isClientMode() && ::bottomNavigationController.isInitialized) {
            clearProfileStack()
        }
        super.onStop()
    }

    /**
     * Each bottom tab owns a WebView. After a language change, reload every
     * loaded tab's current destination so none of them keep the old language.
     * Tabs that have not loaded yet pick up the new language when opened.
     */
    internal fun reloadTabsForLanguageChange() {
        if (!::bottomNavigationController.isInitialized) return

        bottomNavigationController.tabs.forEach { tab ->
            val navigator = delegate.findNavigatorHost(tab.configuration.navigatorHostId)?.navigator
                ?: return@forEach

            if (navigator.isReady()) {
                navigator.currentDestination?.refresh(displayProgress = false)
            }
        }
    }

    private fun switchMode(nextMode: String, nextCompanyId: String?) {
        mode = nextMode
        companyId = nextCompanyId
        MobileSessionStore.save(this, nextMode, nextCompanyId)
        viewModel.selectedTabIndex = 0

        if (::bottomNavigationController.isInitialized) {
            bottomNavigationController.load(buildTabs(), 0)
            showTabs()
        }
        delegate.resetNavigators()
    }

    private fun updateTabsVisibility(url: String?) {
        if (url == null) return

        val visible = CompanyUrl.companyId(url) != null ||
            (CompanyUrl.isAdminPath(url) && !CompanyUrl.isAdminSignIn(url))
        if (visible) showTabs() else hideTabs()
    }

    private fun showTabs() {
        if (!::bottomNavigationController.isInitialized) return
        bottomNavigationController.visibility = HotwireBottomNavigationController.Visibility.DEFAULT
    }

    private fun hideTabs() {
        if (!::bottomNavigationController.isInitialized) return
        bottomNavigationController.visibility = HotwireBottomNavigationController.Visibility.HIDDEN
    }

    private fun startSignInActivity() {
        if (transitioning) return
        transitioning = true
        MobileSessionStore.clear(this)

        startActivity(
            Intent(this, SignInActivity::class.java).addFlags(
                Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK
            )
        )
        finish()
    }

    private fun clearProfileStack() {
        delegate.findNavigatorHost(R.id.employee_navigator_host)?.navigator?.clearAll()
    }

    private fun isClientMode(): Boolean = mode == MobileSessionStore.MODE_CLIENT

    private fun buildTabs(): List<HotwireBottomTab> =
        if (isClientMode()) clientTabs(companyId.orEmpty()) else adminTabs()

    private fun clientTabs(id: String): List<HotwireBottomTab> {
        val root = "/mobile/companies/$id"
        return listOf(
            hotwireTab(
                titleResId = R.string.tab_home,
                iconResId = R.drawable.ic_tab_home,
                name = "home",
                navigatorHostId = R.id.home_navigator_host,
                path = "$root/home"
            ),
            hotwireTab(
                titleResId = R.string.tab_notifications,
                iconResId = R.drawable.ic_tab_notifications,
                name = "notifications",
                navigatorHostId = R.id.notifications_navigator_host,
                path = "$root/notifications"
            ),
            hotwireTab(
                titleResId = R.string.tab_profile,
                iconResId = R.drawable.ic_tab_employee,
                name = "employee",
                navigatorHostId = R.id.employee_navigator_host,
                path = "$root/employee"
            ),
            hotwireTab(
                titleResId = R.string.tab_attendance,
                iconResId = R.drawable.ic_tab_attendance,
                name = "attendance",
                navigatorHostId = R.id.attendance_navigator_host,
                path = "$root/attendance_month"
            ),
            hotwireTab(
                titleResId = R.string.tab_operations,
                iconResId = R.drawable.ic_tab_operations,
                name = "operations",
                navigatorHostId = R.id.operations_navigator_host,
                path = "$root/operations"
            )
        )
    }

    private fun adminTabs(): List<HotwireBottomTab> {
        val root = "/mobile/admin"
        return listOf(
            hotwireTab(
                titleResId = R.string.tab_home,
                iconResId = R.drawable.ic_tab_home,
                name = "admin_home",
                navigatorHostId = R.id.home_navigator_host,
                path = "$root/home"
            ),
            hotwireTab(
                titleResId = R.string.tab_profile,
                iconResId = R.drawable.ic_tab_employee,
                name = "admin_profile",
                navigatorHostId = R.id.employee_navigator_host,
                path = "$root/profile"
            ),
            hotwireTab(
                titleResId = R.string.tab_tickets,
                iconResId = R.drawable.ic_tab_tickets,
                name = "admin_tickets",
                navigatorHostId = R.id.tickets_navigator_host,
                path = "$root/tickets"
            )
        )
    }

    private fun hotwireTab(
        titleResId: Int,
        iconResId: Int,
        name: String,
        navigatorHostId: Int,
        path: String
    ) = HotwireBottomTab(
        title = getString(titleResId),
        iconResId = iconResId,
        configuration = NavigatorConfiguration(
            name = name,
            navigatorHostId = navigatorHostId,
            startLocation = "${BuildConfig.BASE_URL}$path"
        )
    )

    companion object {
        const val EXTRA_COMPANY_ID = "company_id"
        const val EXTRA_MODE = "mode"
        private const val CLIENT_PROFILE_TAB_INDEX = 2
    }
}
