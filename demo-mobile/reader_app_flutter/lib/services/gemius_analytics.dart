import 'dart:convert';

import 'package:http/http.dart' as http;

/// Gemius priemonių (Gemius Prism / Audience matavimo) demo integracija.
///
/// Žingsniai su ekrano pasiekimais / veiksmais siunčiami į Gemius
/// duomenų rinkimo galinį tašką. Realioje gamyboje čia būtų naudojamas
/// oficialus Gemius mobilusis SDK; šiame deme pateikiamas REST sluoksnis.
class GemiusAnalytics {
  GemiusAnalytics({http.Client? client, this.siteId = 'DEMO_GEMIUS_SITE_ID'})
      : _client = client ?? http.Client();

  final http.Client _client;
  final String siteId;
  final String _collectorUrl = 'https://gadm.example.hit.gemius.pl/ppgemius.js-collector';

  Future<void> trackPageView(String pageName, {Map<String, String>? extra}) async {
    try {
      await _client.post(
        Uri.parse(_collectorUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'siteId': siteId,
          'event': 'pageview',
          'page': pageName,
          'timestamp': DateTime.now().toUtc().toIso8601String(),
          ...?extra,
        }),
      );
    } catch (_) {
      // Demo galinis taškas gali būti nepasiekiamas — įvykis praleidžiamas
    }
  }

  Future<void> trackMediaEvent({
    required String mediaId,
    required String action,
    required int positionSeconds,
  }) async {
    await trackPageView(
      'media:$mediaId',
      extra: {'mediaAction': action, 'position': '$positionSeconds'},
    );
  }
}
