package com.example.skyceerandroid

import androidx.annotation.DrawableRes
import androidx.annotation.IdRes
import androidx.annotation.LayoutRes
import androidx.annotation.StringRes
import dev.hotwire.navigation.navigator.NavigatorConfiguration

/**
 * The one source of truth for the bottom tabs of each persona.
 *
 * A [TabSpec.hostId] is only an id until the activity layout declares a matching
 * `NavigatorHost`; Hotwire Native resolves every inflated host by id and throws
 * `IllegalStateException("No configuration found for NavigatorHost")` when one
 * has no configuration. That means the layout and this list must agree in both
 * directions:
 *
 *  - every host in the layout must have a tab here (an extra host crashes the
 *    shell during `setContentView`), and
 *  - every tab here must have a host in the layout (the tab bar crashes when
 *    it loads).
 *
 * [MobileTabsLayoutTest] enforces the pairing.
 */
internal object MobileTabs {
    data class TabSpec(
        @param:StringRes val titleResId: Int,
        @param:DrawableRes val iconResId: Int,
        val name: String,
        @param:IdRes val hostId: Int,
        val path: String
    ) {
        fun configuration(baseUrl: String) = NavigatorConfiguration(
            name = name,
            navigatorHostId = hostId,
            startLocation = "$baseUrl$path"
        )
    }

    /** Employee shell: five company-scoped hosts. */
    @LayoutRes
    val clientLayout = R.layout.activity_main

    /** Staff shell: three hosts. */
    @LayoutRes
    val adminLayout = R.layout.activity_main_admin

    fun client(companyId: String): List<TabSpec> {
        val root = "/mobile/companies/$companyId"
        return listOf(
            TabSpec(
                titleResId = R.string.tab_home,
                iconResId = R.drawable.ic_tab_home,
                name = "home",
                hostId = R.id.home_navigator_host,
                path = "$root/home"
            ),
            TabSpec(
                titleResId = R.string.tab_notifications,
                iconResId = R.drawable.ic_tab_notifications,
                name = "notifications",
                hostId = R.id.notifications_navigator_host,
                path = "$root/notifications"
            ),
            TabSpec(
                titleResId = R.string.tab_profile,
                iconResId = R.drawable.ic_tab_employee,
                name = "employee",
                hostId = R.id.employee_navigator_host,
                path = "$root/employee"
            ),
            TabSpec(
                titleResId = R.string.tab_attendance,
                iconResId = R.drawable.ic_tab_attendance,
                name = "attendance",
                hostId = R.id.attendance_navigator_host,
                path = "$root/attendance_month"
            ),
            TabSpec(
                titleResId = R.string.tab_operations,
                iconResId = R.drawable.ic_tab_operations,
                name = "operations",
                hostId = R.id.operations_navigator_host,
                path = "$root/operations"
            )
        )
    }

    fun admin(): List<TabSpec> = listOf(
        TabSpec(
            titleResId = R.string.tab_home,
            iconResId = R.drawable.ic_tab_home,
            name = "admin_home",
            hostId = R.id.home_navigator_host,
            path = "/mobile/admin/home"
        ),
        TabSpec(
            titleResId = R.string.tab_profile,
            iconResId = R.drawable.ic_tab_employee,
            name = "admin_profile",
            hostId = R.id.employee_navigator_host,
            path = "/mobile/admin/profile"
        ),
        TabSpec(
            titleResId = R.string.tab_tickets,
            iconResId = R.drawable.ic_tab_tickets,
            name = "admin_tickets",
            hostId = R.id.tickets_navigator_host,
            path = "/mobile/admin/tickets"
        )
    )
}
