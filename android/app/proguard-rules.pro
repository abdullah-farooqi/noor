# flutter_local_notifications stores scheduled notifications with Gson. Without
# these, R8 strips the generic types and scheduling crashes in release builds.
-keepattributes Signature
-keepattributes *Annotation*
-keep class com.dexterous.** { *; }
-keep class * extends com.google.gson.reflect.TypeToken
-keep,allowobfuscation,allowshrinking class com.google.gson.reflect.TypeToken
-dontwarn com.google.android.play.core.**
