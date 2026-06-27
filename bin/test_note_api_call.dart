import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  final headers = {
    'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36',
    'Accept': 'application/json, text/plain, */*',
    'Accept-Language': 'ja,en-US;q=0.9,en;q=0.8',
    'Referer': 'https://note.com/search?q=discord&context=note',
    'Origin': 'https://note.com',
    'Sec-Fetch-Dest': 'empty',
    'Sec-Fetch-Mode': 'cors',
    'Sec-Fetch-Site': 'same-origin',
  };

  final url = 'https://note.com/api/v3/searches?q=discord&context=note&size=10&start=0';
  print('Requesting note.com v3 searches with full headers: $url');
  try {
    final res = await http.get(Uri.parse(url), headers: headers);
    print('Status: ${res.statusCode}');
    print('Body length: ${res.body.length}');
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final notes = data['data']?['search']?['notes'] as List? ?? data['data']?['notes'] as List?;
      print('Notes found in v3 search: ${notes?.length}');
      if (notes != null && notes.isNotEmpty) {
        print('First note name: ${notes.first['name']}');
        print('First note URL: ${notes.first['noteUrl']}');
      }
    } else {
      print('Body: ${res.body}');
    }
  } catch (e) {
    print('Error: $e');
  }
}
