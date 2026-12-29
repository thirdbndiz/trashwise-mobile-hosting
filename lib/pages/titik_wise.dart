import '../services/trashwise_api.dart';

import 'package:flutter/material.dart';
import '../services/app_language.dart';
import '../theme/trashwise_theme.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

// ============================================================
// TITIKWISE - WARNA
// ============================================================

const Color _navy = Color(0xFF102A56);
const Color _blue = Color(0xFF246BCE);
const Color _lightBlue = Color(0xFFEAF2FF);
const Color _pageBlue = Color(0xFFF5F8FD);
const Color _green = Color(0xFF239B68);
const Color _red = Color(0xFFE35D5D);
const Color _muted = Color(0xFF8491A5);

// ============================================================
// MODEL BANK SAMPAH
// ============================================================

class BankSampah {
  final int id;
  final String nama;
  final String alamat;
  final String kecamatan;
  final String deskripsi;
  final String jamOperasional;
  final String telepon;
  final double latitude;
  final double longitude;
  final bool isOpen;
  final List<String> layanan;
  final String pengelola;
  final String gambar;

  const BankSampah({
    required this.id,
    required this.nama,
    required this.alamat,
    required this.kecamatan,
    required this.deskripsi,
    required this.jamOperasional,
    required this.telepon,
    required this.latitude,
    required this.longitude,
    required this.isOpen,
    required this.layanan,
    required this.pengelola,
    this.gambar = 'assets/titikwise bank melati.jpg',
  });
}

// ============================================================
// DATA DUMMY
// Nantinya dapat diganti dengan data dari API/backend Laravel.
// ============================================================

final List<BankSampah> _bankSampahDummy = [
  BankSampah(
    id: 1,
    nama: 'Bank Sampah Melati',
    alamat: 'Jl. Sukajadi No. 120, Bandung',
    kecamatan: 'Sukajadi',
    deskripsi:
        'Bank Sampah Melati merupakan fasilitas pengelolaan sampah '
        'berbasis masyarakat yang menerima berbagai jenis sampah '
        'anorganik untuk didaur ulang.',
    jamOperasional: 'Senin - Sabtu, 08.00 - 15.00',
    telepon: '0812-3456-7890',
    latitude: -6.8875,
    longitude: 107.5967,
    isOpen: true,
    layanan: ['Setor Sampah', 'Penimbangan', 'Tabungan Sampah'],
    pengelola: 'Pengelola Bank Sampah Melati',
    gambar: 'assets/titikwise bank melati.jpg',
  ),
  BankSampah(
    id: 2,
    nama: 'Bank Sampah Bersama',
    alamat: 'Jl. Cikutra No. 45, Bandung',
    kecamatan: 'Cibeunying Kidul',
    deskripsi:
        'Bank Sampah Bersama mengajak masyarakat untuk memilah '
        'sampah dari rumah dan mengelolanya menjadi sesuatu yang bernilai.',
    jamOperasional: 'Senin - Jumat, 08.00 - 16.00',
    telepon: '0813-4567-8901',
    latitude: -6.9005,
    longitude: 107.6405,
    isOpen: true,
    layanan: ['Setor Sampah', 'Penimbangan'],
    pengelola: 'Pengelola Bank Sampah Bersama',
    gambar: 'assets/titikwise bank bersama.jpg',
  ),
  BankSampah(
    id: 3,
    nama: 'Bank Sampah Hijau Lestari',
    alamat: 'Jl. Buah Batu No. 88, Bandung',
    kecamatan: 'Buahbatu',
    deskripsi:
        'Bank Sampah Hijau Lestari menyediakan layanan pengumpulan '
        'dan pemilahan sampah anorganik untuk mendukung lingkungan '
        'yang lebih bersih.',
    jamOperasional: 'Senin - Sabtu, 09.00 - 15.00',
    telepon: '0821-5678-9012',
    latitude: -6.9502,
    longitude: 107.6308,
    isOpen: false,
    layanan: ['Setor Sampah', 'Tabungan Sampah'],
    pengelola: 'Pengelola Bank Sampah Hijau Lestari',
    gambar: 'assets/titikwise bank hijau lestari.jpg',
  ),
  BankSampah(
    id: 4,
    nama: 'Bank Sampah Citarum',
    alamat: 'Jl. Asia Afrika No. 25, Bandung',
    kecamatan: 'Regol',
    deskripsi:
        'Bank Sampah Citarum menjadi salah satu tempat bagi masyarakat '
        'untuk menyalurkan sampah terpilah agar dapat dimanfaatkan kembali.',
    jamOperasional: 'Senin - Jumat, 08.00 - 14.00',
    telepon: '0851-6789-0123',
    latitude: -6.9218,
    longitude: 107.6071,
    isOpen: true,
    layanan: ['Setor Sampah', 'Penimbangan', 'Edukasi'],
    pengelola: 'Pengelola Bank Sampah Citarum',
    gambar: 'assets/titikwise bank citarum.jpg',
  ),
  BankSampah(
    id: 5,
    nama: 'Bank Sampah Bandung Lestari',
    alamat: 'Jl. Antapani Lama No. 15, Bandung',
    kecamatan: 'Antapani',
    deskripsi:
        'Bank Sampah Bandung Lestari mendukung kegiatan pengelolaan '
        'sampah berbasis partisipasi warga di lingkungan sekitar.',
    jamOperasional: 'Senin - Sabtu, 08.00 - 15.00',
    telepon: '0877-1234-5678',
    latitude: -6.9145,
    longitude: 107.6592,
    isOpen: true,
    layanan: ['Setor Sampah', 'Penimbangan'],
    pengelola: 'Pengelola Bank Sampah Bandung Lestari',
    gambar: 'assets/titikwise bank bandung lestari.jpg',
  ),
];

