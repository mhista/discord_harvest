import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as html_parser;
import 'package:html/dom.dart';
import 'cloudflare_client.dart';

// ─── Models ───────────────────────────────────────────────────────────────────

class NoteDiscordResult {
  final String discordUrl;
  final String inviteCode;
  final String articleTitle;
  final String articleUrl;
  final String context;
  final String? publishedDate;
  final int? daysAgo;
  final bool withinThreeYears;

  NoteDiscordResult({
    required this.discordUrl,
    required this.inviteCode,
    required this.articleTitle,
    required this.articleUrl,
    required this.context,
    this.publishedDate,
    this.daysAgo,
    required this.withinThreeYears,
  });

  Map<String, dynamic> toJson() => {
    'discordUrl': discordUrl,
    'inviteCode': inviteCode,
    'articleTitle': articleTitle,
    'articleUrl': articleUrl,
    'context': context,
    'publishedDate': publishedDate,
    'daysAgo': daysAgo,
    'withinThreeYears': withinThreeYears,
  };
}

class NoteScrapeResult {
  final bool success;
  final String? error;
  final List<NoteDiscordResult> results;
  final int totalArticlesChecked;
  final int totalLinksFound;
  final String query;

  NoteScrapeResult({
    required this.success,
    this.error,
    required this.results,
    required this.totalArticlesChecked,
    required this.totalLinksFound,
    required this.query,
  });

  Map<String, dynamic> toJson() => {
    'success': success,
    'error': error,
    'results': results.map((r) => r.toJson()).toList(),
    'totalArticlesChecked': totalArticlesChecked,
    'totalLinksFound': totalLinksFound,
    'query': query,
  };
}

// ─── Internal article info (from search API) ──────────────────────────────────

class _ArticleInfo {
  final String key;       // note key, e.g. "n1a2b3c4"
  final String title;
  final String urlname;   // author's URL name
  final String publishAt; // ISO-8601
  final String noteUrl;   // full article URL

  const _ArticleInfo({
    required this.key,
    required this.title,
    required this.urlname,
    required this.publishAt,
    required this.noteUrl,
  });
}

// ─── Scraper ──────────────────────────────────────────────────────────────────

class NoteScraper {
  static final _discordPattern = RegExp(
    r'https?://(www\.)?(discord\.(gg|com/invite)|discordapp\.com/invite)/([a-zA-Z0-9\-_]{2,32})',
    caseSensitive: false,
  );

  static DateTime get _cutoff =>
      DateTime.now().subtract(const Duration(days: 365 * 3));

  final CloudflareClient _cf;
  final http.Client _http;

  // Headers for note.com's JSON API (no browser challenge on these endpoints)
  static const _apiHeaders = {
    'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) '
        'AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36',
    'Accept': 'application/json, text/plain, */*',
    'Accept-Language': 'ja,en-US;q=0.9,en;q=0.8',
    'Referer': 'https://note.com/',
    'Origin': 'https://note.com',
  };

  NoteScraper({CloudflareClient? cfClient, http.Client? httpClient})
      : _cf = cfClient ?? CloudflareClient(),
        _http = httpClient ?? http.Client();

  // ── Main entry ────────────────────────────────────────────────────────────

  Future<NoteScrapeResult> scrape(String keyword, {bool onlyRecent = true}) async {
    final query = keyword.trim();
    if (query.isEmpty) {
      return NoteScrapeResult(
        success: false,
        error: 'Please enter a search keyword.',
        results: [],
        totalArticlesChecked: 0,
        totalLinksFound: 0,
        query: query,
      );
    }

    // Step 1: Find articles via note.com's own search API
    List<_ArticleInfo> articles;
    try {
      articles = await _searchNoteApi(query);
    } catch (e) {
      return NoteScrapeResult(
        success: false,
        error: 'note.com search API failed: ${e.toString().split('\n').first}',
        results: [],
        totalArticlesChecked: 0,
        totalLinksFound: 0,
        query: query,
      );
    }

    if (articles.isEmpty) {
      return NoteScrapeResult(
        success: true,
        results: [],
        totalArticlesChecked: 0,
        totalLinksFound: 0,
        query: query,
      );
    }

    // Step 2: Extract Discord links from each article
    final allResults = <NoteDiscordResult>[];
    final seenCodes = <String>{};
    int checkedCount = 0;

    for (final article in articles) {
      await Future.delayed(const Duration(milliseconds: 400));
      final links = await _extractLinksFromArticle(article, seenCodes, onlyRecent);
      checkedCount++;
      allResults.addAll(links);
    }

    return NoteScrapeResult(
      success: true,
      results: allResults,
      totalArticlesChecked: checkedCount,
      totalLinksFound: allResults.length,
      query: query,
    );
  }

