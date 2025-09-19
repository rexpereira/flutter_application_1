import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AnalysisScreen extends StatefulWidget {
  final String imagePath;

  const AnalysisScreen({super.key, required this.imagePath});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  bool _isLoading = true;
  String _errorMessage = "";
  Map<String, dynamic> _analysisResult = {};

  @override
  void initState() {
    super.initState();
    _analyzeImage();
  }

  Future<void> _analyzeImage() async {
    // Altere o IP para o seu endereço de servidor.
    final url = Uri.parse('http://192.168.15.4:8000/analyze-image/');

    try {
      var request = http.MultipartRequest('POST', url);
      request.files.add(
        await http.MultipartFile.fromPath('file', widget.imagePath),
      );

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(utf8.decode(response.bodyBytes));

        // --- ALTERAÇÃO: Adiciona log para verificar a resposta do servidor ---
        debugPrint('Resposta JSON recebida: $jsonResponse');

        setState(() {
          // Acessa o objeto 'info' do JSON
          _analysisResult = jsonResponse['info'];
          // Verifica se o JSON de análise contém uma chave de erro
          if (_analysisResult.containsKey('error')) {
            _errorMessage = _analysisResult['error'];
          }
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = "Erro na análise. Código: ${response.statusCode}";
          _isLoading = false;
        });
        debugPrint('Erro na análise: ${response.body}');
      }
    } on SocketException {
      setState(() {
        _errorMessage =
            "Erro de conexão. Verifique se o servidor está rodando.";
        _isLoading = false;
      });
      debugPrint('Erro ao analisar a imagem: Connection timed out');
    } catch (e) {
      setState(() {
        _errorMessage = "Erro inesperado: $e";
        _isLoading = false;
      });
      debugPrint('Erro ao analisar a imagem: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Resultado da Análise')),
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (!_isLoading && _errorMessage.isEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(15.0),
                    child: Image.file(
                      File(widget.imagePath),
                      height: 200,
                      fit: BoxFit.cover,
                    ),
                  ),
                const SizedBox(height: 20),
                if (_isLoading)
                  const CircularProgressIndicator()
                else if (_errorMessage.isNotEmpty)
                  Text(
                    _errorMessage,
                    style: const TextStyle(color: Colors.red, fontSize: 18),
                    textAlign: TextAlign.center,
                  )
                else
                  Card(
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15.0),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Placa-Mãe Identificada:",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 10),
                          _buildInfoRow(
                            "Modelo:",
                            _analysisResult['modelo'] ?? "N/A",
                          ),
                          _buildInfoRow(
                            "Marca:",
                            _analysisResult['marca'] ?? "N/A",
                          ),
                          _buildInfoRow(
                            "Detalhes:",
                            _analysisResult['detalhes'] ?? "N/A",
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 16))),
        ],
      ),
    );
  }
}
