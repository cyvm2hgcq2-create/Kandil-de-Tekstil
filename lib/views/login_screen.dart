import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/production_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/apple_pressable.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  void _showKesimhaneSubPicker(BuildContext context, ProductionProvider provider) {
    showCupertinoModalPopup(
      context: context,
      builder: (BuildContext ctx) {
        return CupertinoActionSheet(
          title: const Text(
            'Kesimhane Şubesini Seçin',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.deepBlack),
          ),
          message: const Text(
            'Lütfen giriş yapmak istediğiniz Kesimhane şubesini seçin.',
            style: TextStyle(color: AppTheme.deepBlack, fontWeight: FontWeight.w600),
          ),
          actions: [
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.of(ctx).pop();
                HapticFeedback.mediumImpact();
                provider.loginAsStaff('Kesimhane - Ünaldı');
              },
              child: const Text(
                'Ünaldı',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                  color: AppTheme.deepBlack,
                ),
              ),
            ),
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.of(ctx).pop();
                HapticFeedback.mediumImpact();
                provider.loginAsStaff('Kesimhane - Gazikent');
              },
              child: const Text(
                'Gazikent',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                  color: AppTheme.deepBlack,
                ),
              ),
            ),
          ],
          cancelButton: CupertinoActionSheetAction(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Vazgeç', style: TextStyle(color: AppTheme.deepBlack, fontWeight: FontWeight.bold)),
          ),
        );
      },
    );
  }

  void _showDepartmentPicker(BuildContext context, ProductionProvider provider) {
    showCupertinoModalPopup(
      context: context,
      builder: (BuildContext ctx) {
        return CupertinoActionSheet(
          title: const Text(
            'Personel Bölümünüzü Seçin',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.deepBlack),
          ),
          message: const Text(
            'Giriş yapmak istediğiniz imalat bölümüne dokunun.',
            style: TextStyle(color: AppTheme.deepBlack, fontWeight: FontWeight.w600),
          ),
          actions: ProductionProvider.staffDepartments.map((dept) {
            return CupertinoActionSheetAction(
              onPressed: () {
                Navigator.of(ctx).pop();
                HapticFeedback.mediumImpact();
                if (dept == 'Kesimhane') {
                  _showKesimhaneSubPicker(context, provider);
                } else {
                  provider.loginAsStaff(dept);
                }
              },
              child: Text(
                dept,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                  color: AppTheme.deepBlack,
                ),
              ),
            );
          }).toList(),
          cancelButton: CupertinoActionSheetAction(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Vazgeç', style: TextStyle(color: AppTheme.deepBlack, fontWeight: FontWeight.bold)),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProductionProvider>(context, listen: false);

    return Scaffold(
      backgroundColor: AppTheme.pureWhite, // #FFFFFF Arka Plan
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 380), // %100 Ekran Ortalaması
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Dergi Kapağı Başlık Stili: KANDİL-DE TEKSTİL (GoogleFonts.playfairDisplay ile tüm tarayıcılarda kusursuz)
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'KANDİL-DE TEKSTİL',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 3.5,
                              height: 1.1,
                              color: AppTheme.deepBlack,
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Subtitle (Dergi Kapağı Çizgili Alt Başlık)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            border: Border.symmetric(
                              horizontal: BorderSide(
                                color: AppTheme.deepBlack.withValues(alpha: 0.25),
                                width: 1,
                              ),
                            ),
                          ),
                          child: const Text(
                            'ÇOCUK GİYİM İMALAT & ÜRETİM TAKİP',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 2.0,
                              color: AppTheme.deepBlack,
                            ),
                          ),
                        ),

                        const SizedBox(height: 48),

                        // Two Stacked Tam Oval Küçültülmüş Gri Butonlar (Apple Pressable tactile response)
                        ApplePressable(
                          scalePressed: 0.95,
                          onTap: () {
                            HapticFeedback.mediumImpact();
                            provider.loginAsManager();
                          },
                          child: SizedBox(
                            width: 240,
                            height: 46,
                            child: Container(
                              decoration: const ShapeDecoration(
                                color: AppTheme.mediumGrey,
                                shape: StadiumBorder(),
                              ),
                              alignment: Alignment.center,
                              child: const Text(
                                'YÖNETİCİ GİRİŞİ',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),

                        ApplePressable(
                          scalePressed: 0.95,
                          onTap: () {
                            HapticFeedback.lightImpact();
                            _showDepartmentPicker(context, provider);
                          },
                          child: SizedBox(
                            width: 240,
                            height: 46,
                            child: Container(
                              decoration: const ShapeDecoration(
                                color: AppTheme.mediumGrey,
                                shape: StadiumBorder(),
                              ),
                              alignment: Alignment.center,
                              child: const Text(
                                'PERSONEL GİRİŞİ',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Footer Note (En Alt Kısım)
            const Padding(
              padding: EdgeInsets.only(bottom: 16, top: 8, left: 24, right: 24),
              child: Text(
                'Kandil Çocuk Giyim • İmalat Otomasyonu v1.0',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.deepBlack,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