  // ── Japanese keyword mappings ─────────────────────────────────────────────
  //
  // note.com is a Japanese platform. English finance terms rarely appear
  // in Japanese articles — we expand each keyword to its Japanese equivalents
  // so the search API returns relevant content regardless of which language
  // the article was written in.

  static const Map<String, List<String>> _jpMap = {
    'forex':       ['FX', 'フォレックス', '外国為替'],
    'fx':          ['FX', 'フォレックス', '外国為替'],
    'crypto':      ['仮想通貨', '暗号通貨', 'クリプト'],
    'cryptocurrency': ['仮想通貨', '暗号通貨'],
    'bitcoin':     ['ビットコイン', 'BTC'],
    'btc':         ['ビットコイン', 'BTC'],
    'eth':         ['イーサリアム', 'ETH'],
    'ethereum':    ['イーサリアム', 'ETH'],
    'defi':        ['DeFi', 'ディファイ', '分散型金融'],
    'nft':         ['NFT', 'エヌエフティー'],
    'trading':     ['トレード', 'トレーディング', '取引'],
    'stocks':      ['株', '株式投資', '株式', '株トレード'],
    'stock':       ['株', '株式投資'],
    'investing':   ['投資', '資産運用', '投資信託'],
    'investment':  ['投資', '資産運用'],
    'finance':     ['金融', 'ファイナンス', '資産'],
    'gold':        ['ゴールド', '金投資', 'XAUUSD', '金相場'],
    'xauusd':      ['XAUUSD', 'ゴールド', '金相場'],
    'signals':     ['シグナル', '相場予測', 'FXシグナル'],
    'signal':      ['シグナル', '相場予測'],
    'funded':      ['ファンドトレーダー', 'プロップファーム', 'prop firm'],
    'prop':        ['プロップファーム', 'prop firm'],
    'commodities': ['コモディティ', '商品先物'],
    'options':     ['オプション取引', 'FXオプション'],
    'futures':     ['先物取引', '先物'],
    'day-trading': ['デイトレード', 'デイトレ', '短期売買'],
    'daytrading':  ['デイトレード', 'デイトレ'],
    'scalping':    ['スキャルピング', 'スキャルプ'],
    'market':      ['マーケット', '相場', '市場'],
    'economy':     ['経済', 'マクロ経済'],
    'wealth':      ['資産形成', '富裕層', '資産'],
  };

  /// Returns all search terms for a keyword: the original + Japanese variants.
  List<String> _expandKeyword(String keyword) {
    final key = keyword.trim().toLowerCase();
    final terms = <String>{keyword.trim()}; // always include original

    // Direct map hit
    final direct = _jpMap[key];
    if (direct != null) terms.addAll(direct);

    // Partial match — e.g. "crypto trading" matches both "crypto" and "trading"
    for (final word in key.split(RegExp(r'[\s\-_]+'))) {
      final mapped = _jpMap[word];
      if (mapped != null) terms.addAll(mapped);
    }

    return terms.toList();
  }

  // ── note.com API discovery ─────────────────────────────────────────────────
  //
  // Uses note.com's own search API instead of Google/DuckDuckGo.
  // Searches English keyword + Japanese equivalents, each with "discord.gg"
  // prefix to target only articles that contain Discord invite links.

