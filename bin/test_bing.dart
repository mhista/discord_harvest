import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as html_parser;

void main() async {
  final headers = {
    'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36',
    'Accept-Language': 'en-US,en;q=0.9',
  };

  final query = 'site:note.com "discord.gg" trading';
  final url = 'https://www.bing.com/search?q=${Uri.encodeQueryComponent(query)}';
  
  print('Requesting Bing: $url');
  try {
    final res = await http.get(Uri.parse(url), headers: headers);
    print('Bing Status: ${res.statusCode}');
    print('Bing Body length: ${res.body.length}');
    
    final doc = html_parser.parse(res.body);
    final aTags = doc.querySelectorAll('a');
    print('Bing A tags count: ${aTags.length}');
    
    final noteUrls = aTags
        .map((a) => a.attributes['href'] ?? '')
        .where((href) => href.contains('note.com/'))
        .toList();
    print('Bing note.com URLs found: ${noteUrls.take(10).toList()}');
  } catch (e) {
    print('Bing Error: $e');
  }
}
