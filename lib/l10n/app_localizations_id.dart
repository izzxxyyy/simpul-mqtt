// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'MQTT Client';

  @override
  String get connections => 'Koneksi';

  @override
  String get subscriptions => 'Subscription';

  @override
  String get messages => 'Pesan';

  @override
  String get newConnection => 'Koneksi baru';

  @override
  String get noConnections =>
      'Belum ada koneksi. Tambahkan satu untuk memulai.';

  @override
  String get noConnectionSelected =>
      'Pilih koneksi untuk melihat subscription-nya.';

  @override
  String get noMessages => 'Pesan akan muncul di sini setelah terhubung.';

  @override
  String get settings => 'Pengaturan';

  @override
  String get theme => 'Tema';

  @override
  String get themeLight => 'Terang';

  @override
  String get themeDark => 'Gelap';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get language => 'Bahasa';

  @override
  String get languageHint => 'Default mengikuti sistem';

  @override
  String get languageSystem => 'Ikuti sistem';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageIndonesian => 'Bahasa Indonesia';

  @override
  String get historyLimit => 'Batas riwayat pesan';

  @override
  String get historyLimitHint => 'Per koneksi, 1.000–100.000';

  @override
  String get historyLimitInvalid => 'Masukkan angka antara 1.000 dan 100.000';

  @override
  String get timeFormat => 'Format waktu';

  @override
  String get timeFormatTime => 'Jam saja';

  @override
  String get timeFormatDateTime => 'Tanggal dan jam';

  @override
  String get autoConnect => 'Sambung otomatis saat dibuka';

  @override
  String get autoConnectHint => 'Menyambungkan ulang koneksi terakhir';

  @override
  String get statusDisconnected => 'Terputus';

  @override
  String get statusConnecting => 'Menyambungkan…';

  @override
  String get statusConnected => 'Terhubung';

  @override
  String get statusReconnecting => 'Menyambung ulang…';

  @override
  String get statusError => 'Gagal';

  @override
  String reconnectingIn(int seconds) {
    return 'Menyambung ulang dalam $seconds dtk';
  }

  @override
  String get connect => 'Sambungkan';

  @override
  String get disconnect => 'Putuskan';

  @override
  String get reconnect => 'Sambung ulang';

  @override
  String get cancel => 'Batal';

  @override
  String get delete => 'Hapus';

  @override
  String get edit => 'Ubah';

  @override
  String get duplicate => 'Duplikat';

  @override
  String get save => 'Simpan';

  @override
  String get moreActions => 'Aksi lainnya';

  @override
  String copyName(String name) {
    return '$name (salinan)';
  }

  @override
  String get deleteConnectionTitle => 'Hapus koneksi?';

  @override
  String deleteConnectionBody(String name) {
    return '“$name” akan dihapus beserta subscription dan riwayat pesannya.';
  }

  @override
  String get switchConnectionTitle => 'Ganti koneksi?';

  @override
  String switchConnectionBody(String current, String next) {
    return 'Hanya satu koneksi yang bisa aktif. Putuskan “$current” lalu sambungkan ke “$next”?';
  }

  @override
  String get switchAction => 'Ganti';

  @override
  String get reconnectToApply =>
      'Tersimpan. Sambung ulang agar perubahan berlaku.';

  @override
  String get editConnection => 'Ubah koneksi';

  @override
  String get sectionGeneral => 'Umum';

  @override
  String get sectionMqtt => 'MQTT';

  @override
  String get sectionTls => 'TLS / SSL';

  @override
  String get fieldName => 'Nama';

  @override
  String get fieldProtocol => 'Protokol';

  @override
  String get fieldHost => 'Host';

  @override
  String get fieldPort => 'Port';

  @override
  String get fieldPath => 'Path';

  @override
  String get fieldClientId => 'Client ID';

  @override
  String get generate => 'Buat acak';

  @override
  String get fieldUsername => 'Username';

  @override
  String get fieldPassword => 'Password';

  @override
  String get optional => 'Opsional';

  @override
  String get passwordHint => 'Disimpan di penyimpanan aman';

  @override
  String get fieldVersion => 'Versi MQTT';

  @override
  String get version5Later =>
      'Dukungan MQTT 5.0 hadir di pembaruan berikutnya.';

  @override
  String get fieldCleanSession => 'Clean session';

  @override
  String get fieldKeepAlive => 'Keep alive (dtk)';

  @override
  String get fieldConnectTimeout => 'Batas waktu connect (dtk)';

  @override
  String get fieldAutoReconnect => 'Sambung ulang otomatis';

  @override
  String get fieldReconnectInterval => 'Sambung ulang tiap (dtk)';

  @override
  String get tlsCaCert => 'Sertifikat CA';

  @override
  String get tlsClientCert => 'Sertifikat klien';

  @override
  String get tlsClientKey => 'Kunci klien';

  @override
  String get chooseFile => 'Pilih file…';

  @override
  String get removeFile => 'Hapus';

  @override
  String get fileSet => 'Terpasang';

  @override
  String get fileNotSet => 'Belum diisi';

  @override
  String get fileUnreadable => 'File itu bukan file teks PEM yang bisa dibaca.';

  @override
  String get tlsAllowInvalid =>
      'Izinkan sertifikat tidak valid atau self-signed';

  @override
  String get tlsAllowInvalidWarning =>
      'Koneksi tidak lagi terlindungi dari penyamaran. Gunakan hanya untuk broker yang kamu percaya.';

  @override
  String get tlsOnlySecure =>
      'Pengaturan TLS hanya berlaku untuk mqtts:// dan wss://.';

  @override
  String get clientIdLongWarning =>
      'Lebih dari 23 karakter; sebagian broker menolaknya.';

  @override
  String get errorRequired => 'Wajib diisi';

  @override
  String get errorDuplicateName => 'Nama ini sudah dipakai koneksi lain';

  @override
  String get errorInvalidHost =>
      'Masukkan hostname atau IP, tanpa skema atau port';

  @override
  String errorRange(int min, int max) {
    return 'Harus antara $min dan $max';
  }

  @override
  String get errorPath => 'Harus diawali /';

  @override
  String get errAuthFailed =>
      'Autentikasi gagal: username atau password salah.';

  @override
  String get errNotAuthorized => 'Tidak diizinkan oleh broker.';

  @override
  String get errIdentifierRejected => 'Broker menolak client ID.';

  @override
  String get errProtocolRejected => 'Broker tidak menerima MQTT 3.1.1.';

  @override
  String get errBrokerUnavailable => 'Broker sedang tidak tersedia.';

  @override
  String get errHostNotFound => 'Host tidak ditemukan.';

  @override
  String get errConnectionRefused => 'Koneksi ditolak. Periksa host dan port.';

  @override
  String get errTimeout => 'Koneksi melewati batas waktu.';

  @override
  String get errTlsCertificate => 'Sertifikat broker tidak valid.';

  @override
  String get errTls => 'Handshake TLS gagal.';

  @override
  String get errInvalidCertificateFile =>
      'File sertifikat atau kunci tidak bisa dipakai.';

  @override
  String get errLostConnection => 'Koneksi terputus.';

  @override
  String get errUnknown => 'Tidak bisa tersambung.';

  @override
  String get newSubscription => 'Subscription baru';

  @override
  String get editSubscription => 'Edit subscription';

  @override
  String get fieldTopic => 'Topic';

  @override
  String get topicHint => 'mis. sensors/+/temperature';

  @override
  String get fieldQos => 'QoS';

  @override
  String qosLabel(int qos) {
    return 'QoS $qos';
  }

  @override
  String get fieldAlias => 'Alias';

  @override
  String get aliasHint => 'Ditampilkan menggantikan topic';

  @override
  String get fieldColor => 'Warna';

  @override
  String get fieldPayloadFormat => 'Format payload';

  @override
  String get payloadAuto => 'Otomatis';

  @override
  String get payloadText => 'Teks';

  @override
  String get payloadJson => 'JSON';

  @override
  String get payloadHex => 'Hex';

  @override
  String get payloadBase64 => 'Base64';

  @override
  String get allMessages => 'Semua pesan';

  @override
  String get noSubscriptions =>
      'Belum ada subscription. Tambahkan topic untuk mulai menerima pesan.';

  @override
  String get subscriptionActive => 'Aktif';

  @override
  String get subscriptionPending => 'Sedang subscribe…';

  @override
  String get subscriptionRejected => 'Ditolak broker';

  @override
  String get subscriptionOfflineHint =>
      'Perubahan dikirim ke broker saat tersambung.';

  @override
  String get deleteSubscriptionTitle => 'Hapus subscription?';

  @override
  String deleteSubscriptionBody(String topic) {
    return 'Berhenti mendengarkan $topic dan hapus dari koneksi ini.';
  }

  @override
  String get errTopicWildcard =>
      '“+” dan “#” harus mengisi satu level penuh, dan “#” harus di akhir';

  @override
  String get errTopicInvalidChar => 'Topic berisi karakter yang tidak valid';

  @override
  String get errTopicTooLong => 'Topic terlalu panjang';

  @override
  String get errTopicDuplicate => 'Koneksi ini sudah subscribe ke topic ini';

  @override
  String get clear => 'Hapus';

  @override
  String get clearMessagesTitle => 'Hapus pesan?';

  @override
  String get clearAllBody =>
      'Hapus semua pesan koneksi ini. Tidak bisa dibatalkan.';

  @override
  String clearFilteredBody(String topic) {
    return 'Hapus pesan yang cocok dengan $topic. Tidak bisa dibatalkan.';
  }

  @override
  String messageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pesan',
      zero: 'Tidak ada pesan',
    );
    return '$_temp0';
  }

  @override
  String get noMessagesYet => 'Belum ada pesan.';

  @override
  String get messagesNoConnection => 'Pilih koneksi untuk melihat pesannya.';

  @override
  String get retained => 'Retained';

  @override
  String get send => 'Kirim';

  @override
  String get fieldPayload => 'Payload';

  @override
  String get retain => 'Retain';

  @override
  String get connectToPublish => 'Sambungkan dulu untuk publish';

  @override
  String get invalidJsonWarning =>
      'Bukan JSON yang valid. Akan dikirim apa adanya.';

  @override
  String get errPublishWildcard =>
      'Topic untuk publish tidak boleh berisi + atau #';

  @override
  String errPayloadInvalid(String format) {
    return 'Bukan $format yang valid';
  }

  @override
  String get publishFailed => 'Gagal publish.';

  @override
  String get sectionWill => 'Last Will';

  @override
  String get willHint =>
      'Broker akan mengirim pesan ini jika app terputus tanpa disconnect. Kosongkan topic untuk mematikannya.';

  @override
  String get fieldWillTopic => 'Topic will';

  @override
  String get fieldWillPayload => 'Payload will';

  @override
  String get errWillTopic => 'Isi topic tanpa + atau #';

  @override
  String get search => 'Cari';

  @override
  String get searchHint => 'Cari di topic atau payload';

  @override
  String get directionAll => 'Semua';

  @override
  String get directionIn => 'Masuk';

  @override
  String get directionOut => 'Keluar';

  @override
  String get copyPayload => 'Salin payload';

  @override
  String get copied => 'Disalin';

  @override
  String get exportMessages => 'Export pesan';

  @override
  String get exportAsJson => 'Export sebagai JSON';

  @override
  String get exportAsCsv => 'Export sebagai CSV';

  @override
  String savedTo(String path) {
    return 'Disimpan ke $path';
  }

  @override
  String get saveFailed => 'Gagal menyimpan file.';

  @override
  String get noMatches => 'Tidak ada pesan yang cocok.';

  @override
  String get payloadHistory => 'Pernah dikirim';

  @override
  String get payloadHistoryEmpty => 'Belum ada yang dikirim';

  @override
  String get importConnections => 'Import koneksi…';

  @override
  String get exportConnections => 'Export koneksi…';

  @override
  String importedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count koneksi diimpor',
      zero: 'Tidak ada koneksi yang diimpor',
    );
    return '$_temp0';
  }

  @override
  String importFailed(String detail) {
    return 'Gagal import: $detail';
  }

  @override
  String exportSecretsNote(String path) {
    return 'Disimpan ke $path. Password dan client key tidak disertakan.';
  }

  @override
  String get connectionsMenu => 'Import dan export';

  @override
  String get sectionMqtt5 => 'MQTT 5';

  @override
  String get fieldSessionExpiry => 'Session expiry (dtk)';

  @override
  String get sessionExpiryHint =>
      'Kosong = tidak pernah kedaluwarsa, 0 = berakhir bersama koneksi';

  @override
  String get fieldReceiveMaximum => 'Receive maximum';

  @override
  String get fieldMaximumPacketSize => 'Ukuran paket maksimal (byte)';

  @override
  String get fieldTopicAliasMaximum => 'Topic alias maksimal';

  @override
  String get fieldRequestResponseInfo => 'Minta response information';

  @override
  String get fieldRequestProblemInfo => 'Minta problem information';

  @override
  String get userProperties => 'User properties';

  @override
  String get addUserProperty => 'Tambah property';

  @override
  String get propertyName => 'Nama';

  @override
  String get propertyValue => 'Nilai';

  @override
  String get willProperties => 'Properti will (MQTT 5)';

  @override
  String get fieldPayloadFormatIndicator => 'Payload berupa teks UTF-8';

  @override
  String get fieldWillDelay => 'Jeda will (dtk)';

  @override
  String get fieldMessageExpiry => 'Kedaluwarsa pesan (dtk)';

  @override
  String get fieldContentType => 'Content type';

  @override
  String get fieldResponseTopic => 'Response topic';

  @override
  String get fieldCorrelationData => 'Correlation data';

  @override
  String get fieldTopicAlias => 'Topic alias';

  @override
  String get subscriptionOptions => 'Opsi MQTT 5';

  @override
  String get fieldSubscriptionId => 'Subscription identifier';

  @override
  String get fieldNoLocal => 'No Local: jangan terima pesan sendiri';

  @override
  String get fieldRetainAsPublished => 'Retain as Published';

  @override
  String get fieldRetainHandling => 'Retain handling';

  @override
  String get retainHandling0 => 'Kirim pesan retained saat subscribe';

  @override
  String get retainHandling1 => 'Hanya untuk subscription baru';

  @override
  String get retainHandling2 => 'Jangan kirim pesan retained';

  @override
  String get hasUserProperties => 'Punya user properties';

  @override
  String get metaButton => 'Meta';

  @override
  String get metaTooltip => 'Properti pesan MQTT 5';

  @override
  String get messageDetails => 'Detail pesan';

  @override
  String get propertySubscriptionIds => 'Subscription identifier';

  @override
  String get responseInformation => 'Response information';

  @override
  String get close => 'Tutup';

  @override
  String bgConnectedTitle(String name) {
    return 'Terhubung ke $name';
  }

  @override
  String bgReconnectingTitle(String name) {
    return 'Menyambung ulang ke $name…';
  }

  @override
  String bgConnectingTitle(String name) {
    return 'Menyambung ke $name…';
  }

  @override
  String get bgText => 'Menjaga koneksi MQTT tetap terbuka di latar belakang.';

  @override
  String get bgChannelName => 'Koneksi MQTT';

  @override
  String get toggleTheme => 'Ganti tema terang atau gelap';

  @override
  String get unfiltered => 'Tanpa filter';

  @override
  String get paused => 'Dijeda';

  @override
  String get everyTopic => 'Semua topic pada koneksi ini';

  @override
  String get pauseSubscription => 'Jeda';

  @override
  String get resumeSubscription => 'Lanjutkan';

  @override
  String get fieldFormat => 'Format';

  @override
  String get useTls =>
      'Gunakan TLS (mengganti protokol ke mqtts:// atau wss://)';

  @override
  String get saveConnection => 'Simpan koneksi';

  @override
  String get stateOn => 'aktif';

  @override
  String get stateOff => 'nonaktif';

  @override
  String get fieldVersionShort => 'Versi';

  @override
  String get fieldCleanStart => 'Clean start';

  @override
  String get subscribe => 'Subscribe';

  @override
  String get activeSubscribed => 'Aktif (ter-subscribe)';

  @override
  String get payloadDisplay => 'Tampilan payload';

  @override
  String get qosAtMostOnce => 'Paling banyak sekali';

  @override
  String get qosAtLeastOnce => 'Minimal sekali';

  @override
  String get qosExactlyOnce => 'Tepat sekali';

  @override
  String get fieldTopicFilter => 'Topic filter';

  @override
  String get topicFilterHint =>
      '+ cocok dengan satu level, # cocok dengan sisanya (hanya di akhir).';

  @override
  String get sectionMqtt5Props => 'Properti MQTT 5';

  @override
  String get propertyRemove => 'Hapus properti';

  @override
  String get disconnectToEdit => 'Putuskan dulu untuk mengedit';

  @override
  String get prettyJson => 'Rapikan JSON';

  @override
  String get showRawJson => 'Tampilkan seperti diterima';

  @override
  String get about => 'Tentang';

  @override
  String get appDescription =>
      'Klien MQTT lintas platform untuk desktop dan Android.';

  @override
  String versionLabel(String version) {
    return 'Versi $version';
  }

  @override
  String get releaseNotes => 'Catatan rilis';

  @override
  String get sourceCode => 'Kode sumber di GitHub';

  @override
  String get reportIssue => 'Laporkan masalah';

  @override
  String get openSourceLicenses => 'Lisensi open source';

  @override
  String copyrightLine(int year, String author, String license) {
    return '© $year $author · Lisensi $license';
  }

  @override
  String madeBy(String author) {
    return 'Dibuat oleh $author';
  }

  @override
  String get linkOpenFailed => 'Tautan tidak bisa dibuka.';

  @override
  String get phoneListHint =>
      'Ketuk koneksi untuk membukanya. Tekan lama untuk mengedit, menduplikasi, atau menghapus.';

  @override
  String subscriptionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subscription',
      zero: 'Belum ada subscription',
    );
    return '$_temp0';
  }

  @override
  String get compactJson => 'Jadikan JSON satu baris';
}
