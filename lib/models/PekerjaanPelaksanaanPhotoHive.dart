import 'package:hive/hive.dart';

part 'PekerjaanPelaksanaanPhotoHive.g.dart';

@HiveType(typeId: 3)
class PekerjaanPelaksanaanPhotoHive extends HiveObject {
  @HiveField(0)
  String idPelaksanaan;

  @HiveField(1)
  String IdPelNometDitemukan;

  @HiveField(2)
  String? fotoBangunan;

  @HiveField(3)
  String? fotoPengukur;

  @HiveField(4)
  String? fotoPembatas;

  @HiveField(5)
  String? fotoKabel;

  @HiveField(6)
  bool isSynced = false;

  PekerjaanPelaksanaanPhotoHive({
    required this.idPelaksanaan,
    required this.IdPelNometDitemukan,
    this.fotoBangunan,
    this.fotoPengukur,
    this.fotoPembatas,
    this.fotoKabel,
    this.isSynced = false,
  });

  Map<String, dynamic> toJson() {
    return {
      "IdPelaksanaan": idPelaksanaan,
      "IdPelNometDitemukan": IdPelNometDitemukan,
      "FotoBangunan": fotoBangunan,
      "FotoPengukur": fotoPengukur,
      "FotoPembatas": fotoPembatas,
      "FotoKabel": fotoKabel,
    };
  }

  factory PekerjaanPelaksanaanPhotoHive.fromJson(Map<String, dynamic> json) {
    return PekerjaanPelaksanaanPhotoHive(
      idPelaksanaan: json['IdPelaksanaan'] ?? '',
      IdPelNometDitemukan: json['IdPelNometDitemukan'] ?? '',
      fotoBangunan: json['FotoBangunan'],
      fotoPengukur: json['FotoPengukur'],
      fotoPembatas: json['FotoPembatas'],
      fotoKabel: json['FotoKabel'],
      isSynced: json['isSynced'] == 1 || json['isSynced'] == true,
    );
  }
}