// ============================================================
// FILTER
// ============================================================

enum _FilterBank {
  semua,
  terdekat,
  buka,
}

// ============================================================
// HALAMAN UTAMA TITIKWISE
// ============================================================

class TitikWisePage extends StatefulWidget {
  const TitikWisePage({super.key});

  @override
  State<TitikWisePage> createState() => _TitikWisePageState();
}

class _TitikWisePageState extends State<TitikWisePage> {
  final TextEditingController _searchController =
      TextEditingController();

  _FilterBank _filterAktif = _FilterBank.semua;
  Position? _posisiPengguna;
  bool _sedangMemuatLokasi = false;

  bool _loadingBanks=true;
  String? _bankError;
  @override
  void initState(){super.initState();_bankSampahDummy.clear();_loadBanks();}
  Future<void> _loadBanks() async {
    try {
      final rows=TWApi.rows((await TWApi.get('/titikwise/sinkron/bank-sampah'))['data']);
      final result=<BankSampah>[];
      for(final r in rows){
        final id=TWApi.number(r['id_bank_sampah_website']);
        final lat=double.tryParse('${r['latitude']}');final lng=double.tryParse('${r['longitude']}');
        if(lat==null||lng==null)continue;
        List<Map<String,dynamic>> prices=[];
        try{prices=TWApi.rows((await TWApi.get('/titikwise/sinkron/bank-sampah/$id/kategori'))['data']);}catch(_){}
        result.add(BankSampah(id:id,nama:TWApi.str(r['nama_bank_sampah']),alamat:TWApi.str(r['alamat']),
          kecamatan:TWApi.str(r['kecamatan']),deskripsi:TWApi.str(r['deskripsi']),
          jamOperasional:TWApi.str(r['jam_operasional']??r['hari_operasional'])+' '+TWApi.str(r['jam_buka'])+' - '+TWApi.str(r['jam_tutup']),
          telepon:TWApi.str(r['kontak']),latitude:lat,longitude:lng,isOpen:r['tutup_sementara']!=true && r['tutup_sementara']!=1,
          layanan:prices.map((e)=>'${e['nama_kategori']}${e['harga_per_kg']==null?'':' · Rp ${e['harga_per_kg']}/kg'}').toList(),pengelola:'Bank Sampah TrashWise',gambar:''));
      }
      // Existing backend bank records without a verified website contributor remain available as read-only locations.
      final legacy=TWApi.rows((await TWApi.get('/bank-sampah/'))['data']);
      for(final r in legacy){
        final lat=double.tryParse('${r['latitude']}'),lng=double.tryParse('${r['longitude']}');
        if(lat==null||lng==null||result.any((b)=>b.nama.toLowerCase()==TWApi.str(r['nama_bank_sampah']).toLowerCase()))continue;
        final schedules=TWApi.rows(r['jadwal']);
        result.add(BankSampah(id:-TWApi.number(r['id_bank_sampah']),nama:TWApi.str(r['nama_bank_sampah']),alamat:TWApi.str(r['alamat']),
          kecamatan:TWApi.str(r['nama_kecamatan']),deskripsi:TWApi.str(r['deskripsi']),jamOperasional:schedules.map((j)=>"${j['hari']}: ${j['tutup']==1?'Tutup':'${j['jam_buka']} - ${j['jam_tutup']}'}").join('\n'),
          telepon:TWApi.str(r['telepon_operasional']),latitude:lat,longitude:lng,isOpen:r['sedang_buka']==true,layanan:[],pengelola:'Lokasi katalog backend',gambar:''));
      }
      if(mounted)setState((){_bankSampahDummy..clear()..addAll(result);_loadingBanks=false;_bankError=null;});
    }catch(e){if(mounted)setState((){_loadingBanks=false;_bankError=e.toString();});}
  }
  Future<void> _setoran() async {
    try{
      final list=TWApi.rows((await TWApi.get('/titikwise/sinkron/setoran'))['data']);
      if(!mounted)return;
      await showModalBottomSheet<void>(context:context,showDragHandle:true,builder:(c)=>SafeArea(child:ListView(padding:const EdgeInsets.all(18),children:[
        const Text('Riwayat Setoran',style:TextStyle(fontWeight:FontWeight.bold,fontSize:22)),
        if(list.isEmpty)const ListTile(title:Text('Belum ada setoran')),
        for(final r in list)ListTile(title:Text('${r['total_weight_kg']} kg · ${r['status']}'),subtitle:Text('${r['deposited_at']} · ${r['points_awarded']??0} poin'),leading:const Icon(Icons.recycling))
      ])));
    }catch(e){if(mounted)_pesan(e.toString());}
  }
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ==========================================================
  // MENGAMBIL LOKASI PENGGUNA
  // ==========================================================

