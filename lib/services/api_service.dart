import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/api_keys.dart';

class ApiService {
  static const String baseUrl =
      'http://localhost:5000'; // Updated to match backend structure
  String? _token;

  void setToken(String token) {
    _token = token;
  }

  Map<String, String> get _headers {
    final headers = {'Content-Type': 'application/json'};

    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }

    return headers;
  }

  // Auth endpoints
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/login'),
        headers: _headers,
        body: jsonEncode({'email': email, 'password': password}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'access_token': data['access_token'],
          'user': data['user'],
        };
      } else {
        return {'success': false, 'error': data['error'] ?? 'Login failed'};
      }
    } catch (e) {
      // Debug print removed
      return {'success': false, 'error': 'Network error'};
    }
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/register'),
        headers: _headers,
        body: jsonEncode(userData),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return {
          'success': true,
          'access_token': data['access_token'],
          'user': data['user'],
        };
      } else {
        return {
          'success': false,
          'error': data['error'] ?? 'Registration failed',
        };
      }
    } catch (e) {
      // Debug print removed
      return {'success': false, 'error': 'Network error'};
    }
  }

  Future<Map<String, dynamic>> updateProfile(
    Map<String, dynamic> profileData,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/auth/profile'),
        headers: _headers,
        body: jsonEncode(profileData),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'user': data['user']};
      } else {
        return {'success': false, 'error': data['error'] ?? 'Update failed'};
      }
    } catch (e) {
      // Debug print removed
      return {'success': false, 'error': 'Network error'};
    }
  }

  // Dashboard endpoints
  Future<Map<String, dynamic>> getDashboardOverview() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/dashboard/data'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        return {'success': true, ...jsonDecode(response.body)};
      } else {
        return {'success': false, 'error': 'Failed to fetch dashboard data'};
      }
    } catch (e) {
      // Debug print removed
      return {'success': false, 'error': 'Network error'};
    }
  }

  Future<Map<String, dynamic>> getDashboardData() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/dashboard/data'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      } else {
        return {'success': false, 'error': 'Failed to fetch dashboard data'};
      }
    } catch (e) {
      // Debug print removed
      return {'success': false, 'error': 'Network error'};
    }
  }

  // Transaction endpoints
  Future<Map<String, dynamic>> addTransaction(
    Map<String, dynamic> transactionData,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/transaction/add'),
        headers: _headers,
        body: jsonEncode(transactionData),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return {'success': true, 'transaction': data['transaction']};
      } else {
        return {
          'success': false,
          'error': data['error'] ?? 'Failed to add transaction',
        };
      }
    } catch (e) {
      // Debug print removed
      return {'success': false, 'error': 'Network error'};
    }
  }

  Future<Map<String, dynamic>> getTransactions({
    int page = 1,
    int perPage = 20,
    String? category,
    String? type,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'per_page': perPage.toString(),
      };

      if (category != null) queryParams['category'] = category;
      if (type != null) queryParams['type'] = type;
      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;

      final uri = Uri.parse(
        '$baseUrl/api/transaction/list',
      ).replace(queryParameters: queryParams);
      final response = await http.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      } else {
        return {'success': false, 'error': 'Failed to fetch transactions'};
      }
    } catch (e) {
      // Debug print removed
      return {'success': false, 'error': 'Network error'};
    }
  }

  // Additional transaction methods
  Future<Map<String, dynamic>> updateTransaction(
    int transactionId,
    Map<String, dynamic> transactionData,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/api/transaction/$transactionId'),
        headers: _headers,
        body: jsonEncode(transactionData),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'transaction': data['transaction']};
      } else {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'error': data['error'] ?? 'Failed to update transaction',
        };
      }
    } catch (e) {
      // Debug print removed
      return {'success': false, 'error': 'Network error'};
    }
  }

  Future<Map<String, dynamic>> deleteTransaction(int transactionId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/api/transaction/$transactionId'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Transaction deleted successfully'};
      } else {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'error': data['error'] ?? 'Failed to delete transaction',
        };
      }
    } catch (e) {
      // Debug print removed
      return {'success': false, 'error': 'Network error'};
    }
  }

  Future<Map<String, dynamic>> getTransactionCategories() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/transaction/categories'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      } else {
        return {'success': false, 'error': 'Failed to fetch categories'};
      }
    } catch (e) {
      // Debug print removed
      return {'success': false, 'error': 'Network error'};
    }
  }

  Future<Map<String, dynamic>> getTransactionAnalytics() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/transaction/analytics'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      } else {
        return {'success': false, 'error': 'Failed to fetch analytics'};
      }
    } catch (e) {
      // Debug print removed
      return {'success': false, 'error': 'Network error'};
    }
  }

  // Investment endpoints
  Future<Map<String, dynamic>> calculateSIP(
    Map<String, dynamic> sipData,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/investment/sip'),
        headers: _headers,
        body: jsonEncode(sipData),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      } else {
        return {'success': false, 'error': 'Failed to calculate SIP'};
      }
    } catch (e) {
      // Debug print removed
      return {'success': false, 'error': 'Network error'};
    }
  }

  // Additional investment methods
  Future<Map<String, dynamic>> calculateFIRE(
    Map<String, dynamic> fireData,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/investment/fire-calculator'),
        headers: _headers,
        body: jsonEncode(fireData),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      } else {
        return {'success': false, 'error': 'Failed to calculate FIRE'};
      }
    } catch (e) {
      // Debug print removed
      return {'success': false, 'error': 'Network error'};
    }
  }

  Future<Map<String, dynamic>> calculateEMI(
    Map<String, dynamic> emiData,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/investment/emi'),
        headers: _headers,
        body: jsonEncode(emiData),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      } else {
        return {'success': false, 'error': 'Failed to calculate EMI'};
      }
    } catch (e) {
      // Debug print removed
      return {'success': false, 'error': 'Network error'};
    }
  }

  Future<Map<String, dynamic>> calculateGoal(
    Map<String, dynamic> goalData,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/investment/goal'),
        headers: _headers,
        body: jsonEncode(goalData),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      } else {
        return {'success': false, 'error': 'Failed to calculate goal'};
      }
    } catch (e) {
      // Debug print removed
      return {'success': false, 'error': 'Network error'};
    }
  }

  Future<Map<String, dynamic>> calculateLumpsum(
    Map<String, dynamic> lumpsumData,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/investment/lumpsum'),
        headers: _headers,
        body: jsonEncode(lumpsumData),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      } else {
        return {'success': false, 'error': 'Failed to calculate lumpsum'};
      }
    } catch (e) {
      // Debug print removed
      return {'success': false, 'error': 'Network error'};
    }
  }

  Future<Map<String, dynamic>> getWealthProjection({
    required int currentAge,
    required int retirementAge,
    required double currentSavings,
    required double monthlySavings,
    double annualIncomeGrowth = 8,
    double expectedReturn = 12,
    double monthlyExpensesAtRetirement = 50000,
    double postRetirementReturn = 8,
    int lifeExpectancy = 80,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/investment/wealth-projection'),
        headers: _headers,
        body: jsonEncode({
          'current_age': currentAge,
          'retirement_age': retirementAge,
          'current_savings': currentSavings,
          'monthly_savings': monthlySavings,
          'annual_income_growth': annualIncomeGrowth,
          'expected_return': expectedReturn,
          'monthly_expenses_at_retirement': monthlyExpensesAtRetirement,
          'post_retirement_return': postRetirementReturn,
          'life_expectancy': lifeExpectancy,
        }),
      );

      if (response.statusCode == 200) {
        return {'success': true, ...jsonDecode(response.body)};
      } else {
        return {'success': false, 'error': 'Failed to get wealth projection'};
      }
    } catch (e) {
      // Debug print removed
      return {'success': false, 'error': 'Network error'};
    }
  }

  Future<Map<String, dynamic>> getMarketTimingAnalysis({
    required double investmentAmount,
    required int investmentHorizon,
    String riskTolerance = 'moderate',
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/investment/market-timing'),
        headers: _headers,
        body: jsonEncode({
          'investment_amount': investmentAmount,
          'investment_horizon': investmentHorizon,
          'risk_tolerance': riskTolerance,
        }),
      );

      if (response.statusCode == 200) {
        return {'success': true, ...jsonDecode(response.body)};
      } else {
        return {
          'success': false,
          'error': 'Failed to get market timing analysis',
        };
      }
    } catch (e) {
      // Debug print removed
      return {'success': false, 'error': 'Network error'};
    }
  }

  // Profile endpoints
  Future<Map<String, dynamic>> getGoals() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/profile/goals'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      } else {
        return {'success': false, 'error': 'Failed to fetch goals'};
      }
    } catch (e) {
      // Debug print removed
      return {'success': false, 'error': 'Network error'};
    }
  }

  Future<Map<String, dynamic>> createGoal(Map<String, dynamic> goalData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/profile/goals'),
        headers: _headers,
        body: jsonEncode(goalData),
      );

      if (response.statusCode == 201) {
        return {'success': true, 'data': jsonDecode(response.body)};
      } else {
        return {'success': false, 'error': 'Failed to create goal'};
      }
    } catch (e) {
      // Debug print removed
      return {'success': false, 'error': 'Network error'};
    }
  }

  Future<Map<String, dynamic>> updateGoal(
    int goalId,
    Map<String, dynamic> goalData,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/api/profile/goals/$goalId'),
        headers: _headers,
        body: jsonEncode(goalData),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      } else {
        return {'success': false, 'error': 'Failed to update goal'};
      }
    } catch (e) {
      // Debug print removed
      return {'success': false, 'error': 'Network error'};
    }
  }

  Future<Map<String, dynamic>> deleteGoal(int goalId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/api/profile/goals/$goalId'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Goal deleted successfully'};
      } else {
        return {'success': false, 'error': 'Failed to delete goal'};
      }
    } catch (e) {
      // Debug print removed
      return {'success': false, 'error': 'Network error'};
    }
  }

  Future<Map<String, dynamic>> getProfileInfo() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/profile/info'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      } else {
        return {'success': false, 'error': 'Failed to fetch profile info'};
      }
    } catch (e) {
      // Debug print removed
      return {'success': false, 'error': 'Network error'};
    }
  }

  Future<Map<String, dynamic>> updateProfileInfo(
    Map<String, dynamic> profileData,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/api/profile/info'),
        headers: _headers,
        body: jsonEncode(profileData),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      } else {
        return {'success': false, 'error': 'Failed to update profile'};
      }
    } catch (e) {
      // Debug print removed
      return {'success': false, 'error': 'Network error'};
    }
  }

  Future<Map<String, dynamic>> exportUserData() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/profile/export'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      } else {
        return {'success': false, 'error': 'Failed to export data'};
      }
    } catch (e) {
      // Debug print removed
      return {'success': false, 'error': 'Network error'};
    }
  }

  // Additional chatbot endpoints
  Future<Map<String, dynamic>> getChatHistory({
    int page = 1,
    int perPage = 10,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/api/chatbot/history').replace(
        queryParameters: {
          'page': page.toString(),
          'per_page': perPage.toString(),
        },
      );
      final response = await http.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      } else {
        return {'success': false, 'error': 'Failed to fetch chat history'};
      }
    } catch (e) {
      // Debug print removed
      return {'success': false, 'error': 'Network error'};
    }
  }

  Future<Map<String, dynamic>> getChatSuggestions() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/chatbot/suggestions'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      } else {
        return {'success': false, 'error': 'Failed to fetch suggestions'};
      }
    } catch (e) {
      // Debug print removed
      return {'success': false, 'error': 'Network error'};
    }
  }

  // Chatbot endpoints
  Future<Map<String, dynamic>> sendChatQuery(
    String query, {
    String? queryType,
  }) async {
    // This function is now a proxy to the Gemini API call
    return getChatbotResponse(query, []);
  }

  // Chatbot endpoint
  Future<Map<String, dynamic>> getChatbotResponse(
    String message,
    List<Map<String, dynamic>> history,
  ) async {
    try {
      final geminiHeaders = {'Content-Type': 'application/json'};

      final response = await http.post(
        Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=${ApiKeys.geminiApiKey}',
        ),
        headers: geminiHeaders,
        body: jsonEncode({
          'contents': [
            ...history.map(
              (h) => {
                'role': h['role'] == 'user' ? 'user' : 'model',
                'parts': [
                  {'text': h['text']},
                ],
              },
            ),
            {
              'role': 'user',
              'parts': [
                {'text': message},
              ],
            },
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['candidates'][0]['content']['parts'][0]['text'];
        return {'success': true, 'response': content};
      } else {
        print('Gemini API Error: ${response.statusCode} - ${response.body}');
        final error = jsonDecode(response.body)['error'];
        return {
          'success': false,
          'error': error['message'] ?? 'Error generating response',
        };
      }
    } catch (e) {
      print('Exception in getChatbotResponse: $e');
      return {'success': false, 'error': 'Network error: $e'};
    }
  }
}
