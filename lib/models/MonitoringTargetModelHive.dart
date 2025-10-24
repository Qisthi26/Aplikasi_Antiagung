import 'package:hive/hive.dart';

part 'MonitoringTargetModelHive.g.dart';

@HiveType(typeId: 1)
class MonitoringTargetModelHive {
  @HiveField(0)
  final String idPel;

  @HiveField(1)
  final String nama;

  @HiveField(2)
  final String alamat;

  @HiveField(3)
  final double tagihan;

  @HiveField(4)
  final String indexOrder;

  @HiveField(5)
  final double? tikorLatDil;

  @HiveField(6)
  final double? tikorLongDil;

  @HiveField(7)
  final double? tikorLatBongkar;

  @HiveField(8)
  final double? tikorLongBongkar;

  @HiveField(9)
  final String namaPekerjaan;

  @HiveField(10)
  final bool isSynced;

  MonitoringTargetModelHive({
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
    this.isSynced = false,
  });

  MonitoringTargetModelHive copyWith({
    required String idPel,
    required String nama,
    required String alamat,
    required double tagihan,
    required String indexOrder,
    required double? tikorLongDil,
    required double? tikorLatDil,
    required double? tikorLongBongkar,
    required double? tikorLatBongkar,
    required String namaPekerjaan,
    required bool? isSynced,
  }) {
    return MonitoringTargetModelHive(
      indexOrder: this.indexOrder,
      idPel: this.idPel,
      nama: this.nama,
      alamat: this.alamat,
      tagihan: this.tagihan,
      tikorLongDil: tikorLongDil ?? this.tikorLongDil,
      tikorLatDil: tikorLatDil ?? this.tikorLatDil,
      tikorLatBongkar: tikorLatBongkar ?? this.tikorLatBongkar,
      tikorLongBongkar: tikorLongBongkar ?? this.tikorLongBongkar,
      namaPekerjaan: this.namaPekerjaan,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  factory MonitoringTargetModelHive.fromMap(Map<String, dynamic> map) {
    return MonitoringTargetModelHive(
      indexOrder: map['indexOrder'],
      idPel: map['idPel'],
      nama: map['nama'],
      alamat: map['alamat'],
      tagihan: map['tagihan'],
      tikorLongDil: map['tikorLongDil'] != null
          ? double.tryParse('${map['tikorLongDil']}') ?? 0
          : 0,
      tikorLatDil: map['tikorLatDil'] != null
          ? double.tryParse('${map['tikorLatDil']}') ?? 0
          : 0,
      tikorLatBongkar: map['tikorLatBongkar'] != null
          ? double.tryParse('${map['tikorLatBongkar']}') ?? 0
          : 0,
      tikorLongBongkar: map['tikorLongBongkar'] != null
          ? double.tryParse('${map['tikorLongBongkar']}') ?? 0
          : 0,
      namaPekerjaan: map['namaPekerjaan'] ?? '',
      isSynced: map['isSynced'] == 1 || map['isSynced'] == true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "indexOrder": indexOrder,
      "idPel": idPel,
      "nama": nama,
      "alamat": alamat,
      "tagihan": tagihan,
      "tikorLongDil": tikorLongDil,
      "tikorLatDil": tikorLatDil,
      "tikorLatBongkar": tikorLatBongkar,
      "tikorLongBongkar": tikorLongBongkar,
      "namaPekerjaan": namaPekerjaan,
      "isSynced": isSynced ? 1 : 0,
    };
  }
}
