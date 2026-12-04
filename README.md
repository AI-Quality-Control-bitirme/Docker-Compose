# AI Quality Control

Admin paneli, AIP ve STT servislerini tek komutla ayağa kaldırır. Servis kodu bu depoda durmaz; dört GitHub deposu alt modül olarak bağlanır.

```sh
git clone --recurse-submodules https://github.com/AI-Quality-Control-bitirme/Docker-Compose.git
cd Docker-Compose
docker compose up --build
```

Depo alt modülsüz klonlandıysa önce `git submodule update --init --recursive` çalıştırın.

Windows'ta `.gitattributes` eklenmeden önce klonlanmış bir kopyada `admin-backend` ve `stt-service` `exec /entrypoint.sh: no such file or directory` hatasıyla kapanır: Git betikleri CRLF satır sonuyla çıkarmıştır. Depoyu yeniden klonlayıp `docker compose up --build` çalıştırın.

| Servis | Adres |
| --- | --- |
| Admin Frontend | http://localhost:5173 |
| Admin Backend | http://localhost:8001/docs |
| AIP Service | http://localhost:8000/docs |
| STT Service | http://localhost:8002/docs |
| Admin PostgreSQL | localhost:5433 |
| STT PostgreSQL | localhost:5434 |

STT, AIP ile aynı `8000` portunu kullandığı için dışarıya `8002` olarak açılır. Konteynerlerin kendi arasında AIP `aip-service:8000`, STT `stt-service:8000` adresindedir.

Durdurmak için `docker compose down`. Veritabanı volume'larını da silmek için `docker compose down -v`.

Ücretli sağlayıcılar isteğe bağlıdır. `cp .env.example .env` ile `LLM_PROVIDER=gemini` veya `STT_PROVIDER=openai` seçilebilir. Varsayılanlar `fake` ve yerel `faster-whisper` modelidir.
