<a id="readme-top"></a>

[![Contributors][contributors-shield]][contributors-url]
[![Forks][forks-shield]][forks-url]
[![Stargazers][stars-shield]][stars-url]
[![Issues][issues-shield]][issues-url]
[![License][license-shield]][license-url]

<br />
<div align="center">
  <a href="https://github.com/akiciemir/badapple-win">
    <img src="assets/badapple.png" alt="Logo" width="240">
  </a>

  <h3 align="center">badapple-win</h3>

  <p align="center">
    Windows terminalinizde 30 fps ASCII sanatı olarak Bad Apple!!. Tek satır kurulum, sonra sadece <code>badapple</code> yazın.
    <br />
    <a href="#usage"><strong>Belgelere göz at »</strong></a>
    <br />
    <br />
    <a href="https://github.com/akiciemir/badapple-win/issues/new?labels=bug">Hata Bildir</a>
    &middot;
    <a href="https://github.com/akiciemir/badapple-win/issues/new?labels=enhancement">Özellik İste</a>
    <br />
    <a href="README.md">English</a> | Türkçe
  </p>
</div>

<details>
  <summary>İçindekiler</summary>
  <ol>
    <li><a href="#about-the-project">Proje Hakkında</a><ul><li><a href="#built-with">Kullanılan Teknolojiler</a></li></ul></li>
    <li><a href="#getting-started">Başlarken</a><ul><li><a href="#prerequisites">Gereksinimler</a></li><li><a href="#installation">Kurulum</a></li></ul></li>
    <li><a href="#usage">Kullanım</a></li>
    <li><a href="#roadmap">Yol Haritası</a></li>
    <li><a href="#contributing">Katkı</a></li>
    <li><a href="#license">Lisans</a></li>
    <li><a href="#contact">İletişim</a></li>
    <li><a href="#acknowledgments">Teşekkürler</a></li>
  </ol>
</details>

<a id="about-the-project"></a>

## Proje Hakkında

### Özellikler

- Bad Apple!! PV'sini terminalde 30 fps ASCII sanatı olarak oynatır. Durdurmak için Ctrl+C.
- Tek satır kurulum. Yönetici izni, yeniden başlatma veya elle PATH ayarı gerekmez.
- Windows PowerShell 5.1, PowerShell 7 ve cmd.exe ile çalışır.
- Python eksik veya eskiyse kullanıcıya özel kurar; pip ve PATH'i onarır; iki kez çalıştırmak güvenlidir.
- En iyi sonuç için Windows Terminal ve Cascadia Mono gibi monospace font; pencereyi büyütün, görüntü netleşir.
- Bu repo sadece kurulum scriptidir; oynatıcı PyPI'deki `badapple` paketidir.

<p align="right">(<a href="#readme-top">başa dön</a>)</p>

<a id="built-with"></a>

### Kullanılan Teknolojiler

* [![PowerShell][PowerShell-badge]][PowerShell-url]
* [![Python][Python-badge]][Python-url]

<p align="right">(<a href="#readme-top">başa dön</a>)</p>

<a id="getting-started"></a>

## Başlarken

<a id="prerequisites"></a>

### Gereksinimler

- Windows 10 veya Windows 11.
- Windows PowerShell 5.1 veya PowerShell 7. Yönetici izni gerekmez.
- Python 3.9+; hiçbiri bulunmazsa kurulum programı kullanıcıya özel Python 3.13 kurar.
- ~600 MB boş disk alanı; Python da kurulacaksa ~1 GB.

<a id="installation"></a>

### Kurulum

**PowerShell**'i aç (Windows Terminal önerilir) ve şunu yapıştır:

```powershell
irm https://raw.githubusercontent.com/akiciemir/badapple-win/main/install.ps1 | iex
```

Sonra:

```powershell
badapple
```

Bu kadar. Yönetici izni, yeniden başlatma veya elle PATH ayarı gerekmez.

#### Kurulum programı neyi hallediyor?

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

#### Güncelleme

Kurulum satırını tekrar çalıştırın. Paketi yükseltir ve komutu yeniler.

