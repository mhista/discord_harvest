import 'dart:io';
import 'package:html/parser.dart' as html_parser;
import 'package:html/dom.dart';
import 'cloudflare_client.dart';

// ─── Constants ────────────────────────────────────────────────────────────────

const Map<String, List<String>> presetGroups = {
  'Forex':           ['forex', 'forex-trading', 'forex-signals', 'forex-signal'],
  'Crypto':          ['crypto', 'cryptocurrency', 'bitcoin', 'defi', 'nft'],
  'Stocks':          ['stocks', 'stock-market', 'day-trading', 'options-trading'],
  'General Trading': ['trading', 'trading-signals', 'signals', 'funded-trading'],
  'Gold / Commodities': ['xauusd', 'gold', 'commodities'],
  'Finance':         ['finance', 'investing', 'investment'],
};

const List<String> _financeSeedTags = [
  'forex', 'forex-trading', 'forex-signals', 'crypto', 'cryptocurrency',
  'bitcoin', 'defi', 'stocks', 'day-trading', 'trading', 'trading-signals',
  'signals', 'funded-trading', 'xauusd', 'gold', 'finance', 'investing',
];

const List<String> _financeKeywords = [
  'crypto', 'bitcoin', 'btc', 'eth', 'defi', 'nft', 'forex', 'fx',
  'trad', 'stock', 'stox', 'invest', 'financ', 'money', 'option', 'future',
  'scalp', 'signal', 'prop-firm', 'funded', 'gold', 'xauusd', 'commodit',
  'indices', 'market', 'economy', 'economic', 'wealth', 'polymarket',
];

bool _looksFinancial(String tagName) {
  final n = tagName.toLowerCase();
  return _financeKeywords.any((k) => n.contains(k));
}

// ─── Models ───────────────────────────────────────────────────────────────────

class DisboardServer {
  final String name;
  final String description;
  final String joinUrl;
  final String? memberCount;
  final String? onlineCount;
  final List<String> tags;
  final String sourceTag;

  DisboardServer({
    required this.name,
    required this.description,
    required this.joinUrl,
    this.memberCount,
    this.onlineCount,
    required this.tags,
    required this.sourceTag,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'description': description,
    'joinUrl': joinUrl,
    'memberCount': memberCount,
    'onlineCount': onlineCount,
    'tags': tags,
    'sourceTag': sourceTag,
  };
}

class TagPageResult {
  final bool success;
  final String? error;
  final List<DisboardServer> servers;
  final String tag;
  final int page;
  final bool hasNextPage;
  final String? cachedFile;
  final String? debugInfo;

  TagPageResult({
    required this.success,
    this.error,
    required this.servers,
    required this.tag,
    required this.page,
    required this.hasNextPage,
    this.cachedFile,
    this.debugInfo,
  });

  Map<String, dynamic> toJson() => {
    'success': success,
    'error': error,
    'servers': servers.map((s) => s.toJson()).toList(),
    'tag': tag,
    'page': page,
    'hasNextPage': hasNextPage,
    if (cachedFile != null) 'cachedFile': cachedFile,
    if (debugInfo != null) 'debugInfo': debugInfo,
  };
}

class FinanceTagInfo {
  final String name;
  final String? countLabel;
  FinanceTagInfo({required this.name, this.countLabel});
  Map<String, dynamic> toJson() => {'name': name, 'countLabel': countLabel};
}

class FinanceTagDiscoveryResult {
  final bool success;
  final String? error;
  final List<FinanceTagInfo> tags;
  FinanceTagDiscoveryResult({required this.success, this.error, required this.tags});
  Map<String, dynamic> toJson() => {
    'success': success,
    'error': error,
    'tags': tags.map((t) => t.toJson()).toList(),
  };
}

// ─── Fetch result ─────────────────────────────────────────────────────────────

class _FetchResult {
  final int statusCode;
  final String body;
  final String cachedFile;
  final Map<String, String> responseHeaders;

  _FetchResult({
    required this.statusCode,
    required this.body,
    required this.cachedFile,
    required this.responseHeaders,
  });
}

// ─── Scraper ──────────────────────────────────────────────────────────────────

class DisboardScraper {
  static const _baseUrl = 'https://disboard.org';
  static const _delayMs = 1000;

  late final Directory _tmpDir;
  final CloudflareClient _cf;

