# Flutter rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# GetX rules
-keep class com.getwidgets.** { *; }
-keep class com.getx.** { *; }

# Flutter Local Notifications rules
-keep class com.dexterous.flutterlocalnotifications.** { *; }

# Sqflite rules
-keep class com.tekartik.sqflite.** { *; }

# Keep model classes from being obfuscated/stripped
-keep class com.islambook.athkar_muslm.data.models.** { *; }
-keep class com.islambook.athkar_muslm.data.models.azkar_models.** { *; }

# Vibration rules
-keep class com.benjaminabel.vibration.** { *; }

# Geolocator rules
-keep class com.baseflow.geolocator.** { *; }

# Flutter Compass rules
-keep class com.hemanthraj.flutter_compass.** { *; }

# Suppress Play Core warnings
-dontwarn com.google.android.play.core.**
-dontwarn com.google.android.gms.common.**

# General rules for reflection-based plugins
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes Exceptions
-keepattributes InnerClasses
-keepattributes EnclosingMethod
