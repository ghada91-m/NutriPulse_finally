import '../../../core/services/api_service.dart';
import '../../../core/services/api_endpoints.dart';
import '../models/home_data_model.dart';
import '../models/ingredient_model.dart';

/// Handles all remote data operations for the Home feature.
class HomeService {
  HomeService._();

  static final HomeService instance = HomeService._();

  final _api = ApiService();

  /// Fetches today's meals and activity data from the backend.
  Future<HomeData> fetchHomeData() async {
    final response = await _api.dio.get(ApiEndpoints.meals);
    return HomeData.fromJson(response.data as Map<String, dynamic>);
  }

  /// Persists hydration, steps, and sleep values for today's daily log.
  Future<void> updateActivity({
    required int waterCups,
    required int steps,
    required double sleepHours,
  }) async {
    await _api.dio.put(ApiEndpoints.dailyLog, data: {
      'waterCups': waterCups,
      'steps': steps,
      'sleepHours': sleepHours,
    });
  }

  /// Returns the full ingredient catalogue from the backend.
  Future<List<Ingredient>> fetchIngredients() async {
    final response = await _api.dio.get(ApiEndpoints.ingredients);
    return (response.data as List)
        .map((e) => Ingredient.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Returns ingredients whose name contains [q] (server-side filter).
  Future<List<Ingredient>> searchIngredients(String q) async {
    final response = await _api.dio.get(
      ApiEndpoints.ingredients,
      queryParameters: {'q': q},
    );
    return (response.data as List)
        .map((e) => Ingredient.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Logs a new meal with the given name and ingredient list.
  Future<void> addMeal({
    required String name,
    required List<Map<String, dynamic>> ingredients,
  }) async {
    await _api.dio.post(ApiEndpoints.meals, data: {
      'name': name,
      'ingredients': ingredients,
    });
  }

  /// Fetches a single meal's full details (including ingredients) by ID.
  Future<Map<String, dynamic>> fetchMealById(int id) async {
    final response = await _api.dio.get(ApiEndpoints.mealById(id));
    return response.data as Map<String, dynamic>;
  }

  /// Replaces a meal's name and ingredient list.
  Future<void> updateMeal(
    int id, {
    required String name,
    required List<Map<String, dynamic>> ingredients,
  }) async {
    await _api.dio.put(ApiEndpoints.mealById(id), data: {
      'name': name,
      'ingredients': ingredients,
    });
  }

  /// Permanently deletes a meal by ID.
  Future<void> deleteMeal(int id) async {
    await _api.dio.delete(ApiEndpoints.mealById(id));
  }

  /// Looks up a single ingredient by barcode.
  Future<Ingredient> fetchIngredientByBarcode(String barcode) async {
    final response = await _api.dio.get(ApiEndpoints.ingredientByBarcode(barcode));
    return Ingredient.fromJson(response.data as Map<String, dynamic>);
  }
}
