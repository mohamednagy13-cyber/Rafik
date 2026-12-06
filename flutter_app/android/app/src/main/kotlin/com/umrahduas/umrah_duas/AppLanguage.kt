package com.umrahduas.umrah_duas

import android.content.Context
import android.content.res.Configuration
import org.json.JSONObject
import java.util.Locale

/**
 * The language chosen inside the app, which widgets and notifications follow
 * whatever the phone's own language is.
 */
object AppLanguage {
    private const val PREFS_NAME = "umrah_language_prefs"
    private const val KEY_CODE = "code"

    /** Order matches the rows of card_labels.json: [en, ur, id]. */
    private val supported = listOf("ar", "en", "ur", "id")

    fun save(context: Context, code: String) {
        if (code !in supported) return
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY_CODE, code)
            .apply()
    }

    /** Arabic until the app says otherwise, which is also the app's default. */
    fun code(context: Context): String =
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .getString(KEY_CODE, null) ?: "ar"

    fun isRtl(context: Context): Boolean = code(context).let { it == "ar" || it == "ur" }

    /** A context whose string resources are in the app's language. */
    fun localized(context: Context): Context {
        val config = Configuration(context.resources.configuration)
        config.setLocale(Locale(code(context)))
        return context.createConfigurationContext(config)
    }

    @Volatile
    private var cachedTitles: JSONObject? = null

    private val numberPrefix = Regex("^([٠-٩0-9]+)\\.\\s*")
    private const val ARABIC_DIGITS = "٠١٢٣٤٥٦٧٨٩"

    /** Dua title from the same translation file the app uses; Arabic if absent. */
    fun duaTitle(context: Context, arabic: String): String {
        val column = supported.indexOf(code(context)) - 1
        if (column < 0) return arabic
        val titles = cachedTitles ?: try {
            context.assets
                .open("flutter_assets/assets/data/card_labels.json")
                .bufferedReader(Charsets.UTF_8)
                .use { JSONObject(it.readText()).getJSONObject("titles") }
                .also { cachedTitles = it }
        } catch (_: Exception) {
            return arabic
        }
        val prefix = numberPrefix.find(arabic)
        val row = titles.optJSONArray(arabic.substring(prefix?.value?.length ?: 0))
            ?: return arabic
        val translated = row.optString(column).ifEmpty { return arabic }
        val digits = prefix?.groupValues?.get(1) ?: return translated
        val number = digits.map { d ->
            val i = ARABIC_DIGITS.indexOf(d)
            if (i < 0) d else '0' + i
        }.joinToString("")
        return "$number. $translated"
    }
}
