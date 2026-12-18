# BT Destek ve Helpdesk Arıza Senaryoları

Bu doküman, giriş seviyesi BT destek / helpdesk görüşmelerinde sorulabilecek yaygın arıza senaryolarına karşı hazırlık amacıyla kullanılır. Adımlar örnektir; tuş kombinasyonları ve menü adları Windows sürümüne göre değişebilir.

## 1. Kullanıcı bilgisayar açılmıyor / ekran gelmiyor
- **Belirti:** Güç düğmesine basılıyor, fan sesi var ama görüntü yok.
- **İlk kontroller:** Güç kablosu ve priz, monitör ışığı, görüntü kablosu (HDMI/DP/VGA), klavye ışıkları, açılış sesi, Caps Lock tepkisi.
- **Çözüm adımları:** Monitör giriş kaynağını değiştir; kabloyu söküp tak; güç düğmesine 10 sn basılı tutup yeniden başlat; RAM/ekran kartı erişimi varsa servis ekibiyle kontrol et.
- **Eskalasyon:** Duman/koku, sürekli yeniden başlama, disk sesi veya donanım hatası varsa teknik servise yönlendir.

## 2. Bilgisayar açılıyor ama Windows'a girmiyor
- **Belirti:** Mavi ekran, döngüde yeniden başlama, "No bootable device" mesajı.
- **İlk kontroller:** Hata kodu, BIOS/UEFI'de diskin görünüp görünmediği, son yapılan güncelleme/sürücü değişikliği, güvenli mod açılıyor mu?
- **Çözüm adımları:** Son iyi yapılandırma / sistem geri yükleme; güncelleme kaldırma; `sfc /scannow`; disk sağlığını kontrol etme.
- **Eskalasyon:** Disk arızası şüphesi, bitlocker kurtarma anahtarı gereksinimi veya kullanıcı verisi riski varsa kıdemli destek.

## 3. İnternet yok / ağ bağlantısı kopuyor
- **Belirti:** Görev çubuğunda ağ simgesi ünlemli; web siteleri açılmıyor.
- **İlk kontroller:** Wi-Fi/Ethernet bağlantısı, uçak modu, kablo, mod yönlendirici ışıkları, diğer cihazlarda internet var mı?
- **Çözüm adımları:** `ipconfig /all` ile IP/gateway/DNS kontrolü; `ping 127.0.0.1`, `ping <gateway>`, `ping 8.8.8.8`, `ping google.com`; `ipconfig /release` ve `/renew`; `ipconfig /flushdns`; ağ sürücüsünü devre dışı bırakıp etkinleştirme.
- **Eskalasyon:** Gateway'e ping gidiyor ama dışarı çıkış yoksa ağ yöneticisi; tek cihazda kalıyorsa bilgisayar tarafı ayarları.

## 4. Yazıcı çıktı vermiyor / kuyrukta kalıyor
- **Belirti:** Gönderilen belge yazıcı kuyruğunda "Hata" veya "Spooling" durumunda.
- **İlk kontroller:** Yazıcı açık mı, kağıt/toner var mı, USB veya ağ bağlantısı sağlam mı, doğru yazıcı seçili mi?
- **Çözüm adımları:** Yazdırma kuyruğunu temizle; Print Spooler servisini yeniden başlat (`net stop spooler` / `net start spooler`); yazıcıyı kaldırıp yeniden ekle; sürücüyü güncelle.
- **Eskalasyon:** Ağ yazıcısında IP değişmişse ya da yazıcı panelinde donanım hatası varsa sistem/tedarikçi desteği.

## 5. E-posta gönderilemiyor / Outlook açılmıyor
- **Belirti:** Outlook "Bağlanılıyor" veya "Bağlantı kesildi" diyor; posta kutusu güncellenmiyor.
- **İlk kontroller:** İnternet bağlantısı, Outlook çevrimdışı modda mı, şifre değişmiş olabilir mi, sunucu adresi doğru mu?
- **Çözüm adımları:** Outlook'u güvenli modda açma; hesap ayarlarını kontrol etme; kimlik bilgilerini yeniden girme; yeni profil oluşturma; Office güncellemelerini kontrol etme.
- **Eskalasyon:** E-posta sunucusu/ sertifika hatası, posta kutusu limiti veya hesap kilidi varsa sistem yöneticisi.

