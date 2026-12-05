package com.example.skyceerandroid

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import org.w3c.dom.Element
import java.io.File
import java.lang.reflect.Modifier
import javax.xml.parsers.DocumentBuilderFactory

/**
 * Guards the invariant that crashed the shell: `MainActivity` inflates one
 * activity layout per persona, and Hotwire Native requires a
 * `NavigatorConfiguration` for every `NavigatorHost` in that layout. A host
 * without a tab throws `IllegalStateException("No configuration found for
 * NavigatorHost")` during `setContentView`, before the first page loads.
 */
class MobileTabsLayoutTest {
    @Test
    fun `employee layout declares exactly the employee tab hosts`() {
        val layoutHosts = navigatorHostIds("activity_main.xml")
        val tabHosts = MobileTabs.client(COMPANY_ID).map { it.hostId }.toSet()

        assertTrue("activity_main.xml has no NavigatorHost", layoutHosts.isNotEmpty())
        assertEquals(
            "activity_main.xml must declare one NavigatorHost per employee tab (and no others)",
            tabHosts,
            layoutHosts
        )
    }

    @Test
    fun `staff layout declares exactly the staff tab hosts`() {
        val layoutHosts = navigatorHostIds("activity_main_admin.xml")
        val tabHosts = MobileTabs.admin().map { it.hostId }.toSet()

        assertTrue("activity_main_admin.xml has no NavigatorHost", layoutHosts.isNotEmpty())
        assertEquals(
            "activity_main_admin.xml must declare one NavigatorHost per staff tab (and no others)",
            tabHosts,
            layoutHosts
        )
    }

    @Test
    fun `the two personas never share a layout`() {
        assertTrue(MobileTabs.clientLayout != MobileTabs.adminLayout)
    }

    private fun navigatorHostIds(layoutName: String): Set<Int> {
        val file = layoutFile(layoutName)
        val document = DocumentBuilderFactory.newInstance()
            .newDocumentBuilder()
            .parse(file)
        val nodes = document.getElementsByTagName(FRAGMENT_CONTAINER_VIEW)

        val ids = mutableSetOf<Int>()
        for (index in 0 until nodes.length) {
            val element = nodes.item(index) as Element
            val rawId: String = element.getAttribute("android:id")
            val name = rawId.removePrefix("@+id/").removePrefix("@id/")
            ids += rId(name) ?: error("$layoutName references @id/$name but R.id has no such field")
        }
        return ids
    }

    private fun layoutFile(layoutName: String): File {
        val start: String = System.getProperty("user.dir") ?: "."
        var directory: File? = File(start)
        while (directory != null) {
            val candidate = File(directory, "src/main/res/layout/$layoutName")
            if (candidate.isFile) return candidate
            directory = directory.parentFile
        }
        error("Could not find src/main/res/layout/$layoutName from $start")
    }

    private companion object {
        const val FRAGMENT_CONTAINER_VIEW = "androidx.fragment.app.FragmentContainerView"
        const val COMPANY_ID = "00000000-0000-0000-0000-000000000000"

        val R_IDS: Map<String, Int> = R.id::class.java.fields
            .filter { Modifier.isStatic(it.modifiers) }
            .associate { it.name to it.getInt(null) }

        fun rId(name: String): Int? = R_IDS[name]
    }
}
