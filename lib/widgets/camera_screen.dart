import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:verya_ai/services/asistan_services.dart';
import 'package:verya_ai/services/kayıt_services.dart';
import 'package:verya_ai/services/tts_services.dart';
import 'package:verya_ai/widgets/esya_slot.dart';
import 'package:verya_ai/widgets/radyal_menu.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _cameraController;
  final AsistanServices _asistan = AsistanServices();
  final TtsServices _tts = TtsServices();
  final KayitServices _kayitServices = KayitServices();
  bool _isLoading = false;
  String _lastResult = "";
  String? _bekleyenNesne;
  List<EsyaSlot> _esyalar = [];

  @override
  void initState() {
    super.initState();
    _initCamera();
    _esyalariYukle();
  }

  Future<void> _esyalariYukle() async {
    final kayitlar = await _kayitServices.hepsiniGetir();
    setState(() {
      _esyalar = kayitlar
          .map((k) => EsyaSlot(
                nesne: k['nesne']!,
                oda: k['oda']!,
                icon: EsyaSlotWidget.iconSec(k['nesne']!),
              ))
          .toList();
    });
  }

  Future<void> _initCamera() async {
    final cameras = await availableCameras();
    _cameraController = CameraController(
      cameras[0],
      ResolutionPreset.low,
      enableAudio: false,
    );

    await _cameraController!.initialize();
    setState(() {});

    _asistan.sallamaDinle(
      _cameraController!,
      onSallamaBasladi: () {
        setState(() => _lastResult = "Nesneyi kameraya gösterin...");
        _tts.oku("Nesneyi kameraya gösterin");
      },
      onNesneBulundu: (nesne) {
        setState(() {
          _bekleyenNesne = nesne;
          _lastResult = "'$nesne' tespit edildi. Oda seçmek için basılı tut.";
        });
        _tts.oku("$nesne tespit edildi, kaydetmek için ekrana basılı tut");
        debugPrint("Kaydedilecek nesne: $nesne");
      },
      onLoading: (loading) => setState(() => _isLoading = loading),
    );
  }

  @override
  void dispose() {
    _tts.dispose();
    _asistan.stop();
    _asistan.sallamayiDurdur();
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return const Scaffold(
        backgroundColor: Color(0xFFF4F3EF), // Parlama yapmayan mat kemik rengi
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFE65100)), // Koyu turuncu loader
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F3EF), // Parlamayan Soft Açık Arka Plan
      appBar: AppBar(
        backgroundColor: const Color(0xFFEFEBE4), // Hafif koyu mat gri-krem
        elevation: 0,
        title: const Text(
          "VeryAI",
          style: TextStyle(
            color: Color(0xFF263238), // Yüksek kontrastlı koyu antrasit
            fontSize: 24,
            letterSpacing: 1.2,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 1. Kamera Alanı (Kenar boşlukları 16'dan 6'ya düşürüldü, alan genişletildi)
            Expanded(
              flex: 55, 
              child: Padding(
                padding: const EdgeInsets.only(left: 6,top: 12,right: 6,bottom: 12),// Üst ve yan boşluklar ciddi oranda daraltıldı
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        spreadRadius: 1,
                      )
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: RadyalMenu(
                      onDoubleTap: () {
                        if (_cameraController != null &&
                            _cameraController!.value.isInitialized) {
                          _asistan.manualAnalyze(
                            _cameraController!,
                            onResult: (result) {
                              setState(() => _lastResult = result);
                              if (result != "Temiz") _tts.oku(result);
                            },
                            onLoading: (loading) => setState(() => _isLoading = loading),
                          );
                        }
                      },
                      onOdaSecildi: (oda) {
                        if (_bekleyenNesne != null) {
                          final nesne = _bekleyenNesne!;
                          _kayitServices.kaydet(nesne, oda).then((_) {
                            setState(() {
                              _lastResult = "'$nesne' → $oda kaydedildi ✓";
                              _bekleyenNesne = null;
                            });
                            _tts.oku("$nesne, $oda odasına kaydedildi");
                            _esyalariYukle();
                          });
                        }
                      },
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CameraPreview(_cameraController!),
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: _isLoading ? const Color(0xFFE65100) : Colors.black12,
                                width: 3,
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // 2. Durum / Sonuç Paneli
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFEBE4), // Parlamayan soft panel rengi
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE0DCD5), width: 1),
                ),
                child: _isLoading
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              color: Color(0xFFE65100),
                            ),
                          ),
                          SizedBox(width: 14),
                          Text(
                            "Çevre analiz ediliyor...",
                            style: TextStyle(
                              color: Color(0xFFE65100),
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      )
                    : Text(
                        _lastResult.isEmpty ? "Analiz etmek için ekrana çift dokunun" : _lastResult,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          // Başarılı durumda koyu yeşil, normal durumda koyu antrasit yazarak okumayı kolaylaştırır
                          color: _lastResult.contains('✓') ? const Color(0xFF1B5E20) : const Color(0xFF263238),
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),

            // 3. Eşya Slotları Listesi (Kayıt Barı)
            Expanded(
              flex: 12, 
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFFEFEBE4), // Alt bar rengi de açık konsepte uyarlandı
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: 6.0),
                  child: EsyaSlotWidget(
                    esyalar: _esyalar,
                    onEsyaSecildi: (esya) {
                      setState(() => _lastResult = "${esya.nesne} → ${esya.oda}");
                      _tts.oku("${esya.nesne}, ${esya.oda} odasında");
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}