import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/onboarding_cubit.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _pageController;
  int _currentPage = 0;

  final List<_OnboardingPageData> _pages = const [
    _OnboardingPageData(
      title: 'Листай котиков',
      description:
          'Свайпай карточки влево и вправо, чтобы быстро смотреть новых котиков.',
      icon: Icons.swipe_rounded,
      emoji: '🐱',
    ),
    _OnboardingPageData(
      title: 'Ставь лайки',
      description:
          'Понравился котик — лайкай. Любимчики сохраняются и их можно открыть позже.',
      icon: Icons.favorite_rounded,
      emoji: '😻',
    ),
    _OnboardingPageData(
      title: 'Изучай породы',
      description:
          'Открывай детали породы, смотри описание, происхождение и другие характеристики.',
      icon: Icons.info_rounded,
      emoji: '🐾',
    ),
    _OnboardingPageData(
      title: 'Пользуйся вкладками',
      description:
          'Переключайся между главным экраном, избранным и списком всех пород.',
      icon: Icons.tab_rounded,
      emoji: '✨',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _pageController.addListener(_onPageScroll);
  }

  @override
  void dispose() {
    _pageController
      ..removeListener(_onPageScroll)
      ..dispose();
    super.dispose();
  }

  void _onPageScroll() {
    final page = _pageController.page?.round() ?? 0;
    if (page != _currentPage && mounted) {
      setState(() {
        _currentPage = page;
      });
    }
  }

  bool get _isLastPage => _currentPage == _pages.length - 1;

  Future<void> _nextPage() async {
    if (_isLastPage) {
      await context.read<OnboardingCubit>().completeOnboarding();
      return;
    }

    await _pageController.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _skip() async {
    await context.read<OnboardingCubit>().completeOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
              child: Row(
                children: [
                  const Spacer(),
                  TextButton(
                    onPressed: _skip,
                    child: const Text('Пропустить'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  final data = _pages[index];

                  return AnimatedBuilder(
                    animation: _pageController,
                    builder: (context, child) {
                      double page = index.toDouble();

                      if (_pageController.hasClients &&
                          _pageController.position.hasContentDimensions) {
                        page = _pageController.page ?? index.toDouble();
                      }

                      final distance = (page - index).abs().clamp(0.0, 1.0);
                      final scale = 1 - (distance * 0.18);
                      final rotation = (page - index) * 0.12;
                      final verticalOffset = distance * 36;
                      final opacity = 1 - (distance * 0.35);

                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Transform.translate(
                              offset: Offset(0, verticalOffset),
                              child: Transform.rotate(
                                angle: rotation,
                                child: Transform.scale(
                                  scale: scale,
                                  child: Opacity(
                                    opacity: opacity,
                                    child: _AnimatedCatCard(
                                      emoji: data.emoji,
                                      icon: data.icon,
                                      progress: 1 - distance,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 40),
                            Text(
                              data.title,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              data.description,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: Colors.black87,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
              child: Column(
                children: [
                  _PageIndicator(
                    count: _pages.length,
                    currentIndex: _currentPage,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _nextPage,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        _isLastPage ? 'Начать пользоваться' : 'Далее',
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
  }
}

class _AnimatedCatCard extends StatelessWidget {
  final String emoji;
  final IconData icon;
  final double progress;

  const _AnimatedCatCard({
    required this.emoji,
    required this.icon,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final clampedProgress = progress.clamp(0.0, 1.0);
    final pawRotation = (1 - clampedProgress) * math.pi / 8;
    final pawOffset = (1 - clampedProgress) * 18;

    return Container(
      width: 290,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFE0B2),
            Color(0xFFFFF3E0),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.topRight,
            child: Transform.translate(
              offset: Offset(pawOffset, -pawOffset / 2),
              child: Transform.rotate(
                angle: pawRotation,
                child: const Text(
                  '🐾',
                  style: TextStyle(fontSize: 28),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          AnimatedScale(
            scale: 0.92 + (clampedProgress * 0.08),
            duration: const Duration(milliseconds: 180),
            child: Text(
              emoji,
              style: const TextStyle(fontSize: 84),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 22),
                const SizedBox(width: 10),
                const Text(
                  'Kototinder',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PageIndicator extends StatelessWidget {
  final int count;
  final int currentIndex;

  const _PageIndicator({
    required this.count,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        count,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: index == currentIndex ? 28 : 10,
          height: 10,
          decoration: BoxDecoration(
            color: index == currentIndex
                ? Colors.deepOrange
                : Colors.deepOrange.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
    );
  }
}

class _OnboardingPageData {
  final String title;
  final String description;
  final IconData icon;
  final String emoji;

  const _OnboardingPageData({
    required this.title,
    required this.description,
    required this.icon,
    required this.emoji,
  });
}