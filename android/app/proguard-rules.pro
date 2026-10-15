# Keep WorkManager's Room database (the release build crashed at startup
# without this: "Failed to create an instance of class WorkDatabase").
-keep class androidx.work.** { *; }
-keep class * extends androidx.room.RoomDatabase
-keep class **_Impl { *; }
-keepclassmembers class * extends androidx.room.RoomDatabase {
    <init>();
}
