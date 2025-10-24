// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'PekerjaanPelaksanaanPhotoHive.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PekerjaanPelaksanaanPhotoHiveAdapter
    extends TypeAdapter<PekerjaanPelaksanaanPhotoHive> {
  @override
  final int typeId = 3;

  @override
  PekerjaanPelaksanaanPhotoHive read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PekerjaanPelaksanaanPhotoHive(
      idPelaksanaan: fields[0] as String,
      IdPelNometDitemukan: fields[1] as String,
      fotoBangunan: fields[2] as String?,
      fotoPengukur: fields[3] as String?,
      fotoPembatas: fields[4] as String?,
      fotoKabel: fields[5] as String?,
      isSynced: fields[6] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, PekerjaanPelaksanaanPhotoHive obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.idPelaksanaan)
      ..writeByte(1)
      ..write(obj.IdPelNometDitemukan)
      ..writeByte(2)
      ..write(obj.fotoBangunan)
      ..writeByte(3)
      ..write(obj.fotoPengukur)
      ..writeByte(4)
      ..write(obj.fotoPembatas)
      ..writeByte(5)
      ..write(obj.fotoKabel)
      ..writeByte(6)
      ..write(obj.isSynced);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PekerjaanPelaksanaanPhotoHiveAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
