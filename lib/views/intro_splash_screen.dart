import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class IntroSplashScreen extends StatefulWidget {
  final Widget nextScreen;

  const IntroSplashScreen({super.key, required this.nextScreen});

  @override
  State<IntroSplashScreen> createState() => _IntroSplashScreenState();
}

class _IntroSplashScreenState extends State<IntroSplashScreen> {
  static const String _fullTitle = 'KANDİL-DE TEKSTİL';
  int _visibleLetterCount = 0;
  Timer? _typewriterTimer;
  bool _isTitleComplete = false;
  double _opacity = 1.0;

  @override
  void initState() {
    super.initState();
    _startAnimationSequence();
  }

  void _startAnimationSequence() {
    // 1. Siyah ekranla başlama (600ms)
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;

      // 2. Harf harf sırayla gelme animasyonu (80ms aralıklarla)
      _typewriterTimer = Timer.periodic(const Duration(milliseconds: 80), (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }

        if (_visibleLetterCount < _fullTitle.length) {
          setState(() {
            _visibleLetterCount++;
          });
          HapticFeedback.selectionClick();
        } else {
          timer.cancel();
          setState(() {
            _isTitleComplete = true;
          });

          // 3. Yazı tamamlandıktan sonra Giriş Sayfasına tam piksel çakışmalı geçiş
          Future.delayed(const Duration(milliseconds: 700), () {
            if (!mounted) return;
            setState(() {
              _opacity = 0.0;
            });

            Future.delayed(const Duration(milliseconds: 300), () {
              if (!mounted) return;
              Navigator.of(context).pushReplacement(
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) => widget.nextScreen,
                  transitionsBuilder: (context, animation, secondaryAnimation, child) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                  transitionDuration: const Duration(milliseconds: 400),
                ),
              );
            });
          });
        }
      });
    });
  }

  @override
  void dispose() {
    _typewriterTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayedText = _fullTitle.substring(0, _visibleLetterCount);

    return Scaffold(
      backgroundColor: Colors.black, // SAF SİYAH ARKA PLAN
      body: AnimatedOpacity(
        duration: const Duration(milliseconds: 300),
        opacity: _opacity,
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 380), // LoginScreen BİREBİR HİZALAMASI
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // BİREBİR LOGIN SCREEN BAŞLIĞI VEYA TİPOGRAFİSİ (Georgia 36px)
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              displayedText,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Georgia', // Birebir Giriş Ekranı Tipografisi
                                fontSize: 36,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 3.5,
                                height: 1.1,
                                color: Colors.white,
                                shadows: _isTitleComplete
                                    ? [
                                        Shadow(
                                          color: Colors.white.withValues(alpha: 0.8),
                                          blurRadius: 16,
                                        ),
                                      ]
                                    : [],
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          // Subtitle DUMMY LAYOUT (Giriş Ekranıyla Tam Dikey Piksel Çakışması İçin)
                          Opacity(
                            opacity: 0.0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: const BoxDecoration(
                                border: Border.symmetric(
                                  horizontal: BorderSide(color: Colors.transparent, width: 1),
                                ),
                              ),
                              child: const Text(
                                'ÇOCUK GİYİM İMALAT & ÜRETİM TAKİP',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 2.0,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 48),

                          // Button 1 Dummy Placeholder
                          const Opacity(
                            opacity: 0.0,
                            child: SizedBox(
                              width: 240,
                              height: 46,
                            ),
                          ),

                          const SizedBox(height: 14),

                          // Button 2 Dummy Placeholder
                          const Opacity(
                            opacity: 0.0,
                            child: SizedBox(
                              width: 240,
                              height: 46,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Footer Note Dummy Placeholder
              const Opacity(
                opacity: 0.0,
                child: Padding(
                  padding: EdgeInsets.only(bottom: 16, top: 8, left: 24, right: 24),
                  child: Text(
                    'Kandil Çocuk Giyim • İmalat Otomasyonu v1.0',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
