class MonitoringTargetModel {
  final int? id; // auto increment lokal (SQLite)
  final String indexOrder;
  final String idPel;
  final String tglPelaksanaan;
  final String kondisiBangunan;
  final String kondisiKelistrikan;
  final String komitmen;
  final String tglKomitmen;
  final String namaDitemui;
  final String statusDitemui;
  final String nomorKontakDitemui;
  final String fotoDitemui;
  final double longitudePelaksanaan;
  final double latitudePelaksanaan;
  final double? tikorLatBongkar;
  final double? tikorLongBongkar;
  final String namaAkunEksekusi;
  final bool isSynced;

  MonitoringTargetModel({
    this.id,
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
    required this.fotoDitemui,
    required this.longitudePelaksanaan,
    required this.latitudePelaksanaan,
    this.tikorLatBongkar,
    this.tikorLongBongkar,
    required this.namaAkunEksekusi,
    this.isSynced = false,
  });

  // convert class → Map (buat simpan ke SQLite)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'indexOrder': indexOrder,
      'idPel': idPel,
      'tglPelaksanaan': tglPelaksanaan,
      'kondisiBangunan': kondisiBangunan,
      'kondisiKelistrikan': kondisiKelistrikan,
      'komitmen': komitmen,
      'tglKomitmen': tglKomitmen,
      'namaDitemui': namaDitemui,
      'statusDitemui': statusDitemui,
      'nomorKontakDitemui': nomorKontakDitemui,
      'fotoDitemui': fotoDitemui,
      'longitudePelaksanaan': longitudePelaksanaan,
      'latitudePelaksanaan': latitudePelaksanaan,
      'tikorLatBongkar': tikorLatBongkar,
      'tikorLongBongkar': tikorLongBongkar,
      'namaAkunEksekusi': namaAkunEksekusi,
      'isSynced': isSynced ? 1 : 0,
    };
  }

  // convert Map → class (buat load dari SQLite)
  factory MonitoringTargetModel.fromMap(Map<String, dynamic> map) {
    return MonitoringTargetModel(
      id: map['id'] as int?,
      indexOrder: map['indexOrder'] as String,
      idPel: map['idPel'] as String,
      tglPelaksanaan: map['tglPelaksanaan'] as String,
      kondisiBangunan: map['kondisiBangunan'] as String,
      kondisiKelistrikan: map['kondisiKelistrikan'] as String,
      komitmen: map['komitmen'] as String,
      tglKomitmen: map['tglKomitmen'] as String,
      namaDitemui: map['namaDitemui'] as String,
      statusDitemui: map['statusDitemui'] as String,
      nomorKontakDitemui: map['nomorKontakDitemui'] as String,
      fotoDitemui: map['fotoDitemui'] as String,
      longitudePelaksanaan: map['longitudePelaksanaan'] is double
          ? map['longitudePelaksanaan']
          : double.parse(map['longitudePelaksanaan'].toString()),
      latitudePelaksanaan: map['latitudePelaksanaan'] is double
          ? map['latitudePelaksanaan']
          : double.parse(map['latitudePelaksanaan'].toString()),
      tikorLatBongkar: map['tikorLatBongkar'] is double
          ? map['tikorLatBongkar']
          : double.parse(map['tikorLatBongkar'].toString()),
      tikorLongBongkar: map['tikorLongBongkar'] is double
          ? map['tikorLongBongkar']
          : double.parse(map['tikorLongBongkar'].toString()),
      namaAkunEksekusi: map['namaAkunEksekusi'] as String,
      isSynced: (map['isSynced'] as int) == 1,
    );
  }
}
