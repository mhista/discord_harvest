import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

/// Routes requests through FlareSolverr to bypass Cloudflare JS/cookie challenges.
///
/// ── Setup (one-time) ──────────────────────────────────────────────────────
/// Docker:
///   docker run -d -p 8191:8191 ghcr.io/flaresolverr/flaresolverr:latest
///
/// Verify:
///   curl http://localhost:8191/v1  →  {"msg":"FlareSolverr is ready!"}
/// ─────────────────────────────────────────────────────────────────────────
class CloudflareClient {
  final String solverUrl;
  final int maxTimeoutMs;
  final http.Client _http;

  CloudflareClient({
    String? solverUrl,
    this.maxTimeoutMs = 60000,
    http.Client? httpClient,
  })  : solverUrl = solverUrl ??
            Platform.environment['FLARESOLVERR_URL'] ??
            'http://localhost:8191/v1',
        _http = httpClient ?? http.Client();

  /// GET [url] through FlareSolverr.
  /// Returns decoded HTML body + status code.
  /// Also saves the HTML to [tmpDir] if provided (mirrors existing _fetchPage behaviour).
  Future<CfResponse> get(
    String url, {
    Directory? tmpDir,
  }) async {
    late http.Response raw;
    try {
      raw = await _http
          .post(
            Uri.parse(solverUrl),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'cmd': 'request.get',
              'url': url,
              'maxTimeout': maxTimeoutMs,
            }),
          )
          .timeout(Duration(milliseconds: maxTimeoutMs + 15000));
    } catch (e) {
      throw CloudflareClientException(
        'Cannot reach FlareSolverr at $solverUrl.\n'
        'Start it with: docker run -d -p 8191:8191 ghcr.io/flaresolverr/flaresolverr:latest\n'
        'Error: $e',
      );
    }

    if (raw.statusCode != 200) {
      throw CloudflareClientException(
        'FlareSolverr returned HTTP ${raw.statusCode}: ${raw.body}',
      );
    }

    final data = jsonDecode(raw.body) as Map<String, dynamic>;
    final solution = data['solution'] as Map<String, dynamic>?;
    if (solution == null) {
      final msg = data['message'] ?? data['error'] ?? 'Unknown FlareSolverr error';
      throw CloudflareClientException('FlareSolverr: $msg');
    }

    final statusCode = solution['status'] as int? ?? 200;
    final body = solution['response'] as String? ?? '';

    // Optionally persist to temp file for debugging (same as existing _fetchPage)
    String? cachedFile;
    if (tmpDir != null && body.isNotEmpty) {
      final slug = url
          .replaceAll(RegExp(r'https?://'), '')
          .replaceAll(RegExp(r'[^a-zA-Z0-9]+'), '_');
      final short = slug.length > 80 ? slug.substring(0, 80) : slug;
      final ts = DateTime.now().millisecondsSinceEpoch;
      final file = File('${tmpDir.path}/${short}_$ts.html');
      await file.writeAsString(body);
      cachedFile = file.path;
    }

    return CfResponse(statusCode: statusCode, body: body, cachedFile: cachedFile);
  }

  void close() => _http.close();
}

class CfResponse {
  final int statusCode;
  final String body;
  final String? cachedFile;
  const CfResponse({required this.statusCode, required this.body, this.cachedFile});
}

class CloudflareClientException implements Exception {
  final String message;
  const CloudflareClientException(this.message);
  @override
  String toString() => 'CloudflareClientException: $message';
}
