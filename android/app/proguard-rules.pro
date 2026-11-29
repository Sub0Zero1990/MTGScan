# Regole R8 per la build release (applicate oltre a quelle dei plugin).

# google_mlkit_text_recognition: il plugin referenzia i riconoscitori di
# tutti gli script (cinese, devanagari, giapponese, coreano), ma l'app
# include solo il latino. Senza queste regole R8 fallisce per classi
# mancanti.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
