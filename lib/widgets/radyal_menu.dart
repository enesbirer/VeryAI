import 'package:flutter/material.dart';
import 'dart:math';

const List<Map<String, dynamic>> odalar = [
  {'label': 'Mutfak', 'icon': Icons.kitchen, 'angle': -90.0},
  {'label': 'Salon', 'icon': Icons.weekend, 'angle': -30.0},
  {'label': 'Yatak Odası', 'icon': Icons.bed, 'angle': 30.0},
  {'label': 'Banyo', 'icon': Icons.bathtub, 'angle': 90.0},
  {'label': 'Koridor', 'icon': Icons.door_front_door, 'angle': 150.0},
  {'label': 'Diğer', 'icon': Icons.more_horiz, 'angle': -150.0},
];

class RadyalMenu extends StatefulWidget {
  final Widget child;
  final Function(String oda) onOdaSecildi;
  final VoidCallback? onDoubleTap;

  const RadyalMenu({
    super.key,
    required this.child,
    required this.onOdaSecildi,
    this.onDoubleTap,
  });

  @override
  State<RadyalMenu> createState() => _RadyalMenuState();
}

class _RadyalMenuState extends State<RadyalMenu>
    with SingleTickerProviderStateMixin {
  bool _menuAcik = false;
  Offset _baslangic = Offset.zero;
  String? _seciliOda;
  late AnimationController _animController;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _scaleAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.elasticOut,
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _menuAc(Offset konum) {
    setState(() {
      _menuAcik = true;
      _baslangic = konum;
      _seciliOda = null;
    });
    _animController.forward(from: 0);
  }

  void _menuKapat() {
    _animController.reverse().then((_) {
      setState(() => _menuAcik = false);
    });
    if (_seciliOda != null) {
      widget.onOdaSecildi(_seciliOda!);
    }
  }

  void _surukle(Offset konum) {
    if (!_menuAcik) return;

    final dx = konum.dx - _baslangic.dx;
    final dy = konum.dy - _baslangic.dy;
    final mesafe = sqrt(dx * dx + dy * dy);

    if (mesafe < 30) {
      setState(() => _seciliOda = null);
      return;
    }

    final aci = atan2(dy, dx) * (180 / pi);

    String? enYakin;
    double minFark = double.infinity;

    for (final oda in odalar) {
      double fark = (aci - (oda['angle'] as double)).abs();
      if (fark > 180) fark = 360 - fark;
      if (fark < minFark) {
        minFark = fark;
        enYakin = oda['label'] as String;
      }
    }

    if (enYakin != _seciliOda) {
      setState(() => _seciliOda = enYakin);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTap: widget.onDoubleTap,
      onLongPressStart: (d) => _menuAc(d.localPosition),
      onLongPressMoveUpdate: (d) => _surukle(d.localPosition),
      onLongPressEnd: (_) => _menuKapat(),
      child: Stack(
        children: [
          widget.child,
          if (_menuAcik) ...[
            // Karartma Perdesi (Erişilebilirlik için biraz daha koyulaştırıldı)
            Positioned.fill(
              child: Container(color: Colors.black54),
            ),
            
            // Merkez Dokunma Noktası (VeryAI Turuncusu yapıldı)
            Positioned(
              left: _baslangic.dx - 10,
              top: _baslangic.dy - 10,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: Colors.orangeAccent,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.orangeAccent.withOpacity(0.5),
                      blurRadius: 10,
                      spreadRadius: 2,
                    )
                  ],
                ),
              ),
            ),
            
            // Dairesel Oda Kutucukları
            ...odalar.map((oda) {
              final rad = (oda['angle'] as double) * pi / 180;
              const r = 110.0;
              final x = _baslangic.dx + cos(rad) * r;
              final y = _baslangic.dy + sin(rad) * r;
              final secili = _seciliOda == oda['label'];

              return Positioned(
                left: x - 44,
                top: y - 44,
                child: ScaleTransition(
                  scale: _scaleAnim,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      // VeryAI Teması: Seçili oda saf turuncu, diğerleri koyu gri opak panel
                      color: secili
                          ? Colors.orangeAccent
                          : const Color(0xFF1E1E1E).withOpacity(0.9),
                      border: Border.all(
                        color: secili
                            ? Colors.white
                            : const Color(0xFF3A3A3A),
                        width: secili ? 3 : 1.5,
                      ),
                      boxShadow: secili ? [
                        BoxShadow(
                          color: Colors.orangeAccent.withOpacity(0.4),
                          blurRadius: 14,
                          spreadRadius: 2,
                        )
                      ] : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          oda['icon'] as IconData,
                          // Seçili odanın ikonu siyah (turuncu üstünde iyi okunsun diye), diğerleri beyaz
                          color: secili ? Colors.black : Colors.white,
                          size: 28,
                        ),
                        const SizedBox(height: 4),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4.0),
                          child: Text(
                            oda['label'] as String,
                            style: TextStyle(
                              color: secili ? Colors.black : Colors.white70,
                              fontSize: 11,
                              fontWeight: secili ? FontWeight.bold : FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            
            // Alt Kısımdaki Büyük Seçili Oda Etiketi
            if (_seciliOda != null)
              Positioned(
                bottom: 40,
                left: 16,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.orangeAccent,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 8,
                      )
                    ],
                  ),
                  child: Text(
                    _seciliOda!.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 20,
                      
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}