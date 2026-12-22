import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MaterialApp(title: '333 Flashcard', debugShowCheckedModeBanner: false, home: Shell()));
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  final tts = FlutterTts();
  final web = WebViewController();

  @override
  void initState() {
    super.initState();
    tts.setLanguage('en-US');
    tts.setCompletionHandler(() {
      web.runJavaScript('window.__u&&window.__u.onend&&window.__u.onend()');
    });
    web
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFFF3F5F1))
      ..addJavaScriptChannel('TTS', onMessageReceived: (m) async {
        await tts.stop();
        if (m.message.isEmpty) return;
        final data = jsonDecode(m.message) as Map<String, dynamic>;
        await tts.setSpeechRate((data['r'] as num).toDouble() * 0.5);
        await tts.speak(data['t'] as String);
      })
      ..loadFlutterAsset('assets/app.html');
  }

  @override
  Widget build(BuildContext context) => Scaffold(body: SafeArea(child: WebViewWidget(controller: web)));
}
