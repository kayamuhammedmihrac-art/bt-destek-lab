# BT Destek Lab

BT Destek / Helpdesk / Teknik Destek pozisyonlarına yönelik, Windows üzerinde çalışan sistem envanteri betiği ve arıza çözüm runbook'larından oluşan portfolyo projesi.

> Bu proje öğrenme ve portfolyo amaçlı hazırlanmıştır; gerçek bir iş deneyimini temsil etmez. Betik yalnızca yerel bilgisayarda okuma yapar, sistem ayarlarını değiştirmez.

## Ne gösteriyor?

- Windows sistem bilgisi toplama (CIM/WMI: işletim sistemi, CPU, RAM, disk, ağ)
- PowerShell ile yeniden kullanılabilir betik yazma ve hata yönetimi
- CSV ve HTML rapor üretimi
- Yaygın BT destek arıza senaryolarında izlenecek adımları dokümante etme

## Proje yapısı

```text
bt-destek-lab/
├── Invoke-SistemEnvanteri.ps1   # Sistem envanteri betiği
├── docs/
│   └── ariza-senaryolari.md     # 10 yaygın helpdesk/arıza senaryosu
└── README.md
```

## Betik ne topluyor?

| Kategori | Bilgiler |
|---|---|
| Genel | Bilgisayar adı, kullanıcı, rapor tarihi |
| İşletim sistemi | Windows adı, sürüm, mimari, son açılış, kurulum tarihi |
| Donanım | Üretici/model, CPU, çekirdek/mantıksal işlemci, toplam ve boş RAM |
| Disk | Takılı sabit diskler, dosya sistemi, toplam/boş alan, boş oranı |
| Ağ | Aktif ağ profilleri, IPv4, gateway, DNS |
| Servisler | Spooler, DHCP, DNS Client, LanmanWorkstation, WSearch durumu |
| Güncelleme | Son 5 Windows yaması |

## Kullanım

PowerShell penceresinde proje klasörüne gidin:

```powershell
# Sadece ekranda göster
.\Invoke-SistemEnvanteri.ps1

# CSV ve HTML raporu üret
.\Invoke-SistemEnvanteri.ps1 -OutputCsv .\cikti\sistem-envanteri.csv -OutputHtml .\cikti\sistem-envanteri.html
```

Betik çalışma politikası engellerse:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\Invoke-SistemEnvanteri.ps1 -OutputCsv .\cikti\sistem-envanteri.csv -OutputHtml .\cikti\sistem-envanteri.html
```

Çıktılar `cikti/` klasörüne yazılır ve `.gitignore` ile depoya eklenmez. Her bilgisayarda farklı kişisel bilgiler (kullanıcı adı, IP, cihaz adı) oluşabileceği için örnek çıktıların depoya eklenmemesi tercih edilmiştir.

## Doğrulama

Bu proje Windows 10 üzerinde, Windows PowerShell ile çalıştırılarak test edildi. Betik ekranda bulgu listesini gösterdi; `-OutputCsv` ve `-OutputHtml` parametreleriyle üretilen dosyaların oluştuğu ve okunabilir olduğu kontrol edildi.

## Geliştirme fikirleri

- Envanter sonucunu merkezi bir sunucuya JSON olarak gönderme
- DirectX diyagnostiği (`dxdiag`) veya pil sağlığı raporu ekleme
- Yetkisiz erişimde yalnızca kullanıcıya ait alanları maskeleme
- Pester ile birim testleri ekleme
- Runbook senaryolarını ticket şablonlarıyla eşleştirme