#### Kaldırma

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/akiciemir/badapple-win/main/install.ps1))) -Uninstall
```

`badapple` komutunu, PATH girdisini, profil kancasını ve `badapple` PyPI paketini kaldırır.
Python, numpy ve opencv-python kurulu kalır, çünkü başka programlar kullanıyor olabilir. Onları da kaldırmak için:

```powershell
python -m pip uninstall numpy opencv-python
```

<p align="right">(<a href="#readme-top">başa dön</a>)</p>

<a id="usage"></a>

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

### Seçenekler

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

### Tam olarak neyi değiştiriyor?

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

### Sorun giderme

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

<p align="right">(<a href="#readme-top">başa dön</a>)</p>

<a id="roadmap"></a>

## Yol Haritası

- [x] Python ve PATH'i kuran tek satır kurulum
- [x] Güncelleme ve kaldırma scriptleri

Önerilen özelliklerin (ve bilinen sorunların) tam listesi için [açık issue'lara](https://github.com/akiciemir/badapple-win/issues) bakın.

<p align="right">(<a href="#readme-top">başa dön</a>)</p>

<a id="contributing"></a>

## Katkı

Katkılarınızı bekliyoruz. Önce [CONTRIBUTING.md](CONTRIBUTING.md) dosyasını (İngilizce) okuyun, sonra:

1. Projeyi fork edin
2. Özellik dalınızı açın (`git checkout -b feature/AmazingFeature`)
3. Değişikliklerinizi commit edin (`git commit -m 'feat: add AmazingFeature'`)
4. Dalı push edin (`git push origin feature/AmazingFeature`)
5. Bir Pull Request açın

### En çok katkı verenler:

<a href="https://github.com/akiciemir/badapple-win/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=akiciemir/badapple-win" alt="contrib.rocks image" />
</a>

<p align="right">(<a href="#readme-top">başa dön</a>)</p>

<a id="license"></a>

## Lisans

MIT lisansıyla dağıtılır. Ayrıntılar için [`LICENSE.md`](LICENSE.md) dosyasına bakın.

`badapple` paketi, şarkı ve video kendi sahiplerine aittir.

<p align="right">(<a href="#readme-top">başa dön</a>)</p>

<a id="contact"></a>

## İletişim

Emir Akıcı - [akici.is-a.dev](https://akici.is-a.dev) - [@akiciemir](https://github.com/akiciemir)

Proje Bağlantısı: [https://github.com/akiciemir/badapple-win](https://github.com/akiciemir/badapple-win)

<p align="right">(<a href="#readme-top">başa dön</a>)</p>

<a id="acknowledgments"></a>

## Teşekkürler

Bu repo **sadece kurulum scriptidir**. Asıl iş bu kişilere aittir:

- **Oynatıcı:** PyPI'deki [`badapple`](https://pypi.org/project/badapple/), [bad-apple-lab/Bad-Apple](https://github.com/bad-apple-lab/Bad-Apple)'dan; videoyu konsolda ASCII sanatı olarak oynatır
- **Şarkı:** "Bad Apple!!" feat. nomico, Alstroemeria Records
- **Shadow art PV:** Anira (あにら)
- **Orijinal müzik:** ZUN / Team Shanghai Alice (Touhou Project)

Yukarıdaki ekran görüntüsü Bad Apple!! PV'sinden bir kare, örnek amaçlıdır.

* [Best-README-Template](https://github.com/othneildrew/Best-README-Template)
* [Img Shields](https://shields.io)

<p align="right">(<a href="#readme-top">başa dön</a>)</p>

[contributors-shield]: https://img.shields.io/github/contributors/akiciemir/badapple-win.svg?style=for-the-badge
[contributors-url]: https://github.com/akiciemir/badapple-win/graphs/contributors
[forks-shield]: https://img.shields.io/github/forks/akiciemir/badapple-win.svg?style=for-the-badge
[forks-url]: https://github.com/akiciemir/badapple-win/network/members
[stars-shield]: https://img.shields.io/github/stars/akiciemir/badapple-win.svg?style=for-the-badge
[stars-url]: https://github.com/akiciemir/badapple-win/stargazers
[issues-shield]: https://img.shields.io/github/issues/akiciemir/badapple-win.svg?style=for-the-badge
[issues-url]: https://github.com/akiciemir/badapple-win/issues
[license-shield]: https://img.shields.io/github/license/akiciemir/badapple-win.svg?style=for-the-badge
[license-url]: https://github.com/akiciemir/badapple-win/blob/main/LICENSE.md
[PowerShell-badge]: https://img.shields.io/badge/PowerShell-5391FE?style=for-the-badge&logo=windowsterminal&logoColor=white
[PowerShell-url]: https://learn.microsoft.com/powershell/
[Python-badge]: https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white
[Python-url]: https://www.python.org/
