import 'package:flutter/material.dart';
import 'package:verya_ai/widgets/camera_screen.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // MaterialApp'i buradan kaldırdık (main.dart içinde olmalı), direkt Scaffold ile başlıyoruz.
    return Scaffold(
      backgroundColor: const Color(0xFFF4F3EF), // Parlama yapmayan mat kemik rengi
      appBar: AppBar(
        backgroundColor: const Color(0xFFEFEBE4), // Hafif koyu mat gri-krem
        elevation: 0,
        title: const Text(
          'VeryAI',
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
            // Üst Karşılama Metni
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40.0),
              child: Text(
                'VeryAI Asistanına Hoş Geldiniz',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF263238), // Koyu antrasit
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            // 1. Geliştirilmiş ve Estetik "Göz" Butonu
            Expanded(
              flex: 4,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const CameraScreen()),
                      );
                    },
                    borderRadius: BorderRadius.circular(100),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 220, // Isıtılmış ve yeterince büyük bir çap
                      height: 220,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFEBE4), // Mat gri-krem buton gövdesi
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFE65100), // Koyu turuncu yüksek kontrastlı çerçeve
                          width: 4,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 20,
                            spreadRadius: 2,
                          )
                        ],
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Gözü andıran modern Vision ikonu
                          Icon(
                            Icons.remove_red_eye_rounded, // Gözü temsil eden ikon
                            size: 90,
                            color: Color(0xFFE65100), // Tok koyu turuncu
                          ),
                          SizedBox(height: 12),
                          // Komut Yazısı
                          Text(
                            'ASİSTANI BAŞLAT',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF263238), // Koyu antrasit
                              fontSize: 18,
                              
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            
            // 2. Alt Kısımda Kullanıcıya Rehberlik Eden Ekstra Metin (Erişilebilirlik)
            const Expanded(
              flex: 1,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.0),
                child: Center(
                  child: Text(
                    'Kamerayı açmak için ekranın ortasındaki turuncu daireye dokunun.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF263238),
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      height: 1.4,
                    ),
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