import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/recipe.dart';

class RecipeException implements Exception {
  final String message;

  const RecipeException(this.message);

  @override
  String toString() => message;
}

abstract class RecipeRepository {
  Future<List<Recipe>> getRecipes();
  Future<List<Recipe>> fetchRecipes();
  Future<Recipe> fetchRecipeById(int id);
  Future<List<Recipe>> searchRecipes(String query);
}

class RecipesPageResult {
  final List<Recipe> recipes;
  final int total;

  RecipesPageResult({required this.recipes, required this.total});
}

class RecipesRepository {
  static const String _baseUrl = 'https://dummyjson.com/recipes';

  Future<RecipesPageResult> fetchRecipes({
    int limit = 10,
    int skip = 0,
    String? sortBy,
    String? order,
    String? searchQuery,
  }) async {
    final Map<String, String> queryParams = {
      'limit': limit.toString(),
      'skip': skip.toString(),
    };

    if (sortBy != null && sortBy.isNotEmpty) {
      queryParams['sortBy'] = sortBy;
      queryParams['order'] = order ?? 'asc';
    }

    Uri uri;
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      queryParams['q'] = searchQuery.trim();
      uri = Uri.parse('$_baseUrl/search').replace(queryParameters: queryParams);
    } else {
      uri = Uri.parse(_baseUrl).replace(queryParameters: queryParams);
    }

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final List<dynamic> list = data['recipes'] ?? [];
      final int total = data['total'] ?? 0;
      final recipes = list.map((json) => Recipe.fromJson(json)).toList();
      return RecipesPageResult(recipes: recipes, total: total);
    } else {
      throw Exception('Սերվերի սխալ՝ ${response.statusCode}');
    }
  }
}