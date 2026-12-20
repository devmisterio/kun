<p align="center"><img src="docs/logo.png" width="128" alt="Kün uygulama simgesi: güneşin içinde runik 𐰚 harfi"></p>

<h1 align="center">Kün 𐰚𐰇𐰤</h1>

[English](README.md)

Bağlı bütün ekranların parlaklığını ayarlayan küçük bir macOS menü çubuğu uygulaması. Başka bir şey yapmaz.

*Kün*, Eski Türkçede "güneş, gün" demektir.

<img src="docs/menu.tr.png" width="280" alt="Bağlı monitör için parlaklık kaydırıcısı gösteren Kün menüsü">

- Her ekran için ayrı kaydırıcı; sıralama masaüstündeki yerleşime göre soldan sağa.
- Ekranın üstüne karartma koymaz, monitörün gerçek parlaklık ayarını değiştirir (DDC/CI).
- Klavyendeki parlaklık tuşları da çalışır. Farenin bulunduğu harici monitörü 16 basamakta ayarlar.
- Menüyü her açtığında değeri monitörden yeniden okur.
- Ağ erişimi ve dış bağımlılık yok.
- Mac'in birinci dili Türkçeyse Türkçe, değilse İngilizce açılır.

## Gerekenler

- Apple Silicon işlemcili bir Mac
- macOS 14 veya sonrası

## Kurulum

1. Zip dosyasını [Releases](../../releases/latest) sayfasından indir ve aç.
2. `Kün.app` uygulamasını Uygulamalar klasörüne taşı ve aç.
3. Uygulama Apple tarafından onaylanmadığı için macOS ilk açılışı engeller. **Sistem Ayarları → Gizlilik ve Güvenlik** bölümünü aç, **Güvenlik** başlığına in ve **Yine de Aç** düğmesine tıkla. Düğme, engellenen açılıştan sonra yaklaşık bir saat görünür. Ayrıntı: [Apple'ın açıklaması](https://support.apple.com/tr-tr/102445).

Kün'ün oturum açınca başlaması için **Sistem Ayarları → Genel → Giriş Öğeleri** bölümüne ekle.

## Parlaklık tuşları

macOS, bir uygulamanın parlaklık tuşlarını görmesine senin iznin olmadan izin vermez. Menü bu izin olmadan da çalışır.

1. Menü çubuğunda 𐰚𐰇𐰤 simgesine tıkla, **Ayarlar…** seçeneğini aç.
2. **İzin ver…** düğmesine tıkla ve **Giriş İzleme** listesinde Kün'ü aç.
3. Tuşlar hâlâ çalışmıyorsa Kün'den çık ve yeniden aç.

Giriş İzleme izni teknik olarak bastığın bütün tuşları görmeye yeter. Kün macOS'tan yalnız medya tuşlarını ister, yalnız iki parlaklık tuşuna tepki verir ve hiçbir şey kaydetmez. Kodu [BrightnessKeys.swift](Sources/BrightnessKeys.swift) dosyasında.

1.4 sürümünden beri her sürüm aynı sertifikayla imzalanıyor, bu yüzden güncellemede iznin korunması beklenir. 1.3'ten güncelliyorsan ya da Kün'ü kendin derliyorsan izni yeniden vermen gerekir. Kün listede olduğu hâlde tuşlar çalışmıyorsa onu **−** ile sil ve yeniden ekle.

Tuşa basınca ne görüneceğini de aynı pencereden seçersin: köşede ince çubuk (varsayılan), altta klasik kare ya da yalnız menü çubuğunda yüzde.

MacBook'un kapağı açıksa macOS aynı anda MacBook ekranını da değiştirebilir. Bu henüz denenmedi.

## Kaynaktan derleme

Apple'ın komut satırı araçları gerekir (`xcode-select --install`).

```sh
git clone https://github.com/devmisterio/kun.git
cd kun
./build.sh
open build/Kün.app
```

`./build.sh zip` dağıtım zip'ini de hazırlar.

## Benim ekranımda çalışır mı?

| Ekran | Çalışır mı? |
| --- | --- |
| HDMI, USB-C veya DisplayPort ile bağlı, DDC/CI destekli harici monitör | Evet. Bazı monitörlerde DDC/CI, monitörün kendi menüsünde kapalıdır. |
| MacBook'un kendi ekranı | Çalışması beklenir, henüz denenmedi |
| DisplayLink dock veya adaptöre bağlı monitör | Hayır |
| Televizyon | Genellikle hayır |
| M1 ve giriş seviyesi M2 Mac'lerin yerleşik HDMI girişi | Büyük ihtimalle hayır. USB-C kullan. |

Ayarlanamayan ekran da listede görünür; kaydırıcı yerine kısa bir açıklama yazar.

Şimdiye kadar tek bir düzenekte denendi: MacBook Pro (M4 Pro), macOS 26.7, HDMI ile bağlı ViewSonic VX3276, Logitech MX Keys. Başka düzeneklerdeki sonucunu Issues bölümüne yazabilirsin.

## Nasıl çalışır?

Harici monitörlere IOKit içindeki `IOAVService` üzerinden DDC/CI komutu gönderir. MacBook ekranı ve Apple monitörleri için `DisplayServices` kullanır. Apple ikisini de belgelemez; bir macOS güncellemesi uygulamayı bozabilir.

Daha çok özellik istersen [MonitorControl](https://github.com/MonitorControl/MonitorControl) veya [BetterDisplay](https://github.com/waydabber/BetterDisplay) uygulamalarına bak.

## Lisans

[MIT](LICENSE)
