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
| Mock Hotel API | http://localhost:8003/docs |
| Mailpit (yerel e-posta kutusu) | http://localhost:8025 |
| Admin PostgreSQL | localhost:5433 |
| STT PostgreSQL | localhost:5434 |

AIP ve STT yalnızca konteynerlerin iç ağındadır: `aip-service:8000` ve `stt-service:8000`. AIP, `SERVICE_TOKEN` taşımayan istekleri, STT ise `STT_ADMIN_API_KEY` taşımayan istekleri reddeder; `/health` ikisinde de açıktır. Health check tanımlı servislerin durumu `docker compose ps` çıktısında `healthy` olarak görünür.

Mock Hotel API salt okunurdur ve veritabanı yoktur. Konteynerler ona `mock-hotel-api:8003` adresinden erişir. Tek servisi yenilemek için: `docker compose up --build mock-hotel-api`.

Durdurmak için `docker compose down`. Veritabanı volume'larını da silmek için `docker compose down -v`.

## Değerlendirme ayarları

Ajan prompt'ları, rubric, kurallar ve toollar Admin veritabanındadır; AIP bunları her değerlendirmede Admin Backend'den okur. Bunun için `.env` dosyasında `SERVICE_TOKEN` (en az 32 karakter) gerekir. Token yoksa servisler açılır ama değerlendirme `503` ile başarısız olur.

Ürün, fiyat ve prosedür bilgisi şirketin online seyahat acentesi (OTA) API'sinden gelir. Adresi şirket admini panelde tool tanımında girer, yığındaki mock API için:

| Tool | Adres |
| --- | --- |
| Ürün bilgisi | `http://mock-hotel-api:8003/v1/products/{product_id}` |
| Müsaitlik ve fiyat | `http://mock-hotel-api:8003/v1/products/{product_id}/availability` |
| Otel bilgisi | `http://mock-hotel-api:8003/v1/hotels/{hotel_id}` |
| Prosedür adımları | `http://mock-hotel-api:8003/v1/procedures/{call_type}` |

AIP iç ağdaki adreslere istek atmaz; yalnızca `OTA_PRIVATE_HOSTS` içindekilere izin verir (varsayılan `mock-hotel-api:8003` ve `host.docker.internal:8003`).

Eski `.env` dosyalarındaki `MOCK_HOTEL_URL` ve `HOTEL_COMPANY_NAME` artık okunmaz.

## Ücretli sağlayıcılar

Ücretli sağlayıcılar isteğe bağlıdır. `cp .env.example .env` ile `LLM_PROVIDER=gemini` veya `STT_PROVIDER=openai` seçilebilir. Varsayılanlar `fake` ve yerel `faster-whisper` modelidir.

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
