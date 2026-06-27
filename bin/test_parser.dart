import 'dart:io';
import 'package:html/parser.dart' as html_parser;
import 'package:discord_harvest/scraper.dart';

void main() {
  final tradingHtmlFile = File('disboard/trading.dart');
  if (!tradingHtmlFile.existsSync()) {
    print('Error: disboard/trading.dart does not exist');
    return;
  }
  
  final html = tradingHtmlFile.readAsStringSync();
  final document = html_parser.parse(html);
  
  print('=== Document Title: ${document.querySelector('title')?.text} ===');
  
  // Run the parser and see what servers it extracts
  final scraper = DisboardScraper();
  final servers = scraper.parsePageHtml(html, 'trading');
  print('Scraper extracted ${servers.length} servers.');
  for (var i = 0; i < servers.length && i < 5; i++) {
    final s = servers[i];
    print('Server $i:');
    print('  Name: ${s.name}');
    print('  JoinUrl: ${s.joinUrl}');
    print('  Online: ${s.onlineCount}');
    print('  Members: ${s.memberCount}');
    print('  Tags: ${s.tags}');
  }
}
