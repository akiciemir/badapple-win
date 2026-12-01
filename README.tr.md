<p align="center"><img src="assets/badapple.png" width="480" alt="Bad Apple!! silüet karesi"></p>
<h1 align="center">badapple-win</h1>
<p align="center">Windows terminalinizde 30 fps ASCII sanatı olarak Bad Apple!!. Tek satır kurulum, sonra sadece <code>badapple</code> yazın.</p>
<p align="center"><a href="README.md">English</a> | Türkçe</p>

---

## Özellikler

- Bad Apple!! PV'sini terminalde 30 fps ASCII sanatı olarak oynatır. Durdurmak için Ctrl+C.
- Tek satır kurulum. Yönetici izni, yeniden başlatma veya elle PATH ayarı gerekmez.
- Windows PowerShell 5.1, PowerShell 7 ve cmd.exe ile çalışır.
- Python eksik veya eskiyse kullanıcıya özel kurar; pip ve PATH'i onarır; iki kez çalıştırmak güvenlidir.
- En iyi sonuç için Windows Terminal ve Cascadia Mono gibi monospace font; pencereyi büyütün, görüntü netleşir.
- Bu repo sadece kurulum scriptidir; oynatıcı PyPI'deki `badapple` paketidir.

## Gereksinimler

- Windows 10 veya Windows 11.
- Windows PowerShell 5.1 veya PowerShell 7. Yönetici izni gerekmez.
- Python 3.9+; hiçbiri bulunmazsa kurulum programı kullanıcıya özel Python 3.13 kurar.
- ~600 MB boş disk alanı; Python da kurulacaksa ~1 GB.

## Kurulum

**PowerShell**'i aç (Windows Terminal önerilir) ve şunu yapıştır:

```powershell
irm https://raw.githubusercontent.com/akiciemir/badapple-win/main/install.ps1 | iex
```

Sonra:

```powershell
badapple
```

Bu kadar. Yönetici izni, yeniden başlatma veya elle PATH ayarı gerekmez.

## Kurulum programı neyi hallediyor?

Önceden hiçbir şey kurulu olması gerekmez. Script her şeyi kontrol eder ve düzeltebildiğini düzeltir:

| Durum | Ne olur |
|---|---|
| **Python yok** | Onayınızı alıp `winget` ile kullanıcıya özel Python 3.13 kurar. Resmi python.org kurucusuna düşer ve çalıştırmadan önce **dijital imzasını doğrular** |
| **Python eski** (3.9 altı) | Bulduğunu söyler ve daha yenisini kurar |
| **Microsoft Store "python" kısayolu** | Algılanır ve yok sayılır (sadece Store'u açan bir kısayoldur) |
| **Python kurulu ama PATH'te değil** | Yine de standart kurulum klasörlerinde bulur |
| **pip yok** | Önce `ensurepip`, sonra resmi `get-pip.py` dener |
| **`pip` / `python` tanınmıyor** | Python ve `Scripts` klasörlerini **kullanıcı** PATH'ine ekler (mevcut `%VARIABLES%` bozulmaz) ve Windows'a bildirir, yeni terminaller hemen görür |
| **İnternet yok** | Çevrimdışı mısınız yoksa güvenlik duvarı/proxy mi engelliyor, ayırt edip söyler |
| **Kurumsal proxy** | Sistem proxy'sini Windows kimlik bilgilerinizle kullanır; `HTTPS_PROXY`'ye uyar |
| **Yetersiz disk alanı** | Kurulum ve TEMP sürücülerinde önce boş alan kontrol eder (~600 MB, Python gerekiyorsa ~1 GB). Alan azken pip önbelleğini atlar |
| **Düşük RAM** | Uyarır |
| **İzin hataları** | Kullanıcıya özel kurulumla tekrar dener, sonra pip'i yükseltip bir kez daha dener |
| **Eksik Visual C++ runtime** | OpenCV DLL hatalarını algılar ve indirme bağlantısını verir |
| **ASCII olmayan kullanıcı adı** (örn. `Ömer`, `Şükrü`) | Komut yine çalışır |
| **Kısıtlı çalıştırma ilkesi** | Önemli değil: `badapple` sadece PowerShell fonksiyonu değil, `.cmd` komutu olarak da vardır |
| **Windows PowerShell 5.1 _ve_ PowerShell 7** | Komut ikisinde de çalışır, `cmd.exe` de |
| **İki kez çalıştırma** | Güvenli. Bir şey çoğaltmaz, günceller |
| **Bir şey başarısız olursa** | Net mesaj gösterir. Pencerenizi asla kapatmaz |

## Kullanım

```powershell
badapple            # oynat
badapple --help     # oynatıcının her seçeneği
```

Durdurmak için **Ctrl+C**.

En iyi sonuç için:

- Eski konsol penceresi yerine **[Windows Terminal](https://aka.ms/terminal)** kullanın
- **Cascadia Mono** gibi monospace font kullanın
- Pencereyi büyütün. Daha çok sütun daha keskin görüntü demektir

## Seçenekler

Scripti script block olarak çalıştırıyorsanız switch geçebilirsiniz:

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/akiciemir/badapple-win/main/install.ps1))) -Yes
```

| Switch | Ortam değişkeni | Etki |
|---|---|---|
| `-Yes` | `$env:BADAPPLE_YES = 1` | Her şeye "evet" de (unattended) |
| `-NoProfile` | `$env:BADAPPLE_NO_PROFILE = 1` | PowerShell profil dosyalarına dokunma |
| `-Uninstall` | `$env:BADAPPLE_UNINSTALL = 1` | Her şeyi kaldır (aşağıya bakın) |
| | `$env:BADAPPLE_PYTHON_VERSION = '3.13.1'` | python.org fallback'i için Python sürümü |

Ortam değişkenleri normal `irm ... | iex` satırıyla da çalışır.

## Güncelleme

Kurulum satırını tekrar çalıştırın. Paketi yükseltir ve komutu yeniler.

## Kaldırma

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/akiciemir/badapple-win/main/install.ps1))) -Uninstall
```

