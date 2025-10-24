// lib/pages/monitoring/InputMonitoringTarget.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../service/SharedPreferencesService.dart';
import '../../widget/LocationPickerMap.dart';
import '../../service/SyncManager.dart';
import '../../models/PekerjaanPelaksanaanModelHive.dart';

class PickedFoto {
  final XFile file;
  final String base64;
  PickedFoto(this.file, this.base64);
}

class InputMonitoringTarget extends StatefulWidget {
  final String indexOrder;
  final String idPel;
  final String nama;
  final String tagihan;
  final String alamat;
  final String namaAkunEksekusi;
  final String namaPekerjaan;
  final double? tikorLatDil;
  final double? tikorLongDil;
  final double? tikorLatBongkar;
  final double? tikorLongBongkar;

  const InputMonitoringTarget({
    super.key,
    required this.indexOrder,
    required this.idPel,
    required this.nama,
    required this.tagihan,
    required this.alamat,
    required this.namaAkunEksekusi,
    required this.namaPekerjaan,
    this.tikorLatDil,
    this.tikorLongDil,
    this.tikorLatBongkar,
    this.tikorLongBongkar,
  });

  @override
  State<InputMonitoringTarget> createState() => _InputMonitoringTargetState();
}

class _InputMonitoringTargetState extends State<InputMonitoringTarget> {
  final _formKey = GlobalKey<FormState>();
  final picker = ImagePicker();

  // form fields
  String? kondisiBangunan;
  String? kondisiKelistrikan;
  String? komitmen;
  String? statusDitemui;

  final _namaDitemui = TextEditingController();
  final _nomorKontak = TextEditingController();
  final _IdPelNometDitemukan = TextEditingController();

  // photos
  final List<PickedFoto> _fotosDitemui = [];
  final List<PickedFoto> _fotosBangunan = [];
  final List<PickedFoto> _fotosPengukur = [];
  final List<PickedFoto> _fotosPembatas = [];
  final List<PickedFoto> _fotosKabel = [];

  // location
  double? _selectedLat;
  double? _selectedLng;

  bool _isSaving = false;
  String? _loggedInUser;

  // enum lists
  final List<String> kondisiBangunanList = [
    'BERPENGHUNI',
    'LOKASI TIDAK JELAS',
    'RATA TANAH',
    'TIDAK BERPENGHUNI',
  ];
  final List<String> kondisiKelistrikanList = [
    'PASANG BARU',
    'SAMBUNGAN LAMA',
    'MENYALUR SUMBER LEGAL',
    'MENYALUR SUMBER ILEGAL',
    'TIDAK ADA ALIRAN',
    'TIDAK DIKETAHUI',
  ];
  final List<String> komitmenList = [
    'KONFIRMASI',
    'MELUNASI',
    'TIDAK DIKETAHUI',
  ];
  final List<String> statusDitemuiList = [
    'PEMILIK',
    'PENANGGUNG JAWAB',
    'PENYEWA',
    'RT',
    'SAKSI',
    'TOKOH SETEMPAT',
  ];

  DateTime _tglPelaksanaanDate = DateTime.now();
  DateTime _tglKomitmenDate = DateTime.now().add(const Duration(days: 7));

  String get tglPelaksanaan =>
      DateFormat('yyyy-MM-dd').format(_tglPelaksanaanDate);
  String get tglKomitmen => DateFormat('yyyy-MM-dd').format(_tglKomitmenDate);

  final String baseUrl = 'http://10.96.100.119/pln';

  Map<String, dynamic>? _unitData;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void dispose() {
    _namaDitemui.dispose();
    _nomorKontak.dispose();
    _IdPelNometDitemukan.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    final name = await SharedPreferencesService.getUserName();
    final unit = await SharedPreferencesService.getUnit();

    setState(() {
      _loggedInUser = name ?? widget.namaAkunEksekusi;
      _unitData = unit;
    });
  }

  String normalizeEnum(String? text) {
    if (text == null) return '';
    return text.trim().toUpperCase();
  }

