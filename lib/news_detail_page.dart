import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'news_provider.dart';

class NewsDetailPage extends StatefulWidget {
  final NewsArticle article;
  const NewsDetailPage({super.key, required this.article});

  @override
  State<NewsDetailPage> createState() => _NewsDetailPageState();
}

class _NewsDetailPageState extends State<NewsDetailPage> {
  final FlutterTts flutterTts = FlutterTts();
  bool isSpeaking = false;

  Future<void> _speak() async {
    await flutterTts.stop();
    // Speak full title, description, and content (no truncation)
    await flutterTts.speak('${widget.article.title}. ${widget.article.description} ${widget.article.content}');
    setState(() {
      isSpeaking = true;
    });
  }

  Future<void> _stop() async {
    await flutterTts.stop();
    setState(() {
      isSpeaking = false;
    });
  }

  @override
  void dispose() {
    flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final article = widget.article;
    return Scaffold(
      appBar: AppBar(
        title: Text(article.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            icon: Icon(isSpeaking ? Icons.stop : Icons.volume_up),
            onPressed: isSpeaking ? _stop : _speak,
            tooltip: isSpeaking ? 'Stop Recite' : 'Recite News',
          ),
          IconButton(
            icon: const Icon(Icons.open_in_browser),
            onPressed: () async {
              if (await canLaunchUrl(Uri.parse(article.url))) {
                await launchUrl(Uri.parse(article.url), mode: LaunchMode.externalApplication);
              }
            },
            tooltip: 'Read on Web',
          ),
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Search on Google',
            onPressed: () async {
              final query = Uri.encodeComponent(article.title);
              final googleUrl = 'https://www.google.com/search?q=$query';
              if (await canLaunchUrl(Uri.parse(googleUrl))) {
                await launchUrl(Uri.parse(googleUrl), mode: LaunchMode.externalApplication);
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (article.urlToImage.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                article.urlToImage,
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 120),
              ),
            ),
          const SizedBox(height: 16),
          Text(article.title, style: Theme.of(context).textTheme.headlineSmall, maxLines: 3),
          const SizedBox(height: 8),
          Text('By ${article.sourceName} • ${article.publishedAt}', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 16),
          Text(article.description, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 16),
          Text(article.content, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
