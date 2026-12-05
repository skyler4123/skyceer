package com.example.skyceerandroid

import android.content.Context

/**
 * Persists the signed-in persona and, for employees, the company routing hint.
 * Both values are hints only: every server request is still authorized against
 * the session. A stored company id with no mode (installs from before the staff
 * workspace) reads as a client session.
 */
object MobileSessionStore {
    const val MODE_CLIENT = "client"
    const val MODE_ADMIN = "admin"

    private const val PREFS = "skyceer_mobile"
    private const val KEY_MODE = "mode"
    private const val KEY_COMPANY_ID = "company_id"

    fun mode(context: Context): String? {
        val stored = prefs(context).getString(KEY_MODE, null)
        if (stored != null) return stored

        return if (companyId(context) != null) MODE_CLIENT else null
    }

    fun companyId(context: Context): String? =
        prefs(context).getString(KEY_COMPANY_ID, null)

    fun save(context: Context, mode: String, companyId: String? = null) {
        prefs(context).edit()
            .putString(KEY_MODE, mode)
            .putString(KEY_COMPANY_ID, companyId)
            .apply()
    }

    fun clear(context: Context) {
        prefs(context).edit()
            .remove(KEY_MODE)
            .remove(KEY_COMPANY_ID)
            .apply()
    }

    private fun prefs(context: Context) =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
}
