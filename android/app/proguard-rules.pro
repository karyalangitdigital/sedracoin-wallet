# Flutter Proguard Rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }
-dontwarn io.flutter.embedding.engine.deferredcomponents.**

# Play Core deferred components
-dontwarn com.google.android.play.core.**

# Tangem SDK
-keep class com.tangem.** { *; }
-dontwarn com.tangem.**

# gRPC & Protobuf
-keep class io.grpc.** { *; }
-dontwarn io.grpc.**
-keep class com.google.protobuf.** { *; }
-dontwarn com.google.protobuf.**
-dontwarn okio.**
-dontwarn java.lang.invoke.**

# Optional TLS/JDK providers referenced by OkHttp and eddsa but absent on Android
-dontwarn org.conscrypt.**
-dontwarn org.openjsse.**
-dontwarn sun.security.x509.**
