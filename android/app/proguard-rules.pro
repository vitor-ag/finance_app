# Gson reads these generic signatures when loading scheduled notifications.
-keepattributes Signature
-keep,allowobfuscation,allowshrinking class com.google.gson.reflect.TypeToken
-keep,allowobfuscation,allowshrinking class * extends com.google.gson.reflect.TypeToken

# The notification plugin stores these models as JSON using their field names.
-keep class com.dexterous.flutterlocalnotifications.models.** { *; }
