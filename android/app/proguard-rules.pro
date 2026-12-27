# Flutter & R8 Keep Rules untuk RawatRutin

# Lindungi kelas penjadwal notifikasi lokal & model serialisasi Gson saat R8 aktif
-keep class com.dexterous.** { *; }
-keepattributes Signature, InnerClasses, EnclosingMethod
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}

# Lindungi SQLite / Drift JNI bindings jika digunakan
-keep class net.sqlcipher.** { *; }
-keep class androidx.sqlite.** { *; }

# Lindungi WidgetProvider & store Android Home Widget saat R8 aktif
-keep class com.rawat.rawat.widget.** { *; }

# Abaikan script OCR opsional ML Kit yang tidak dibundel (hanya memakai Latin)
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
