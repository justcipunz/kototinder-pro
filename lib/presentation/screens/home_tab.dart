import 'package:appinio_swiper/appinio_swiper.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/cat.dart';
import '../../utils/error_handler.dart';
import '../cubits/cats_cubit.dart';
import '../cubits/cats_state.dart';
import 'details_screen.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final AppinioSwiperController _swiperController = AppinioSwiperController();

  void _maybeLoadMore(CatsCubit cubit) {
    if (cubit.state.cats.length <= 2) {
      cubit.loadMoreCats();
    }
  }

  Future<void> _handleLike(CatsCubit cubit, Cat cat) async {
    await cubit.addToFavorites(cat);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Котик добавлен в избранное!'),
        duration: Duration(milliseconds: 500),
      ),
    );
  }

  void _onSwipeEnd(
    BuildContext context,
    int previousIndex,
    int targetIndex,
    SwiperActivity activity,
  ) async {
    final cubit = context.read<CatsCubit>();
    final cat = cubit.getCatAt(previousIndex);

    if (cat == null) return;

    if (activity is Swipe && activity.direction == AxisDirection.right) {
      await _handleLike(cubit, cat);
    }

    cubit.removeCatById(cat.id);
    _maybeLoadMore(cubit);
  }

  void _onLikeButton() {
    _swiperController.swipeRight();
  }

  void _onDislikeButton() {
    _swiperController.swipeLeft();
  }

  void _onEnd() {
    context.read<CatsCubit>().loadMoreCats();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CatsCubit, CatsState>(
      builder: (context, state) {
        if (state.status == CatsStatus.loading ||
            state.status == CatsStatus.initial) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.status == CatsStatus.failure) {
          final errorText = ErrorHandler.getErrorMessage(
            Exception(state.errorMessage ?? 'Неизвестная ошибка'),
          );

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
                    'Произошла ошибка: $errorText',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      context.read<CatsCubit>().loadInitialCats();
                    },
                    child: const Text('Попробовать снова'),
                  ),
                ],
              ),
            ),
          );
        }

        if (state.cats.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Котики закончились'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    context.read<CatsCubit>().loadInitialCats();
                  },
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
                  controller: _swiperController,
                  cardCount: state.cats.length,
                  onSwipeEnd: (previousIndex, targetIndex, activity) {
                    _onSwipeEnd(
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
                  backgroundCardScale: 0.9,
                  cardBuilder: (context, index) {
                    final cat = state.cats[index];

                    return GestureDetector(
                      onTap: () {
                        if (cat.breed != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetailsScreen(
                                breed: cat.breed!,
                                imageUrl: cat.url,
                              ),
                            ),
                          );
                        }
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
                                placeholder: (context, url) => const Center(
                                  child: CircularProgressIndicator(),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        cat.breed?.name ?? 'Милый котик',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      if (cat.breed != null)
                                        Text(
                                          cat.breed!.origin,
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
            const SizedBox(height: 24),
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
      },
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