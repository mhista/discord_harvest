import 'package:discord_harvest/note_scraper.dart';

void main() async {
  final scraper = NoteScraper();
  print('Scraping note.com for keyword "trading"...');
  final result = await scraper.scrape('trading', onlyRecent: false);
  print('Success: ${result.success}');
  print('Error: ${result.error}');
  print('Total articles checked: ${result.totalArticlesChecked}');
  print('Total links found: ${result.totalLinksFound}');
  if (result.results.isNotEmpty) {
    print('First link: ${result.results.first.discordUrl}');
    print('First article title: ${result.results.first.articleTitle}');
  }
}
