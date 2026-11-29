package com.example.skyceerandroid

import dev.hotwire.core.turbo.errors.VisitError

/** Implemented by activities that host [SkyceerWebFragment]. */
interface MobileWebListener {
    fun onMobileWebLocationChanged(url: String?)

    fun onMobileWebError(error: VisitError) {}
}
