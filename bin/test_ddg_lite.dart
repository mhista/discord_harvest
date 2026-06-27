import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as html_parser;

void main() async {
  final headers = {
    'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36',
  };

  final query = 'site:note.com "discord.gg" trading';
  final url = 'https://lite.duckduckgo.com/lite/';
  
  print('Requesting DDG Lite for query: $query');
  try {
    final res = await http.post(
      Uri.parse(url),
      headers: {
        ...headers,
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: {
        'q': query,
      },
    );
    
    print('DDG Lite Status: ${res.statusCode}');
    print('DDG Lite Body length: ${res.body.length}');
    
    final doc = html_parser.parse(res.body);
    final aTags = doc.querySelectorAll('a');
    print('DDG Lite A tags count: ${aTags.length}');
    
    final noteUrls = aTags
        .map((a) => a.attributes['href'] ?? '')
        .where((href) => href.contains('note.com'))
        .toList();
    print('DDG Lite note.com URLs found: $noteUrls');
  } catch (e) {
    print('DDG Lite Error: $e');
  }
}
