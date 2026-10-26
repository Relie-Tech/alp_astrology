import 'dart:js_interop';

@JS('triggerAlpPwaInstall')
external void _triggerAlpPwaInstall();

@JS('isAlpPwaInstalled')
external bool _isAlpPwaInstalled();

/// Web implementation triggering JavaScript PWA install prompt.
void triggerPlatformPwaInstall() {
  try {
    _triggerAlpPwaInstall();
  } catch (_) {}
}

/// Checks if app is already running in installed standalone mode.
bool isPwaAlreadyInstalled() {
  try {
    return _isAlpPwaInstalled();
  } catch (_) {
    return false;
  }
}
