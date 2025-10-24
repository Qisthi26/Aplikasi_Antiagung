import 'package:hive/hive.dart';

part 'PekerjaanPelaksanaanModelHive.g.dart';

@HiveType(typeId: 2)
class PekerjaanPelaksanaanModelHive extends HiveObject {
  @HiveField(0)
  String localId; // ID unik lokal (bukan dari server)

  @HiveField(1)
  String indexOrder;

  @HiveField(2)
  String idPel;

  @HiveField(3)
  String tglPelaksanaan;

  @HiveField(4)
  String kondisiBangunan;

  @HiveField(5)
  String kondisiKelistrikan;

  @HiveField(6)
  String komitmen;

  @HiveField(7)
  String tglKomitmen;

  @HiveField(8)
  String namaDitemui;

  @HiveField(9)
  String statusDitemui;

  @HiveField(10)
  String nomorKontakDitemui;

  @HiveField(11)
  String fotoDitemuiPath;

  @HiveField(12)
  String longitudePelaksanaan;

  @HiveField(13)
  String latitudePelaksanaan;

  @HiveField(14)
  String namaAkunEksekusi;

  @HiveField(15)
  String statusSync; // "BELUM SYNC" atau "SUDAH SYNC"

  // 🔹 Field tambahan untuk Foto Aliran
  @HiveField(16)
  String? IdPelNometDitemukan; // ID nomet ditemukan

  @HiveField(17)
  String? fotoBangunan;

  @HiveField(18)
  String? fotoPengukur;

  @HiveField(19)
  String? fotoPembatas;

  @HiveField(20)
  String? fotoKabel;

  PekerjaanPelaksanaanModelHive({
    required this.localId,
    required this.indexOrder,
    required this.idPel,
    required this.tglPelaksanaan,
    required this.kondisiBangunan,
    required this.kondisiKelistrikan,
    required this.komitmen,
    required this.tglKomitmen,
    required this.namaDitemui,
    required this.statusDitemui,
    required this.nomorKontakDitemui,
    required this.fotoDitemuiPath,
    required this.longitudePelaksanaan,
    required this.latitudePelaksanaan,
    required this.namaAkunEksekusi,
    this.statusSync = "BELUM SYNC",

    // tambahan
    this.IdPelNometDitemukan,
    this.fotoBangunan,
    this.fotoPengukur,
    this.fotoPembatas,
    this.fotoKabel,
  });

  // ✅ Konversi ke JSON untuk dikirim ke server
  Map<String, dynamic> toJson() {
    return {
      "IndexOrder": indexOrder,
      "IdPel": idPel,
      "TglPelaksanaan": tglPelaksanaan,
      "KondisiBangunan": kondisiBangunan,
      "KondisiKelistrikan": kondisiKelistrikan,
      "Komitmen": komitmen,
      "TglKomitmen": tglKomitmen,
      "NamaDitemui": namaDitemui,
      "StatusDitemui": statusDitemui,
      "NomorKontakDitemui": nomorKontakDitemui,
      "fotoDitemui": fotoDitemuiPath,
      "LongitudePelaksanaan": longitudePelaksanaan,
      "LatitudePelaksanaan": latitudePelaksanaan,
      "NamaAkunEksekusi": namaAkunEksekusi,

      // tambahan foto aliran
      "IdPelNometDitemukan": IdPelNometDitemukan ?? '',
      "FotoBangunan": fotoBangunan ?? '',
      "FotoPengukur": fotoPengukur ?? '',
      "FotoPembatas": fotoPembatas ?? '',
      "FotoKabel": fotoKabel ?? '',
    };
  }

  // ✅ Buat dari JSON (kalau ambil dari server)
  factory PekerjaanPelaksanaanModelHive.fromJson(Map<String, dynamic> json) {
    return PekerjaanPelaksanaanModelHive(
      localId:
          json['IdPelaksanaan'] ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      indexOrder: json['IndexOrder'] ?? '',
      idPel: json['IdPel'] ?? '',
      tglPelaksanaan: json['TglPelaksanaan'] ?? '',
      kondisiBangunan: json['KondisiBangunan'] ?? '',
      kondisiKelistrikan: json['KondisiKelistrikan'] ?? '',
      komitmen: json['Komitmen'] ?? '',
      tglKomitmen: json['TglKomitmen'] ?? '',
      namaDitemui: json['NamaDitemui'] ?? '',
      statusDitemui: json['StatusDitemui'] ?? '',
      nomorKontakDitemui: json['NomorKontakDitemui'] ?? '',
      fotoDitemuiPath: json['fotoDitemui'] ?? '',
      longitudePelaksanaan: json['LongitudePelaksanaan'] ?? '',
      latitudePelaksanaan: json['LatitudePelaksanaan'] ?? '',
      namaAkunEksekusi: json['NamaAkunEksekusi'] ?? '',
      statusSync: json['StatusSync'] ?? 'SUDAH SYNC',

      // tambahan foto aliran
      IdPelNometDitemukan: json['IdPelNometDitemukan'] ?? '',
      fotoBangunan: json['FotoBangunan'] ?? '',
      fotoPengukur: json['FotoPengukur'] ?? '',
      fotoPembatas: json['FotoPembatas'] ?? '',
      fotoKabel: json['FotoKabel'] ?? '',
    );
  }
}
