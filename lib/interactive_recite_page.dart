import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:provider/provider.dart';
import 'news_provider.dart';

class InteractiveRecitePage extends StatefulWidget {
  const InteractiveRecitePage({super.key});

  @override
  State<InteractiveRecitePage> createState() => _InteractiveRecitePageState();
}

class _InteractiveRecitePageState extends State<InteractiveRecitePage> {
  final FlutterTts _tts = FlutterTts();
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isReciting = false;
  bool _isListening = false;
  int _currentIndex = 0;

  @override
  void dispose() {
    _tts.stop();
    _speech.stop();
    super.dispose();
  }

  Future<void> _startRecite(List<NewsArticle> articles) async {
    setState(() {
      _isReciting = true;
      _currentIndex = 0;
    });
    for (int i = 0; i < articles.length; i++) {
      if (!_isReciting) break;
      _currentIndex = i;
      await _tts.speak(articles[i].title);
      await _waitTtsDone();
      if (!_isReciting) break;
      await _listenForCommand(articles[i]);
    }
    setState(() {
      _isReciting = false;
    });
  }

  Future<void> _waitTtsDone() async {
    bool speaking = true;
    _tts.setCompletionHandler(() => speaking = false);
    while (speaking && _isReciting) {
      await Future.delayed(const Duration(milliseconds: 100));
    }
  }

  Future<void> _listenForCommand(NewsArticle article) async {
    setState(() {
      _isListening = true;
    });
    bool available = await _speech.initialize();
    if (!available) {
      setState(() {
        _isListening = false;
      });
      return;
    }
    _speech.listen(
      onResult: (result) async {
        String recognized = result.recognizedWords.toLowerCase();
        if (recognized.contains('tell me more')) {
          await _tts.speak(article.description);
          await _waitTtsDone();
          _speech.stop();
        } else if (recognized.contains('stop')) {
          _speech.stop();
          _stopRecite();
        }
      },
      listenFor: const Duration(seconds: 3),
      pauseFor: const Duration(seconds: 3),
      localeId: 'en_US',
      cancelOnError: true,
      partialResults: false,
    );
    await Future.delayed(const Duration(seconds: 3));
    _speech.stop();
    setState(() {
      _isListening = false;
    });
  }

  void _stopRecite() {
    setState(() {
      _isReciting = false;
      _isListening = false;
    });
    _tts.stop();
    _speech.stop();
  }

  @override
  Widget build(BuildContext context) {
    final articles = Provider.of<NewsProvider>(context).articles;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recite All News'),
        actions: [
          if (_isReciting)
            IconButton(
              icon: const Icon(Icons.stop),
              tooltip: 'Stop Recite',
              onPressed: _stopRecite,
            ),
        ],
      ),
      body: Center(
        child: _isReciting
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Reading news ${_currentIndex + 1} of ${articles.length}'),
                  if (_isListening) const Text('Listening for command...'),
                ],
              )
            : ElevatedButton.icon(
                icon: const Icon(Icons.volume_up),
                label: const Text('Start Recite'),
                onPressed: articles.isEmpty ? null : () => _startRecite(articles),
              ),
      ),
    );
  }
}
