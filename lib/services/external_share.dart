import 'external_share_stub.dart'
    if (dart.library.html) 'external_share_web.dart' as platform_share;

/// Membuka tautan eksternal (seperti WhatsApp wa.me) di tab baru pada browser.
Future<bool> openExternalUrl(String url) {
  return platform_share.openExternalUrl(url);
}
