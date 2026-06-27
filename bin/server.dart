import 'dart:convert';
import 'dart:io';

import 'package:relic/relic.dart';
import 'package:relic/io_adapter.dart';

import 'package:discord_harvest/scraper.dart';
import 'package:discord_harvest/note_scraper.dart';
import 'package:discord_harvest/excel_builder.dart';
import 'package:discord_harvest/template.dart';

// ─── Feature flags ────────────────────────────────────────────────────────────
// Set to false to hide the note.com tab and disable all /scrape/note* routes.
// Can also be driven by an env var: NOTE_ENABLED=false dart run bin/server.dart
const bool _noteEnabled = bool.fromEnvironment('NOTE_ENABLED', defaultValue: false);

void main() async {
  final disboardScraper = DisboardScraper();
  final noteScraper     = NoteScraper();
  const port            = 8082;

  final handler = const Pipeline()
      .addMiddleware(_cors())
      .addHandler(respondWith((Request req) async {
    var path = req.url.path;
    if (path.startsWith('/')) path = path.substring(1);

    stdout.writeln('[REQ] ${req.method} "$path"');

    // ── UI ────────────────────────────────────────────────────────────────
    if (req.method == RequestMethod.get && (path == '' || path == '/')) {
      return Response.ok(
        body: Body.fromString(
          buildHomePage(noteEnabled: _noteEnabled),
          mimeType: MimeType.html,
        ),
      );
    }

    // ── Health ────────────────────────────────────────────────────────────
    if (req.method == RequestMethod.get && path == 'health') {
      return _jsonOk({'status': 'ok', 'version': '3.2.0', 'noteEnabled': _noteEnabled});
    }

    // ═══════════════════════════════════════════════════════════════════
    // DISBOARD ROUTES  (all use POST — client sends tag/page as JSON body)
    // ═══════════════════════════════════════════════════════════════════

    // POST /scrape/disboard/page
    // Body: { "tag": "crypto", "page": 1, "cookie": "...", "userAgent": "..." }
    // Returns one page of results. UI calls this on demand and handles
    // Prev / Next pagination buttons itself. The server never loops.
    if (req.method == RequestMethod.post && path == 'scrape/disboard/page') {
      try {
        final body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
        final tag  = (body['tag'] as String? ?? '').trim();
        final page = (body['page'] as int?) ?? 1;

        if (tag.isEmpty) return _jsonErr('"tag" field is required.');

        final result = await disboardScraper.scrapeTagPage(tag, page);
        return _jsonOk(result.toJson());
      } catch (e) {
        return _jsonErr('Scrape error: $e');
      }
    }

    // POST /scrape/disboard/discover-tags
    // Body: { "cookie": "...", "userAgent": "..." }
    // Walks seed finance tags, mines "similar tags" from Disboard, returns list.
    if (req.method == RequestMethod.post && path == 'scrape/disboard/discover-tags') {
      try {
        final result = await disboardScraper.discoverFinanceTags();
        return _jsonOk(result.toJson());
      } catch (e) {
        return _jsonErr('Tag discovery error: $e');
      }
    }

    // POST /parse/disboard
    // Body: { "html": "<full page html>", "tag": "trading" }
    // Parses a locally saved HTML file — used for Cloudflare bypass upload.
    if (req.method == RequestMethod.post && path == 'parse/disboard') {
      try {
        final body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
        final html = body['html'] as String? ?? '';
        final tag  = body['tag'] as String? ?? 'uploaded';
        if (html.isEmpty) return _jsonErr('"html" field is required.');
        final servers = disboardScraper.parsePageHtml(html, tag);
        return _jsonOk({
          'success': true,
          'servers': servers.map((s) => s.toJson()).toList(),
          'totalFound': servers.length,
          'tag': tag,
          'page': 1,
          'hasNextPage': false,
        });
      } catch (e) {
        return _jsonErr('Parse error: $e');
      }
    }

    // POST /export/disboard  — Excel download
    if (req.method == RequestMethod.post && path == 'export/disboard') {
      try {
        final body    = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
        final servers = (body['servers'] as List).cast<Map<String, dynamic>>();
        final bytes   = buildDisboardExcel(servers);
        return Response.ok(
          body: Body.fromData(
            bytes,
            mimeType: MimeType.parse(
              'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
            ),
          ),
          headers: Headers.fromMap({
            'content-disposition': ['attachment; filename="disboard_servers.xlsx"'],
          }),
        );
      } catch (e) {
        return _jsonErr('Export error: $e');
      }
    }

    // ═══════════════════════════════════════════════════════════════════
    // NOTE.COM ROUTES  (only active when _noteEnabled == true)
    // ═══════════════════════════════════════════════════════════════════

    if (path.startsWith('scrape/note') ||
        path.startsWith('parse/note') ||
        path.startsWith('export/note')) {
      if (!_noteEnabled) {
        return _jsonErr('note.com scraping is disabled on this server.');
      }
    }

    // POST /scrape/note
    if (req.method == RequestMethod.post && path == 'scrape/note') {
      try {
        final body       = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
        final keyword    = body['keyword'] as String? ?? '';
        final onlyRecent = body['onlyRecent'] as bool? ?? true;
        if (keyword.trim().isEmpty) return _jsonErr('Keyword is required.');
        final result = await noteScraper.scrape(keyword, onlyRecent: onlyRecent);
        return _jsonOk(result.toJson());
      } catch (e) {
        return _jsonErr('note.com error: $e');
      }
    }

    // POST /parse/note
    if (req.method == RequestMethod.post && path == 'parse/note') {
      try {
        final body = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
        final html = body['html'] as String? ?? '';
        final url  = body['url'] as String? ?? 'Uploaded Page';
        if (html.isEmpty) return _jsonErr('"html" field is required.');
        final result = noteScraper.parseArticleHtml(html, url);
        return _jsonOk({
          'success': true,
          'results': result.map((r) => r.toJson()).toList(),
          'totalLinksFound': result.length,
          'totalArticlesChecked': 1,
          'query': url,
        });
      } catch (e) {
        return _jsonErr('Parse error: $e');
      }
    }

    // POST /export/note  — Excel download
    if (req.method == RequestMethod.post && path == 'export/note') {
      try {
        final body    = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
        final results = (body['results'] as List).cast<Map<String, dynamic>>();
        final bytes   = buildNoteExcel(results);
        return Response.ok(
          body: Body.fromData(
            bytes,
            mimeType: MimeType.parse(
              'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
            ),
          ),
          headers: Headers.fromMap({
            'content-disposition': ['attachment; filename="note_discord_links.xlsx"'],
          }),
        );
      } catch (e) {
        return _jsonErr('Export error: $e');
      }
    }

    stdout.writeln('[404] No route matched: ${req.method} "$path"');
    return Response.notFound(body: Body.fromString('Not found: $path'));
  }));

  await serve(handler, InternetAddress.anyIPv4, port);
  stdout.writeln('''

  ⚡ DiscordHarvest v3.2
  → http://localhost:$port

  note.com tab: ${_noteEnabled ? 'ENABLED' : 'DISABLED'}
  To disable: dart run -DNOTE_ENABLED=false bin/server.dart

  Endpoints:
  POST /scrape/disboard/page         { tag, page, cookie?, userAgent? }
  POST /scrape/disboard/discover-tags { cookie?, userAgent? }
  POST /parse/disboard               { html, tag }
  POST /export/disboard              { servers[] }
  ${_noteEnabled ? '''POST /scrape/note                  { keyword, onlyRecent, cookie?, userAgent? }
  POST /parse/note                   { html, url }
  POST /export/note                  { results[] }''' : '(note.com routes disabled)'}
  GET  /health
''');
}

Response _jsonOk(Object body) => Response.ok(
    body: Body.fromString(jsonEncode(body), mimeType: MimeType.json));

Response _jsonErr(String msg) => Response.internalServerError(
    body: Body.fromString(
      jsonEncode({'success': false, 'error': msg}),
      mimeType: MimeType.json,
    ));

Middleware _cors() => createMiddleware(
      onRequest: (req) {
        if (req.method == RequestMethod.options) {
          return Response.ok(
            body: Body.empty(),
            headers: Headers.fromMap(
              _corsHeaders().map((k, v) => MapEntry(k, [v])),
            ),
          );
        }
        return null;
      },
      onResponse: (res) => res.copyWith(
        headers: res.headers.transform((mh) {
          _corsHeaders().forEach((k, v) => mh[k] = [v]);
        }),
      ),
    );

Map<String, String> _corsHeaders() => {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type',
};