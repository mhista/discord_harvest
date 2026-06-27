import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as html_parser;

void main() async {
  final headers = {
    'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36',
  };

  // Test Google
  final googleQuery = 'site:note.com "discord.gg" trading after:2023-06-27';
  final googleUrl = 'https://www.google.com/search?q=${Uri.encodeQueryComponent(googleQuery)}&num=10&hl=en';
  print('Requesting Google: $googleUrl');
  try {
    final res = await http.get(Uri.parse(googleUrl), headers: headers);
    print('Google Status: ${res.statusCode}');
    print('Google Body length: ${res.body.length}');
    final doc = html_parser.parse(res.body);
    final aTags = doc.querySelectorAll('a');
    print('Google A tags count: ${aTags.length}');
    final noteUrls = aTags.map((a) => a.attributes['href'] ?? '').where((href) => href.contains('note.com')).toList();
    print('Google note.com URLs found: $noteUrls');
  } catch (e) {
    print('Google Error: $e');
  }

  // Test DuckDuckGo
  final ddgQuery = 'site:note.com "discord.gg" trading';
  final ddgUrl = 'https://html.duckduckgo.com/html/?q=${Uri.encodeQueryComponent(ddgQuery)}';
  print('\nRequesting DuckDuckGo: $ddgUrl');
  try {
    final res = await http.get(Uri.parse(ddgUrl), headers: headers);
    print('DDG Status: ${res.statusCode}');
    print('DDG Body length: ${res.body.length}');
    final doc = html_parser.parse(res.body);
    final aTags = doc.querySelectorAll('a');
    print('DDG A tags count: ${aTags.length}');
    final noteUrls = aTags.map((a) => a.attributes['href'] ?? '').where((href) => href.contains('note.com')).toList();
    print('DDG note.com URLs found: ${noteUrls.take(5).toList()}');
  } catch (e) {
    print('DDG Error: $e');
  }
}
