import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:store/auth/signup_screen.dart';
import 'package:store/core/settings_controller.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_onboarding', true);

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const SignupScreen()),
    );
  }

  void _toggleLanguage() {
    final settings = SettingsController.instance;
    final isAr = settings.locale.languageCode == 'ar';
    settings.setLanguage(isAr ? 'en' : 'ar');
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = SettingsController.instance;

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final isAr = settings.locale.languageCode == 'ar';

        final pages = [
          {
            'image': 'assets/images/onboarding1.png',
            'title': isAr
                ? 'إكسسوارات ستانلس ستيل تدوم طويلاً'
                : 'Timeless Stainless Steel',
            'subtitle': isAr
                ? 'اكتشفي تشكيلة مقاومة للماء ولا يتغير لونها، مصممة لتمنحكِ أناقة كل يوم.'
                : 'Discover waterproof, tarnish-free jewelry crafted to shine with you every single day.',
          },
          {
            'image': 'assets/images/onboarding2.png',
            'title': isAr
                ? 'تسوق سهل وتوصيل سريع'
                : 'Seamless Shopping & Fast Delivery',
            'subtitle': isAr
                ? 'اطلبي قطعكِ المفضلة بسهولة، ادفعي العربون عبر إنستا باي، وتابعي طلبكِ خطوة بخطوة.'
                : 'Order your favorite pieces easily, pay your deposit via InstaPay, and track every step.',
          },
        ];

        final isLastPage = _currentIndex == pages.length - 1;

        return Scaffold(
          backgroundColor: const Color(0xFFFAF7F2),
          body: SafeArea(
            child: Column(
              children: [
                // الشريط العلوي: زرار تغيير اللغة + زرار Skip
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _toggleLanguage,
                        icon: const Icon(
                          Icons.language,
                          size: 18,
                          color: Color(0xFF1B2A4A),
                        ),
                        label: Text(
                          isAr ? 'English' : 'العربية',
                          style: const TextStyle(
                            color: Color(0xFF1B2A4A),
                            fontWeight: FontWeight.w600,
                            fontSize: 13.5,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: Colors.grey.shade300),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _completeOnboarding,
                        child: Text(
                          isAr ? 'تخطي' : 'Skip',
                          style: const TextStyle(
                            color: Color(0xFF1B2A4A),
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // محتوى الصفحتين
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: pages.length,
                    onPageChanged: (index) =>
                        setState(() => _currentIndex = index),
                    itemBuilder: (context, index) {
                      final item = pages[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(24),
                              child: Image.asset(
                                item['image']!,
                                height: 300,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(height: 36),
                            Text(
                              item['title']!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1B2A4A),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              item['subtitle']!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 15,
                                height: 1.5,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // مؤشر الصفحات + زرار التالي / ابدأ الآن
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 12, 28, 32),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: List.generate(
                          pages.length,
                          (index) => AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            height: 8,
                            width: _currentIndex == index ? 24 : 8,
                            decoration: BoxDecoration(
                              color: _currentIndex == index
                                  ? const Color(0xFFC59B27)
                                  : Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          if (isLastPage) {
                            _completeOnboarding();
                          } else {
                            _pageController.nextPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1B2A4A),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 28,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          isLastPage
                              ? (isAr ? 'ابدأ الآن' : 'Get Started')
                              : (isAr ? 'التالي' : 'Next'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}