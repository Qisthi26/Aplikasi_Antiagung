// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'PekerjaanPelaksanaanModelHive.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PekerjaanPelaksanaanModelHiveAdapter
    extends TypeAdapter<PekerjaanPelaksanaanModelHive> {
  @override
  final int typeId = 2;

  @override
  PekerjaanPelaksanaanModelHive read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PekerjaanPelaksanaanModelHive(
      localId: fields[0] as String,
      indexOrder: fields[1] as String,
      idPel: fields[2] as String,
      tglPelaksanaan: fields[3] as String,
      kondisiBangunan: fields[4] as String,
      kondisiKelistrikan: fields[5] as String,
      komitmen: fields[6] as String,
      tglKomitmen: fields[7] as String,
      namaDitemui: fields[8] as String,
      statusDitemui: fields[9] as String,
      nomorKontakDitemui: fields[10] as String,
      fotoDitemuiPath: fields[11] as String,
      longitudePelaksanaan: fields[12] as String,
      latitudePelaksanaan: fields[13] as String,
      namaAkunEksekusi: fields[14] as String,
      statusSync: fields[15] as String,
      IdPelNometDitemukan: fields[16] as String?,
      fotoBangunan: fields[17] as String?,
      fotoPengukur: fields[18] as String?,
      fotoPembatas: fields[19] as String?,
      fotoKabel: fields[20] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, PekerjaanPelaksanaanModelHive obj) {
    writer
      ..writeByte(21)
      ..writeByte(0)
      ..write(obj.localId)
      ..writeByte(1)
      ..write(obj.indexOrder)
      ..writeByte(2)
      ..write(obj.idPel)
      ..writeByte(3)
      ..write(obj.tglPelaksanaan)
      ..writeByte(4)
      ..write(obj.kondisiBangunan)
      ..writeByte(5)
      ..write(obj.kondisiKelistrikan)
      ..writeByte(6)
      ..write(obj.komitmen)
      ..writeByte(7)
      ..write(obj.tglKomitmen)
      ..writeByte(8)
      ..write(obj.namaDitemui)
      ..writeByte(9)
      ..write(obj.statusDitemui)
      ..writeByte(10)
      ..write(obj.nomorKontakDitemui)
      ..writeByte(11)
      ..write(obj.fotoDitemuiPath)
      ..writeByte(12)
      ..write(obj.longitudePelaksanaan)
      ..writeByte(13)
      ..write(obj.latitudePelaksanaan)
      ..writeByte(14)
      ..write(obj.namaAkunEksekusi)
      ..writeByte(15)
      ..write(obj.statusSync)
      ..writeByte(16)
      ..write(obj.IdPelNometDitemukan)
      ..writeByte(17)
      ..write(obj.fotoBangunan)
      ..writeByte(18)
      ..write(obj.fotoPengukur)
      ..writeByte(19)
      ..write(obj.fotoPembatas)
      ..writeByte(20)
      ..write(obj.fotoKabel);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PekerjaanPelaksanaanModelHiveAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
