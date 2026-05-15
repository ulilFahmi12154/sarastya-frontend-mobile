class ApiConstants {
  const ApiConstants._();

  static const String baseUrl =
      'https://sarastya-backend-production.up.railway.app';

  static const String register = '/api/auth/register';
  static const String login = '/api/auth/login';

  static const String projects = '/api/projects';
  static String projectById(String id) => '$projects/$id';

  static const String tasks = '/api/tasks';
  static String taskById(String id) => '$tasks/$id';
}