`badapple` komutunu, PATH girdisini, profil kancasını ve `badapple` PyPI paketini kaldırır.
Python, numpy ve opencv-python kurulu kalır, çünkü başka programlar kullanıyor olabilir. Onları da kaldırmak için:

```powershell
python -m pip uninstall numpy opencv-python
```

## Tam olarak neyi değiştiriyor?

İnternetten shell'inize script akıtmak dikkat ister, işte tam liste:

1. **Python** (sadece eksikse, sadece onayınızdan sonra), kullanıcıya özel kurulur
2. **`pip install badapple`**, `numpy` ve `opencv-python` da gelir
3. **Kullanıcı PATH'i**: Python klasörünü, `Scripts` klasörlerini ve `%LOCALAPPDATA%\badapple\bin` ekler
4. **`%LOCALAPPDATA%\badapple\bin\badapple.cmd`**: tek satırlık başlatıcı
5. **PowerShell profili** (`Documents\WindowsPowerShell\profile.ps1` ve `Documents\PowerShell\profile.ps1`): açıkça işaretli `badapple` fonksiyon bloğu. `-NoProfile` ile veya profiller yüklenemiyorsa atlanır

Başka hiçbir şey. Yönetici izni, servis, telemetri yok.

Çalıştırmadan önce okumak ister misiniz? Önce bunu yapın:

```powershell
irm https://raw.githubusercontent.com/akiciemir/badapple-win/main/install.ps1 | more
```

Veya dosya olarak indirip çalıştırın:

```powershell
irm https://raw.githubusercontent.com/akiciemir/badapple-win/main/install.ps1 -OutFile install.ps1
notepad install.ps1
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

## Sorun giderme

| Sorun | Çözüm |
|---|---|
| `badapple`, **zaten açık** pencerede tanınmıyor | Yeni terminal açın. Kurulum yaptığınız pencere hemen çalışır |
| Görüntü bozuk veya sarıyor | Pencereyi büyütün, Windows Terminal ve monospace font kullanın |
| `DLL load failed` (OpenCV) | [Visual C++ Redistributable](https://aka.ms/vs/17/release/vc_redist.x64.exe) kurun |
| `SSL`/`certificate` hataları | Bir güvenlik duvarı veya antivirüs HTTPS'i denetliyor. Başka ağ deneyin veya IT'nize sorun |
| Proxy arkasında | `$env:HTTPS_PROXY = 'http://proxy:port'` ve kurulum satırını tekrar çalıştırın |
| İndirme yarıda kesildi | Kurulum satırını tekrar çalıştırın. Mümkün olan yerden devam eder |
| Takılma / 30 fps altında | Ağır programları kapatın, küçük pencere kullanın veya conhost yerine Windows Terminal kullanın |
| ARM64 Windows'ta | x64 Python kullanın. OpenCV'nin native ARM64 sürümü olmayabilir |

Hâlâ sorun mu var? [Issue açın](https://github.com/akiciemir/badapple-win/issues) ve tüm çıktıyı yapıştırın.

## Emeği geçenler

Bu repo **sadece kurulum scriptidir**. Asıl iş bu kişilere aittir:

- **Oynatıcı:** PyPI'deki [`badapple`](https://pypi.org/project/badapple/), [bad-apple-lab/Bad-Apple](https://github.com/bad-apple-lab/Bad-Apple)'dan; videoyu konsolda ASCII sanatı olarak oynatır
- **Şarkı:** "Bad Apple!!" feat. nomico, Alstroemeria Records
- **Shadow art PV:** Anira (あにら)
- **Orijinal müzik:** ZUN / Team Shanghai Alice (Touhou Project)

Yukarıdaki ekran görüntüsü Bad Apple!! PV'sinden bir kare, örnek amaçlıdır.

## Lisans

Kurulum scripti [MIT](LICENSE) lisanslıdır. `badapple` paketi, şarkı ve video kendi sahiplerine aittir.

## Depo

https://github.com/akiciemir/badapple-win
