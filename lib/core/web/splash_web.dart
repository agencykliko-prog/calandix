import 'dart:js_interop';
import 'dart:js_interop_unsafe';

/// Appelle `window.cxHideSplash`, défini dans `web/flutter_bootstrap.js`.
void hideSplash() {
  if (globalContext.has('cxHideSplash')) {
    globalContext.callMethod('cxHideSplash'.toJS);
  }
}
