# Tesseract4Android / Leptonica JNI code looks up these classes, fields
# (e.g. mNativeData) and callbacks by name, and the AAR ships no consumer
# rules, so R8 must not rename or strip them.
-keep class com.googlecode.tesseract.android.** { *; }
-keep class com.googlecode.leptonica.android.** { *; }
