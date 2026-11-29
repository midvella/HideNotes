
# Hide Notes

**KDE Plasma 6 için ekran kenarına sabitlenen gizlenebilir not uygulaması**

[English Documentation](../README.md)

---

Hide Notes, KDE Plasma 6 masaüstünde ekranın sağ veya sol kenarına yerleşen bir not eklentisidir. Notlarınızı fareyle kenara geldiğinizde açabilir, masaüstünüzde görünmez hâlde tutabilirsiniz.

## Özellikler

- **Kenar notları:** Notlar ekranın sağında veya solunda etiketler hâlinde görünür.
- **Gizli görünüm:** Fare kenara geldiğinde notlar açılır, uzaklaştığında gizlenir.
- **Otomatik kaydetme:** Başlık ve içerik değişiklikleri yazarken kaydedilir.
- **Markdown ve düz metin:** Notlarınızı tercih ettiğiniz biçimde düzenleyin; kontrol listeleri, alıntılar, kalın ve italik metin kullanın.
- **Notları özelleştirme:** Renk, yazı boyutu ve çizgili ya da düz kâğıt görünümü seçin.
- **Arşiv ve geri alma:** Notları arşivleyin, gerektiğinde geri yükleyin veya kalıcı olarak silin.
- **Tema seçenekleri:** Hide Notes, Adaptive ve Plasma görünümleri arasından seçim yapın.

## Sistem Gereksinimleri

- KDE Plasma 6.0 veya üzeri
- KDE Frameworks 6
- Qt 6
- Wayland veya X11

## Kurulum

### Otomatik kurulum

```bash
git clone https://github.com/midvella/hidenotes.git
cd hidenotes
chmod +x install.sh
./install.sh
```

### Manuel kurulum

```bash
zip -rq dist/hidenotes.plasmoid metadata.json contents
kpackagetool6 --type Plasma/Applet --install dist/hidenotes.plasmoid
```

Mevcut kurulumu güncellemek için:

```bash
kpackagetool6 --type Plasma/Applet --upgrade dist/hidenotes.plasmoid
```

## Kullanım

1. Masaüstünde boş bir yere sağ tıklayın ve **Widget Ekle…** seçeneğini açın. Alternatif olarak `Meta+W` tuşlarına basın.
2. **Hide Notes** araması yapıp widget'ı masaüstüne ekleyin.
3. Widget'ı ekranın sağ veya sol kenarına yerleştirin.
4. Kenara geldiğinizde notlar açılır. Düzenlemek istediğiniz nota tıklayın.
5. Yeni not eklemek için `+`, notu kapatmak için `X` düğmesini kullanın.

## Ayarlar

Ayarları widget'ın sağ tık menüsünden veya açık bir not üzerindeki **Ayarlar** düğmesinden açabilirsiniz.

- **Yazı boyutu:** 10–24 px
- **Biçim:** Markdown veya düz metin
- **Kâğıt:** Çizgili veya düz
- **Kenar:** Sağ veya sol
- **Boştayken görünüm:** Hover (Gizli), Noktalar veya Açık
- **Tema:** Hide Notes, Adaptive veya Plasma

[LICENSE](../LICENSE)
