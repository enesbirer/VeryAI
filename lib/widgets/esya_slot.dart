import 'package:flutter/material.dart';

class EsyaSlot {
  final String nesne;
  final String oda;
  final IconData icon;

  EsyaSlot({required this.nesne, required this.oda, required this.icon});
}

class EsyaSlotWidget extends StatefulWidget {
  final List<EsyaSlot> esyalar;
  final Function(EsyaSlot esya) onEsyaSecildi;

  static IconData iconSec(String nesne) {
    final n = nesne.toLowerCase();
    if (n.contains('anahtar')) return Icons.key;
    if (n.contains('cüzdan')) return Icons.wallet;
    if (n.contains('gözlük')) return Icons.remove_red_eye;
    if (n.contains('telefon')) return Icons.phone_android;
    if (n.contains('şarj')) return Icons.cable;
    if (n.contains('kemer')) return Icons.radio_button_unchecked;
    if (n.contains('saat')) return Icons.watch;
    return Icons.inventory_2; // varsayılan
  }

  const EsyaSlotWidget({
    super.key,
    required this.esyalar,
    required this.onEsyaSecildi,
  });

  @override
  State<EsyaSlotWidget> createState() => _EsyaSlotWidgetState();
}

class _EsyaSlotWidgetState extends State<EsyaSlotWidget> {
  int? _aktifIndex;

  void _slotKontrolEt(Offset globalPos) {
    if (widget.esyalar.isEmpty) return;

    final RenderBox box = context.findRenderObject() as RenderBox;
    final localPos = box.globalToLocal(globalPos);

    // Tasarımdaki boyutlar
    const double slotGenislik = 70; // Tıklama alanı kolaylaşsın diye biraz büyütüldü
    const double gap = 10;
    const double paddingLeft = 16;

    for (int i = 0; i < widget.esyalar.length; i++) {
      final double baslangic = paddingLeft + i * (slotGenislik + gap);
      final double bitis = baslangic + slotGenislik;

      if (localPos.dx >= baslangic && localPos.dx <= bitis) {
        if (_aktifIndex != i) {
          setState(() => _aktifIndex = i);
          widget.onEsyaSecildi(widget.esyalar[i]);
        }
        return;
      }
    }
  }

  void _temizle() {
    // 1500ms çok uzundu, parmak kalktığı an (veya hemen sonra) görsel geri bildirimi temizlemek daha akıcı hissettirir
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _aktifIndex = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.esyalar.isEmpty) {
      return const Center(
        child: Text(
          "Henüz kaydedilmiş eşya yok",
          style: TextStyle(color: Colors.white60, fontSize: 14),
        ),
      );
    }

    return GestureDetector(
      onHorizontalDragUpdate: (d) => _slotKontrolEt(d.globalPosition),
      onHorizontalDragEnd: (_) => _temizle(),
      onTapDown: (d) => _slotKontrolEt(d.globalPosition),
      onTapUp: (_) => _temizle(),
      child: Container(
        height: 90, // İçeriğin rahat sığması için yükseklik artırıldı
        color: Colors.transparent, // Dokunmatik alanın kaçmaması için görünmez arka plan
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          // Eşya sayısı çok olursa kaydırılabilsin diye SingleChildScrollView mantığına izin verdik,
          // ancak senin özel matematiksel seçiminle çakışmaması için BouncingScrollPhysics çaktık.
          physics: const BouncingScrollPhysics(), 
          itemCount: widget.esyalar.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (context, i) {
            final esya = widget.esyalar[i];
            final aktif = _aktifIndex == i;

            return AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              width: 70, // Görme engelli bireyin dokunmasını kolaylaştırmak için genişlik artırıldı
              decoration: BoxDecoration(
                // VeryAI Teması: Aktifken Neon Turuncu, pasifken koyu gri tonu
                color: aktif
                    ? Colors.orangeAccent.withOpacity(0.2)
                    : const Color(0xFF262626),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: aktif
                      ? Colors.orangeAccent
                      : const Color(0xFF3A3A3A),
                  width: aktif ? 2 : 1,
                ),
                boxShadow: aktif ? [
                  BoxShadow(
                    color: Colors.orangeAccent.withOpacity(0.3),
                    blurRadius: 8,
                    spreadRadius: 1,
                  )
                ] : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    esya.icon,
                    size: 26, // İkon görünürlüğü artırıldı
                    // Opaklık hatası düzeltildi, aktifken parıl parıl turuncu yanacak
                    color: aktif ? Colors.orangeAccent : Colors.white70,
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: Text(
                      esya.nesne,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: aktif ? FontWeight.bold : FontWeight.w500,
                        color: aktif ? Colors.white : Colors.white60,
                      ),
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}