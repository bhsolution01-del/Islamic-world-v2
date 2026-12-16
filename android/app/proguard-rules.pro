# Keep Flutter embedding classes.
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep shared_preferences classes
-keep class io.flutter.plugins.sharedpreferences.** { *; }

# Keep flutter_svg classes
-keep class com.github.sudo.** { *; }

# Keep serialization for data classes
-keep class com.islamicworld.app.** { *; }

# Keep enum values
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}