# google_mlkit_text_recognition references the Chinese, Devanagari, Japanese
# and Korean recognizers as compileOnly. We bundle only the Latin model
# (ADR 0013), so those classes are absent on purpose.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
