import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SlideData {
  final IconData icon;
  final String title;
  final String description;

  const _SlideData({
    required this.icon,
    required this.title,
    required this.description,
  });
}

const _slides = [
  _SlideData(
    icon: Icons.sports_tennis,
    title: 'Courts at Altitude',
    description:
        "Book any of ALPA's 3 premium courts — A-Airbus, B-Boeing, or "
        'C-Bombardier — from your phone in seconds.',
  ),
  _SlideData(
    icon: Icons.phone_android,
    title: 'Pay with Telebirr',
    description:
        'No cash, no queues. Pay your court fee instantly using Telebirr '
        'mobile money and get confirmed in seconds.',
  ),
  _SlideData(
    icon: Icons.notifications,
    title: 'Never Miss a Session',
    description:
        'Get reminders 24 hours and 1 hour before your booking. Manage, '
        'reschedule, or cancel from the app.',
  ),
];

const _navy = Color(0xFF1B3A5C);
const _navyDark = Color(0xFF0F2035);
const _amber = Color(0xFFE8A020);
const _skyBlue = Color(0xFF2E75B6);

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasSeenOnboarding', true);
    if (mounted) {
      context.go('/login');
    }
  }

  void _handleNext() {
    if (_currentIndex < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_navy, _navyDark],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Skip button
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 20, top: 8),
                  child: TextButton(
                    onPressed: _completeOnboarding,
                    child: Text(
                      'Skip',
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        color: _skyBlue,
                      ),
                    ),
                  ),
                ),
              ),

              // Illustration area (60% of remaining space)
              Expanded(
                flex: 6,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (index) {
                    setState(() => _currentIndex = index);
                  },
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return Center(
                      child: Container(
                        width: 128,
                        height: 128,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.1),
                        ),
                        child: Icon(
                          slide.icon,
                          size: 64,
                          color: Colors.white,
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Content card (40% of remaining space)
              Expanded(
                flex: 4,
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(top: 0),
                  padding: const EdgeInsets.fromLTRB(28, 32, 28, 24),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(28),
                      topRight: Radius.circular(28),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title & description
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: Column(
                            key: ValueKey(_currentIndex),
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _slides[_currentIndex].title,
                                style: GoogleFonts.montserrat(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: _navy,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _slides[_currentIndex].description,
                                style: GoogleFonts.dmSans(
                                  fontSize: 14,
                                  color: Colors.grey.shade600,
                                  height: 1.6,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Dot indicators
                      Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Row(
                          children: List.generate(3, (i) {
                            final isActive = i == _currentIndex;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              margin: const EdgeInsets.only(right: 8),
                              width: isActive ? 24 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                color: isActive
                                    ? _amber
                                    : _navy.withValues(alpha: 0.3),
                              ),
                            );
                          }),
                        ),
                      ),

                      // Next / Get Started button
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _handleNext,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _amber,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 0,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _currentIndex < 2 ? 'Next' : 'Get Started',
                                style: GoogleFonts.montserrat(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (_currentIndex < 2) ...[
                                const SizedBox(width: 8),
                                const Icon(Icons.chevron_right, size: 18),
                              ],
                            ],
                          ),
                        ),
                      ),

                      // "Already a member?" link on last slide
                      if (_currentIndex == 2) ...[
                        const SizedBox(height: 12),
                        Center(
                          child: TextButton(
                            onPressed: _completeOnboarding,
                            child: Text.rich(
                              TextSpan(
                                text: 'Already a member? ',
                                style: GoogleFonts.dmSans(
                                  fontSize: 14,
                                  color: _skyBlue,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'Sign In',
                                    style: GoogleFonts.dmSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: _skyBlue,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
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