## 6. Bilgisayar çok yavaş çalışıyor
- **Belirti:** Açılış uzun sürüyor, uygulamalar geç yanıt veriyor, disk kullanımı sürekli yüksek.
- **İlk kontroller:** Görev Yöneticisi'nde CPU/RAM/disk kullanımı; başlangıç programları; disk boş alanı; son yüklenen program/güncelleme.
- **Çözüm adımları:** Gereksiz başlangıç uygulamalarını devre dışı bırak; geçici dosyaları temizle; disk birleştirme/trim (SSD için optimizasyon); sürücüleri güncelle; kötü amaçlı yazılım taraması yap.
- **Eskalasyon:** Disk sağlığı zayıf, RAM sürekli %95+ veya donanım yükseltmesi gerekiyorsa sorumluya bildir.

## 7. Ses gelmiyor / mikrofon çalışmıyor
- **Belirti:** Video görüşmesinde karşı taraf duyulmuyor veya kullanıcı duyulmuyor.
- **İlk kontroller:** Ses açık mı, doğru çıkış/giriş cihazı seçili mi, kulaklık takılı mı, fiziksel sessize alma tuşu?
- **Çözüm adımları:** Ses ayarlarında cihazı değiştir; Windows ses sorun gidericisini çalıştır; ses sürücüsünü yeniden yükle; uygulama izinlerini kontrol et (mikrofon erişimi).
- **Eskalasyon:** Sürücü yüklense de donanım tanınmıyorsa garanti/servis süreci.

## 8. Masaüstü / dosyalar kayboldu, oturum açılamıyor
- **Belirti:** Geçici profil açılıyor, masaüstü boş, "Kullanıcı profili yüklenemedi" mesajı.
- **İlk kontroller:** Kullanıcı doğru hesapla mı giriş yaptı, disk dolu mu, son güncelleme sonrası mı oldu, başka kullanıcıda sorun var mı?
- **Çözüm adımları:** Yeniden başlat; profil boyutunu ve disk alanını kontrol et; kullanıcı profil hizmetini kontrol et; olay günlüklerine bak; gerekirse yeni yerel profil oluşturup verileri taşı.
- **Eskalasyon:** Kayıt defteri profil hatası veya dosya sistemi bozulması varsa kıdemli destek ve yedekten dönüş planı.

## 9. Yeni bilgisayar kurulumu / teslim öncesi kontrol
- **Belirti:** Yeni alınan bilgisayar kullanıcıya teslim edilecek.
- **İlk kontroller:** Windows lisansı, güncellemeler, sürücüler, antivirüs, kurumsal uygulamalar, yazıcı/ağ erişimi, kullanıcı hesabı ve yetkileri.
- **Çözüm adımları:** İsimlendirme standardına göre bilgisayarı adlandır; etki alanına/gruba ekle; gerekli yazılımları kur; veri klasörlerini yönlendir; kullanıcıya kısa teslim bilgisi ver.
- **Eskalasyon:** Lisans/yetki eksikliği veya kurumsal politika dışı istek varsa yönetici onayı.

## 10. Şüpheli e-posta / fidye yazılımı şüphesi
- **Belirti:** Kullanıcı bilinmeyen ek/link açtığını, dosyalarının şifrelendiğini veya garip pencere açıldığını bildiriyor.
- **İlk kontroller:** Cihazı ağdan ayır (Wi-Fi/kablo); ekran görüntüsü al; hangi dosya/link olduğunu not et; başka cihazlarda belirti var mı?
- **Çözüm adımları:** Cihazı kapatma; güvenlik ekibini bilgilendir; kullanıcı şifrelerini değiştir; gerekirse cihazı yeniden imajla; olay kaydı aç.
- **Eskalasyon:** Durum derhal güvenlik sorumlusuna / BT yöneticisine iletilir; kullanıcıya fidye ödememesi gerektiği hatırlatılır.
