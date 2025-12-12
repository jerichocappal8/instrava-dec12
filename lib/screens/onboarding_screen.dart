// lib/screens/onboarding_screen.dart
import 'package:flutter/material.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  final List<_PageData> pages = const [
    _PageData(
      image: 'assets/images/onboard1.png',
      title: 'Choose Products',
      subtitle:
          'Amet minim mollit non deserunt ullamco est sit aliqua dolor do amet sint. Velit officia consequat duis enim velit mollit.',
    ),
    _PageData(
      image: 'assets/images/onboard2.png',
      title: 'Make Payment',
      subtitle:
          'Amet minim mollit non deserunt ullamco est sit aliqua dolor do amet sint. Velit officia consequat duis enim velit mollit.',
    ),
    _PageData(
      image: 'assets/images/onboard3.png',
      title: 'Get Your Order',
      subtitle:
          'Amet minim mollit non deserunt ullamco est sit aliqua dolor do amet sint. Velit officia consequat duis enim velit mollit.',
    ),
  ];

  void _next() {
    if (_index < pages.length - 1) {
      _controller.animateToPage(_index + 1,
          duration: const Duration(milliseconds: 350), curve: Curves.easeInOut);
    } else {
      _finish();
    }
  }

  void _prev() {
    if (_index > 0) {
      _controller.previousPage(
          duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    }
  }

  void _skip() => _finish();

  void _finish() {
    // Navigate to the LoginScreen (no DB, simulated login).
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  Widget _dot(bool active) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: active ? 24 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: active ? Colors.black : Colors.black26,
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top + 8.0;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18.0),
          child: Column(
            children: [
              SizedBox(height: topPadding),
              // top controls
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${_index + 1}/${pages.length}',
                      style: const TextStyle(fontSize: 14)),
                  TextButton(
                      onPressed: _skip,
                      child:
                          const Text('Skip', style: TextStyle(fontSize: 14))),
                ],
              ),

              // PageView
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: pages.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) {
                    final p = pages[i];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        const SizedBox(height: 12),
                        Expanded(
                          flex: 6,
                          child: Center(
                            child: Image.asset(p.image,
                                fit: BoxFit.contain, width: double.infinity),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          flex: 3,
                          child: Column(
                            children: [
                              Text(p.title,
                                  style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600)),
                              const SizedBox(height: 8),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10.0),
                                child: Text(
                                  p.subtitle,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      color: Colors.black54, fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              // bottom controls: Prev | dots | Next/Get Started
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8.0, vertical: 18),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Prev (disabled on first page)
                    TextButton(
                      onPressed: _index == 0 ? null : _prev,
                      child: Text('Prev',
                          style: TextStyle(
                              color:
                                  _index == 0 ? Colors.black12 : Colors.black)),
                    ),

                    // indicators
                    Row(
                        children: List.generate(
                            pages.length, (i) => _dot(i == _index))),

                    // Next or Get Started
                    TextButton(
                      onPressed: _next,
                      child: Text(
                          _index == pages.length - 1 ? 'Get Started' : 'Next'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageData {
  final String image;
  final String title;
  final String subtitle;
  const _PageData(
      {required this.image, required this.title, required this.subtitle});
}
