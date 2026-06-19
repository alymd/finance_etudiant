
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/models.dart';
import '../utils/constants.dart';

class ApiService {
  static String? _token;

  static void setToken(String token) => _token = token;
  static void clearToken() => _token = null;

  static Map<String, String> get _headers => {
        'Content-Type': 'application/json; charset=UTF-8',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  static Future<Map<String, dynamic>> register({
    required String nom,
    required String email,
    required String motDePasse,
  }) async {
    final response = await http.post(
      Uri.parse('$kBaseUrl/auth/register'),
      headers: _headers,
      body: jsonEncode({
        'nom': nom,
        'email': email,
        'motDePasse': motDePasse,
      }),
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> verifyOtp({
    required String email,
    required String otp,
  }) async {
    final response = await http.post(
      Uri.parse('$kBaseUrl/auth/verify-otp'),
      headers: _headers,
      body: jsonEncode({
        'email': email,
        'otp': otp,
      }),
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> resendOtp({
    required String email,
  }) async {
    final response = await http.post(
      Uri.parse('$kBaseUrl/auth/resend-otp'),
      headers: _headers,
      body: jsonEncode({
        'email': email,
      }),
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String motDePasse,
  }) async {
    final response = await http.post(
      Uri.parse('$kBaseUrl/auth/login'),
      headers: _headers,
      body: jsonEncode({
        'email': email,
        'motDePasse': motDePasse,
      }),
    );
    return _handleResponse(response);
  }

  static Future<Dashboard> getDashboard() async {
    final response = await http.get(
      Uri.parse('$kBaseUrl/dashboard'),
      headers: _headers,
    );
    final data = _handleResponse(response);
    return Dashboard.fromJson(data);
  }

  static Future<List<Transaction>> getRevenus() async {
    final response = await http.get(
      Uri.parse('$kBaseUrl/revenus'),
      headers: _headers,
    );
    final List data = _handleResponse(response);
    return data.map((e) => Transaction.fromJson(e)).toList();
  }

  static Future<Transaction> addRevenu(Transaction transaction) async {
    final response = await http.post(
      Uri.parse('$kBaseUrl/revenus'),
      headers: _headers,
      body: jsonEncode(transaction.toJson()),
    );
    return Transaction.fromJson(_handleResponse(response));
  }

  static Future<Transaction> updateRevenu(Transaction transaction) async {
    final response = await http.put(
      Uri.parse('$kBaseUrl/revenus/${transaction.id}'),
      headers: _headers,
      body: jsonEncode(transaction.toJson()),
    );
    return Transaction.fromJson(_handleResponse(response));
  }

  static Future<void> deleteRevenu(int id) async {
    final response = await http.delete(
      Uri.parse('$kBaseUrl/revenus/$id'),
      headers: _headers,
    );
    _handleResponse(response);
  }

  // ──────────────────────────────────────────────────────────
  // DÉPENSES
  // ──────────────────────────────────────────────────────────

  static Future<List<Transaction>> getDepenses() async {
    final response = await http.get(
      Uri.parse('$kBaseUrl/depenses'),
      headers: _headers,
    );
    final List data = _handleResponse(response);
    return data.map((e) => Transaction.fromJson(e)).toList();
  }

  static Future<Transaction> addDepense(Transaction transaction) async {
    final response = await http.post(
      Uri.parse('$kBaseUrl/depenses'),
      headers: _headers,
      body: jsonEncode(transaction.toJson()),
    );
    return Transaction.fromJson(_handleResponse(response));
  }

  static Future<Transaction> updateDepense(Transaction transaction) async {
    final response = await http.put(
      Uri.parse('$kBaseUrl/depenses/${transaction.id}'),
      headers: _headers,
      body: jsonEncode(transaction.toJson()),
    );
    return Transaction.fromJson(_handleResponse(response));
  }

  static Future<void> deleteDepense(int id) async {
    final response = await http.delete(
      Uri.parse('$kBaseUrl/depenses/$id'),
      headers: _headers,
    );
    _handleResponse(response);
  }

  // ──────────────────────────────────────────────────────────
  // BUDGET
  // ──────────────────────────────────────────────────────────

  static Future<Budget?> getBudget() async {
    final response = await http.get(
      Uri.parse('$kBaseUrl/budget'),
      headers: _headers,
    );
    final data = _handleResponse(response);
    if (data == null || data['montant'] == null) return null;
    return Budget.fromJson(data);
  }

  static Future<Budget> saveBudget(Budget budget) async {
    final response = await http.post(
      Uri.parse('$kBaseUrl/budget'),
      headers: _headers,
      body: jsonEncode(budget.toJson()),
    );
    return Budget.fromJson(_handleResponse(response));
  }

  // ──────────────────────────────────────────────────────────
  // GESTION DES RÉPONSES HTTP
  // ──────────────────────────────────────────────────────────
  static dynamic _handleResponse(http.Response response) {
    final body = utf8.decode(response.bodyBytes);
    final decoded = jsonDecode(body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    } else {
      final message = decoded['message'] ?? 'Erreur serveur (${response.statusCode})';
      throw ApiException(message, response.statusCode);
    }
  }
}

/// Exception personnalisée pour les erreurs API
class ApiException implements Exception {
  final String message;
  final int statusCode;
  ApiException(this.message, this.statusCode);

  @override
  String toString() => message;
}