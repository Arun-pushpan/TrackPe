import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trackpe/core/utils/extension.dart';
import '../../core/constant/assest_image.dart';
import '../../core/constant/style.dart';
import '../../core/theme/app_theme.dart';
import '../../models/onboarding_model.dart';
import '../../viewmodels/auth/auth_bloc.dart';
import '../../viewmodels/auth/auth_event.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingData> _pages = [
    const OnboardingData(
      title: 'Privacy by Default, With Zero\nAds or Hidden Tracking',
      description: 'No ads. No trackers. No third-party analytics.',
    ),
    const OnboardingData(
      title: 'Insights That Help You Spend\nBetter Without Complexity',
      description: 'See category-wise spending, recent activity.',
    ),
    const OnboardingData(
      title: 'Local-First Tracking That\nStays Fully On Your Device',
      description: 'Your finances stay on your phone.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _onBack() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _completeOnboarding() {
    context.read<AuthBloc>().add(OnboardingCompleted());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(AppAssetsImage.onboardingImage),
          ),
        ),
        child:SafeArea(
            child:  Column(
              children: [
                // Skip button
                Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: TextButton(
                      onPressed: _completeOnboarding,
                      child: Text(
                        'SKIP',
                        style: TextStyle(
                          color:_currentPage == _pages.length - 1
                              ?Colors.transparent:AppTheme.textPrimary,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                          fontSize: 16
                        ),
                      ),
                    ),
                  ),
                ),

                // Onboarding pages
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _pages.length,
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      final data = _pages[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Indicator bar
                            Row(
                              children: List.generate(
                                _pages.length,
                                    (index) => Expanded(
                                  child: Container(
                                    height: 4,
                                    margin: EdgeInsets.only(
                                      right: index == _pages.length - 1 ? 0 : 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: index <= _currentPage
                                          ? AppTheme.textPrimary
                                          : AppTheme.border,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            41.height,
                            Text(
                              data.title,
                              textAlign: TextAlign.start,
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(
                                fontWeight: FontWeight.w800,
                                fontSize: 24,
                                // height: 1.3,
                                color: AppTheme.textPrimary,
                              ),
                            ),

                            10.height,
                            Text(
                              data.description,
                              textAlign: TextAlign.start,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                color: AppTheme.textSecondary,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                37.height,

                // Bottom Action Row
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: Row(
                    children: [
                      // Back Arrow Button (only visible on Page 2 and 3)
                      if (_currentPage > 0)
                        Container(
                          margin: const EdgeInsets.only(right: 16),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppTheme.textPrimary, width: 1.5),
                          ),
                          child: IconButton(
                            icon: const Icon(
                              Icons.arrow_back,
                              color: AppTheme.textPrimary,
                            ),
                            onPressed: _onBack,
                          ),
                        )
                      else
                        const SizedBox.shrink(),

                      Expanded(
                        child: ElevatedButton(
                          onPressed: _onNext,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: Text(
                            _currentPage == _pages.length - 1
                                ? 'Get Started'
                                : 'Next',
                            style: bold16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                16.height
              ],
            ),)
      ),
    );
  }
}
