// Retire l'écran de chargement HTML une fois la première image de l'app
// dessinée (web seulement ; ne fait rien ailleurs).
export 'splash_stub.dart' if (dart.library.js_interop) 'splash_web.dart';
