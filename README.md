# verya_ai


## ✨ Özellikler

* **Anlık Çevre Analizi:** Ekrana çift dokunarak çevre milisaniyeler içinde taranır ve engeller tespit edilir.
* **Cihaz Sallama Modu:** Telefon sallandığında otomatik olarak nesne arama modu tetiklenir.
* **Erişilebilir UX Tasarımı:** Parlama yapmayan, göz dostu mat açık tema ve ekranı kaplayan devasa dokunma alanları.
* **Akıllı Oda/Eşya Kaydı:** Geliştirilen özel **Radyal Menü** (uzun basıp parmağı kaydırma) sayesinde eşyalar ilgili odalara sesli rehberlikle kaydedilir ve alt bardan kolayca takip edilir.
* **Gelişmiş Senkronize TTS:** Peş peşe gelen engel bildirimlerini birbirini ezmeden ve takılmadan okuyan optimize edilmiş seslendirme motoru.



## 🛠️ Kurulum ve Çalıştırma

Bu proje **Gemini API** kullanmaktadır. Projeyi yerelde çalıştırmak için:
1. Google AI Studio'dan bir API Key alın.
2. Proje kök dizinindeki `.env.example` dosyasının adını `.env` olarak değiştirin.
3. İçindeki `GEMINI_API_KEY` alanına kendi anahtarınızı yapıştırın.
4. `flutter run` komutu ile projeyi ayağa kaldırın.



## 🏗️ Kullanılan Teknolojiler (Tech Stack)

* **Framework:** Flutter (Dart)
* **AI Engine:** Google Gemini API (`google_generative_ai`)
* **Hardware & Audio:** `camera` (Anlık Görüntü Akışı), `flutter_tts` (Metinden Sese Dönüştürücü)
* **Environment:** `flutter_dotenv` (Güvenli API Yönetimi)

## 🔒 Güvenlik
Projenin gerçek API anahtarı `.gitignore` mimarisiyle korunmaktadır ve GitHub geçmişine kesinlikle dahil edilmemiştir. Test edecek geliştiricilerin kendi anahtarlarını `.env` dosyasına tanımlamaları gerekmektedir.

