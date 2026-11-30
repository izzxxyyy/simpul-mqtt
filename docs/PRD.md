# PRD — MQTT Client (Flutter)

Tanggal: 2026-11-30 · Sumber utama: [dokumen PRD](https://claude.ai/artifact/6sGDCDukGcfssvNyqNFL2a)

## Ringkasan

Kita membangun **MQTT Client lintas platform** (Android, Windows, macOS, Linux) dari satu codebase Flutter, untuk mengelola koneksi broker, subscribe topic, serta mengirim dan memantau pesan MQTT.

**Masalah:** developer IoT dan backend butuh alat cepat untuk menguji broker dan topic. Alat yang ada sering hanya tersedia di desktop, atau di Android hanya mendukung WebSocket, sehingga pengujian di lapangan lewat HP sulit dilakukan.

**Solusi:** satu aplikasi dengan pengalaman yang sama di desktop dan HP, mendukung koneksi TCP, TLS dan WebSocket, dengan riwayat pesan yang tersimpan per koneksi.

## Tujuan, non-tujuan dan metrik

**Tujuan v1.0**

1. Pengguna bisa membuat, mengubah, menghapus dan menyambungkan koneksi broker MQTT 3.1.1 dan 5.0 lewat TCP, TLS, WS dan WSS.
2. Pengguna bisa mengelola subscription dengan warna dan alias, lalu menerima pesan secara real-time.
3. Pengguna bisa publish pesan dan melihat riwayat pesan masuk/keluar yang bisa dibersihkan.
4. Tampilan light/dark dan dua bahasa (English dan Indonesia) tersedia, dengan perilaku yang sama di Android dan desktop.

**Non-tujuan v1.0** (dipertimbangkan nanti)

- Lebih dari satu koneksi aktif sekaligus (direncanakan v1.1)
- Versi web dan iOS, serta distribusi lewat Play Store
- Sinkronisasi data antar perangkat atau akun cloud
- Dashboard grafik, scripting, dan benchmark/load test
- Broker bawaan di dalam aplikasi

**Metrik keberhasilan**

| Metrik | Target |
| --- | --- |
| Waktu dari buka app sampai terhubung ke koneksi tersimpan | < 3 detik (jaringan normal) |
| Laju pesan yang ditampilkan tanpa UI patah-patah | ≥ 200 pesan/detik, 60 fps |
| Riwayat tersimpan per koneksi tanpa penurunan performa | ≥ 10.000 pesan |
| Crash-free session | ≥ 99,5% |
| Ukuran APK (per ABI) | < 25 MB |

## Pengguna dan user stories

| Persona | Konteks | Kebutuhan utama |
| --- | --- | --- |
| Developer IoT | Membuat firmware atau device yang publish data sensor | Melihat payload yang masuk dari device dan mengirim perintah ke device |
| Backend developer | Membangun service yang memakai broker | Debug topic, QoS, retained message dan Last Will |
| Teknisi lapangan / QA | Menguji instalasi di lokasi lewat HP | Terhubung cepat ke broker, cek device online, kirim perintah tes |

**User stories**

- Sebagai developer, saya ingin menyimpan beberapa konfigurasi broker supaya tidak mengetik ulang host dan kredensial.
- Sebagai developer, saya ingin connect dan disconnect dengan satu klik serta melihat status koneksi dengan jelas.
- Sebagai developer, saya ingin subscribe ke topic dengan wildcard dan memberi warna supaya pesan dari topic berbeda mudah dibedakan.
- Sebagai developer, saya ingin memilih sebuah subscription dan hanya melihat pesan yang cocok dengan topic tersebut.
- Sebagai developer, saya ingin publish payload JSON dengan QoS dan retain tertentu, lalu melihatnya di riwayat.
- Sebagai teknisi, saya ingin memakai aplikasi yang sama di HP dengan koneksi TCP/TLS ke broker produksi.
- Sebagai pengguna, saya ingin menghapus riwayat pesan dan memilih tema gelap atau terang.

## Platform dan tech stack

Satu codebase Flutter untuk **Android 8.0+ (API 26), Windows 10+, macOS 12+ dan Linux (x64)**. Web dan iOS tidak termasuk v1.0. Android didistribusikan sebagai APK langsung, bukan lewat Play Store.

| Kebutuhan | Pilihan |
| --- | --- |
| Framework | Flutter 3.x, Dart 3 |
| Klien MQTT | `mqtt_client` (3.1.1) dan `mqtt5_client` (5.0), di balik satu interface `MqttGateway` |
| State management | Riverpod (`flutter_riverpod`, `riverpod_generator`) |
| Database | Drift (SQLite) + `sqlite3_flutter_libs` |
| Penyimpanan rahasia | `flutter_secure_storage` |
| Model data | `freezed`, `json_serializable` |
| Routing | `go_router` |
| Lokalisasi (EN/ID) | `flutter_localizations` + `intl`, file ARB (`app_en.arb`, `app_id.arb`) |
| Tema | Material 3, `ColorScheme.fromSeed`, `ThemeMode` |
| Layout adaptif | `LayoutBuilder` / `flutter_adaptive_scaffold` |
| Color picker | `flex_color_picker` |
| Pilih file sertifikat | `file_picker` |
| Window desktop | `window_manager` |
| Koneksi di background (Android) | `flutter_foreground_task` |
| Packaging | `flutter build apk --split-per-abi` (APK langsung, ditandatangani dengan keystore sendiri); `fastforge` untuk installer desktop (unsigned di v1.0) |
| Testing | `flutter_test`, `mocktail`, Mosquitto via Docker |

## Kebutuhan fungsional

Prioritas: **P0** = wajib di v1.0, **P1** = sebaiknya ada di v1.0, **P2** = rilis berikutnya.

### F1. Manajemen koneksi

Pengguna bisa menambah, mengubah, menduplikasi dan menghapus konfigurasi koneksi (P0). Import/export JSON adalah P1.

| Field | Tipe / default | Prioritas | Validasi |
| --- | --- | --- | --- |
| Name | teks | P0 | Wajib, unik |
| Protocol | `mqtt` / `mqtts` / `ws` / `wss`, default `mqtt` | P0 | Wajib |
| Host | teks | P0 | Wajib, hostname atau IP |
| Port | angka, default 1883 / 8883 / 8083 / 8084 sesuai protocol | P0 | 1–65535 |
| Path | teks, default `/mqtt` | P0 | Hanya untuk ws/wss |
| Client ID | teks, tombol generate acak | P0 | Wajib, maks 23 karakter disarankan |
| Username, Password | teks; password disimpan di secure storage | P0 | Opsional |
| Versi MQTT | 3.1.1 / 5.0, default 3.1.1 | P0 | |
| Clean session | boolean, default true | P0 | |
| Keep alive | detik, default 60 | P0 | 0–65535 |
| Connect timeout | detik, default 10 | P1 | > 0 |
| Auto reconnect, interval | boolean + detik, default on / 5 | P0 | |
| TLS: CA cert, client cert, client key | file PEM | P0 | File harus bisa dibaca |
| TLS: izinkan sertifikat tidak valid | boolean, default off | P0 | Tampilkan peringatan saat aktif |
| Last Will: topic, payload, QoS, retain | opsional | P1 | Topic tanpa wildcard |

Kriteria penerimaan:

- [ ] Menghapus koneksi meminta konfirmasi, lalu ikut menghapus subscription dan riwayat pesannya.
- [ ] Password tidak pernah tersimpan dalam database atau file export dalam bentuk teks biasa.
- [ ] Mengubah koneksi yang sedang aktif meminta pengguna reconnect agar perubahan berlaku.

### F2. Sesi koneksi

- Pengguna memilih koneksi dari daftar lalu menekan Connect atau Disconnect (P0).
- Status tampil jelas: Disconnected, Connecting, Connected, Reconnecting, Error (P0).
- Pesan error mudah dipahami, misalnya "Autentikasi gagal", "Host tidak ditemukan" atau "Sertifikat tidak valid" (P0).
- Setelah reconnect, semua subscription yang aktif di-subscribe ulang otomatis (P0).
- Hanya satu koneksi aktif pada satu waktu (P0). Connect ke koneksi lain meminta konfirmasi, lalu memutus koneksi yang sedang aktif.
- Di Android, koneksi bertahan saat aplikasi di background melalui foreground service dengan notifikasi (P1).

### F3. Manajemen subscription

| Field | Tipe / default | Prioritas | Validasi |
| --- | --- | --- | --- |
| Topic filter | teks | P0 | Wajib; `+` hanya satu level penuh, `#` hanya di akhir |
| QoS | 0 / 1 / 2, default 0 | P0 | |
| Color | warna, default diacak dari palet | P0 | |
| Alias | teks | P0 | Opsional, ditampilkan menggantikan topic |
| Aktif | boolean, default on | P0 | Mati = unsubscribe tanpa menghapus |
| Format tampilan payload | auto / text / JSON / hex / base64 | P1 | |

Kriteria penerimaan:

- [ ] Subscription bisa ditambah, diedit dan dihapus saat online maupun offline; saat online langsung subscribe atau unsubscribe ke broker.
- [ ] Subscription yang ditolak broker (SUBACK 0x80) ditandai error.
- [ ] Topic filter duplikat dalam satu koneksi ditolak.

### F4. Pesan: terima, publish dan riwayat

**Menerima (P0)**

- Setiap pesan masuk dicatat dengan: waktu, topic, payload, QoS, flag retain, arah (masuk/keluar), dan subscription yang cocok.
- Pesan diberi warna sesuai subscription yang cocok. Jika cocok dengan lebih dari satu, dipakai yang pertama.
- Saat sebuah subscription dipilih, daftar hanya menampilkan pesan yang topic-nya cocok dengan filter itu. Pilihan "Semua" menampilkan semua pesan koneksi.
- Payload JSON bisa ditampilkan dalam format rapi; payload biner ditampilkan sebagai hex.
- Daftar otomatis menggulir ke pesan terbaru, kecuali pengguna sedang menggulir ke atas.

**Publish (P0)**

- Panel berisi: topic, payload, QoS, retain, dan format payload (text / JSON / hex / base64).
- Saat subscription dipilih dan topic-nya tanpa wildcard, field topic terisi otomatis.
- Topic publish dengan wildcard ditolak. JSON yang tidak valid diberi peringatan, tapi tetap boleh dikirim.
- Pesan yang dikirim muncul di riwayat sebagai pesan keluar.
- Riwayat payload yang pernah dikirim bisa dipilih ulang (P1).

**Riwayat (P0)**

- Riwayat tersimpan per koneksi dan tetap ada setelah aplikasi ditutup.
- Tombol **Clear** menghapus riwayat untuk tampilan saat ini (semua, atau subscription terpilih), dengan konfirmasi.
- Batas maksimal pesan per koneksi bisa diatur antara 1.000 dan 100.000, default 10.000 (perkiraan 5–10 MB untuk payload JSON kecil, cukup untuk beberapa jam debugging); pesan tertua dihapus otomatis.
- Pencarian teks pada topic atau payload, filter arah masuk/keluar (P1).
- Copy payload, dan export riwayat ke JSON/CSV (P1).

### F5. Dukungan MQTT 5 (P1)

Field berikut hanya muncul jika koneksi memakai versi 5.0. Cakupannya mengikuti MQTTX ([docs](https://mqttx.app/docs/advanced)), ditambah beberapa field yang di MQTTX tidak terdokumentasi (ditandai †).

| Area | Field | Prioritas |
| --- | --- | --- |
| Koneksi | Clean Start + Session Expiry Interval (kosong = tidak pernah kedaluwarsa), Receive Maximum, Topic Alias Maximum, User Properties (baris key–value) | P1 |
| Koneksi | Request Response Information (Response Information dari CONNACK tampil di header koneksi, bisa di-copy), Request Problem Information †, Maximum Packet Size † | P1 |
| Koneksi | Authentication Method (SCRAM-SHA-1/256/512) | P2 |
| Last Will | Payload Format Indicator; Will Delay Interval †, Message Expiry †, Content Type †, Response Topic †, Correlation Data †, User Properties † | P1 |
| Subscription | Subscription Identifier, No Local, Retain as Published, Retain Handling (0/1/2), User Properties (ikon penanda di daftar) | P1 |
| Publish | Tombol **Meta** membuka kartu: User Properties, Content Type, Response Topic, Correlation Data, Payload Format Indicator; Message Expiry Interval †, Topic Alias † | P1 |
| Pesan masuk | Detail pesan menampilkan User Properties, Content Type, Response Topic, Correlation Data dan Subscription Identifier † | P1 |
| Error | Reason code + reason string dari CONNACK, SUBACK, PUBACK dan DISCONNECT † | P1 |

Kriteria penerimaan:

- [ ] Error dari broker MQTT 5 ditampilkan dengan reason code dan reason string-nya.
- [ ] User Properties bisa ditambah dan dihapus per baris di form koneksi, subscription dan publish.
- [ ] Field MQTT 5 tersembunyi otomatis saat versi koneksi 3.1.1.

### F6. Pengaturan

| Pengaturan | Pilihan / default | Prioritas |
| --- | --- | --- |
| Tema | Light / Dark / Ikuti sistem, default Ikuti sistem | P0 |
| Batas riwayat per koneksi | angka, default 10.000 | P1 |
| Format waktu | jam:menit:detik.milidetik / tanggal lengkap | P1 |
| Bahasa | English / Indonesia, default ikuti bahasa sistem (selain ID → English) | P0 |
| Auto-connect saat app dibuka | koneksi terakhir, default off | P2 |

- [ ] Perubahan tema dan bahasa langsung berlaku tanpa restart dan tetap tersimpan setelah aplikasi dibuka ulang.

## Kebutuhan non-fungsional

| Area | Kebutuhan |
| --- | --- |
| Performa | Pesan masuk ditulis ke database secara batch (setiap ~200 ms); daftar pesan memakai `ListView.builder`; UI tetap 60 fps pada 200 pesan/detik |
| Batas payload | Payload > 256 KB disimpan, tapi tampilannya dipotong dengan tombol "Tampilkan semua" |
| Keamanan | Password dan private key di secure storage OS; tidak ada data yang dikirim ke server pihak ketiga; tidak ada log password |
| Keandalan | Kegagalan koneksi tidak membuat app crash; auto reconnect dengan jeda bertahap (5 s, maks 60 s) |
| Penyimpanan | Data lokal saja (SQLite); migrasi skema terkelola lewat Drift |
| Aksesibilitas | Kontras teks memenuhi WCAG AA di kedua tema; target sentuh ≥ 48 dp di Android; navigasi keyboard dan shortcut di desktop |
| Privasi | Tanpa analitik/telemetri di v1.0 |
| Kualitas kode | Unit test untuk topic matcher, validasi form dan payload formatter; integration test terhadap Mosquitto lokal |

## UX dan layout

Layout menyesuaikan lebar layar: **≥ 900 px** memakai tiga panel berdampingan, **< 900 px** (HP) memakai navigasi bertingkat.

```
┌──────────────────────────────────────────────────────────────────────────┐
│ App bar: koneksi aktif, status koneksi, tombol Settings (tema, bahasa)   │
├──────────────────┬──────────────────┬────────────────────────────────────┤
│ Connections      │ Subscriptions    │ Messages                           │
│ Daftar koneksi   │ Topic + warna +  │ Riwayat masuk/keluar, berwarna     │
│ Titik status     │ alias            │ per subscription                   │
│ Tambah/edit/hapus│ QoS, toggle aktif│ Hanya pesan yang cocok dengan      │
│ Connect /        │ Tambah/edit/hapus│ subscription terpilih              │
│ Disconnect       │ Item "Semua"     │ Cari, copy payload, Clear riwayat  │
│                  │                  ├────────────────────────────────────┤
│                  │                  │ Publish                            │
│                  │                  │ Topic, payload, QoS, retain, Kirim │
└──────────────────┴──────────────────┴────────────────────────────────────┘
```

Di desktop, memilih koneksi mengisi panel Subscriptions, dan memilih subscription memfilter panel Messages.

**Alur di Android**

1. Halaman Connections: daftar koneksi dan tombol tambah. Tekan koneksi untuk membuka detail.
2. Halaman detail koneksi: tombol Connect/Disconnect di app bar, deretan chip subscription (warna + alias) di atas, daftar pesan di tengah.
3. Panel publish menempel di bawah seperti kolom chat; bisa dibuka penuh untuk mengatur QoS, retain dan format.
4. Form koneksi dan subscription terbuka sebagai halaman penuh (HP) atau dialog (desktop).

**Prinsip UI**

- Warna subscription muncul sebagai garis tepi kiri di setiap pesan.
- Pesan keluar dan masuk dibedakan dengan ikon arah dan perataan.
- Field TLS dan Last Will disembunyikan di bagian "Advanced" yang bisa dibuka.
- Shortcut desktop: Ctrl/Cmd+Enter untuk kirim, Ctrl/Cmd+K untuk pencarian.

## Model data dan arsitektur

UI tidak pernah memanggil `mqtt_client` atau database secara langsung; semua lewat provider dan repository, supaya mudah diuji dan diganti (misalnya ke `mqtt5_client`).

```
              ┌──────────────────────────────────────────┐
              │ UI (Flutter widgets)                     │
              │ Halaman, form, daftar pesan, go_router   │
              └────────────────────┬─────────────────────┘
                                   │
              ┌────────────────────┴─────────────────────┐
              │ Providers (Riverpod)                     │
              │ Status koneksi, filter pesan, tema       │
              └────────────────────┬─────────────────────┘
                                   │
              ┌────────────────────┴─────────────────────┐
              │ Repositories dan services                │
              │ Connection, Subscription, Message,       │
              │ Settings                                 │
              └──────┬─────────────┬──────────────┬──────┘
                     │             │              │
      ┌──────────────┴───┐ ┌───────┴────────┐ ┌───┴──────────────┐
      │ MqttGateway      │ │ Drift (SQLite) │ │ Secure storage   │
      │ mqtt_client /    │ │ Konfigurasi +  │ │ Password,        │
      │ mqtt5_client     │ │ riwayat pesan  │ │ private key      │
      └────────┬─────────┘ └────────────────┘ └──────────────────┘
               │ subscribe, publish, pesan masuk
      ┌────────┴─────────┐
      │ Broker MQTT      │
      │ TCP/TLS/WS/WSS   │
      └──────────────────┘
```

Pesan masuk dari `MqttGateway` ditulis batch oleh MessageRepository ke Drift; UI membacanya lewat `watch` query sehingga riwayat dan tampilan selalu sama.

**Tabel utama (Drift)**

| Tabel | Kolom penting |
| --- | --- |
| `connections` | id, name, protocol, host, port, path, client_id, username, mqtt_version, clean_session, keep_alive, connect_timeout, auto_reconnect, reconnect_interval, tls_enabled, allow_invalid_cert, ca_cert, client_cert, will_topic, will_payload, will_qos, will_retain, sort_order, created_at, updated_at |
| `subscriptions` | id, connection_id, topic_filter, qos, color, alias, enabled, payload_format, sort_order |
| `messages` | id, connection_id, topic, payload (blob), qos, retained, direction (in/out), received_at; indeks pada (connection_id, received_at) |
| `publish_history` | id, connection_id, topic, payload, qos, retained, format, last_used_at |
| `settings` | key, value |

Password dan client key disimpan di secure storage dengan kunci `conn:<id>:password` dan `conn:<id>:client_key`, bukan di tabel.

**Struktur folder**

```
lib/
  app/            # MaterialApp, router, theme, l10n
  core/
    mqtt/         # MqttGateway + implementasi mqtt_client / mqtt5_client
    db/           # Drift database, tabel, DAO
    secure/       # wrapper flutter_secure_storage
    utils/        # topic matcher, payload formatter
  features/
    connections/  session/  subscriptions/
    messages/     publish/  settings/
  l10n/           # app_en.arb, app_id.arb
```

## Rilis, risiko dan pertanyaan terbuka

**Milestone** (berurutan; tanggal belum ditetapkan)

1. **M1 — Fondasi:** setup project Flutter, Riverpod, Drift, theme light/dark, lokalisasi EN/ID, halaman Settings.
2. **M2 — Koneksi:** CRUD koneksi, secure storage, connect/disconnect lewat TCP/TLS/WS untuk MQTT 3.1.1, status dan error.
3. **M3 — Subscription:** CRUD subscription, warna dan alias, subscribe ulang setelah reconnect.
4. **M4 — Pesan:** riwayat tersimpan, filter per subscription, panel publish, Clear.
5. **M5 — Polish v1.0:** Last Will, file sertifikat, dukungan MQTT 5 (F5), foreground service Android, pencarian, export, APK langsung dan installer desktop.
6. **v1.1:** beberapa koneksi aktif sekaligus, template payload.

**Risiko**

| Risiko | Dampak | Mitigasi |
| --- | --- | --- |
| Android memutus koneksi saat app di background | Pesan terlewat | Foreground service dengan notifikasi; dokumentasikan pengaturan optimasi baterai |
| Laju pesan tinggi membuat UI lambat | UX buruk | Batch write, batasi jumlah pesan di memori, list virtual |
| MQTT 5 memakai package terpisah | Kode ganda | Semua akses lewat interface `MqttGateway` |
| Sertifikat self-signed dan format PEM beragam | Gagal connect | Opsi "izinkan sertifikat tidak valid" + pesan error yang jelas; uji dengan Mosquitto TLS |
| Kematangan Flutter desktop di Linux | Bug khusus platform | Uji tiap milestone di ketiga OS desktop |

**Keputusan**

| Pertanyaan | Keputusan |
| --- | --- |
| MQTT 5 di v1.0 atau v1.1? | Masuk v1.0 (F5, P1) |
| Beberapa koneksi aktif sekaligus? | Tidak, v1.0 hanya satu koneksi aktif |
| Distribusi | APK langsung (bukan Play Store) |
| Batas default riwayat pesan | 10.000 pesan per koneksi, bisa diatur 1.000–100.000 |
| Bahasa | Dua bahasa sejak v1.0: English dan Indonesia |
| Code signing installer desktop | Unsigned dulu di v1.0 (pemakaian internal); ditinjau ulang jika dibagikan ke pengguna luar |

**Panduan instalasi untuk tim** (karena installer unsigned)

- **macOS:** klik kanan aplikasi → Open, atau izinkan di System Settings → Privacy & Security.
- **Windows:** saat muncul SmartScreen, klik "More info" → "Run anyway".
- **Android:** aktifkan "Install unknown apps" untuk aplikasi yang membuka APK.
