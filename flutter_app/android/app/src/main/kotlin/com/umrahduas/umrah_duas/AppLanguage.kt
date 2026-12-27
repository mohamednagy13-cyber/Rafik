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
    private val labelColumns = listOf("en", "ur", "id")

    /** Each has a file in assets/data/lang that translates the English texts. */
    private val fileLanguages = listOf("tr", "fr", "bn", "hi", "ms")

    private val supported = listOf("ar") + labelColumns + fileLanguages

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

    /** The texts of the last language read from a file, with its code. */
    @Volatile
    private var cachedTexts: Pair<String, JSONObject>? = null

    private fun json(context: Context, asset: String, key: String): JSONObject? =
        try {
            context.assets
                .open("flutter_assets/assets/data/$asset")
                .bufferedReader(Charsets.UTF_8)
                .use { JSONObject(it.readText()).getJSONObject(key) }
        } catch (_: Exception) {
            null
        }

    /** [english] in the language of [code], or unchanged without a translation. */
    private fun fromFile(context: Context, code: String, english: String): String {
        val texts = cachedTexts?.takeIf { it.first == code }?.second
            ?: json(context, "lang/$code.json", "texts")
                ?.also { cachedTexts = code to it }
            ?: return english
        return texts.optString(english).ifEmpty { english }
    }

    private val numberPrefix = Regex("^([٠-٩0-9]+)\\.\\s*")
    private const val ARABIC_DIGITS = "٠١٢٣٤٥٦٧٨٩"

    /** Dua title from the same translation file the app uses; Arabic if absent. */
    fun duaTitle(context: Context, arabic: String): String {
        val code = code(context)
        if (code == "ar") return arabic
        val titles = cachedTitles
            ?: json(context, "card_labels.json", "titles")?.also { cachedTitles = it }
            ?: return arabic
        val prefix = numberPrefix.find(arabic)
        val row = titles.optJSONArray(arabic.substring(prefix?.value?.length ?: 0))
            ?: return arabic
        // A file language starts from the English title.
        val column = labelColumns.indexOf(code).coerceAtLeast(0)
        val label = row.optString(column).ifEmpty { return arabic }
        val translated =
            if (code in fileLanguages) fromFile(context, code, label) else label
        val digits = prefix?.groupValues?.get(1) ?: return translated
        val number = digits.map { d ->
            val i = ARABIC_DIGITS.indexOf(d)
            if (i < 0) d else '0' + i
        }.joinToString("")
        return "$number. $translated"
    }
}
