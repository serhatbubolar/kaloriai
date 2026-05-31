## Flutter wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }
-dontwarn io.flutter.embedding.**

## Google Play Services & AdMob
-keep class com.google.android.gms.** { *; }
-keep class com.google.ads.** { *; }
-dontwarn com.google.android.gms.**

## Firebase
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**

## In-App Purchase
-keep class com.android.vending.billing.** { *; }

## Gson (Firebase serialization)
-keepattributes Signature
-keepattributes *Annotation*
-dontwarn sun.misc.**
-keep class * extends com.google.gson.TypeAdapter
-keep class * implements com.google.gson.TypeAdapterFactory
-keep class * implements com.google.gson.JsonSerializer
-keep class * implements com.google.gson.JsonDeserializer

## OkHttp (networking)
-dontwarn okhttp3.**
-dontwarn okio.**
-dontwarn javax.annotation.**

## Kotlin
-dontwarn kotlin.**
-keep class kotlin.** { *; }

## Genel
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile
