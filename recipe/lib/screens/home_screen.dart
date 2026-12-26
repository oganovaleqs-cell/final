import 'package:flutter/material.dart';
import '../repositories/recipe_repository.dart';
import '../models/recipe.dart';
import '../widgets/recipe_card.dart';
import 'recipe_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final RecipesRepository _repository = RecipesRepository();
  final ScrollController _scrollController = ScrollController();

  final List<Recipe> _recipes = [];
  bool _isLoading = false;
  bool _hasMore = true;
  String? _errorMessage;

  static const int _limit = 10;
  int _skip = 0;

  String? _sortBy;
  String? _order;

  @override
  void initState() {
    super.initState();
    _loadMoreRecipes();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreRecipes();
    }
  }

  Future<void> _loadMoreRecipes({bool refresh = false}) async {
    if (_isLoading) return;
    if (!refresh && !_hasMore) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      if (refresh) {
        _recipes.clear();
        _skip = 0;
        _hasMore = true;
      }
    });

    try {
      final result = await _repository.fetchRecipes(
        limit: _limit,
        skip: _skip,
        sortBy: _sortBy,
        order: _order,
      );

      if (!mounted) return;

      setState(() {
        _recipes.addAll(result.recipes);
        _skip += result.recipes.length;
        _hasMore = _recipes.length < result.total && result.recipes.isNotEmpty;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  void _onSortSelected(String value) {
    String? newSortBy;
    String? newOrder;

    if (value == 'rating') {
      newSortBy = 'rating';
      newOrder = 'desc';
    } else if (value == 'time') {
      newSortBy = 'cookTimeMinutes';
      newOrder = 'asc';
    } else if (value == 'name') {
      newSortBy = 'name';
      newOrder = 'asc';
    }

    if (_sortBy == newSortBy && _order == newOrder) return;

    setState(() {
      _sortBy = newSortBy;
      _order = newOrder;
    });

    _loadMoreRecipes(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Բաղադրատոմսեր'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            onSelected: _onSortSelected,
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'rating',
                child: Row(
                  children: [
                    Icon(
                      Icons.star,
                      size: 20,
                      color: _sortBy == 'rating' ? Colors.orange : null,
                    ),
                    const SizedBox(width: 8),
                    const Text('Ըստ գնահատականի'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'time',
                child: Row(
                  children: [
                    Icon(
                      Icons.timer,
                      size: 20,
                      color: _sortBy == 'cookTimeMinutes' ? Colors.orange : null,
                    ),
                    const SizedBox(width: 8),
                    const Text('Ըստ ժամանակի'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'name',
                child: Row(
                  children: [
                    Icon(
                      Icons.sort_by_alpha,
                      size: 20,
                      color: _sortBy == 'name' ? Colors.orange : null,
                    ),
                    const SizedBox(width: 8),
                    const Text('Ըստ անվան'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_recipes.isEmpty && _isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_recipes.isEmpty && _errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_errorMessage!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => _loadMoreRecipes(refresh: true),
              child: const Text('Կրկին փորձել'),
            ),
          ],
        ),
      );
    }

    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(12),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.75,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final recipe = _recipes[index];
                return RecipeCard(
                  recipe: recipe,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => RecipeDetailsScreen(recipe: recipe),
                      ),
                    );
                  },
                );
              },
              childCount: _recipes.length,
            ),
          ),
        ),
        if (_isLoading)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(strokeWidth: 3),
                ),
              ),
            ),
          ),
        if (!_hasMore && _recipes.isNotEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'Բոլոր բաղադրատոմսերը բեռնված են',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ),
          ),
      ],
    );
  }
}