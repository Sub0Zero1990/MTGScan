# Regole R8 per la build release (applicate oltre a quelle dei plugin).

# google_mlkit_text_recognition: il plugin referenzia i riconoscitori di
# tutti gli script (cinese, devanagari, giapponese, coreano), ma l'app
# include solo il latino. Senza queste regole R8 fallisce per classi
# mancanti.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**

# ML Kit si inizializza con i ComponentRegistrar di Firebase Components,
# istanziati per riflessione dai nomi nel manifest. In modalità R8 "full"
# `-keep class * implements ComponentRegistrar` (regola delle librerie)
# conserva la classe ma NON il costruttore senza argomenti: i registrar
# non si creano, SharedPrefManager resta null e ogni
# `InputImage.fromByteArray` fallisce con una NullPointerException
# (InputImageConverterError a ogni frame: lo scanner non riconosce nulla).
-keep class * implements com.google.firebase.components.ComponentRegistrar {
    public <init>();
}

# Rete di sicurezza per le altre classi di ML Kit usate per riflessione o
# dal codice nativo dell'OCR incluso nell'app.
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_text_bundled_common.** { *; }
