import 'dart:convert';

class User {
  final int id;
  final String email;
  final String username;
  final String name;
  final int? age;
  final double monthlyIncome;
  final double monthlySavings;
  final double monthlyExpenses;
  final double realEstateValue;
  final List<String> materialAssets;
  final double savingsTargetPercentage;
  final String riskAppetite;
  final bool proMode;
  final String? profilePicture;
  final DateTime createdAt;

  User({
    required this.id,
    required this.email,
    required this.username,
    required this.name,
    this.age,
    required this.monthlyIncome,
    required this.monthlySavings,
    required this.monthlyExpenses,
    required this.realEstateValue,
    required this.materialAssets,
    required this.savingsTargetPercentage,
    required this.riskAppetite,
    required this.proMode,
    this.profilePicture,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      username: json['username'],
      name: json['name'],
      age: json['age'],
      monthlyIncome: (json['monthly_income'] ?? 0.0).toDouble(),
      monthlySavings: (json['monthly_savings'] ?? 0.0).toDouble(),
      monthlyExpenses: (json['monthly_expenses'] ?? 0.0).toDouble(),
      realEstateValue: (json['real_estate_value'] ?? 0.0).toDouble(),
      materialAssets: json['material_assets'] is String
          ? List<String>.from(jsonDecode(json['material_assets'] ?? '[]'))
          : List<String>.from(json['material_assets'] ?? []),
      savingsTargetPercentage: (json['savings_target_percentage'] ?? 20.0)
          .toDouble(),
      riskAppetite: json['risk_appetite'] ?? 'balanced',
      proMode: json['pro_mode'] is int
          ? (json['pro_mode'] ?? 0) == 1
          : (json['pro_mode'] ?? false),
      profilePicture: json['profile_picture'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'username': username,
      'name': name,
      'age': age,
      'monthly_income': monthlyIncome,
      'monthly_savings': monthlySavings,
      'monthly_expenses': monthlyExpenses,
      'real_estate_value': realEstateValue,
      'material_assets': materialAssets,
      'savings_target_percentage': savingsTargetPercentage,
      'risk_appetite': riskAppetite,
      'pro_mode': proMode,
      'profile_picture': profilePicture,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Alias methods for database compatibility
  Map<String, dynamic> toMap() => toJson();

  factory User.fromMap(Map<String, dynamic> map) => User.fromJson(map);

  User copyWith({
    int? id,
    String? email,
    String? username,
    String? name,
    int? age,
    double? monthlyIncome,
    double? monthlySavings,
    double? monthlyExpenses,
    double? realEstateValue,
    List<String>? materialAssets,
    double? savingsTargetPercentage,
    String? riskAppetite,
    bool? proMode,
    String? profilePicture,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      username: username ?? this.username,
      name: name ?? this.name,
      age: age ?? this.age,
      monthlyIncome: monthlyIncome ?? this.monthlyIncome,
      monthlySavings: monthlySavings ?? this.monthlySavings,
      monthlyExpenses: monthlyExpenses ?? this.monthlyExpenses,
      realEstateValue: realEstateValue ?? this.realEstateValue,
      materialAssets: materialAssets ?? this.materialAssets,
      savingsTargetPercentage:
          savingsTargetPercentage ?? this.savingsTargetPercentage,
      riskAppetite: riskAppetite ?? this.riskAppetite,
      proMode: proMode ?? this.proMode,
      profilePicture: profilePicture ?? this.profilePicture,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
