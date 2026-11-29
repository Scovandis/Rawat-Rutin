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
