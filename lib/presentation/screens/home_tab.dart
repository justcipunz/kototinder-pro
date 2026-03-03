import 'package:appinio_swiper/appinio_swiper.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/cat.dart';
import '../../utils/error_handler.dart';
import '../cubits/cats_cubit.dart';
import 'details_screen.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab>
    with AutomaticKeepAliveClientMixin<HomeTab> {
  final AppinioSwiperController _swiperController = AppinioSwiperController();

  final List<Cat> _deck = [];
  final Set<String> _deckIds = {};

  bool _isInitialLoading = true;
  bool _isLoadingMore = false;
  String? _errorMessage;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitial();
    });
  }

  Future<void> _loadInitial() async {
    if (!mounted) return;

    setState(() {
      _isInitialLoading = true;
      _errorMessage = null;
    });

    try {
      final cats = await context.read<CatsCubit>().fetchInitialDeck(limit: 12);

      if (!mounted) return;

      _replaceDeck(cats);

      setState(() {
        _isInitialLoading = false;
      });

      _ensureEnoughCards();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isInitialLoading = false;
        _errorMessage = ErrorHandler.getErrorMessage(Exception(e.toString()));
      });
    }
  }

  void _replaceDeck(List<Cat> cats) {
    _deck
      ..clear()
      ..addAll(cats);
    _deckIds
      ..clear()
      ..addAll(cats.map((cat) => cat.id));
  }

  void _appendUnique(List<Cat> cats) {
    for (final cat in cats) {
      if (_deckIds.add(cat.id)) {
        _deck.add(cat);
      }
    }
  }

  Future<void> _ensureEnoughCards() async {
    if (_isLoadingMore) return;
    if (_deck.length > 4) return;

    setState(() {
      _isLoadingMore = true;
    });

    final newCats = await context.read<CatsCubit>().fetchMoreDeck(limit: 12);

    if (!mounted) return;

    setState(() {
      _appendUnique(newCats);
      _isLoadingMore = false;
    });
  }

  Future<void> _handleLike(Cat cat) async {
    await context.read<CatsCubit>().addToFavorites(cat);

    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Котик добавлен в избранное!'),
          duration: Duration(milliseconds: 500),
        ),
      );
  }

  Future<void> _onSwipeEnd(
    BuildContext context,
    int previousIndex,
    int targetIndex,
    SwiperActivity activity,
  ) async {
    if (previousIndex < 0 || previousIndex >= _deck.length) return;

    final cat = _deck[previousIndex];

    if (activity is Swipe && activity.direction == AxisDirection.right) {
      await _handleLike(cat);
    }

    if (!mounted) return;

    setState(() {
      if (previousIndex >= 0 && previousIndex < _deck.length) {
        final removed = _deck.removeAt(previousIndex);
        _deckIds.remove(removed.id);
      }
    });

    _ensureEnoughCards();
  }

  void _onLikeButton() {
    _swiperController.swipeRight();
  }

  void _onDislikeButton() {
    _swiperController.swipeLeft();
  }

  void _onEnd() {
    _ensureEnoughCards();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (_isInitialLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null && _deck.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.cloud_off, size: 64, color: Colors.red.shade300),
              const SizedBox(height: 16),
              Text(
                'Упс!',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Произошла ошибка: $_errorMessage',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade700),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _loadInitial,
                child: const Text('Попробовать снова'),
              ),
            ],
          ),
        ),
      );
    }

    if (_deck.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Котики закончились'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadInitial,
              child: const Text('Загрузить ещё'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Text(
            'Kototinder',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.deepOrange,
                  fontFamily: 'Nunito',
                ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: AppinioSwiper(
              key: ValueKey(_deck.first.id),
              controller: _swiperController,
              cardCount: _deck.length,
              onSwipeEnd: (previousIndex, targetIndex, activity) async {
                await _onSwipeEnd(
                  context,
                  previousIndex,
                  targetIndex,
                  activity,
                );
              },
              onEnd: _onEnd,
              swipeOptions: const SwipeOptions.only(
                left: true,
                right: true,
              ),
              backgroundCardScale: 0.92,
              backgroundCardCount: _deck.length > 1 ? 2 : 1,
              allowUnSwipe: false,
              cardBuilder: (context, index) {
                final cat = _deck[index];
                final breed = cat.breed;

                return GestureDetector(
                  onTap: () {
                    if (breed == null) return;

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailsScreen(
                          breed: breed,
                          imageUrl: cat.url,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CachedNetworkImage(
                            imageUrl: cat.url,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: Colors.grey[300],
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: Colors.grey[200],
                              child: const Icon(
                                Icons.broken_image,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 40, 16, 16),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [
                                    Colors.black.withValues(alpha: 0.8),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    breed?.name ?? 'Милый котик',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (breed != null)
                                    Text(
                                      breed.origin,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 14,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (_isLoadingMore)
          const SizedBox(
            height: 18,
            width: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildActionButton(
              icon: Icons.close,
              color: Colors.red,
              onPressed: _onDislikeButton,
            ),
            const SizedBox(width: 32),
            _buildActionButton(
              icon: Icons.favorite,
              color: Colors.green,
              onPressed: _onLikeButton,
            ),
          ],
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.2),
            blurRadius: 10,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: color),
        iconSize: 32,
        padding: const EdgeInsets.all(16),
      ),
    );
  }
}