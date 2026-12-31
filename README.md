# AI Quality Control

Admin paneli, AIP, STT ve mock acente API'sini tek komutla ayağa kaldırır. Servis kodu bu depoda durmaz; beş GitHub deposu alt modül olarak bağlanır.

```sh
git clone --recurse-submodules https://github.com/AI-Quality-Control-bitirme/Docker-Compose.git
cd Docker-Compose
cp .env.example .env   # SERVICE_TOKEN değerini doldurun
docker compose up --build
```

`.env` olmadan da bütün servisler açılır, ama çağrılar değerlendirilmez.

Depo alt modülsüz klonlandıysa önce `git submodule update --init --recursive` çalıştırın.

Windows'ta `.gitattributes` eklenmeden önce klonlanmış bir kopyada `admin-backend` ve `stt-service` `exec /entrypoint.sh: no such file or directory` hatasıyla kapanır: Git betikleri CRLF satır sonuyla çıkarmıştır. Depoyu yeniden klonlayıp `docker compose up --build` çalıştırın.

| Servis | Adres |
| --- | --- |
| Admin Frontend | http://localhost:5173 |
| Admin Backend | http://localhost:8001/docs |
| AIP Service | Dışarıya açık değil |
| STT Service | Dışarıya açık değil |
| Mock OTA API | http://localhost:8003 |
| Mailpit (yerel e-posta kutusu) | http://localhost:8025 |
| Admin PostgreSQL | localhost:5433 |
| STT PostgreSQL | localhost:5434 |

AIP ve STT yalnızca konteynerlerin iç ağındadır: `aip-service:8000` ve `stt-service:8000`. AIP, `SERVICE_TOKEN` taşımayan istekleri, STT ise `STT_ADMIN_API_KEY` taşımayan istekleri reddeder; `/health` ikisinde de açıktır. Health check tanımlı servislerin durumu `docker compose ps` çıktısında `healthy` olarak görünür.

[Mock OTA konsolunda](http://localhost:8003) **Oteller** bölümünden otel, oda veya pansiyon ekleyin. Ürün ID'si otomatik atanır. İlk üç ürün Adempira İstanbul (1001), Kaz Dağları (1002) ve Hattuşa Termal (1003). Fiyat ve oda sayısı yalnızca takvimde girilir. Yeni ürünler takvim açılana kadar satışa kapalıdır. Ödeme koşulları ürün bazında tutulur.

Katalog Docker içindeki `/data/ota.sqlite3` dosyasında, `mock_ota_data` volume’unda saklanır. Eski `catalog.json` ilk açılışta içe aktarılır. Yönetim uçları yerel test için oturumsuz çalışır. 8003 yalnızca yerel makineye açılır. Çağrı yüklemek için şirket hesabı gerekir.

AIP’nin `get_availability` aracı ve Mock OTA konsolundaki teklif hesaplama (`/quote`) aynı hesaplayıcıyı kullanır. Görüşmede yıl söylenmiyorsa yükleme sırasında gerçek görüşme tarihini girin. Var olan kayıtlarda tarih kendiliğinden doldurulmaz.

Durdurmak için `docker compose down`. `docker compose down -v` veritabanlarını, yüklenen ses kayıtlarını ve Mock OTA kataloğunu da kalıcı olarak siler.

## Güncel kodu çalıştırmak

Bu depo her servisin birlikte test edilmiş bir sürümünü (pin) tutar. Servislerin `main` dalındaki son kodu çalıştırmak için pin PR'ı açmaya gerek yoktur:

```sh
git pull
git submodule update --init --remote
docker compose up --build -d
```

- `git status` servisleri değişmiş gösterir; bunları commit'e eklemeyin.
- Bir servis klasöründe kendi dalınızda çalışıyorsanız komut klasörü `main`'e geçirir. Commit'leriniz dalda kalır.
- Test edilmiş sürümlere dönmek için: `git submodule update --init`
- Pin'ler sprint sonunda ve demodan önce, bütün servisler birlikte denendikten sonra güncellenir.

## Değerlendirme ayarları

Ajan prompt'ları, rubric, kurallar ve toollar Admin veritabanındadır; AIP bunları her değerlendirmede Admin Backend'den okur. Bunun için `.env` dosyasında `SERVICE_TOKEN` (en az 32 karakter) gerekir. Token yoksa servisler açılır ama değerlendirme `503` ile başarısız olur.

Ürün, fiyat ve prosedür bilgisi şirketin online seyahat acentesi (OTA) API'sinden gelir. Adresi şirket admini panelde tool tanımında girer, yığındaki mock API için:

| Tool | Adres |
| --- | --- |
| Ürün bilgisi | `http://mock-ota-api:8003/v1/products/{product_id}` |
| Müsaitlik ve fiyat | `http://mock-ota-api:8003/v1/products/{product_id}/availability` |
| Otel bilgisi | `http://mock-ota-api:8003/v1/hotels/{hotel_id}` |
| Prosedür adımları | `http://mock-ota-api:8003/v1/procedures/{call_type}` |

AIP iç ağdaki adreslere istek atmaz; yalnızca `OTA_PRIVATE_HOSTS` içindekilere izin verir (varsayılan `mock-ota-api:8003` ve `host.docker.internal:8003`).

Eski `.env` dosyalarındaki kullanılmayan acente API anahtarları artık okunmaz.

## Ücretli sağlayıcılar

Varsayılanlar `fake` ve yerel `faster-whisper` modelidir. Bunlarla servisler açılır, kayıt yüklenir ve transkript çıkar, ama değerlendirme başarısız olur.

Yeni bir kaydı değerlendirmek için `.env` dosyasında `SERVICE_TOKEN`'a ek olarak şunlar gerekir. İkisi de dış sağlayıcıların API'leridir ve ücret çıkarabilir:

- `LLM_PROVIDER=gemini` ve `GEMINI_API_KEY`
- `STT_PROVIDER=scribe` ve `ELEVENLABS_API_KEY`. Konuşmacıları yalnızca Scribe ayırır; `local`, `openai` ve `mock` ile çıkan transkript değerlendirilemez.

## SCRUM-101 · Yerel parola sıfırlama

Alt modülleri `git submodule update --init --recursive` ile eşitleyin.
Yalnızca parola akışını denemek için aşağıdaki komutlar yeterlidir.

```sh
docker compose up -d --wait admin-db mailpit
docker compose up -d --build --no-deps admin-backend admin-frontend
```

1. http://localhost:5173 üzerinden bir test hesabı oluşturup çıkış yapın.
2. **Parolamı unuttum** ile bağlantı isteyin. Kayıtsız e-posta için aynı yanıtı görmelisiniz.
3. http://localhost:8025 adresindeki Mailpit kutusundan bağlantıyı açıp yeni parolanızı kaydedin.
4. Eski parola ve kullanılan bağlantı reddedilmeli. Yeni parolayla giriş yapın, çıkış yapıp Geri düğmesini deneyin.

Mailpit yalnızca yerel test içindir. SMTP portu dışarı açılmaz, web kutusu yalnızca
127.0.0.1 üzerinde yayınlanır. Bu kutuya erişebilen herkes test bağlantılarını okuyabilir.
Gerçek e-posta adreslerine teslim yapılmaz. Üretimde Mailpit yerine kimlik doğrulamalı
SMTP, STARTTLS ve HTTPS panel adresi yapılandırın.
