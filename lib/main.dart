import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'owl.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final words = (jsonDecode(await rootBundle.loadString('assets/words.json')) as List).cast<Map<String, dynamic>>();
  final prefs = await SharedPreferences.getInstance();
  runApp(MaterialApp(
    title: 'Lexicon 333',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: navy), scaffoldBackgroundColor: const Color(0xFFF3F5F1)),
    home: Home(words, prefs),
  ));
}

class Home extends StatefulWidget {
  final List<Map<String, dynamic>> words;
  final SharedPreferences prefs;
  const Home(this.words, this.prefs, {super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final rng = Random(), tts = FlutterTts();
  int tab = 0, i = 0;
  bool flipped = false;
  String mood = 'idle', query = '';
  String? picked;
  late List<String> options;
  late Set<String> learned = (widget.prefs.getStringList('learned') ?? []).toSet();

  Map<String, dynamic> get word => widget.words[i];

  @override
  void initState() {
    super.initState();
    next();
  }

  void next() {
    final left = [for (var n = 0; n < widget.words.length; n++) if (!learned.contains(widget.words[n]['w']) && n != i) n];
    i = left.isEmpty ? rng.nextInt(widget.words.length) : left[rng.nextInt(left.length)];
    flipped = false;
    picked = null;
    mood = 'idle';
    final set = <String>{word['d']};
    while (set.length < 4) {
      set.add(widget.words[rng.nextInt(widget.words.length)]['d']);
    }
    options = set.toList()..shuffle();
  }

  void mark(bool ok) {
    ok ? learned.add(word['w']) : learned.remove(word['w']);
    widget.prefs.setStringList('learned', learned.toList());
    mood = ok ? 'yay' : 'oops';
  }

  Widget speak(String text) => IconButton(icon: const Icon(Icons.volume_up), onPressed: () => tts.speak(text));

  Widget bn(Map<String, dynamic> w) => Text(w['b'], textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, color: Color(0xFF9A7522)));

  Widget study() {
    final back = flipped;
    return Column(children: [
      GestureDetector(
        onTap: () => setState(() => flipped = !flipped),
        child: TweenAnimationBuilder<double>(
          key: ValueKey(i),
          tween: Tween(end: back ? pi : 0),
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutBack,
          builder: (_, a, __) => Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, .001)
              ..rotateY(a > pi / 2 ? a - pi : a),
            child: Card(
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 280),
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: a <= pi / 2
                    ? [Text(word['w'], style: const TextStyle(fontSize: 36, color: navy)), Text(word['p']), speak(word['w']), const Text('Tap to flip')]
                    : [Text(word['d'], textAlign: TextAlign.center, style: const TextStyle(fontSize: 20)), const SizedBox(height: 12), bn(word), const SizedBox(height: 12), Text(word['e'], textAlign: TextAlign.center)]),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 16),
      Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
        OutlinedButton(onPressed: () => answer(false), child: const Text('Still learning')),
        FilledButton(onPressed: () => answer(true), child: const Text('I know it')),
      ]),
    ]);
  }

  void answer(bool ok) {
    setState(() {
      mark(ok);
      final m = mood;
      next();
      mood = m;
    });
  }

  Widget quiz() => Column(children: [
        Text(word['w'], style: const TextStyle(fontSize: 34, color: navy)),
        speak(word['w']),
        for (final o in options)
          AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            margin: const EdgeInsets.symmetric(vertical: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: picked == null ? Colors.white : o == word['d'] ? const Color(0xFFCDE8D9) : o == picked ? const Color(0xFFF6D5D5) : Colors.white,
            ),
            child: ListTile(
              title: Text(o),
              onTap: picked != null
                  ? null
                  : () => setState(() {
                        picked = o;
                        mark(o == word['d']);
                      }),
            ),
          ),
        if (picked != null) ...[bn(word), FilledButton(onPressed: () => setState(next), child: const Text('Next word'))],
      ]);

  Widget list() {
    final found = widget.words.where((w) => w['w'].contains(query) || w['b'].contains(query)).toList();
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search words'), onChanged: (v) => setState(() => query = v.trim().toLowerCase())),
      ),
      Expanded(
        child: ListView.builder(
          itemCount: found.length + 1,
          itemBuilder: (_, n) {
            if (n == found.length) {
              return const Padding(padding: EdgeInsets.all(20), child: Text('Made by Fahim Shakil, a Bangladeshi', textAlign: TextAlign.center));
            }
            final w = found[n];
            return ListTile(
              title: Text(w['w']),
              subtitle: Text('${w['d']}\n${w['b']}'),
              leading: Icon(learned.contains(w['w']) ? Icons.check_circle : Icons.circle_outlined, color: navy),
              trailing: speak(w['w']),
            );
          },
        ),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Image.asset('assets/logo.png', height: 48), centerTitle: true),
        body: Column(children: [
          TweenAnimationBuilder<double>(
            tween: Tween(end: learned.length / widget.words.length),
            duration: const Duration(milliseconds: 600),
            builder: (_, v, __) => LinearProgressIndicator(value: v, color: gold),
          ),
          Text('${learned.length} of ${widget.words.length} learned'),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              child: tab == 2
                  ? list()
                  : SingleChildScrollView(
                      key: ValueKey(tab),
                      padding: const EdgeInsets.all(16),
                      child: Column(children: [Owl(mood: mood), const SizedBox(height: 8), tab == 0 ? study() : quiz()]),
                    ),
            ),
          ),
        ]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (t) => setState(() {
            tab = t;
            next();
          }),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.style), label: 'Study'),
            NavigationDestination(icon: Icon(Icons.quiz), label: 'Quiz'),
            NavigationDestination(icon: Icon(Icons.menu_book), label: 'Words'),
          ],
        ),
      );
}
