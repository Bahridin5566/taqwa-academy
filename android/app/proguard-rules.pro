# Flutter wrappers
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# Keep JNI / native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

# Play Core / in-app updates
-keep class com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.**

# Notifications
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-dontwarn com.dexterous.flutterlocalnotifications.**

# Geolocator / location
-keep class com.baseflow.** { *; }
-dontwarn com.baseflow.**

# Gson-style reflective models used by plugins (if any)
-keepattributes Signature
-keepattributes *Annotation*
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile
