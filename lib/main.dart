import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() => runApp(const QuranApp());

class QuranApp extends StatelessWidget {
  const QuranApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'القرآن الكريم - ماجد برهوت',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0D5C4A)),
          useMaterial3: true,
        ),
        home: const QuranHome(),
      );
}

class QuranHome extends StatefulWidget {
  const QuranHome({super.key});
  @override
  State<QuranHome> createState() => _QuranHomeState();
}

class _QuranHomeState extends State<QuranHome> {
  late final WebViewController controller;
  bool loading = true;
  int progress = 0;

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFFFAF7F0))
      ..setNavigationDelegate(NavigationDelegate(
        onProgress: (value) => setState(() => progress = value),
        onPageFinished: (_) => setState(() => loading = false),
        onWebResourceError: (error) {
          if (error.isForMainFrame == true && mounted) {
            setState(() => loading = false);
          }
        },
      ))
      ..loadFlutterAsset('assets/index.html');
  }

  Future<bool> _back() async {
    if (await controller.canGoBack()) {
      await controller.goBack();
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          if (!didPop && await _back() && mounted) Navigator.of(context).maybePop();
        },
        child: Scaffold(
          body: SafeArea(
            child: Stack(children: [
              WebViewWidget(controller: controller),
              if (loading)
                Positioned.fill(
                  child: ColoredBox(
                    color: const Color(0xFFFAF7F0),
                    child: Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        const CircularProgressIndicator(color: Color(0xFF0D5C4A)),
                        const SizedBox(height: 14),
                        const Text('القرآن الكريم', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text('جارٍ تجهيز التطبيق... $progress%'),
                      ]),
                    ),
                  ),
                ),
            ]),
          ),
        ),
      );
}
