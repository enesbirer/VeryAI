import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsServices {
  final FlutterTts _tts = FlutterTts();
  bool _hazir = false;

  TtsServices() {
    initTts(); // İsmini daha standart yaptık
  }

  Future<void> initTts() async {
    try {
      await _tts.setLanguage('tr-TR');
      await _tts.setSpeechRate(0.6); // Görme engelliler için 0.5 biraz yavaş kalabilir, 0.6 idealdir.
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      
      // Motorun hazır olduğunu dinleyen callback'ler (Android/iOS garantisi)
      _tts.setStartHandler(() => debugPrint("TTS Konuşmaya Başladı"));
      _tts.setCompletionHandler(() => debugPrint("TTS Konuşmayı Bitirdi"));
      _tts.setErrorHandler((msg) => debugPrint("TTS Hatası: $msg"));

      _hazir = true;
      debugPrint("TTS Servisi Başarıyla Kuruldu.");
    } catch (e) {
      debugPrint("TTS Başlatma Hatası: $e");
    }
  }

  Future<void> oku(String metin) async {
    if (metin.isEmpty) return;
    
    debugPrint("TTS çağrıldı: $metin");

    // Eğer bir şekilde hazır değilse tekrar kurmayı dene
    if (!_hazir) {
      await initTts();
    }

    try {
      // ÖNCEKİ SESİ KES: Yeni bir engel uyarısı geldiyse eskisini beklemeden anında kesmesi gerekir.
      // Ancak await stop() bazen kilitleyebilir, o yüzden dümdüz stop() çakıyoruz.
      _tts.stop(); 

      // Konuşmayı başlatıyoruz
      final result = await _tts.speak(metin);
      
      debugPrint("==================================================");
      debugPrint("TTS sonuç (1 başarılı): $result");
      debugPrint("==================================================");
    } catch (e) {
      debugPrint("TTS Speak Hatası: $e");
    }
  }

  Future<void> durdur() async {
    await _tts.stop();
  }

  void dispose() {
    _tts.stop();
  }
}