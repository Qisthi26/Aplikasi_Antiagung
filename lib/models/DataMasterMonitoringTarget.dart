class DataMaster {
  final String idPel;
  final String nama;
  final String alamat;
  final double tagihan;
  final String indexOrder;
  final double? tikorLongDil;
  final double? tikorLatDil;
  final double? tikorLongBongkar;
  final double? tikorLatBongkar;
  final String namaPekerjaan;

  DataMaster({
    required this.idPel,
    required this.nama,
    required this.alamat,
    required this.tagihan,
    required this.indexOrder,
    this.tikorLatDil,
    this.tikorLongDil,
    this.tikorLatBongkar,
    this.tikorLongBongkar,
    required this.namaPekerjaan,
  });

  factory DataMaster.fromJson(Map<String, dynamic> json) {
    return DataMaster(
      idPel: json['idPel'].toString(),
      nama: json['nama'] ?? '',
      alamat: json['alamat'] ?? '',
      tagihan: double.tryParse(json['tagihan'].toString()) ?? 0,
      indexOrder: json['indexOrder'] ?? '',
      tikorLatDil: json['tikorLatDil'] != null
          ? double.tryParse(json['tikorLatDil'].toString())
          : null,
      tikorLongDil: json['tikorLongDil'] != null
          ? double.tryParse(json['tikorLongDil'].toString())
          : null,
      tikorLatBongkar: json['tikorLatBongkar'] != null
          ? double.tryParse(json['tikorLatBongkar'].toString())
          : null,
      tikorLongBongkar: json['tikorLongBongkar'] != null
          ? double.tryParse(json['tikorLongBongkar'].toString())
          : null,
      namaPekerjaan: json['namaPekerjaan'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': idPel,
      'nama': nama,
      'alamat': alamat,
      'tagihan': tagihan,
      'indexOrder': indexOrder,
      'tikorLatDil': tikorLatDil,
      'tikorLongDil': tikorLongDil,
      'tikorLatBongkar': tikorLatBongkar,
      'tikorLongBongkar': tikorLongBongkar,
      'namaPekerjaan': namaPekerjaan,
    };
  }
}
