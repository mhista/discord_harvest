import 'package:http/http.dart' as http;

void main() async {
  final query = 'discord';
  final url = 'https://note.com/search?q=${Uri.encodeQueryComponent(query)}';
  print('Requesting page: $url');
  
  final headers = {
    'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/122.0.0.0 Safari/537.36',
    'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,image/apng,*/*;q=0.8',
    'Accept-Language': 'ja,en-US;q=0.9,en;q=0.8',
  };
  
  try {
    final response = await http.get(Uri.parse(url), headers: headers);
    print('Status: ${response.statusCode}');
    print('Body length: ${response.body.length}');
    
    // Search for note article URLs in the raw HTML body
    final noteUrlPattern = RegExp(r'https?://note\.com/[a-zA-Z0-9_]+/n/[a-zA-Z0-9_]+|/[a-zA-Z0-9_]+/n/[a-zA-Z0-9_]+');
    final matches = noteUrlPattern.allMatches(response.body);
    print('Found ${matches.length} note article URL matches in raw HTML body.');
    for (var i = 0; i < matches.length && i < 15; i++) {
      print('Match $i: ${matches.elementAt(i).group(0)}');
    }
  } catch (e) {
    print('Error: $e');
  }
}