  DisboardScraper({CloudflareClient? cfClient})
      : _cf = cfClient ?? CloudflareClient() {
    _tmpDir = Directory(
      '${Directory.systemTemp.path}/discord_harvest_pages',
    )..createSync(recursive: true);
  }

  // ── Core fetch via FlareSolverr ──────────────────────────────────────────
  //
  // Strategy:
  //   1. Perform a GET (Disboard only accepts GET for page listings).
  //   2. Write raw bytes immediately to a temp file named after the URL + ts.
  //   3. Decode bytes using the actual Content-Encoding header, not a guess.
  //   4. Return both the decoded text and the temp file path for debugging.
  //
  // This eliminates the "Unexpected extension byte" FormatException because
  // we never blindly call utf8.decode() on compressed bytes.
  Future<_FetchResult> _fetchPage(String url) async {
    final cfRes = await _cf.get(url, tmpDir: _tmpDir);

    return _FetchResult(
      statusCode: cfRes.statusCode,
      body: cfRes.body,
      cachedFile: cfRes.cachedFile ?? '${_tmpDir.path}/(not saved)',
      responseHeaders: {},
    );
  }

  // ── Fetch exactly one page of one tag ────────────────────────────────────
  //
  // The UI drives pagination — call this once per page. The caller decides
  // whether to go to the next page based on `hasNextPage` in the response.
  Future<TagPageResult> scrapeTagPage(String tag, int page) async {
    final cleanTag = tag.trim().toLowerCase().replaceAll(' ', '-');
    final url = page == 1
        ? '$_baseUrl/servers/tag/$cleanTag'
        : '$_baseUrl/servers/tag/$cleanTag?page=$page';

    stdout.writeln('[SCRAPE] GET $url');

    _FetchResult res;
    try {
      res = await _fetchPage(url);
    } catch (e) {
      return TagPageResult(
        success: false,
        error: 'Network error fetching page $page of "$cleanTag": '
            '${e.toString().split('\n').first}',
        servers: [],
        tag: cleanTag,
        page: page,
        hasNextPage: false,
      );
    }

    final debug = 'HTTP ${res.statusCode} | '
        'Content-Encoding: ${res.responseHeaders['content-encoding'] ?? 'none'} | '
        'Body length: ${res.body.length} | '
        'Saved: ${res.cachedFile}';
    stdout.writeln('[DEBUG] $debug');

    switch (res.statusCode) {
      case 404:
        return TagPageResult(
          success: true,
          servers: [],
          tag: cleanTag,
          page: page,
          hasNextPage: false,
          cachedFile: res.cachedFile,
          debugInfo: debug,
        );
      case 403:
        return TagPageResult(
          success: false,
          error: 'Disboard blocked the request (HTTP 403). '
              'Open Settings above and paste your browser cookies and User-Agent. '
              'Raw response saved to: ${res.cachedFile}',
          servers: [],
          tag: cleanTag,
          page: page,
          hasNextPage: false,
          cachedFile: res.cachedFile,
          debugInfo: debug,
        );
      case 429:
        return TagPageResult(
          success: false,
          error: 'Disboard is rate-limiting requests (HTTP 429). '
              'Wait a few minutes, then try again.',
          servers: [],
          tag: cleanTag,
          page: page,
          hasNextPage: false,
          cachedFile: res.cachedFile,
          debugInfo: debug,
        );
      case 200:
        break; // handled below
      default:
        return TagPageResult(
          success: false,
          error: 'Disboard returned HTTP ${res.statusCode}. '
              'Raw response saved to: ${res.cachedFile}',
          servers: [],
          tag: cleanTag,
          page: page,
          hasNextPage: false,
          cachedFile: res.cachedFile,
          debugInfo: debug,
        );
    }

    final servers = _parsePage(res.body, cleanTag);
    stdout.writeln('[SCRAPE] Parsed ${servers.length} servers from page $page of "$cleanTag".');

    if (servers.isEmpty && page == 1) {
      // Surface a hint: the body preview helps diagnose parse failures.
      final preview = res.body.length > 400
          ? res.body.substring(0, 400)
          : res.body;
      stdout.writeln('[WARN] No servers parsed. Body preview:\n$preview');
    }

    return TagPageResult(
      success: true,
      servers: servers,
      tag: cleanTag,
      page: page,
      // Disboard shows 24 cards per page; fewer means we're on the last page.
      hasNextPage: servers.length >= 24,
      cachedFile: res.cachedFile,
      debugInfo: debug,
    );
  }

