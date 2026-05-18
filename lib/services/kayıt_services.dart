import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class KayitServices {
  static const String _key = 'nesne_kayitlari';

  Future<void> kaydet(String nesne, String oda) async {
    final prefs = await SharedPreferences.getInstance();
    final kayitlar = await hepsiniGetir();

    // Aynı nesne varsa güncelle, yoksa ekle
    kayitlar.removeWhere((k) => k['nesne'] == nesne);
    kayitlar.add({
      'nesne': nesne,
      'oda': oda,
      'tarih': DateTime.now().toString().substring(0, 16),
    });

    await prefs.setString(_key, jsonEncode(kayitlar));
    debugPrint("Kaydedildi: $nesne → $oda");
  }

  Future<List<Map<String, String>>> hepsiniGetir() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];

    final liste = jsonDecode(raw) as List;
    return liste.map((e) => Map<String, String>.from(e)).toList();
  }

  Future<void> sil(String nesne) async {
    final prefs = await SharedPreferences.getInstance();
    final kayitlar = await hepsiniGetir();
    kayitlar.removeWhere((k) => k['nesne'] == nesne);
    await prefs.setString(_key, jsonEncode(kayitlar));
  }
}