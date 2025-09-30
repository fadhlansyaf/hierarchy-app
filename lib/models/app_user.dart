class AppUser {
  final int id;
  final String username;
  final String role; // 'admin' or 'user'
  AppUser({required this.id, required this.username, required this.role});
}