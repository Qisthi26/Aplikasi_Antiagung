// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'MonitoringTargetModelHive.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MonitoringTargetModelHiveAdapter
    extends TypeAdapter<MonitoringTargetModelHive> {
  @override
  final int typeId = 1;

  @override
  MonitoringTargetModelHive read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MonitoringTargetModelHive(
      idPel: fields[0] as String,
      nama: fields[1] as String,
      alamat: fields[2] as String,
      tagihan: fields[3] as double,
      indexOrder: fields[4] as String,
      tikorLatDil: fields[5] as double?,
      tikorLongDil: fields[6] as double?,
      tikorLatBongkar: fields[7] as double?,
      tikorLongBongkar: fields[8] as double?,
      namaPekerjaan: fields[9] as String,
      isSynced: fields[10] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, MonitoringTargetModelHive obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.idPel)
      ..writeByte(1)
      ..write(obj.nama)
      ..writeByte(2)
      ..write(obj.alamat)
      ..writeByte(3)
      ..write(obj.tagihan)
      ..writeByte(4)
      ..write(obj.indexOrder)
      ..writeByte(5)
      ..write(obj.tikorLatDil)
      ..writeByte(6)
      ..write(obj.tikorLongDil)
      ..writeByte(7)
      ..write(obj.tikorLatBongkar)
      ..writeByte(8)
      ..write(obj.tikorLongBongkar)
      ..writeByte(9)
      ..write(obj.namaPekerjaan)
      ..writeByte(10)
      ..write(obj.isSynced);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MonitoringTargetModelHiveAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
