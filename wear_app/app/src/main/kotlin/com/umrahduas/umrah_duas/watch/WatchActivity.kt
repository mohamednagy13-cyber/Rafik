package com.umrahduas.umrah_duas.watch

import android.content.Context
import android.os.Bundle
import androidx.activity.ComponentActivity
import com.umrahduas.umrah_duas.AppLanguage

/** Follows the language of the phone app, even when it changes while this is open. */
abstract class WatchActivity : ComponentActivity() {
    private var shownLanguage = ""

    override fun attachBaseContext(base: Context) {
        PhoneSettings.useWatchLanguageUntilSynced(base)
        super.attachBaseContext(AppLanguage.localized(base))
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        shownLanguage = AppLanguage.code(this)
    }

    override fun onResume() {
        super.onResume()
        recreateIfLanguageChanged()
    }

    protected fun recreateIfLanguageChanged(): Boolean {
        val changed = AppLanguage.code(this) != shownLanguage
        if (changed) recreate()
        return changed
    }
}
