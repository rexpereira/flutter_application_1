import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  final String baseUrl = 'http://192.168.15.4:8000';

  Future<Map<String, dynamic>> analyzeImage(String imagePath) async {
    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/analyze'));
    request.files.add(await http.MultipartFile.fromPath('file', imagePath));
    var response = await request.send();
    if (response.statusCode == 200) {
      final respStr = await response.stream.bytesToString();
      return jsonDecode(respStr);
    } else {
      throw Exception('Erro ao analisar imagem: Status ${response.statusCode}');
    }
  }
}