  Future<void> _pickMultipleFotos(
    List<PickedFoto> targetList, {
    required bool fromCamera,
  }) async {
    if (fromCamera) {
      final XFile? picked = await picker.pickImage(source: ImageSource.camera);
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() => targetList.add(PickedFoto(picked, base64Encode(bytes))));
      }
    } else {
      final List<XFile> pickedFiles = await picker.pickMultiImage();
      for (var f in pickedFiles) {
        final bytes = await f.readAsBytes();
        setState(() => targetList.add(PickedFoto(f, base64Encode(bytes))));
      }
    }
  }

  Widget _buildImagePreview(List<PickedFoto> fotos) {
    if (fotos.isEmpty) return const SizedBox();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: fotos.asMap().entries.map((entry) {
          final i = entry.key;
          final f = entry.value;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(
                    base64Decode(f.base64),
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: GestureDetector(
                    onTap: () => setState(() => fotos.removeAt(i)),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(3),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget buildModernTextField({
    required String label,
    required IconData icon,
    TextEditingController? controller,
    TextInputType? type,
    String? hint,
    bool readOnly = false,
    VoidCallback? onTap,
    String? Function(String?)? validator,
    String? prefixText,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      onTap: onTap,
      validator: validator,
      keyboardType: type,
      decoration: InputDecoration(
        labelStyle: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w500,
        ),
        labelText: label,
        hintText: hint,
        prefixText: prefixText,
        prefixIcon: Icon(icon, color: const Color(0xFF14A0B7)),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          borderSide: BorderSide(color: Colors.black12, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF14A0B7), width: 2),
        ),
      ),
    );
  }

  Widget _buildMultiFotoPreview(String label, List<PickedFoto> fotos) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: () => _pickMultipleFotos(fotos, fromCamera: true),
              icon: const Icon(Icons.camera_alt, color: Colors.white),
              label: const Text(
                'Kamera',
                style: TextStyle(color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF14A0B7),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton.icon(
              onPressed: () => _pickMultipleFotos(fotos, fromCamera: false),
              icon: const Icon(Icons.photo_library, color: Colors.white),
              label: const Text(
                'Galeri',
                style: TextStyle(color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF14A0B7),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _buildImagePreview(fotos),
        const SizedBox(height: 12),
      ],
    );
  }

  Future<void> _pickDate(BuildContext context, bool isPelaksanaan) async {
    DateTime tempDate = isPelaksanaan ? _tglPelaksanaanDate : _tglKomitmenDate;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return SafeArea(
          child: Container(
            margin: const EdgeInsets.only(top: 300),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 12,
                  offset: Offset(0, -3),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Pilih Tanggal ${isPelaksanaan ? "Pelaksanaan" : "Komitmen"}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 8),

                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 0),
                    child: TableCalendar(
                      firstDay: DateTime(2000),
                      lastDay: DateTime(2100),
                      focusedDay: tempDate,
                      currentDay: DateTime.now(),
                      selectedDayPredicate: (day) => isSameDay(day, tempDate),
                      onDaySelected: (selectedDay, focusedDay) {
                        tempDate = selectedDay;
                      },
                      availableGestures: AvailableGestures.all,
                      headerStyle: const HeaderStyle(
                        titleCentered: true,
                        formatButtonVisible: false,
                        titleTextStyle: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        leftChevronIcon: Icon(
                          Icons.chevron_left,
                          color: Color(0xFF14A0B7),
                        ),
                        rightChevronIcon: Icon(
                          Icons.chevron_right,
                          color: Color(0xFF14A0B7),
                        ),
                      ),
                      calendarStyle: CalendarStyle(
                        todayDecoration: BoxDecoration(
                          color: const Color(0xFF14A0B7).withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        todayTextStyle: const TextStyle(
                          color: Color(0xFF14A0B7),
                          fontWeight: FontWeight.w600,
                        ),
                        selectedDecoration: const BoxDecoration(
                          color: Color(0xFF14A0B7),
                          shape: BoxShape.circle,
                        ),
                        selectedTextStyle: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                        defaultTextStyle: const TextStyle(
                          color: Colors.black87,
                        ),
                        weekendTextStyle: const TextStyle(
                          color: Colors.redAccent,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 25),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            side: const BorderSide(color: Color(0xFF14A0B7)),
                          ),
                          onPressed: () => Navigator.pop(context),
                          child: const Text(
                            'Batal',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF14A0B7),
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF14A0B7),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            setState(() {
                              if (isPelaksanaan) {
                                _tglPelaksanaanDate = tempDate;
                              } else {
                                _tglKomitmenDate = tempDate;
                              }
                            });
                            Navigator.pop(context);
                          },
                          child: const Text(
                            'Simpan',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget buildStyledDropdown({
    required String label,
    required List<String> items,
    String? value,
    String? Function(String?)? validator,
    void Function(String?)? onChanged,
  }) {
    return DropdownButtonFormField2<String>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w500,
        ),
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        prefixIcon: const Icon(
          Icons.arrow_drop_down_circle_outlined,
          color: Color(0xFF14A0B7),
        ),
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          borderSide: BorderSide(color: Colors.black12, width: 2),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          borderSide: BorderSide(color: Colors.black12, width: 2),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          borderSide: BorderSide(color: Color(0xFF14A0B7), width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      iconStyleData: const IconStyleData(
        icon: Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF14A0B7)),
        iconSize: 28,
      ),
      dropdownStyleData: DropdownStyleData(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        elevation: 4,
        maxHeight: 250,
        padding: const EdgeInsets.symmetric(vertical: 6),
      ),
      menuItemStyleData: const MenuItemStyleData(
        height: 48,
        padding: EdgeInsets.symmetric(horizontal: 16),
      ),
      style: const TextStyle(
        color: Colors.black87,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
      items: items
          .map(
            (e) => DropdownMenuItem(
              value: e,
              child: Row(children: [Text(e)]),
            ),
          )
          .toList(),
      validator: validator,
      onChanged: onChanged,
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final idPelaksanaan = DateTime.now().millisecondsSinceEpoch.toString();
      final normKondisiBangunan = normalizeEnum(kondisiBangunan);
      final normKondisiKelistrikan = kondisiBangunan == 'LOKASI TIDAK JELAS'
          ? normalizeEnum('TIDAK DIKETAHUI')
          : normalizeEnum(kondisiKelistrikan);
      final normKomitmen = kondisiBangunan == 'LOKASI TIDAK JELAS'
          ? normalizeEnum('TIDAK DIKETAHUI')
          : normalizeEnum(komitmen);
      final normStatusDitemui = normalizeEnum(statusDitemui);

      final token = await SharedPreferencesService.getToken() ?? '';
      final headers = {'Authorization': 'Bearer $token'};

      // main target request
      final uri = Uri.parse('$baseUrl/input_monitoring_target.php');
      final request = http.MultipartRequest('POST', uri);
      request.headers.addAll(headers);

      request.fields.addAll({
        'IdPelaksanaan': idPelaksanaan,
        'IndexOrder': widget.indexOrder,
        'IdPel': widget.idPel,
        'TglPelaksanaan': tglPelaksanaan,
        'KondisiBangunan': normKondisiBangunan,
        'KondisiKelistrikan': normKondisiKelistrikan,
        'Komitmen': normKomitmen,
        'TglKomitmen': tglKomitmen,
        'NamaDitemui': _namaDitemui.text,
        'StatusDitemui': normStatusDitemui,
        'NomorKontakDitemui': _nomorKontak.text.trim().isEmpty
            ? ''
            : '+62${_nomorKontak.text.trim()}',
        'LongitudePelaksanaan': (_selectedLng ?? 0.0).toString(),
        'LatitudePelaksanaan': (_selectedLat ?? 0.0).toString(),
        'NamaAkunEksekusi': _loggedInUser ?? '',
      });

      if (_fotosDitemui.isNotEmpty) {
        final firstFoto = _fotosDitemui.first;
        request.files.add(
          await http.MultipartFile.fromPath(
            'FotoDitemui',
            firstFoto.file.path,
            filename: firstFoto.file.name,
          ),
        );
      }

      final streamedResp = await request.send();
      final respBody = await streamedResp.stream.bytesToString();
      final bodyJson = jsonDecode(respBody);

      if (streamedResp.statusCode != 200 || bodyJson['success'] != true) {
        final debug = bodyJson['debug'] ?? bodyJson['message'] ?? 'Unknown';
        throw Exception('Gagal insert data: $debug');
      }

      final serverIdPelaksanaan = bodyJson['IdPelaksanaan'] ?? idPelaksanaan;

      // Upload aliran photos
      final needUploadAliran =
          _fotosBangunan.isNotEmpty ||
          _fotosPengukur.isNotEmpty ||
          _fotosPembatas.isNotEmpty ||
          _fotosKabel.isNotEmpty ||
          _IdPelNometDitemukan.text.trim().isNotEmpty;

      if (needUploadAliran) {
        final uri2 = Uri.parse(
          '$baseUrl/pekerjaan_pelaksanaan_sambungan_aliran.php',
        );
        final req2 = http.MultipartRequest('POST', uri2);
        req2.headers.addAll(headers);
        req2.fields['IdPelaksanaan'] = serverIdPelaksanaan.toString();
        req2.fields['IdPelNometDitemukan'] = _IdPelNometDitemukan.text.trim();

        for (var f in _fotosBangunan) {
          req2.files.add(
            await http.MultipartFile.fromPath('FotoBangunan[]', f.file.path),
          );
        }
        for (var f in _fotosPengukur) {
          req2.files.add(
            await http.MultipartFile.fromPath('FotoPengukur[]', f.file.path),
          );
        }
        for (var f in _fotosPembatas) {
          req2.files.add(
            await http.MultipartFile.fromPath('FotoPembatas[]', f.file.path),
          );
        }
        for (var f in _fotosKabel) {
          req2.files.add(
            await http.MultipartFile.fromPath('FotoKabel[]', f.file.path),
          );
        }

        await req2.send(); // ignore response for now
      }

      // Save offline
      await SyncManager.insertPekerjaan(
        PekerjaanPelaksanaanModelHive(
          localId: idPelaksanaan,
          indexOrder: widget.indexOrder,
          idPel: widget.idPel,
          tglPelaksanaan: tglPelaksanaan,
          kondisiBangunan: normKondisiBangunan,
          kondisiKelistrikan: normKondisiKelistrikan,
          komitmen: normKomitmen,
          tglKomitmen: tglKomitmen,
          namaDitemui: _namaDitemui.text,
          statusDitemui: normStatusDitemui,
          nomorKontakDitemui: _nomorKontak.text.trim().isEmpty
              ? ''
              : '+62${_nomorKontak.text.trim()}',
          fotoDitemuiPath: _fotosDitemui.map((f) => f.base64).join('|'),
          longitudePelaksanaan: _selectedLng?.toString() ?? '',
          latitudePelaksanaan: _selectedLat?.toString() ?? '',
          namaAkunEksekusi: _loggedInUser ?? '',
          statusSync: 'SUDAH SYNC',
        ),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Data berhasil disimpan & diupload')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('❌ Gagal submit: $e')));
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final safeKondisiKel = kondisiKelistrikan;
    final tampilFotoAliran =
        safeKondisiKel != null &&
        safeKondisiKel != 'TIDAK ADA ALIRAN' &&
        safeKondisiKel != 'TIDAK DIKETAHUI';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Input Monitoring - ${widget.nama}'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Header
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13),
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.24),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 🔹 Header Biru
                      Container(
                        margin: const EdgeInsets.fromLTRB(5, 5, 5, 0),
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(10),
                            topRight: Radius.circular(10),
                          ),
                          gradient: LinearGradient(
                            colors: [Color(0xFF14A0B7), Color(0xFF138097)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Stack(
                          children: [
                            // Ikon petir di kanan atas
                            Positioned(
                              right: -60,
                              top: -30,
                              child: Icon(
                                Icons.flash_on_rounded,
                                size: 150,
                                color: Colors.yellow.shade400,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(14),
                              child:
                                  // Teks info pelanggan
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Index Order: ${widget.indexOrder}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'ID Pelanggan: ${widget.idPel}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Text(
                                        'Nama: ${widget.nama}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Text(
                                        'Alamat: ${widget.alamat}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ],
                                  ),
                            ),
                          ],
                        ),
                      ),

                      // divider
                      Container(
                        margin: const EdgeInsets.fromLTRB(5, 0, 5, 0),
                        width: double.infinity,
                        color: const Color(0xFF267B93),
                        height: 13,
                      ),

                      // 🔸 Tagihan
                      Container(
                        margin: const EdgeInsets.fromLTRB(5, 0, 5, 0),
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(10),
                            bottomRight: Radius.circular(10),
                          ),
                        ),
                        child: Text(
                          'Tagihan: ${widget.tagihan}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black54,
                          ),
                        ),
                      ),

                      // 🔻 ExpansionTile di bawah
                      Theme(
                        data: Theme.of(
                          context,
                        ).copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          initiallyExpanded: true,
                          iconColor: const Color(0xFF267B93),
                          collapsedIconColor: const Color(0xFF267B93),
                          title: Text(
                            'Info Petugas',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Colors.black54,
                              fontSize: 16,
                            ),
                          ),

                          controlAffinity: ListTileControlAffinity.leading,
                          tilePadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                          ),
                          childrenPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Column(
                                spacing: 4,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Unit: ${_unitData != null ? (_unitData!['upi']) : 'Memuat...'} /${_unitData != null ? (_unitData!['ap']) : 'Memuat...'} / ${_unitData != null ? (_unitData!['up']) : 'Memuat...'}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: Colors.black54,
                                    ),
                                  ),
                                  Text(
                                    'Nama: ${widget.namaAkunEksekusi}',
                                    style: TextStyle(
                                      color: Colors.black54,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    'Pekerjaan: ${widget.namaPekerjaan}',
                                    style: TextStyle(
                                      color: Colors.black54,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    'Tanggal Pelaksanaan: $tglPelaksanaan',
                                    style: TextStyle(
                                      color: Colors.black54,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Kondisi Bangunan
              const SizedBox(height: 15),
              buildStyledDropdown(
                label: 'Kondisi Bangunan',
                items: kondisiBangunanList,
                value: kondisiBangunan,
                validator: (v) => v == null ? 'Pilih kondisi bangunan' : null,
                onChanged: (v) {
                  setState(() {
                    kondisiBangunan = v;
                    if (v == 'LOKASI TIDAK JELAS') {
                      kondisiKelistrikan = 'TIDAK DIKETAHUI';
                      komitmen = 'TIDAK DIKETAHUI';
                    }
                  });
                },
              ),
              const SizedBox(height: 12),

              buildStyledDropdown(
                label: 'Kondisi Kelistrikan',
                items: kondisiKelistrikanList,
                value: kondisiKelistrikan,
                validator: (v) {
                  if (kondisiBangunan != 'LOKASI TIDAK JELAS' &&
                      (v == null || v.isEmpty)) {
                    return 'Pilih kondisi kelistrikan';
                  }
                  return null;
                },
                onChanged: kondisiBangunan == 'LOKASI TIDAK JELAS'
                    ? null
                    : (v) => setState(() => kondisiKelistrikan = v),
              ),
              const SizedBox(height: 18),

              if (tampilFotoAliran) ...[
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '📷 Foto Aliran (4 bagian)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                const SizedBox(height: 6),
                buildModernTextField(
                  label: 'ID Nomet Ditemukan',
                  icon: Icons.confirmation_number_rounded,
                  controller: _IdPelNometDitemukan,
                  validator: (v) {
                    if (tampilFotoAliran && (v == null || v.trim().isEmpty)) {
                      return 'Wajib diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                _buildMultiFotoPreview('Foto Bangunan', _fotosBangunan),
                _buildMultiFotoPreview('Foto Pengukur', _fotosPengukur),
                _buildMultiFotoPreview('Foto Pembatas', _fotosPembatas),
                _buildMultiFotoPreview('Foto Kabel', _fotosKabel),
              ],

              buildStyledDropdown(
                label: 'Komitmen',
                items: komitmenList,
                value: komitmen,
                onChanged: kondisiBangunan == 'LOKASI TIDAK JELAS'
                    ? null
                    : (v) => setState(() => komitmen = v),
              ),
              const SizedBox(height: 18),

              Row(
                children: const [
                  Text(
                    'Tanggal Komitmen',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  SizedBox(width: 8),
                  Text(
                    '*7 Hari Pengerjaan',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: () => _pickDate(context, false),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.black12, width: 2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('dd MMMM, yyyy').format(_tglKomitmenDate),
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black87,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Icon(
                        Icons.calendar_month_rounded,
                        color: Color(0xFF14A0B7),
                        size: 24,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              buildStyledDropdown(
                label: 'Status Ditemui',
                items: statusDitemuiList,
                value: statusDitemui,
                onChanged: (v) => setState(() => statusDitemui = v),
              ),
              const SizedBox(height: 12),

              buildModernTextField(
                label: 'Nama Ditemui',
                icon: Icons.person_rounded,
                controller: _namaDitemui,
              ),
              const SizedBox(height: 12),

              buildModernTextField(
                label: 'Nomor Kontak Ditemui',
                icon: Icons.phone_rounded,
                controller: _nomorKontak,
                prefixText: '+62 ',
                type: TextInputType.phone,
              ),
              const SizedBox(height: 18),

              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '📷 Foto Ditemui',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
              ),
              const SizedBox(height: 6),

              // Ditemui photos
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: () =>
                        _pickMultipleFotos(_fotosDitemui, fromCamera: true),
                    icon: const Icon(Icons.camera_alt, color: Colors.white),
                    label: const Text(
                      'Kamera',
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF14A0B7),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: () =>
                        _pickMultipleFotos(_fotosDitemui, fromCamera: false),
                    icon: const Icon(Icons.photo_library, color: Colors.white),
                    label: const Text(
                      'Galeri',
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF14A0B7),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              _buildImagePreview(_fotosDitemui),
              const SizedBox(height: 12),

              // Location picker
              Align(
                alignment: Alignment.centerLeft,
                child: const Text(
                  '📍 Pilih Lokasi Pelaksanaan',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
              ),
              const SizedBox(height: 6),

              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  height: 200,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black38, width: 2),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        "lib/assets/map_placeholder.png",
                        fit: BoxFit.cover,
                      ),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: Colors.black.withOpacity(0.6),
                        ),
                      ),
                      Center(
                        child: ElevatedButton(
                          child: const Text('Pilih Lokasi'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF14A0B7),
                            foregroundColor: Colors.white,
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => LocationPickerMap(
                                  initialLat:
                                      _selectedLat ?? widget.tikorLatDil,
                                  initialLng:
                                      _selectedLng ?? widget.tikorLongDil,
                                  tikorLatDil: widget.tikorLatDil,
                                  tikorLongDil: widget.tikorLongDil,
                                  tikorLatBongkar: widget.tikorLatBongkar,
                                  tikorLongBongkar: widget.tikorLongBongkar,
                                  onLocationSelected: (lat, lng) {
                                    setState(() {
                                      _selectedLat = lat;
                                      _selectedLng = lng;
                                    });
                                  },
                                ),
                              ),
                            );
                            if (result != null) {
                              setState(() {
                                _selectedLat = result['lat'];
                                _selectedLng = result['lng'];
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              if (widget.tikorLatDil != null && widget.tikorLongDil != null)
                KoordinatCard(
                  icon: Icons.location_on_rounded,
                  title: "Koordinat Dil:",
                  koordinat: "${widget.tikorLatDil}, ${widget.tikorLongDil}",
                  color: const Color(0xFF3A7AF5), // biru
                ),

              if (widget.tikorLatBongkar != null &&
                  widget.tikorLongBongkar != null)
                KoordinatCard(
                  icon: Icons.location_on_rounded,
                  title: "Koordinat Bongkar:",
                  koordinat:
                      "${widget.tikorLatBongkar}, ${widget.tikorLongBongkar}",
                  color: const Color(0xFF35A854), // hijau
                ),

              if (_selectedLat != null && _selectedLng != null)
                KoordinatCard(
                  icon: Icons.location_on_rounded,
                  title: "Koordinat Pelaksanaan:",
                  koordinat: "$_selectedLat, $_selectedLng",
                  color: const Color(0xFFD9544F), // merah
                ),

              const SizedBox(height: 12),

              _isSaving
                  ? const Center(child: CircularProgressIndicator())
                  : SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          await _submitForm();
                        },
                        icon: const Icon(Icons.save),
                        label: const Text(
                          'Simpan Data',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E5D71),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 3,
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

class KoordinatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String koordinat;
  final Color color;

  const KoordinatCard({
    super.key,
    required this.icon,
    required this.title,
    required this.koordinat,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color, width: 1.8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  koordinat,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
