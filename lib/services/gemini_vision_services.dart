import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiVisionServices {
  final String _apiKey = dotenv.env['GEMINI_API_KEY'] ?? "";
  late GenerativeModel _model;

  String? sonTespitEdilenNesne;

  GeminiVisionServices() {
    _model = GenerativeModel(
      model: 'gemini-2.5-flash-lite',
      apiKey: _apiKey,
    );
  }

  Future<Uint8List> _gorselSikistir(XFile image) async {
    final bytes = await image.readAsBytes();
    return await FlutterImageCompress.compressWithList(
      bytes,
      minWidth: 480,
      minHeight: 480,
      quality: 40,
    );
  }

  // Yürüyüş modu - engel tespiti
  Future<String> engelTespiti(XFile image) async {
    try {
      final compressed = await _gorselSikistir(image);

      final response = await _model.generateContent([
        Content.multi([
          DataPart('image/jpeg', compressed),
          TextPart(
            "Görüntüdeki fiziksel engelleri ve etraftaki önemli nesneleri tespit et. "
            "Konum: sağda, solda, ortada, yakında, uzakta. "
            "Engel örnekleri: sandalye, masa, direk, çukur, taş, basamak, araç, insan, kapı, kablo, islak zemin. "
            "Önemli nesne örnekleri: masadaki eşyalar, tezgahtaki nesneler, yere düşmüş objeler. "
            "Önce engelleri söyle, sonra dikkat çekici nesneleri ekle. "
            "Format: maksimum 3 madde, her biri 4-5 kelime. "
            "Örnek: 'Sağda sandalye var. Masada bardak ve telefon var.' "
            "Hiçbir engel veya nesne yoksa sadece 'Temiz' de.",
          ),
        ])
      ]);

      return response.text?.trim() ?? "Anlaşılamadı";
    } catch (e) {
      debugPrint("Engel tespiti hatası: $e");
      return "Hata: $e";
    }
  }

  // Nesne kayıt modu - elde ne var
  Future<String> nesneTespiti(XFile image) async {
    try {
      final compressed = await _gorselSikistir(image);

      final response = await _model.generateContent([
        Content.multi([
          DataPart('image/jpeg', compressed),
          TextPart(
            "Kullanıcının avucunda veya elinde tutulan nesneyi tespit et. "
            "Sadece elde tutulan nesneye odaklan, arka planı yoksay. "
            "Nesneyi tek kelimeyle söyle. Örnek: 'Anahtar', 'Cüzdan', 'Gözlük'. "
            "Elde nesne yoksa sadece 'Yok' de.",
          ),
        ])
      ]);

      final result = response.text?.trim() ?? "Anlaşılamadı";

      if (result != "Yok" && result != "Anlaşılamadı") {
        sonTespitEdilenNesne = result;
        debugPrint("Hafızada: $sonTespitEdilenNesne");
      }

      return result;
    } catch (e) {
      debugPrint("Nesne tespiti hatası: $e");
      return "Hata: $e";
    }
  }
}