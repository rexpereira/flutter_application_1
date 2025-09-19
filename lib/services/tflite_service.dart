import 'package:camera/camera.dart';
import 'dart:async';
import 'dart:math';

class TFLiteService {
  final List<String> labels = ['B550M', 'OutroModelo'];
  Random random = Random();

  TFLiteService();

  /// Mock de inferência em tempo real
  Future<String> runModelMock(CameraImage image) async {
    await Future.delayed(
        const Duration(milliseconds: 500)); // simula tempo de inferência

    // Simula 80% de chance de detectar B550M e 20% OutroModelo
    return random.nextInt(100) < 80 ? 'B550M' : 'OutroModelo';
  }

  void close() {
    // não precisa fechar nada no mock
  }
}
