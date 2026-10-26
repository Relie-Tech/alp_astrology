import 'pwa_install_stub.dart'
    if (dart.library.js_interop) 'pwa_install_web.dart' as impl;

/// Triggers PWA installation prompt if available on Web.
void triggerPwaInstall() {
  impl.triggerPlatformPwaInstall();
}

/// Returns true if the app is already installed and running as a standalone PWA.
bool isPwaInstalled() {
  return impl.isPwaAlreadyInstalled();
}