  // ── Public parser — called by /parse/disboard endpoint too ───────────────
  List<DisboardServer> parsePageHtml(String html, String sourceTag) =>
      _parsePage(html, sourceTag);

  // ── Finance tag discovery ─────────────────────────────────────────────────
  Future<FinanceTagDiscoveryResult> discoverFinanceTags() async {
    final found = <String, FinanceTagInfo>{};

    try {
      for (final seed in _financeSeedTags) {
        final url = '$_baseUrl/servers/tag/$seed';
        final res = await _fetchPage(url);

        if (res.statusCode != 200) {
          await Future.delayed(const Duration(milliseconds: _delayMs));
          continue;
        }

        final doc = html_parser.parse(res.body);

        if (_looksFinancial(seed) && !found.containsKey(seed)) {
          found[seed] = FinanceTagInfo(name: seed, countLabel: null);
        }

        for (final el in doc.querySelectorAll('.similar-tags ul.tags li a.tag')) {
          final name = el.attributes['title']?.trim() ??
              el.querySelector('.name')?.text.trim() ?? '';
          if (name.isEmpty || found.containsKey(name)) continue;
          if (!_looksFinancial(name)) continue;
          final countLabel = el.querySelector('.count')?.text.trim();
          found[name] = FinanceTagInfo(name: name, countLabel: countLabel);
        }

        await Future.delayed(const Duration(milliseconds: _delayMs));
      }

      final tags = found.values.toList()..sort((a, b) => a.name.compareTo(b.name));
      return FinanceTagDiscoveryResult(success: true, tags: tags);
    } catch (e) {
      return FinanceTagDiscoveryResult(
        success: false,
        error: 'Tag discovery failed: ${e.toString().split('\n').first}',
        tags: found.values.toList(),
      );
    }
  }

  // ── DOM parsing ───────────────────────────────────────────────────────────

  List<DisboardServer> _parsePage(String html, String sourceTag) {
    final document = html_parser.parse(html);
    final cards = document.querySelectorAll('[class*="listing-card"]');

    if (cards.isEmpty) return _parseFallback(document, sourceTag);

    final servers = <DisboardServer>[];
    for (final card in cards) {
      final s = _parseCard(card, sourceTag);
      if (s != null) servers.add(s);
    }

    return servers.isEmpty ? _parseFallback(document, sourceTag) : servers;
  }

  DisboardServer? _parseCard(Element card, String sourceTag) {
    final nameEl = card.querySelector('.server-name a');
    final name = nameEl?.attributes['title']?.trim() ?? nameEl?.text.trim() ?? '';
    if (name.isEmpty) return null;

    final descEl = card.querySelector('.elastic-text-inner, .server-description');
    final desc = descEl?.text.trim().replaceAll(RegExp(r'\s+'), ' ') ?? '';

    final joinEl = card.querySelector('a[href*="/server/join/"]');
    if (joinEl == null) return null;
    final joinHref = joinEl.attributes['href'] ?? '';
    final joinUrl = joinHref.startsWith('http') ? joinHref : '$_baseUrl$joinHref';

    final onlineEl = card.querySelector('.server-online');
    final online = onlineEl?.text.trim();

    final tagEls = card.querySelectorAll('ul.tags a.tag .name');
    final tags = tagEls
        .map((e) => e.text.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    return DisboardServer(
      name: name,
      description: desc,
      joinUrl: joinUrl,
      onlineCount: online,
      tags: tags,
      sourceTag: sourceTag,
    );
  }

  List<DisboardServer> _parseFallback(Document doc, String sourceTag) {
    final servers = <DisboardServer>[];
    final joinLinks = doc.querySelectorAll('a[href*="/server/join/"]');

    for (final link in joinLinks) {
      final href = link.attributes['href'] ?? '';
      final joinUrl = href.startsWith('http') ? href : '$_baseUrl$href';

      Element? block = link.parent;
      for (int i = 0; i < 6; i++) {
        if (block == null) break;
        if (block.text.trim().length > 30) break;
        block = block.parent;
      }

      final blockText = block?.text.trim() ?? '';
      final lines = blockText
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toList();

      final name = lines.isNotEmpty ? lines.first : '';
      final desc = lines.length > 1 ? lines.skip(1).take(3).join(' ') : '';
      if (name.isEmpty) continue;

      servers.add(DisboardServer(
        name: name,
        description: desc,
        joinUrl: joinUrl,
        tags: [sourceTag],
        sourceTag: sourceTag,
      ));
    }

    return servers;
  }
}