import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'news_provider.dart';
import 'news_detail_page.dart';
import 'package:flutter_tts/flutter_tts.dart';

class NewsListPage extends StatelessWidget {
  const NewsListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<NewsProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shanaya News'),
        actions: [
          PopupMenuButton<NewsCategory>(
            onSelected: (cat) => provider.setCategory(cat),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: NewsCategory.science,
                child: Text('Science'),
              ),
              const PopupMenuItem(
                value: NewsCategory.technology,
                child: Text('Technology'),
              ),
            ],
            icon: const Icon(Icons.filter_list),
          ),
        ],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.error.isNotEmpty
              ? Center(child: Text(provider.error))
              : ListView.separated(
                  itemCount: provider.articles.length,
                  separatorBuilder: (context, idx) => const SizedBox(height: 4),
                  itemBuilder: (context, index) {
                    final article = provider.articles[index];
                    return Card(
                      child: ListTile(
                        leading: article.urlToImage.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  article.urlToImage,
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 48),
                                ),
                              )
                            : const Icon(Icons.image, size: 48),
                        title: Text(article.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(article.sourceName, maxLines: 1, overflow: TextOverflow.ellipsis),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => NewsDetailPage(article: article),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }
}