  Future<List<_ArticleInfo>> _searchNoteApi(String keyword) async {
    final results = <_ArticleInfo>[];
    final seen = <String>{};
    const maxPages = 3; // 3 × 20 = up to 60 articles per query term

    // Build all search terms: English + Japanese equivalents
    final terms = _expandKeyword(keyword);

    // For each term, search with "discord.gg {term}" and "discord {term}"
    final queries = <String>[];
    for (final term in terms) {
      queries.add('discord.gg $term');
      queries.add('discord $term');
    }

    for (final q in queries) {
      final encoded = Uri.encodeQueryComponent(q);

      for (int page = 1; page <= maxPages; page++) {
        final url =
            'https://note.com/api/v2/searches?context=note&q=$encoded&size=20&page=$page';

        final body = await _getJson(url);
        if (body == null) break;

        List? contents;
        try {
          final data = jsonDecode(body) as Map<String, dynamic>;
          // v2 structure: data.notes.contents
          contents = data['data']?['notes']?['contents'] as List?;
        } catch (_) {
          break;
        }

        if (contents == null || contents.isEmpty) break;

        for (final note in contents.cast<Map<String, dynamic>>()) {
          final key = note['key'] as String? ?? '';
          final urlname = note['user']?['urlname'] as String? ?? '';
          if (key.isEmpty || urlname.isEmpty || seen.contains(key)) continue;
          seen.add(key);

          final noteUrl = note['noteUrl'] as String? ??
              'https://note.com/$urlname/n/$key';

          results.add(_ArticleInfo(
            key: key,
            title: note['name'] as String? ?? '',
            urlname: urlname,
            publishAt: note['publishAt'] as String? ?? '',
            noteUrl: noteUrl,
          ));
        }

        final isLastPage =
            (jsonDecode(body) as Map)['data']?['notes']?['isLastPage'] as bool? ?? true;
        if (isLastPage || page == maxPages) break;

        await Future.delayed(const Duration(milliseconds: 300));
      }
    }

    return results;
  }

  // ── Per-article Discord link extraction ───────────────────────────────────
  //
  // Priority:
  //   1. note.com /api/v2/notes/{key} — returns body_html as JSON, fast & clean
  //   2. FlareSolverr full-page scrape — fallback if API blocks or article is paywalled

  Future<List<NoteDiscordResult>> _extractLinksFromArticle(
    _ArticleInfo article,
    Set<String> seenCodes,
    bool onlyRecent,
  ) async {
    // Apply date filter using metadata from search result (no extra request needed)
    if (onlyRecent && article.publishAt.isNotEmpty) {
      try {
        final dt = DateTime.parse(article.publishAt);
        if (!dt.isAfter(_cutoff)) return [];
      } catch (_) {}
    }

    // ── Try note.com article API first ──────────────────────────────────────
    final apiUrl = 'https://note.com/api/v2/notes/${article.key}';
    final apiBody = await _getJson(apiUrl);

    if (apiBody != null) {
      try {
        final data = jsonDecode(apiBody) as Map<String, dynamic>;
        final bodyHtml = data['data']?['body_html'] as String?;
        final title = data['data']?['name'] as String? ?? article.title;
        final publishAt = data['data']?['publishAt'] as String? ?? article.publishAt;

        if (bodyHtml != null && bodyHtml.isNotEmpty) {
          return parseArticleHtml(
            bodyHtml,
            article.noteUrl,
            seenCodes: seenCodes,
            onlyRecent: false, // date already checked above
            overrideTitle: title,
            overrideDate: publishAt,
          );
        }
      } catch (_) {}
    }

    // ── Fallback: FlareSolverr full page scrape ──────────────────────────────
    try {
      final res = await _cf.get(article.noteUrl);
      if (res.statusCode != 200) return [];
      return parseArticleHtml(
        res.body,
        article.noteUrl,
        seenCodes: seenCodes,
        onlyRecent: false,
      );
    } catch (_) {
      return [];
    }
  }

  // ── JSON API helper ────────────────────────────────────────────────────────
  //
  // Tries direct HTTP first (fast), falls back to FlareSolverr if blocked.

  Future<String?> _getJson(String url) async {
    try {
      final res = await _http
          .get(Uri.parse(url), headers: _apiHeaders)
          .timeout(const Duration(seconds: 15));
      if (res.statusCode == 200) return res.body;
    } catch (_) {}

    // Fallback via FlareSolverr
    try {
      final res = await _cf.get(url);
      if (res.statusCode == 200) return res.body;
    } catch (_) {}

    return null;
  }

  // ── Public HTML parser ─────────────────────────────────────────────────────
  //
  // Used by the /parse/note endpoint (manual HTML upload) and internally.

