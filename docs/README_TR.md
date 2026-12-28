
# Hide Notes

**KDE Plasma 6 için ekran kenarına sabitlenen gizlenebilir not uygulaması**

**KDE Store** - [HideNotes](https://www.opendesktop.org/p/2383101/)

[English Documentation](../README.md)

Kararlı sürüm **1.0.2**

---

Hide Notes, KDE Plasma 6 masaüstünde ekranın sağ veya sol kenarına yerleşen bir not eklentisidir. Notlarınızı fareyle kenara geldiğinizde açabilir, masaüstünüzde görünmez hâlde tutabilirsiniz.

## 1.0.2’deki yenilikler

- **Açık notta arama** yapmak için `Ctrl+F` tuşlarına basın veya arama simgesine tıklayın. Sayaç kaçıncı eşleşmede olduğunuzu gösterir. Düzenleyici, seçtiğiniz eşleşmeyi otomatik olarak ekrana getirir.
- Arama araçları desteklenen 11 dilde kullanılabilir. Arayüz dili Türkçeyken arama, `i` ile `İ` harflerini ve `ı` ile `I` harflerini eşleştirir.
- Notları kenar sekmelerinden sürükleyerek sıralamak artık daha kolay. **Not başlıklarını göster** seçeneğini kapattığınızda sekmelerdeki başlıklar gizlenir.
- Araç çubuğu düğmelerini artık yardımcı teknolojilerle etkinleştirebilirsiniz. Plasma tema simgeleri yüklenirken yerleşik simgeler görünür kalır.

## Özellikler

- **Kenar notları:** Notlar ekranın sağında veya solunda etiketler hâlinde görünür.
- **Gizli görünüm:** Fare kenara geldiğinde notlar açılır, uzaklaştığında gizlenir.
- **Otomatik kaydetme:** Başlık ve içerik değişiklikleri yazarken kaydedilir.
- **Markdown ve düz metin** arasında geçiş yaparken özgün metin korunur. Kontrol listeleri, alıntılar, kalın, italik ve üstü çizili metin kullanabilirsiniz.
- **Markdown önizlemesinde** görevleri doğrudan işaretleyebilir veya işaretlerini kaldırabilirsiniz.
- **Kelime ve karakter sayıları** yazarken güncellenir.
- **Notları özelleştirme:** Renk, yazı boyutu ve çizgili ya da düz kâğıt görünümü seçin.
- **Arşiv ve geri alma:** Notları arşivleyin, gerektiğinde geri yükleyin veya kalıcı olarak silin.
- **Tema seçenekleri:** Hide Notes, Adaptive ve Plasma görünümleri arasından seçim yapın.

## Sistem Gereksinimleri

- KDE Plasma 6.0 veya üzeri
- KDE Frameworks 6
- Qt 6
- Wayland veya X11
- Kaynak koddan paket oluşturmak için Python 3

## Kurulum

### Kaynak koddan otomatik kurulum

```bash
git clone https://github.com/midvella/HideNotes.git HideNotes
cd HideNotes
chmod +x install.sh
./install.sh
```

Kaynak kod zaten bilgisayarınızdaysa güncel proje dizininde `./install.sh` komutunu çalıştırın. Kurulum betiği, eski Hide Notes ve NoteDeck kimlikleriyle kurulmuş widget’ları da yerinde günceller. Not ve ayarları korumak için mevcut widget’ı masaüstünde tutun. Plasma hâlâ önceki sürümü gösteriyorsa oturumu kapatıp yeniden açın.

### Elle kurulum

[KDE Store](https://www.opendesktop.org/p/2383101/) üzerinden `.plasmoid` dosyasını indirin. İndirme klasöründe bir terminal açın ve komutlarda indirdiğiniz dosyanın adını kullanın.

**İlk kurulum**

```bash
kpackagetool6 --type Plasma/Applet --install hidenotes-v1.0.2.plasmoid
```

**Mevcut kurulumu güncelleme**

```bash
kpackagetool6 --type Plasma/Applet --upgrade hidenotes-v1.0.2.plasmoid
```

### Sürüm dosyalarını oluşturma

Her iki paketi de projenin ana dizininde oluşturabilirsiniz.

```bash
python3 package.py
```

Betik, KDE Plasma eklentisini `dist/hidenotes.plasmoid`, kaynak arşivini `hidenotes.zip` adıyla oluşturur. Kendi oluşturduğunuz paketi kurmak veya güncellemek için yukarıdaki komutlarda dosya adı olarak `dist/hidenotes.plasmoid` kullanın.

Dört [mağaza ekran görüntüsü](store/) 1920 × 1080 PNG olarak hazır.

## Kullanım

1. Masaüstünde boş bir yere sağ tıklayın ve **Widget Ekle…** seçeneğini açın. Alternatif olarak `Meta+W` tuşlarına basın.
2. **Hide Notes** araması yapıp widget'ı masaüstüne ekleyin.
3. Widget'ı ekranın sağ veya sol kenarına yerleştirin.
4. Kenara geldiğinizde notlar açılır. Düzenlemek istediğiniz nota tıklayın.
5. Yeni not eklemek için `+`, notu kapatmak için `X` düğmesini kullanın.
6. Notun adını değiştirmek için başlığa tıklayın. Başlığı kaydetmek için onay işaretine tıklayın veya kaydedip notun gövdesine geçmek için `Enter` tuşuna basın.
7. Notları yeniden sıralamak için sekmeleri ekran kenarı boyunca sürükleyin.

### Markdown düzenleme ve önizleme

Markdown önizlemesi ile düz metin arasında geçiş yapmak için **MD** düğmesine tıklayın. Markdown modunda kaynak metni düzenlemek için notun gövdesine tıklayın. Metin seçtiğinizde biçimlendirme araç çubuğu açılır. Önizlemeye dönmek için `Esc` tuşuna basın veya metin alanının dışına tıklayın.

Düz metin modu kaynak metni her zaman gösterir. Yapıştırdığınız adresler olduğu gibi kalır. Bağlantı oluşturmak için `[KDE](https://kde.org)` gibi bir Markdown ifadesi kullanın.

### Klavye kısayolları

| İşlem | Kısayol |
| --- | --- |
| Açık notta ara | `Ctrl+F` |
| Sonraki eşleşmeye git | `Enter` veya `F3` |
| Önceki eşleşmeye git | `Shift+Enter` veya `Shift+F3` |
| Aramayı kapat veya Markdown önizlemesine dön | `Esc` |
| Seçili metni kalın yap veya biçimi kaldır | `Ctrl+B` |
| Seçili metni italik yap veya biçimi kaldır | `Ctrl+I` |
| Seçili metnin üstünü çiz veya çizgiyi kaldır | `Ctrl+Shift+X` |

## Ayarlar

Ayarları widget'ın sağ tık menüsünden veya açık bir not üzerindeki **Ayarlar** düğmesinden açabilirsiniz.

- **Dil:** Sistem dilini kullanabilir veya Türkçe, İngilizce, Rusça, İspanyolca, Endonezce, Almanca, Fransızca, Portekizce, Çince, Japonca ve Hintçe arasından seçim yapabilirsiniz.
- **Yazı boyutu:** 10–24 px
- **Biçim:** Markdown veya düz metin
- **Kâğıt:** Çizgili veya düz
- **Kenar:** Sağ veya sol
- **Boştayken görünüm:** Hover (Gizli), Noktalar veya Açık
- **Tema:** Hide Notes, Adaptive veya Plasma

Açık notun ayarlarındaki `−` ve `+` düğmeleriyle yazı boyutunu değiştirebilirsiniz. Diğer seçenekler için widget’a sağ tıklayıp ayarları açın.

- **Plasma sistem yazı tipini** veya özel bir yazı tipini seçin. Yazı boyutunu bağımsız olarak ayarlayabilir ya da **Sistem yazı boyutunu kullan** düğmesine basabilirsiniz.
- Tüm notlar için **sabit genişlik ve yükseklik** belirleyin. Kenar sekmelerinde **not başlıklarını** gösterin veya gizleyin.
- **Renk paletini** HEX veya RGB değerleriyle özelleştirin. Yazı rengini otomatik, koyu veya açık olarak ayarlayın.
- Masaüstü simgelerini kullanmak için **Plasma simge temasını kullan** seçeneğini etkinleştirin (deneysel).
- **Arşivlenen notlar** varsayılan olarak süresiz saklanır. İsterseniz 30 dakika, 1 gün, 7 gün veya 30 gün sonra otomatik olarak silinmelerini sağlayabilirsiniz.

[LICENSE](../LICENSE)