  Future<void> _ambilLokasi() async {
    setState(() => _sedangMemuatLokasi = true);

    try {
      final serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        _pesan('Aktifkan layanan lokasi pada perangkat.');
        return;
      }

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _pesan('Izin lokasi belum diberikan.');
        return;
      }

      final position = await Geolocator.getCurrentPosition();

      if (!mounted) return;

      setState(() {
        _posisiPengguna = position;
      });

      _pesan('Lokasi berhasil ditemukan.');
    } catch (e) {
      _pesan('Tidak dapat mengambil lokasi saat ini.');
    } finally {
      if (mounted) {
        setState(() => _sedangMemuatLokasi = false);
      }
    }
  }

  // ==========================================================
  // SNACKBAR
  // ==========================================================

  void _pesan(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: TText(pesan),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ==========================================================
  // MENGHITUNG JARAK BANK SAMPAH
  // ==========================================================

  double? _jarakKeBank(BankSampah bank) {
    if (_posisiPengguna == null) return null;

    return Geolocator.distanceBetween(
      _posisiPengguna!.latitude,
      _posisiPengguna!.longitude,
      bank.latitude,
      bank.longitude,
    ) / 1000;
  }

  // ==========================================================
  // FILTER DAN PENCARIAN
  // ==========================================================

  List<BankSampah> get _bankTerfilter {
    List<BankSampah> hasil = List.from(_bankSampahDummy);

    final keyword = _searchController.text.toLowerCase().trim();

    if (keyword.isNotEmpty) {
      hasil = hasil.where((bank) {
        return bank.nama.toLowerCase().contains(keyword) ||
            bank.alamat.toLowerCase().contains(keyword) ||
            bank.kecamatan.toLowerCase().contains(keyword);
      }).toList();
    }

    if (_filterAktif == _FilterBank.buka) {
      hasil = hasil.where((bank) => bank.isOpen).toList();
    }

    if (_filterAktif == _FilterBank.terdekat &&
        _posisiPengguna != null) {
      hasil.sort((a, b) {
        return _jarakKeBank(a)!.compareTo(_jarakKeBank(b)!);
      });
    }

    return hasil;
  }

  // ==========================================================
  // NAVIGASI KE DAFTAR LOKASI
  // ==========================================================

  void _bukaPeta({BankSampah? bank}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TitikWiseMapPage(
          bankTerpilih: bank,
          posisiPengguna: _posisiPengguna,
        ),
      ),
    );
  }

  // ==========================================================
  // NAVIGASI KE DETAIL
  // ==========================================================

  void _bukaDetail(BankSampah bank) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TitikWiseDetailPage(
          bank: bank,
          jarak: _jarakKeBank(bank),
        ),
      ),
    );
  }

  // ==========================================================
  // BUILD HALAMAN UTAMA
  // ==========================================================

  @override
  Widget build(BuildContext context) {
   if(_loadingBanks||_bankError!=null)return Scaffold(appBar:AppBar(title:const Text('TitikWise')),body:Center(child:_loadingBanks?const CircularProgressIndicator():Column(mainAxisSize:MainAxisSize.min,children:[Text(_bankError!),TextButton(onPressed:(){setState(()=>_loadingBanks=true);_loadBanks();},child:const Text('Coba lagi'))])));
    final daftarBank = _bankTerfilter;

    return Scaffold(
      floatingActionButton: FloatingActionButton(onPressed:_setoran,tooltip:"Riwayat setoran",child:const Icon(Icons.receipt_long_outlined)),
      backgroundColor: TW.page,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // ==================================================
            // HEADER: senada dengan halaman fitur lain (ReMarket, dll.)
            // ==================================================
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Kembali',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 38, minHeight: 40),
                    onPressed: () => Navigator.maybePop(context),
                    icon: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: TW.ink,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: TText(
                      'TitikWise',
                      style: TextStyle(
                        color: TW.ink,
                        fontSize: 23,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Material(
                    color: TW.pale,
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: 'Buka peta',
                      onPressed: () => _bukaPeta(),
                      icon: Icon(
                        Icons.map_outlined,
                        color: TW.ink,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ==================================================
            // BANNER FOTO
            // ==================================================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: SizedBox(
                  height: 280,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/bandung homepage.jpg',
                        fit: BoxFit.cover,
                        alignment: Alignment.center,
                        errorBuilder: (_, __, ___) =>
                            const ColoredBox(color: _navy),
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0x400C2947),
                              Color(0x1A0C2947),
                              Color(0x990C2947),
                              Color(0xF50C2947),
                            ],
                            stops: [0.0, 0.25, 0.55, 1.0],
                          ),
                        ),
                      ),
                      // Ringkasan jumlah bank sampah.
                      Positioned(
                        left: 16,
                        top: 16,
                        child: Row(
                          children: [
                            _HeaderStat(
                              icon: Icons.recycling_rounded,
                              value: '${_bankSampahDummy.length}',
                              label: 'Bank Sampah',
                            ),
                            const SizedBox(width: 8),
                            _HeaderStat(
                              icon: Icons.storefront_rounded,
                              value:
                                  '${_bankSampahDummy.where((b) => b.isOpen).length}',
                              label: 'Sedang Buka',
                            ),
                          ],
                        ),
                      ),
                      const Positioned(
                        left: 20,
                        right: 20,
                        bottom: 22,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TText(
                              'Temukan Bank Sampah\nTerdekat di Sekitarmu',
                              style: TextStyle(
                                color: _lightBlue,
                                fontSize: 26,
                                height: 1.2,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            SizedBox(height: 12),
                            TText(
                              'Temukan informasi dan lokasi bank sampah '
                              'terdekat beserta petunjuk arahnya.',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ==================================================
            // SEARCH + LOKASI SAYA
            // ==================================================
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: TW.surface,
                        borderRadius: BorderRadius.circular(40),
                        boxShadow: [
                          BoxShadow(
                            color: _blue.withValues(alpha: 0.10),
                            blurRadius: 14,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: tx('Cari bank sampah...'),
                          prefixIcon: Icon(Icons.search, color: TW.ink),
                          suffixIcon: _searchController.text.isEmpty
                              ? null
                              : IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                  icon: Icon(
                                    Icons.close_rounded,
                                    color: TW.muted,
                                    size: 18,
                                  ),
                                ),
                          border: InputBorder.none,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 17),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: TW.pale,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: IconButton(
                      tooltip: 'Gunakan lokasi saya',
                      onPressed: _sedangMemuatLokasi ? null : _ambilLokasi,
                      icon: _sedangMemuatLokasi
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: _navy,
                              ),
                            )
                          : Icon(Icons.my_location_rounded, color: TW.ink),
                    ),
                  ),
                ],
              ),
            ),

            // ==================================================
            // KONTEN TITIKWISE
            // ==================================================
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // JUDUL DAFTAR
                  Row(
                    children: [
                      Expanded(
                        child: TText(
                          'Bank Sampah di Bandung',
                          style: TextStyle(
                            color: TW.ink,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      TText(
                        '${daftarBank.length} lokasi',
                        style: TextStyle(
                          color: TW.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  // FILTER
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterChipWise(
                          label: 'Semua',
                          selected: _filterAktif == _FilterBank.semua,
                          onTap: () {
                            setState(() {
                              _filterAktif = _FilterBank.semua;
                            });
                          },
                        ),
                        const SizedBox(width: 8),
                        _FilterChipWise(
                          label: 'Terdekat',
                          selected:
                              _filterAktif == _FilterBank.terdekat,
                          onTap: () async {
                            if (_posisiPengguna == null) {
                              await _ambilLokasi();
                            }

                            if (!mounted) return;

                            setState(() {
                              _filterAktif = _FilterBank.terdekat;
                            });
                          },
                        ),
                        const SizedBox(width: 8),
                        _FilterChipWise(
                          label: 'Sedang Buka',
                          selected: _filterAktif == _FilterBank.buka,
                          onTap: () {
                            setState(() {
                              _filterAktif = _FilterBank.buka;
                            });
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // LOKASI PENGGUNA
                  InkWell(
                    onTap: _sedangMemuatLokasi ? null : _ambilLokasi,
                    borderRadius: BorderRadius.circular(15),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: TW.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: _posisiPengguna == null
                              ? TW.line
                              : _green.withValues(alpha: 0.35),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _navy.withValues(alpha: 0.04),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 43,
                            height: 43,
                            decoration: BoxDecoration(
                              color: _posisiPengguna == null
                                  ? TW.pale
                                  : _green.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Icon(
                              _posisiPengguna == null
                                  ? Icons.my_location_rounded
                                  : Icons.check_circle_rounded,
                              color: _posisiPengguna == null ? _blue : _green,
                              size: 21,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TText(
                                  'Gunakan Lokasi Saya',
                                  style: TextStyle(
                                    color: TW.ink,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                TText(
                                  _posisiPengguna == null
                                      ? 'Temukan bank sampah terdekat'
                                      : 'Lokasi berhasil terdeteksi',
                                  style: TextStyle(
                                    color: TW.muted,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (_sedangMemuatLokasi)
                            const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          else
                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 15,
                              color: _blue,
                            ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 19),

                  // JELAJAHI PETA
                  InkWell(
                    onTap: () => _bukaPeta(),
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      height: 150,
                      padding: const EdgeInsets.fromLTRB(19, 16, 8, 16),
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [_blue, _navy],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: _blue.withValues(alpha: 0.25),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const TText(
                                  'Jelajahi Peta',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const TText(
                                  'Lihat persebaran bank sampah dan buka '
                                  'petunjuk arah lewat Google Maps.',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 10.5,
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: TW.surface,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      TText(
                                        'Buka Peta',
                                        style: TextStyle(
                                          color: _blue,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(width: 4),
                                      Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 14,
                                        color: _blue,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Image.asset(
                            'assets/titikwise peta.png',
                            width: 128,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.map_rounded,
                              size: 55,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  // DAFTAR BANK SAMPAH
                  TText(
                    'Daftar Bank Sampah',
                    style: TextStyle(
                      color: TW.ink,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  TText(
                    'Ketuk kartu untuk melihat detail dan petunjuk arah.',
                    style: TextStyle(color: TW.muted, fontSize: 11),
                  ),

                  const SizedBox(height: 14),

                  if (daftarBank.isEmpty)
                    Center(
                      child: Padding(
                        padding: EdgeInsets.all(30),
                        child: Column(
                          children: [
                            Icon(
                              Icons.search_off_rounded,
                              size: 46,
                              color: TW.muted,
                            ),
                            SizedBox(height: 10),
                            TText(
                              'Bank sampah tidak ditemukan.',
                              style: TextStyle(color: TW.muted),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ...daftarBank.map(
                      (bank) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _BankListCard(
                          bank: bank,
                          jarak: _jarakKeBank(bank),
                          onTap: () => _bukaDetail(bank),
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
  }
}

// ============================================================
// HALAMAN DAFTAR LOKASI TITIKWISE
// Membuka Google Maps melalui aplikasi eksternal.
// ============================================================

class TitikWiseMapPage extends StatelessWidget {
  final BankSampah? bankTerpilih;
  final Position? posisiPengguna;

  const TitikWiseMapPage({
    super.key,
    this.bankTerpilih,
    this.posisiPengguna,
  });

  Future<void> _bukaMaps(
    BuildContext context,
    BankSampah bank,
  ) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1'
      '&query=${bank.latitude},${bank.longitude}',
    );

    try {
      final berhasil = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!berhasil && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: TText('Tidak dapat membuka Google Maps.'),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: TText('Terjadi kesalahan saat membuka lokasi.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final daftarBank = List<BankSampah>.from(_bankSampahDummy);

    if (bankTerpilih != null) {
      daftarBank.removeWhere(
        (bank) => bank.id == bankTerpilih!.id,
      );
      daftarBank.insert(0, bankTerpilih!);
    }

    return Scaffold(
      backgroundColor: TW.page,
      appBar: AppBar(
        backgroundColor: _navy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const TText(
          'Lokasi Bank Sampah',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TText(
            'Temukan Lokasi Bank Sampah',
            style: TextStyle(
              color: TW.ink,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          TText(
            'Pilih bank sampah untuk melihat lokasi dan petunjuk arah '
            'melalui Google Maps.',
            style: TextStyle(
              color: TW.muted,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),

          // INFORMASI
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_blue, _navy],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.location_on_rounded,
                  color: Colors.white,
                  size: 48,
                ),
                SizedBox(height: 12),
                TText(
                  'Jelajahi Lokasi TitikWise',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                TText(
                  'Temukan bank sampah di sekitar Kota Bandung dan buka '
                  'petunjuk arah langsung melalui Google Maps.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // JUDUL DAFTAR
          Row(
            children: [
              Expanded(
                child: TText(
                  'Daftar Bank Sampah',
                  style: TextStyle(
                    color: TW.ink,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              TText(
                '${daftarBank.length} lokasi',
                style: TextStyle(
                  color: TW.muted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // DAFTAR BANK SAMPAH
          ...daftarBank.map(
            (bank) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Material(
                color: TW.surface,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _bukaMaps(context, bank),
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Row(
                      children: [
                        _BankThumb(bank: bank, size: 60, radius: 14),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TText(
                                bank.nama,
                                style: TextStyle(
                                  color: TW.ink,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 5),
                              TText(
                                bank.alamat,
                                style: TextStyle(
                                  color: TW.muted,
                                  fontSize: 10,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 8),
                              _StatusPill(isOpen: bank.isOpen),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.open_in_new_rounded,
                          color: _blue,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // KETERANGAN
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: TW.pale,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: _blue,
                  size: 20,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: TText(
                    'Ketuk salah satu bank sampah untuk membuka lokasinya '
                    'melalui aplikasi Google Maps atau browser.',
                    style: TextStyle(
                      color: TW.ink,
                      fontSize: 11,
                      height: 1.5,
                    ),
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

// ============================================================
// HALAMAN DETAIL BANK SAMPAH
// ============================================================

class TitikWiseDetailPage extends StatelessWidget {
  final BankSampah bank;
  final double? jarak;

  const TitikWiseDetailPage({
    super.key,
    required this.bank,
    this.jarak,
  });

  void _pesan(BuildContext context, String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: TText(pesan),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _bukaLokasi(BuildContext context) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1'
      '&query=${bank.latitude},${bank.longitude}',
    );

    try {
      final berhasil = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!berhasil && context.mounted) {
        _pesan(context, 'Tidak dapat membuka Google Maps.');
      }
    } catch (e) {
      if (context.mounted) {
        _pesan(context, 'Terjadi kesalahan saat membuka lokasi.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TW.page,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: _navy,
            foregroundColor: Colors.white,
            title: const TText(
              'Detail Bank Sampah',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [_blue, _navy],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                // Ilustrasi bank sampah dalam bingkai, di bawah judul.
                padding: EdgeInsets.fromLTRB(
                  20,
                  MediaQuery.paddingOf(context).top + kToolbarHeight + 4,
                  20,
                  18,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.22),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: twImage(bank.gambar,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      alignment: const Alignment(0, 0.2),
                      errorBuilder: (_, __, ___) => Center(
                        child: Icon(
                          Icons.recycling_rounded,
                          size: 90,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // NAMA DAN STATUS
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TText(
                          bank.nama,
                          style: TextStyle(
                            color: TW.ink,
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      _StatusPill(isOpen: bank.isOpen),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: _blue,
                        size: 17,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: TText(
                          bank.alamat,
                          style: TextStyle(
                            color: TW.muted,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (jarak != null) ...[
                    const SizedBox(height: 8),
                    TText(
                      'Berjarak sekitar ${jarak!.toStringAsFixed(1)} km dari lokasimu',
                      style: const TextStyle(
                        color: _blue,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),

                  // DESKRIPSI
                  const _SectionHeading(
                    title: 'Tentang Bank Sampah',
                  ),
                  const SizedBox(height: 10),
                  TText(
                    bank.deskripsi,
                    style: TextStyle(
                      color: TW.muted,
                      fontSize: 13,
                      height: 1.7,
                    ),
                  ),
                  const SizedBox(height: 22),

                  // INFORMASI
                  const _SectionHeading(
                    title: 'Informasi',
                  ),
                  const SizedBox(height: 12),
                  _InfoBox(
                    icon: Icons.access_time_rounded,
                    title: 'Jam Operasional',
                    value: bank.jamOperasional,
                  ),
                  const SizedBox(height: 10),
                  _InfoBox(
                    icon: Icons.phone_outlined,
                    title: 'Nomor Telepon',
                    value: bank.telepon,
                  ),
                  const SizedBox(height: 10),
                  _InfoBox(
                    icon: Icons.location_city_outlined,
                    title: 'Kecamatan',
                    value: bank.kecamatan,
                  ),
                  const SizedBox(height: 10),
                  _InfoBox(
                    icon: Icons.person_outline_rounded,
                    title: 'Pengelola',
                    value: bank.pengelola,
                  ),
                  const SizedBox(height: 22),

                  // LAYANAN
                  const _SectionHeading(
                    title: 'Layanan Tersedia',
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: bank.layanan.map((layanan) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: TW.pale,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: TText(
                          layanan,
                          style: const TextStyle(
                            color: _blue,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 26),

                  // TOMBOL GOOGLE MAPS
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _bukaLokasi(context),
                      icon: const Icon(Icons.map_outlined),
                      label: const TText('Lihat Lokasi di Google Maps'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          vertical: 15,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// WIDGET KARTU BANK SAMPAH
// ============================================================

class _BankListCard extends StatelessWidget {
  final BankSampah bank;
  final double? jarak;
  final VoidCallback onTap;

  const _BankListCard({
    required this.bank,
    required this.onTap,
    this.jarak,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: TW.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: TW.line),
        boxShadow: [
          BoxShadow(
            color: _navy.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(11),
            child: Row(
              children: [
                _BankThumb(bank: bank, size: 96, radius: 15),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TText(
                              bank.nama,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: TW.ink,
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: TW.muted,
                            size: 20,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 13,
                            color: _blue,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: TText(
                              bank.alamat,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: TW.muted,
                                fontSize: 10.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 13,
                            color: TW.muted,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: TText(
                              bank.jamOperasional,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: TW.muted,
                                fontSize: 10.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _StatusPill(isOpen: bank.isOpen),
                          if (jarak != null)
                            _MiniPill(
                              icon: Icons.near_me_rounded,
                              label: '${jarak!.toStringAsFixed(1)} km',
                            ),
                          _MiniPill(
                            icon: Icons.layers_outlined,
                            label: '${bank.layanan.length} layanan',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// WIDGET GAMBAR BANK SAMPAH
// ============================================================

class _BankThumb extends StatelessWidget {
  final BankSampah bank;
  final double size;
  final double radius;

  const _BankThumb({
    required this.bank,
    required this.size,
    this.radius = 14,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: size,
        height: size,
        child: twImage(bank.gambar,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: TW.pale,
            child: Icon(
              Icons.recycling_rounded,
              color: _blue,
              size: size * 0.45,
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// WIDGET PIL KECIL & STATISTIK HEADER
// ============================================================

class _MiniPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MiniPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: TW.pale,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: _blue),
          const SizedBox(width: 4),
          TText(
            label,
            style: const TextStyle(
              color: _blue,
              fontSize: 9,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderStat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _HeaderStat({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 7, 12, 7),
      decoration: BoxDecoration(
        color: const Color(0xFF0C2947).withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 15, color: Colors.white),
          ),
          const SizedBox(width: 8),
          TText(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 4),
          TText(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.78),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// WIDGET FILTER CHIP
// ============================================================

class _FilterChipWise extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipWise({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: selected ? _blue : TW.surface,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: selected ? _blue : TW.line,
          ),
        ),
        child: TText(
          label,
          style: TextStyle(
            color: selected ? Colors.white : TW.muted,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

// ============================================================
// WIDGET STATUS
// ============================================================

class _StatusPill extends StatelessWidget {
  final bool isOpen;

  const _StatusPill({
    required this.isOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: isOpen
            ? _green.withValues(alpha: 0.10)
            : _red.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: isOpen ? _green : _red,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          TText(
            isOpen ? 'Sedang Buka' : 'Tutup',
            style: TextStyle(
              color: isOpen ? _green : _red,
              fontSize: 9,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// WIDGET INFORMATION BOX
// ============================================================

class _InfoBox extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoBox({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: TW.surface,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: TW.line,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: TW.pale,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              color: _blue,
              size: 19,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TText(
                  title,
                  style: TextStyle(
                    color: TW.muted,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 4),
                TText(
                  value,
                  style: TextStyle(
                    color: TW.ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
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

// ============================================================
// WIDGET SECTION HEADING
// ============================================================

class _SectionHeading extends StatelessWidget {
  final String title;

  const _SectionHeading({
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return TText(
      title,
      style: TextStyle(
        color: TW.ink,
        fontSize: 15,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
