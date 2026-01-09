import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:agilite_app/services/auth_service.dart';

class ApiService {
  final String _baseUrl = "XXXXXXX";
  final AuthService _authService = AuthService();

  Future<Map<String, String>> _getAuthHeaders() async {
    final token = await _authService.getIdToken();
    // Se o token for nulo, a função agora lança um erro em vez de não retornar nada.
    if (token == null) {
      throw Exception('Usuário não autenticado ou token inválido.');
    }
    // Se o token existir, ela retorna os cabeçalhos como prometido.
    return {
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    };
  }

  Future<void> addLavagem(Map<String, dynamic> data) async {
    final headers = await _getAuthHeaders();
    final response = await http.post(
      Uri.parse('$_baseUrl/lavagens'),
      headers: headers,
      body: jsonEncode(data),
    );
    if (response.statusCode != 201) {
      print('Erro da API: ${response.body}');
      throw Exception('Falha ao adicionar lavagem na API.');
    }
  }

  Future<void> addCusto(Map<String, dynamic> data) async {
    final headers = await _getAuthHeaders();
    final response = await http.post(
      Uri.parse('$_baseUrl/custos'), // Aponta para a nova rota /custos
      headers: headers,
      body: jsonEncode(data),
    );
    if (response.statusCode != 201) {
      print('Erro da API: ${response.body}');
      throw Exception('Falha ao adicionar custo na API.');
    }
  }

  // MÉTODO PARA O CHATBOT
  Future<String> askChatbot(String question) async {
    final headers = await _getAuthHeaders();
    final response = await http.post(
      Uri.parse('$_baseUrl/chatbot'),
      headers: headers,
      body: jsonEncode({
        'question': question,
      }), // Envia a pergunta em um corpo JSON
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      return data['response'] ?? "Não recebi uma resposta válida.";
    } else {
      print('Erro da API do Chatbot: ${response.body}');
      throw Exception('Falha ao comunicar com o assistente.');
    }
  }
}
