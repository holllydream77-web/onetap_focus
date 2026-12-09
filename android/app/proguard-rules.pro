# R8 / ProGuard rules for release builds (applied automatically by the Flutter
# Gradle plugin because this file exists next to build.gradle.kts).

# --- WorkManager / Room ------------------------------------------------------
# Pulled in transitively by google_mobile_ads. WorkManager creates its Room
# database by reflection (Class.newInstance on WorkDatabase_Impl). R8 full mode
# (AGP 8+/9) does not keep the implicit default constructor, and the old Room
# 2.2.5 consumer rule ("-keep class * extends RoomDatabase") keeps only the
# class name. Without this the app crashes on start-up with
# "Failed to create an instance of androidx.work.impl.WorkDatabase".
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class androidx.work.impl.WorkDatabase_Impl { *; }

# --- androidx.startup --------------------------------------------------------
# Initializers (WorkManagerInitializer, etc.) are instantiated by reflection
# from the manifest metadata.
-keep class * extends androidx.startup.Initializer { <init>(); }