  List<NoteDiscordResult> parseArticleHtml(
    String html,
    String articleUrl, {
    Set<String>? seenCodes,
    bool onlyRecent = false,
    String? overrideTitle,
    String? overrideDate,
  }) {
    final activeSeenCodes = seenCodes ?? <String>{};
    final doc = html_parser.parse(html);
    final results = <NoteDiscordResult>[];

    final title = overrideTitle ?? _extractTitle(doc);
    final publishedDate = overrideDate ?? _extractDate(doc, html);
    final daysAgo = _daysAgo(publishedDate);
    final withinThreeYears = _isWithinThreeYears(publishedDate);

    if (onlyRecent && !withinThreeYears) return [];

    // Strategy 1: anchor tags with href
    for (final anchor in doc.querySelectorAll('a[href]')) {
      final href = anchor.attributes['href'] ?? '';
      if (!_discordPattern.hasMatch(href)) continue;
      final code = _extractCode(href);
      if (code == null || activeSeenCodes.contains(code)) continue;
      activeSeenCodes.add(code);

      results.add(NoteDiscordResult(
        discordUrl: 'https://discord.gg/$code',
        inviteCode: code,
        articleTitle: title,
        articleUrl: articleUrl,
        context: _contextAround(anchor, doc),
        publishedDate: publishedDate,
        daysAgo: daysAgo,
        withinThreeYears: withinThreeYears,
      ));
    }

    // Strategy 2: raw regex scan — catches plain-text discord.gg/xxx mentions
    for (final m in _discordPattern.allMatches(html)) {
      final code = m.group(4);
      if (code == null || activeSeenCodes.contains(code)) continue;
      activeSeenCodes.add(code);

      final start = (m.start - 400).clamp(0, html.length);
      final end = (m.end + 400).clamp(0, html.length);
      final ctx = _stripTags(html.substring(start, end));

      results.add(NoteDiscordResult(
        discordUrl: 'https://discord.gg/$code',
        inviteCode: code,
        articleTitle: title,
        articleUrl: articleUrl,
        context: ctx.length > 280 ? '${ctx.substring(0, 280)}...' : ctx,
        publishedDate: publishedDate,
        daysAgo: daysAgo,
        withinThreeYears: withinThreeYears,
      ));
    }

    return results;
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  String _extractTitle(Document doc) {
    final og = doc.querySelector('meta[property="og:title"]');
    if (og != null) return og.attributes['content']?.trim() ?? '';
    final t = doc.querySelector('title');
    if (t != null) return t.text.trim();
    return doc.querySelector('h1')?.text.trim() ?? 'Untitled';
  }

  String? _extractDate(Document doc, String rawHtml) {
    for (final script in doc.querySelectorAll('script[type="application/ld+json"]')) {
      for (final p in [
        RegExp(r'"datePublished"\s*:\s*"([^"]+)"'),
        RegExp(r'"dateCreated"\s*:\s*"([^"]+)"'),
        RegExp(r'"dateModified"\s*:\s*"([^"]+)"'),
      ]) {
        final m = p.firstMatch(script.text);
        if (m != null) return m.group(1);
      }
    }
    for (final name in ['article:published_time', 'og:published_time', 'pubdate', 'date']) {
      final el = doc.querySelector('meta[property="$name"], meta[name="$name"]');
      final c = el?.attributes['content'];
      if (c != null && c.isNotEmpty) return c;
    }
    final time = doc.querySelector('time[datetime]');
    if (time != null) return time.attributes['datetime'];
    return RegExp(r'(\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2})').firstMatch(rawHtml)?.group(1);
  }

  int? _daysAgo(String? dateStr) {
    if (dateStr == null) return null;
    try { return DateTime.now().difference(DateTime.parse(dateStr)).inDays; } catch (_) { return null; }
  }

  bool _isWithinThreeYears(String? dateStr) {
    if (dateStr == null) return true;
    try { return DateTime.parse(dateStr).isAfter(_cutoff); } catch (_) { return true; }
  }

  String? _extractCode(String raw) => _discordPattern.firstMatch(raw)?.group(4);

  String _contextAround(Element anchor, Document doc) {
    Element? block = anchor.parent;
    for (int i = 0; i < 4; i++) {
      if (block == null) break;
      if (block.text.trim().length > 30) break;
      block = block.parent;
    }
    final cleaned = (block?.text.trim() ?? anchor.text.trim()).replaceAll(RegExp(r'\s+'), ' ');
    return cleaned.length > 280 ? '${cleaned.substring(0, 280)}...' : cleaned;
  }

  String _stripTags(String html) => html
      .replaceAll(RegExp(r'<style[^>]*>.*?</style>', dotAll: true), '')
      .replaceAll(RegExp(r'<script[^>]*>.*?</script>', dotAll: true), '')
      .replaceAll(RegExp(r'<[^>]+>'), ' ')
      .replaceAll(RegExp(r'&[a-z#0-9]+;'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}
