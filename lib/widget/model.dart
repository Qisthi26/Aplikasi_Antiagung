class LoginResponse {
  final bool success;
  final String? token;

  LoginResponse({required this.success, this.token});

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      success: json['success'] ?? false,
      token: json['token'],
    );
  }
}

class User {
  final String token;
  final Map<String, bool> menus;

  User({required this.token, required this.menus});
}
