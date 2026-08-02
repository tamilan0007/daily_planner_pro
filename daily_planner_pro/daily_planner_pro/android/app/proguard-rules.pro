# Keep flutter_local_notifications classes (reflection-based scheduling)
-keep class com.dexterous.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep Hive-generated / reflective classes
-keep class * extends com.hive.** { *; }
