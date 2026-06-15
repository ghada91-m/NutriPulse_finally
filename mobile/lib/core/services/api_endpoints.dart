class ApiEndpoints {
  // Authentication
  static const String register = '/api/Authentication/register';

  static const String login = '/api/Authentication/login';

  static const String forgotPassword = '/api/Authentication/forgot-password';

  static const String resetPassword = '/api/Authentication/reset-password';

  // Profile
  static const String profile = '/api/Profile';

  // Daily Log
  static const String dailyLog = '/api/DailyLog';

  // Meals
  static const String meals = '/api/Meals';
  static String mealById(int id) => '/api/Meals/$id';

  // Ingredients
  static const String ingredients = '/api/ingredients';
  static String ingredientByBarcode(String barcode) =>
      '/api/ingredients/barcode/${Uri.encodeComponent(barcode)}';

  // Reminders
  static const String reminders = '/api/Reminders';
  static String reminderById(int id) => '/api/Reminders/$id';
  static String reminderToggle(int id) => '/api/Reminders/$id/toggle';

  // Dietary Plans
  static const String myPlan = '/api/dietaryplans/my-plan';
  static const String dietaryPlans = '/api/dietaryplans';
  static String dietaryPlanById(int id) => '/api/dietaryplans/$id';
  static String selectPlan(int id) => '/api/dietaryplans/$id/select';

  // Chat
  static const String chatMessages = '/api/chat/messages';

  // Progress
  static const String progressSummary     = '/api/progress/summary';
  static const String progressHealthStatus = '/api/progress/health-status';
  static const String progressGoal         = '/api/progress/goal-progress';
  static const String progressWeekly      = '/api/progress/weekly-summary';
  static const String progressAiCoach     = '/api/progress/ai-coach';
  static String progressNutrition(int days) => '/api/progress/nutrition?days=$days';
  static String progressHydration(int days) => '/api/progress/hydration?days=$days';
  static String progressActivity(int days)  => '/api/progress/activity?days=$days';
  static String progressSleep(int days)     => '/api/progress/sleep?days=$days';
}
