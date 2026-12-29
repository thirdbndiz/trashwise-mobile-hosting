import '../services/trashwise_api.dart';
import '../services/activity_history.dart';
import '../services/app_language.dart';
import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/trashwise_theme.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

/// TrashWise - Laporan Warga
/// UI dan interaksi lokal/dummy. Data belum dikirim ke backend/database.
class LaporanWargaPage extends StatefulWidget {
  const LaporanWargaPage({super.key});

  @override
  State<LaporanWargaPage> createState() => _LaporanWargaPageState();
}

class _LaporanWargaPageState extends State<LaporanWargaPage> {
  static const navy = Color(0xFF10264F);
  static const blue = Color(0xFF176BFF);
  static const teal = Color(0xFF20C4C8);
  static const muted = Color(0xFF7184A7);
  static const bg = Color(0xFFF1F7FF);

  final List<Map<String, dynamic>> _myReports = [
    {
      'title': 'Sampah menumpuk di pinggir jalan',
      'description':
          'Terdapat tumpukan sampah di pinggir jalan yang sudah berlangsung beberapa hari. Bau cukup menyengat dan mengganggu pengguna jalan.',
      'address': 'Jl. Dipatiukur, Kec. Coblong, Bandung',
      'date': '24 Okt 2026, 16.20',
      'status': 'Proses',
      'photos': <Uint8List>[],
      'history': <String>['Laporan diterima dan sedang ditindaklanjuti.'],
      'imageAsset': 'assets/sampah menumpuk jalan.jpg',
    },
    {
      'title': 'Tempat sampah penuh',
      'description':
          'Tempat sampah di sekitar area publik sudah penuh dan sebagian sampah berserakan di sekitarnya.',
      'address': 'Jl. Gegerkalong, Kec. Sukasari, Bandung',
      'date': '28 Okt 2026, 09.12',
      'status': 'Selesai',
      'photos': <Uint8List>[],
      'history': <String>['Laporan selesai ditangani.'],
      'imageAsset': 'assets/tempat sampah penuh.jpg',
    },
    {
      'title': 'Tumpukan sampah rumah tangga',
      'description':
          'Ada tumpukan sampah rumah tangga di dekat jalan kecil dan perlu diangkut.',
      'address': 'Jl. Ciumbuleuit, Kec. Cidadap, Bandung',
      'date': '20 Okt 2026, 11.35',
      'status': 'Ditolak',
      'photos': <Uint8List>[],
      'history': <String>['Laporan tidak dapat ditindaklanjuti pada saat ini.'],
      'imageAsset': 'assets/sampah rumah tangga.jpg',
    },
  ];

  final List<Map<String, dynamic>> _communityReports = [
    {
      'title': 'Sampah menumpuk di pinggir jalan',
      'description':
          'Tumpukan sampah terlihat di tepi jalan dan mulai mengganggu pejalan kaki. Kondisi ini dilaporkan warga agar segera ditangani.',
      'address': 'Jl. Dipatiukur, Kec. Coblong',
      'date': '10 menit yang lalu',
      'status': 'Menunggu',
      'photos': <Uint8List>[],
      'imageAsset': 'assets/report_pinggir_jalan.jpg',
      'color': const Color(0xFFED5666),
      'icon': Icons.access_time_rounded,
      'reporter': 'Warga Bandung',
    },
    {
      'title': 'Tempat sampah penuh',
      'description':
          'Tempat sampah di area permukiman sudah penuh. Sampah tambahan mulai diletakkan di samping tempat sampah.',
      'address': 'Jl. Gegerkalong, Kec. Sukasari',
      'date': '1 jam yang lalu',
      'status': 'Proses',
      'photos': <Uint8List>[],
      'imageAsset': 'assets/report_tempat_penuh.jpg',
      'color': const Color(0xFFEC9C22),
      'icon': Icons.hourglass_top_rounded,
      'reporter': 'Warga Sukasari',
    },
    {
      'title': 'Sampah berserakan',
      'description':
          'Sampah berserakan di pinggir jalan setelah aktivitas warga. Perlu pembersihan agar lingkungan tetap nyaman.',
      'address': 'Jl. Setiabudi, Kec. Sukajadi',
      'date': '2 jam yang lalu',
      'status': 'Selesai',
      'photos': <Uint8List>[],
      'imageAsset': 'assets/report_berserakan.jpg',
      'color': const Color(0xFF16A77A),
      'icon': Icons.check_circle_rounded,
      'reporter': 'Warga Setiabudi',
    },
    {
      'title': 'Tumpukan sampah rumah tangga',
      'description':
          'Sampah rumah tangga menumpuk di dekat fasilitas umum. Warga berharap jadwal pengangkutan dapat dipercepat.',
      'address': 'Jl. Ciumbuleuit, Kec. Cidadap',
      'date': '1 hari yang lalu',
      'status': 'Selesai',
      'photos': <Uint8List>[],
      'imageAsset': 'assets/report_rumah_tangga.jpg',
      'color': const Color(0xFF16A77A),
      'icon': Icons.check_circle_rounded,
      'reporter': 'Warga Cidadap',
    },
    {
      'title': 'Sampah di area fasilitas umum',
      'description':
          'Sampah ditemukan di sekitar fasilitas umum. Laporan ditinjau oleh pengelola setempat.',
      'address': 'Jl. Sukabungan, Kec. Sukajadi',
      'date': '2 hari yang lalu',
      'status': 'Ditolak',
      'photos': <Uint8List>[],
      'imageAsset': 'assets/report_fasilitas_umum.jpg',
      'color': const Color(0xFFED5666),
      'icon': Icons.cancel_rounded,
      'reporter': 'Warga Sukajadi',
    },
    {
      'title': 'Pembuangan sampah besar',
      'description':
          'Barang berukuran besar diletakkan di tepi jalan dan membutuhkan penanganan khusus.',
      'address': 'Jl. Sarijadi, Kec. Sukasari',
      'date': '3 hari yang lalu',
      'status': 'Ditolak',
      'photos': <Uint8List>[],
      'imageAsset': 'assets/report_sampah_besar.jpg',
      'color': const Color(0xFFED5666),
      'icon': Icons.cancel_rounded,
      'reporter': 'Warga Sarijadi',
    },
  ];

  bool loading=true;
  String? loadError;
  @override
  void initState(){super.initState();_myReports.clear();_communityReports.clear();_loadReports();}
  Map<String,dynamic> _mapReport(Map<String,dynamic> r) {
    final status=switch(r['status_laporan']){'diproses'||'terverifikasi'=>'Proses','selesai'=>'Selesai','ditolak'=>'Ditolak',_=>'Menunggu'};
    final photos=TWApi.rows(r['foto']);
    final notes=[...TWApi.rows(r['riwayat_status']),...TWApi.rows(r['tanggapan_admin'])];
    return {'id':r['id_laporan'],'title':TWApi.str(r['judul_laporan']),'description':TWApi.str(r['deskripsi']),
      'address':TWApi.str(r['alamat_lokasi']),'date':TWApi.str(r['dibuat_pada']).replaceFirst('T',' '),'status':status,
      'latitude':r['latitude'],'longitude':r['longitude'],'photos':<Uint8List>[],
      'remotePhotos':photos,'imageAsset':photos.isEmpty?null:TWApi.media(TWApi.str(photos.first['url_foto'])),
      'history':notes.map((n)=>'${TWApi.str(n['status_laporan']??n['status_baru'])} ${TWApi.str(n['catatan'])}'.trim()).toList(),
      'reporter':TWApi.str(r['nama_pelapor']??r['nama_pengguna']??r['name'],'Warga Bandung'),
      'color':status=='Selesai'?const Color(0xFF16A77A):const Color(0xFFEC9C22),'icon':Icons.access_time_rounded};
  }
  Future<void> _loadReports() async{
    try {
      final mine=TWApi.rows((await TWApi.get('/laporan/saya'))['data']).map(_mapReport).toList();
      final all=TWApi.rows((await TWApi.get('/laporan/komunitas'))['data']).map(_mapReport).toList();
      if(mounted)setState((){_myReports..clear()..addAll(mine);_communityReports..clear()..addAll(all);loading=false;loadError=null;});
    }catch(e){if(mounted)setState((){loading=false;loadError=e.toString();});}
  }
  void _toast(String message){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(message)));}
  void _openCreateReport() async {
    final result=await Navigator.push<Map<String,dynamic>>(context,MaterialPageRoute(builder:(_)=>const BuatLaporanPage()));
    if(result!=null){await _loadReports();HistoryCubit.instance.refresh();_toast('Laporan terkirim ke admin.');}
  }
  Future<void> _detail(Map<String,dynamic> report) async {
    final data=TWApi.map((await TWApi.get('/laporan/${report['id']}'))['data']);
    report.addAll(_mapReport(data));
    final photos=<Uint8List>[];final ids=<int>[];
    for(final f in TWApi.rows(data['foto'])){
      try{
        final resp=await http.get(Uri.parse(TWApi.media(TWApi.str(f['url_foto'])))).timeout(const Duration(seconds:8));
        if(resp.statusCode==200){photos.add(resp.bodyBytes);ids.add(TWApi.number(f['id_foto_laporan']));}
      }catch(_){}
    }
    report['photos']=photos;report['photoIds']=ids;
    if(photos.isNotEmpty)report['imageAsset']=null;
  }
  void _openReportDetail(Map<String,dynamic> report,{required bool isMine}) async {
    try{await _detail(report);}catch(e){_toast(e.toString());return;}
    if(!mounted)return;
    await Navigator.push<bool>(context,MaterialPageRoute(builder:(_)=>DetailLaporanPage(report:report,isMine:isMine,
      onEdit:isMine?()async{
        final updated=await Navigator.push<Map<String,dynamic>>(context,MaterialPageRoute(builder:(_)=>BuatLaporanPage(existingReport:report)));
        if(updated!=null){await _detail(report);await _loadReports();HistoryCubit.instance.refresh();}
      }:null,
      onDelete:isMine?()async{
        try{await TWApi.delete('/laporan/${report['id']}');if(mounted)Navigator.pop(context,true);}
        catch(e){_toast(e.toString());}
      }:null)));
    await _loadReports();HistoryCubit.instance.refresh();
  }

  int _countStatus(List<Map<String, dynamic>> list, String status) =>
      list.where((r) => r['status'] == status).length;

  void _openCommunityList() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LaporanWargaLainnyaPage(
          reports: _communityReports,
          onOpen: (report) => _openReportDetail(report, isMine: false),
        ),
      ),
    );
  }

  void _openMyReports() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LaporanSayaPage(
          reports: _myReports,
          onOpen: (report) => _openReportDetail(report, isMine: true),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
   if(loading || loadError!=null)return Scaffold(appBar:AppBar(title:const Text('Laporan Warga')),body:Center(child:loading?const CircularProgressIndicator():Column(mainAxisSize:MainAxisSize.min,children:[Text(loadError!),TextButton(onPressed:(){setState(()=>loading=true);_loadReports();},child:const Text('Coba lagi'))])));
    final latest = _communityReports.take(5).toList();
    return Scaffold(
      backgroundColor: TW.page,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // HEADER
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Row(
                  children: [
                    _backButton(context),
                    const SizedBox(width: 6),
                    Expanded(
                      child: TText(
                        'Laporan Warga',
                        style: TextStyle(
                          color: TW.ink,
                          fontSize: 23,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    _RoundIconButton(
                      icon: Icons.search_rounded,
                      tooltip: 'Cari laporan',
                      onTap: () => showSearch(
                        context: context,
                        delegate: _ReportSearchDelegate(
                          reports: [..._communityReports, ..._myReports],
                          onSelect: (report) => _openReportDetail(
                            report,
                            isMine: _myReports.contains(report),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // HERO: banner foto, senada dengan halaman fitur lain.
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: SizedBox(
                    height: 330,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          'assets/bandung homepage.jpg',
                          fit: BoxFit.cover,
                          alignment: Alignment.center,
                          errorBuilder: (_, __, ___) => const ColoredBox(color: navy),
                        ),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0x400C2947),
                                Color(0x1A0C2947),
                                Color(0xA60C2947),
                                Color(0xF50C2947),
                              ],
                              stops: [0.0, 0.22, 0.5, 1.0],
                            ),
                          ),
                        ),
                        // Label kecil di pojok kiri atas.
                        Positioned(
                          left: 16,
                          top: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0C2947).withValues(alpha: .42),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white.withValues(alpha: .18)),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.campaign_rounded, color: Colors.white, size: 15),
                                SizedBox(width: 6),
                                TText(
                                  'Suara Warga Bandung',
                                  style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 20,
                          right: 20,
                          bottom: 20,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // FittedBox menjaga judul tetap 2 baris di layar sempit.
                              const FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: TText(
                                  'Laporkan Masalah Sampah\ndi Sekitarmu',
                                  style: TextStyle(
                                    color: Color(0xFFDEF2FF),
                                    fontSize: 25,
                                    height: 1.2,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              const TText(
                                'Bersama TrashWise, wujudkan Kota Bandung yang '
                                'lebih bersih, nyaman, dan berkelanjutan.',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: FilledButton.icon(
                                  onPressed: _openCreateReport,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: blue,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(40),
                                    ),
                                  ),
                                  icon: const Icon(Icons.photo_camera_rounded, size: 20),
                                  label: const TText(
                                    'Buat Laporan Sampah',
                                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
                                  ),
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
            ),

            // RINGKASAN
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: Row(
                  children: [
                    _statCard('${_myReports.length}', 'Laporan\nSaya', Icons.description_rounded, blue),
                    const SizedBox(width: 10),
                    _statCard('${_countStatus(_communityReports, 'Proses')}', 'Sedang\nDiproses', Icons.hourglass_top_rounded, const Color(0xFFEC9C22)),
                    const SizedBox(width: 10),
                    _statCard('${_countStatus(_communityReports, 'Selesai')}', 'Sudah\nSelesai', Icons.check_circle_rounded, const Color(0xFF16A77A)),
                  ],
                ),
              ),
            ),

            // LAPORAN TERBARU (CAROUSEL)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 12, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: TText(
                        'Laporan Terbaru',
                        style: TextStyle(color: TW.ink, fontSize: 18, fontWeight: FontWeight.w900),
                      ),
                    ),
                    TextButton(
                      onPressed: _openCommunityList,
                      child: const TText(
                        'Lihat semua',
                        style: TextStyle(color: blue, fontWeight: FontWeight.w800, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 236,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: latest.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final report = latest[index];
                    return _MiniReportCard(
                      report: report,
                      onTap: () => _openReportDetail(report, isMine: _myReports.contains(report)),
                    );
                  },
                ),
              ),
            ),

            // MENU
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
                child: TText(
                  'Jelajahi Laporan',
                  style: TextStyle(color: TW.ink, fontSize: 18, fontWeight: FontWeight.w900),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    _menuCard(
                      icon: Icons.groups_rounded,
                      iconColor: blue,
                      iconBg: const Color(0xFFE7F1FF),
                      title: 'Laporan Warga Lainnya',
                      subtitle: 'Lihat laporan di sekitar Bandung beserta status penanganannya.',
                      badge: '${_communityReports.length}',
                      onTap: _openCommunityList,
                    ),
                    const SizedBox(height: 10),
                    _menuCard(
                      icon: Icons.fact_check_rounded,
                      iconColor: teal,
                      iconBg: const Color(0xFFE0FAF4),
                      title: 'Laporan Saya',
                      subtitle: 'Pantau status dan perkembangan laporan yang kamu buat.',
                      badge: '${_myReports.length}',
                      onTap: _openMyReports,
                    ),
                    const SizedBox(height: 10),
                    _menuCard(
                      icon: Icons.lightbulb_outline_rounded,
                      iconColor: const Color(0xFFDE9A19),
                      iconBg: const Color(0xFFFFF4D8),
                      title: 'Tips Membuat Laporan',
                      subtitle: 'Foto yang jelas, lokasi tepat, dan deskripsi singkat.',
                      onTap: () => showModalBottomSheet<void>(
                        context: context,
                        showDragHandle: true,
                        backgroundColor: Colors.white,
                        builder: (context) => const _ReportTipsSheet(),
                      ),
                    ),
                    const SizedBox(height: 28),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String value, String label, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: TW.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: TW.line),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TText(value, style: TextStyle(color: TW.ink, fontSize: 17, fontWeight: FontWeight.w900)),
                  TText(label, maxLines: 2, style: TextStyle(color: TW.muted, fontSize: 9, height: 1.2)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _backButton(BuildContext context) => IconButton(
        tooltip: 'Kembali',
        onPressed: () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: TText('Kamu sudah berada di halaman utama.')),
            );
          }
        },
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 36, minHeight: 40),
        icon: Icon(Icons.arrow_back_ios_new_rounded, color: TW.ink, size: 21),
      );

  Widget _menuCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    String? badge,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: TW.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: TW.line),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: iconColor, size: 26),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TText(title, style: TextStyle(color: TW.ink, fontSize: 14, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 4),
                      TText(subtitle, style: TextStyle(color: TW.muted, fontSize: 11, height: 1.4)),
                    ],
                  ),
                ),
                if (badge != null) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: TText(
                      badge,
                      style: TextStyle(color: iconColor, fontSize: 11, fontWeight: FontWeight.w900),
                    ),
                  ),
                ],
                const SizedBox(width: 4),
                Icon(Icons.chevron_right_rounded, color: TW.muted, size: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// KARTU KECIL LAPORAN (CAROUSEL HALAMAN UTAMA)
// ============================================================

class _MiniReportCard extends StatelessWidget {
  final Map<String, dynamic> report;
  final VoidCallback onTap;

  const _MiniReportCard({required this.report, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final status = report['status'] as String? ?? 'Menunggu';
    final photos = report['photos'] as List<Uint8List>? ?? [];
    return SizedBox(
      width: 200,
      child: Material(
        color: TW.surface,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 128,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _reportPhoto(photos, imageAsset: report['imageAsset'] as String?),
                    Positioned(
                      left: 10,
                      top: 10,
                      child: _StatusBadge(status: status, solid: true),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                child: TText(
                  report['title'] as String,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: TW.ink, fontSize: 13, height: 1.25, fontWeight: FontWeight.w900),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Row(
                  children: [
                    Icon(Icons.location_on_rounded, color: TW.muted, size: 13),
                    const SizedBox(width: 3),
                    Expanded(
                      child: TText(
                        report['address'] as String,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: TW.muted, fontSize: 10),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  const _RoundIconButton({required this.icon, required this.onTap, this.tooltip});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? '',
      child: Material(
        color: TW.pale,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Icon(icon, color: TW.ink, size: 24),
          ),
        ),
      ),
    );
  }
}

class LaporanWargaLainnyaPage extends StatefulWidget {
  final List<Map<String, dynamic>> reports;
  final ValueChanged<Map<String, dynamic>> onOpen;

  const LaporanWargaLainnyaPage({
    super.key,
    required this.reports,
    required this.onOpen,
  });

  @override
  State<LaporanWargaLainnyaPage> createState() => _LaporanWargaLainnyaPageState();
}

class _LaporanWargaLainnyaPageState extends State<LaporanWargaLainnyaPage> {
  static const navy = _kNavy;
  static const blue = _kBlue;
  static const muted = _kMuted;
  static const bg = _kBg;

  final _searchController = TextEditingController();
  String _tab = 'Di Sekitarmu';
  String _filter = 'Semua';
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filtered {
    final q = _query.toLowerCase().trim();
    final list = widget.reports.where((r) {
      final queryMatch = q.isEmpty ||
          (r['title'] as String).toLowerCase().contains(q) ||
          (r['address'] as String).toLowerCase().contains(q) ||
          (r['description'] as String? ?? '').toLowerCase().contains(q);
      final filterMatch = _filter == 'Semua' || r['status'] == _filter;
      return queryMatch && filterMatch;
    }).toList();
    if (_tab == 'Terbaru') return list.reversed.toList();
    return list;
  }

  int _count(String status) => status == 'Semua'
      ? widget.reports.length
      : widget.reports.where((r) => r['status'] == status).length;

  @override
  Widget build(BuildContext context) {
    final reports = _filtered;
    return Scaffold(
      backgroundColor: TW.page,
      appBar: _reportAppBar(context, 'Laporan Warga Lainnya'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          // PENCARIAN
          Container(
            decoration: BoxDecoration(
              color: TW.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: TW.line),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v),
              style: TextStyle(color: TW.ink, fontSize: 13),
              decoration: InputDecoration(
                hintText: tx('Cari judul, lokasi, atau deskripsi'),
                hintStyle: TextStyle(color: TW.muted, fontSize: 12),
                prefixIcon: const Icon(Icons.search_rounded, color: blue),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: Icon(Icons.close_rounded, color: TW.muted, size: 19),
                      ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // TAB
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: TW.pale,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                _tabButton('Di Sekitarmu', Icons.near_me_rounded),
                _tabButton('Terbaru', Icons.schedule_rounded),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // FILTER STATUS
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: ['Semua', 'Menunggu', 'Proses', 'Selesai', 'Ditolak']
                  .map((e) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _StatusFilterChip(
                          label: e,
                          count: _count(e),
                          selected: _filter == e,
                          onTap: () => setState(() => _filter = e),
                        ),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: TText(
                  _tab == 'Terbaru' ? 'Laporan terbaru' : 'Laporan di sekitarmu',
                  style: TextStyle(color: TW.ink, fontSize: 17, fontWeight: FontWeight.w900),
                ),
              ),
              TText('${reports.length} laporan', style: TextStyle(color: TW.muted, fontSize: 11, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 12),
          if (reports.isEmpty)
            const _EmptyState(title: 'Belum ada laporan', subtitle: 'Coba ubah filter atau kata pencarian.'),
          ...reports.map((report) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _CommunityReportCard(
                  report: report,
                  onTap: () => widget.onOpen(report),
                ),
              )),
        ],
      ),
    );
  }

  Widget _tabButton(String value, IconData icon) {
    final selected = _tab == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tab = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: selected ? TW.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: selected
                ? [BoxShadow(color: navy.withValues(alpha: .08), blurRadius: 10, offset: const Offset(0, 3))]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: selected ? blue : TW.muted),
              const SizedBox(width: 6),
              TText(
                value,
                style: TextStyle(color: selected ? blue : TW.muted, fontWeight: FontWeight.w900, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Kartu laporan warga: foto besar di atas, info di bawah.
class _CommunityReportCard extends StatelessWidget {
  final Map<String, dynamic> report;
  final VoidCallback onTap;

  const _CommunityReportCard({required this.report, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final status = report['status'] as String? ?? 'Menunggu';
    final photos = report['photos'] as List<Uint8List>? ?? [];
    final reporter = report['reporter'] as String? ?? 'Warga Bandung';
    return Container(
      decoration: BoxDecoration(
        color: TW.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(color: _kNavy.withValues(alpha: .05), blurRadius: 14, offset: const Offset(0, 5)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 170,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _reportPhoto(photos, imageAsset: report['imageAsset'] as String?),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x00000000), Color(0x00000000), Color(0x66000000)],
                          stops: [0, .55, 1],
                        ),
                      ),
                    ),
                    Positioned(left: 12, top: 12, child: _StatusBadge(status: status, solid: true)),
                    Positioned(
                      left: 12,
                      bottom: 10,
                      child: Row(
                        children: [
                          const Icon(Icons.access_time_rounded, color: Colors.white, size: 13),
                          const SizedBox(width: 4),
                          TText(
                            report['date'] as String? ?? 'Baru saja',
                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    if (photos.length > 1)
                      Positioned(
                        right: 12,
                        bottom: 10,
                        child: _PhotoCountPill(count: photos.length),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TText(
                      report['title'] as String,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: TW.ink, fontSize: 15, height: 1.2, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.location_on_rounded, color: _kBlue, size: 14),
                        const SizedBox(width: 4),
                        Expanded(
                          child: TText(
                            report['address'] as String,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: TW.muted, fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Divider(height: 1, color: TW.line),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _Avatar(name: reporter, size: 24),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TText(
                            'Dilaporkan oleh $reporter',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: TW.muted, fontSize: 11, fontWeight: FontWeight.w600),
                          ),
                        ),
                        const TText('Detail', style: TextStyle(color: _kBlue, fontSize: 11, fontWeight: FontWeight.w900)),
                        const Icon(Icons.chevron_right_rounded, color: _kBlue, size: 18),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LaporanSayaPage extends StatefulWidget {
  final List<Map<String, dynamic>> reports;
  final ValueChanged<Map<String, dynamic>> onOpen;

  const LaporanSayaPage({super.key, required this.reports, required this.onOpen});

  @override
  State<LaporanSayaPage> createState() => _LaporanSayaPageState();
}

class _LaporanSayaPageState extends State<LaporanSayaPage> {
  static const bg = _kBg;
  String _filter = 'Semua';

  int _count(String status) => status == 'Semua'
      ? widget.reports.length
      : widget.reports.where((r) => r['status'] == status).length;

  @override
  Widget build(BuildContext context) {
    final reports = widget.reports.where((r) => _filter == 'Semua' || r['status'] == _filter).toList();
    return Scaffold(
      backgroundColor: TW.page,
      appBar: _reportAppBar(context, 'Laporan Saya'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          // RINGKASAN
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF176BFF), Color(0xFF20C4C8)],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(color: _kBlue.withValues(alpha: .2), blurRadius: 18, offset: const Offset(0, 8)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.volunteer_activism_rounded, color: Colors.white, size: 25),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const TText('Kontribusimu berarti!', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900)),
                          const SizedBox(height: 3),
                          TText(
                            'Kamu sudah membuat ${widget.reports.length} laporan lingkungan.',
                            style: TextStyle(color: Colors.white.withValues(alpha: .92), fontSize: 11.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    for (final s in ['Menunggu', 'Proses', 'Selesai', 'Ditolak']) ...[
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .16),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            children: [
                              TText('${_count(s)}', style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
                              const SizedBox(height: 2),
                              TText(s, style: TextStyle(color: Colors.white.withValues(alpha: .9), fontSize: 9.5, fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                      ),
                      if (s != 'Ditolak') const SizedBox(width: 7),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: ['Semua', 'Menunggu', 'Proses', 'Selesai', 'Ditolak'].map((e) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _StatusFilterChip(
                    label: e,
                    count: _count(e),
                    selected: _filter == e,
                    onTap: () => setState(() => _filter = e),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          if (reports.isEmpty)
            const _EmptyState(title: 'Belum ada laporan di kategori ini', subtitle: 'Laporan yang kamu buat akan muncul di sini.'),
          ...reports.map((report) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _MyReportCard(report: report, onTap: () => widget.onOpen(report)),
              )),
        ],
      ),
    );
  }
}

// Kartu Laporan Saya: foto kiri + progres status.
class _MyReportCard extends StatelessWidget {
  final Map<String, dynamic> report;
  final VoidCallback onTap;

  const _MyReportCard({required this.report, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final status = report['status'] as String? ?? 'Menunggu';
    final color = _statusColor(status);
    final photos = report['photos'] as List<Uint8List>? ?? [];
    final progress = switch (status) {
      'Menunggu' => 1 / 3,
      'Proses' => 2 / 3,
      _ => 1.0,
    };
    return Material(
      color: TW.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: SizedBox(
                      width: 92,
                      height: 92,
                      child: _reportPhoto(photos, imageAsset: report['imageAsset'] as String?),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _StatusBadge(status: status),
                        const SizedBox(height: 7),
                        TText(
                          report['title'] as String,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: TW.ink, fontSize: 14, height: 1.2, fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 6),
                        _metaLine(Icons.location_on_rounded, report['address'] as String),
                        const SizedBox(height: 3),
                        _metaLine(Icons.calendar_today_rounded, report['date'] as String? ?? 'Baru saja'),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        color: color,
                        backgroundColor: const Color(0xFFEAF0F8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const TText('Lihat detail', style: TextStyle(color: _kBlue, fontSize: 11, fontWeight: FontWeight.w900)),
                  const Icon(Icons.chevron_right_rounded, color: _kBlue, size: 18),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _metaLine(IconData icon, String text) => Row(
        children: [
          Icon(icon, color: TW.muted, size: 13),
          const SizedBox(width: 4),
          Expanded(
            child: TText(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: TW.muted, fontSize: 10.5),
            ),
          ),
        ],
      );
}

class BuatLaporanPage extends StatefulWidget {
  final Map<String, dynamic>? existingReport;
  const BuatLaporanPage({super.key, this.existingReport});

  @override
  State<BuatLaporanPage> createState() => _BuatLaporanPageState();
}

class _BuatLaporanPageState extends State<BuatLaporanPage> {
  static const blue = Color(0xFF176BFF);
  static const green = Color(0xFF18A875);

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  final List<Uint8List> _photos = [];
  // true = foto yang sudah tersimpan sebelumnya (saat edit laporan).
  final List<bool> _photoSaved = [];
  bool _assetPhotoLoaded = false;
  bool _locationSelected = false;
  Position? _currentPosition;
  bool _isGettingLocation = false;

  bool get _editing => widget.existingReport != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingReport;
    if (existing != null) {
      _titleController.text = existing['title'] as String? ?? '';
      _descriptionController.text = existing['description'] as String? ?? '';
      _addressController.text = existing['address'] as String? ?? '';
      final saved = (existing['photos'] as List<Uint8List>?) ?? [];
      _photos.addAll(saved);
      _photoSaved.addAll(List.filled(saved.length, true));
      _locationSelected = _addressController.text.isNotEmpty;
      final lat = existing['latitude'];
      final lng = existing['longitude'];
      if (lat is num && lng is num) {
        _currentPosition = Position(
          latitude: lat.toDouble(),
          longitude: lng.toDouble(),
          timestamp: DateTime.now(),
          accuracy: 0,
          altitude: 0,
          altitudeAccuracy: 0,
          heading: 0,
          headingAccuracy: 0,
          speed: 0,
          speedAccuracy: 0,
        );
      }
      // Laporan contoh menyimpan fotonya sebagai gambar aset.
      // Muat gambar itu supaya tampil sebagai foto yang sudah tersimpan.
      final asset = existing['imageAsset'] as String?;
      if (saved.isEmpty && asset != null && asset.isNotEmpty) {
        rootBundle.load(asset).then((data) {
          if (!mounted) return;
          setState(() {
            _photos.insert(0, data.buffer.asUint8List());
            _photoSaved.insert(0, true);
            _assetPhotoLoaded = true;
          });
        }).catchError((_) {});
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  // Mengambil koordinat GPS perangkat dan mengubahnya menjadi alamat.
  Future<void> _ambilLokasiSekarang() async {
    if (_isGettingLocation) return;
    setState(() => _isGettingLocation = true);

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Aktifkan layanan lokasi pada perangkat.');
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Izin akses lokasi belum diberikan.');
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );

      final uri = Uri.https(
        'nominatim.openstreetmap.org',
        '/reverse',
        {
          'format': 'jsonv2',
          'lat': position.latitude.toString(),
          'lon': position.longitude.toString(),
          'zoom': '18',
          'addressdetails': '1',
        },
      );

      final response = await http.get(
        uri,
        headers: {
          'Accept-Language': 'id',
          'User-Agent': 'TrashWiseMobile/1.0',
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Alamat tidak berhasil ditemukan. Coba lagi.');
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final alamat = data['display_name'] as String?;
      if (alamat == null || alamat.trim().isEmpty) {
        throw Exception('Alamat tidak ditemukan untuk lokasi ini.');
      }

      if (!mounted) return;
      setState(() {
        _currentPosition = position;
        _addressController.text = alamat;
        _locationSelected = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: TText('Lokasi berhasil ditemukan.'),
          backgroundColor: Color(0xFF18A875),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: TText(e.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) setState(() => _isGettingLocation = false);
    }
  }

  // Pilih sumber foto: kamera atau galeri.
  Future<void> _choosePhotoSource() async {
    if (_photos.length >= 5) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: TText('Maksimal 5 foto.')));
      return;
    }
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      backgroundColor: TW.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TText('Tambah Foto', style: TextStyle(color: TW.ink, fontSize: 17, fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              TText('Sisa ${5 - _photos.length} foto lagi.', style: TextStyle(color: TW.muted, fontSize: 12)),
              const SizedBox(height: 14),
              Row(
                children: [
                  for (final option in const [
                    (ImageSource.camera, Icons.photo_camera_rounded, 'Kamera'),
                    (ImageSource.gallery, Icons.photo_library_rounded, 'Galeri'),
                  ]) ...[
                    Expanded(
                      child: Material(
                        color: TW.pale,
                        borderRadius: BorderRadius.circular(18),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () => Navigator.pop(sheetContext, option.$1),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            child: Column(
                              children: [
                                Icon(option.$2, color: blue, size: 30),
                                const SizedBox(height: 6),
                                TText(option.$3, style: TextStyle(color: TW.ink, fontWeight: FontWeight.w800)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (option.$1 == ImageSource.camera) const SizedBox(width: 12),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (source != null) await _pickPhoto(source);
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final image = await _picker.pickImage(source: source, imageQuality: 82, maxWidth: 1400);
      if (image == null) return;
      final bytes = await image.readAsBytes();
      if (!mounted) return;
      setState(() {
        _photos.add(bytes);
        _photoSaved.add(false);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: TText('Gagal memilih foto: $e')));
    }
  }

  void _removePhoto(int index) {
    setState(() {
      _photos.removeAt(index);
      _photoSaved.removeAt(index);
    });
  }

  bool _saving=false;
 int? _createdReportId;
 Future<void> _save() async {
   if(_saving||!_formKey.currentState!.validate())return;
   if(_addressController.text.trim().isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Isi lokasi laporan terlebih dahulu.')));return;}
   setState(()=>_saving=true);
   try {
     final existing=widget.existingReport;
     final body=<String,dynamic>{'judul_laporan':_titleController.text.trim(),'deskripsi':_descriptionController.text.trim(),
       'alamat_lokasi':_addressController.text.trim(),'latitude':_currentPosition?.latitude??existing?['latitude'],
       'longitude':_currentPosition?.longitude??existing?['longitude']};
     int id;
     if(existing!=null){id=TWApi.number(existing['id']);await TWApi.put('/laporan/$id',body);}
     else if(_createdReportId!=null){id=_createdReportId!;await TWApi.put('/laporan/$id',body);}
     else {final r=await TWApi.post('/laporan/',body);id=TWApi.number(r['id_laporan']);_createdReportId=id;}
     final previous=existing?['photos'] as List<Uint8List>? ?? [];
     final priorIds=existing?['photoIds'] as List<int>? ?? [];
     for(int i=0;i<previous.length&&i<priorIds.length;i++){if(!_photos.contains(previous[i]))await TWApi.delete('/laporan/$id/foto/${priorIds[i]}');}
     final newPhotos=<Uint8List>[];
     for(int i=0;i<_photos.length;i++){if(!_photoSaved[i])newPhotos.add(_photos[i]);}
     if(newPhotos.isNotEmpty)await TWApi.multipart('POST','/laporan/$id/foto',fileField:'files',files:newPhotos);
     if(mounted)Navigator.pop<Map<String,dynamic>>(context,{'id':id});
   }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Laporan/foto belum lengkap: $e')));}
   finally{if(mounted)setState(()=>_saving=false);}
 }

  // ==================================================
  // TAMPILAN
  // ==================================================

  @override
  Widget build(BuildContext context) {
    final steps = [
      ('Judul', _titleController.text.trim().isNotEmpty),
      ('Deskripsi', _descriptionController.text.trim().isNotEmpty),
      ('Lokasi', _addressController.text.trim().isNotEmpty),
      ('Foto', _photos.isNotEmpty),
    ];
    final doneCount = steps.where((s) => s.$2).length;

    return Scaffold(
      backgroundColor: TW.page,
      appBar: AppBar(
        backgroundColor: TW.page,
        foregroundColor: TW.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: TText(_editing ? 'Edit Laporan' : 'Buat Laporan', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: TW.surface,
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .06), blurRadius: 14, offset: const Offset(0, -4))],
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: blue,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    side: const BorderSide(color: blue),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: const TText('Batal', style: TextStyle(fontWeight: FontWeight.w900)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: blue,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  icon: Icon(_editing ? Icons.save_rounded : Icons.send_rounded, size: 18),
                  label: TText(_editing ? 'Simpan Perubahan' : 'Kirim Laporan', style: const TextStyle(fontWeight: FontWeight.w900)),
                ),
              ),
            ],
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
          children: [
            // HEADER + KELENGKAPAN
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF176BFF), Color(0xFF20C4C8)],
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [BoxShadow(color: blue.withValues(alpha: .2), blurRadius: 18, offset: const Offset(0, 8))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: .2), borderRadius: BorderRadius.circular(14)),
                        child: Icon(_editing ? Icons.edit_note_rounded : Icons.campaign_rounded, color: Colors.white, size: 26),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TText(
                              _editing ? 'Perbarui laporanmu' : 'Ceritakan kondisi di sekitarmu',
                              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 3),
                            TText(
                              'Informasi yang jelas membantu laporan cepat ditindaklanjuti.',
                              style: TextStyle(color: Colors.white.withValues(alpha: .9), fontSize: 11.5, height: 1.35),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: doneCount / steps.length,
                            minHeight: 7,
                            color: Colors.white,
                            backgroundColor: Colors.white.withValues(alpha: .25),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      TText('$doneCount/${steps.length} lengkap',
                          style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w900)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: steps
                        .map((s) => Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                              decoration: BoxDecoration(
                                color: s.$2 ? Colors.white : Colors.white.withValues(alpha: .16),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(s.$2 ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                                      size: 13, color: s.$2 ? green : Colors.white),
                                  const SizedBox(width: 4),
                                  TText(s.$1,
                                      style: TextStyle(
                                          color: s.$2 ? const Color(0xFF116B49) : Colors.white,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800)),
                                ],
                              ),
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 1. JUDUL
            _formCard(
              step: 1,
              title: 'Judul Laporan',
              hint: 'Tulis judul singkat yang menggambarkan masalah.',
              done: steps[0].$2,
              child: TextFormField(
                controller: _titleController,
                style: TextStyle(color: TW.ink, fontSize: 14, fontWeight: FontWeight.w600),
                cursorColor: blue,
                maxLength: 100,
                onChanged: (_) => setState(() {}),
                validator: (v) => v == null || v.trim().isEmpty ? 'Judul laporan wajib diisi.' : null,
                decoration: _inputDecoration('Contoh: Sampah menumpuk di pinggir jalan', Icons.title_rounded),
              ),
            ),
            const SizedBox(height: 12),

            // 2. DESKRIPSI
            _formCard(
              step: 2,
              title: 'Deskripsi',
              hint: 'Jelaskan kondisi, sejak kapan, dan dampaknya.',
              done: steps[1].$2,
              child: TextFormField(
                controller: _descriptionController,
                style: TextStyle(color: TW.ink, fontSize: 14, height: 1.5, fontWeight: FontWeight.w500),
                cursorColor: blue,
                maxLength: 500,
                minLines: 4,
                maxLines: 7,
                onChanged: (_) => setState(() {}),
                validator: (v) => v == null || v.trim().isEmpty ? 'Deskripsi laporan wajib diisi.' : null,
                decoration: _inputDecoration('Contoh: Tumpukan sampah plastik sudah 3 hari di dekat halte...', null),
              ),
            ),
            const SizedBox(height: 12),

            // 3. LOKASI
            _formCard(
              step: 3,
              title: 'Lokasi',
              hint: 'Ketik alamat atau gunakan lokasimu saat ini.',
              done: steps[2].$2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: _addressController,
                    style: TextStyle(color: TW.ink, fontSize: 14, fontWeight: FontWeight.w600),
                    cursorColor: blue,
                    minLines: 1,
                    maxLines: 3,
                    onChanged: (v) => setState(() {
                      _locationSelected = v.trim().isNotEmpty;
                      // Jika alamat diubah manual, koordinat GPS sebelumnya tidak lagi dianggap cocok.
                      _currentPosition = null;
                    }),
                    decoration: _inputDecoration('Nama jalan, kelurahan, atau kecamatan', Icons.location_on_outlined),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _isGettingLocation ? null : _ambilLokasiSekarang,
                      icon: _isGettingLocation
                          ? const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.my_location_rounded, size: 19),
                      label: TText(_isGettingLocation ? 'Mengambil lokasi...' : 'Gunakan Lokasi Saya Sekarang',
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: blue,
                        side: BorderSide(color: blue.withValues(alpha: .5)),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
                      ),
                    ),
                  ),
                  if (_locationSelected || _currentPosition != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: green.withValues(alpha: .1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_rounded, color: green, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TText(
                              _currentPosition != null
                                  ? 'Lokasi GPS: ${_currentPosition!.latitude.toStringAsFixed(5)}, ${_currentPosition!.longitude.toStringAsFixed(5)}'
                                  : 'Lokasi sudah diisi',
                              style: const TextStyle(color: Color(0xFF116B49), fontSize: 11.5, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 4. FOTO
            _formCard(
              step: 4,
              title: 'Foto Laporan',
              hint: 'Opsional, maksimal 5 foto. Foto pertama jadi sampul.',
              done: steps[3].$2,
              trailing: TText('${_photos.length}/5',
                  style: TextStyle(color: TW.muted, fontSize: 12, fontWeight: FontWeight.w800)),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  const gap = 9.0;
                  final size = (constraints.maxWidth - gap * 2) / 3;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      ...List.generate(_photos.length, (index) => _photoTile(index, size)),
                      if (_photos.length < 5) _addPhotoTile(size),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _photoTile(int index, double size) {
    final saved = index < _photoSaved.length && _photoSaved[index];
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.memory(_photos[index], fit: BoxFit.cover),
          ),
          if (index == 0 || saved)
            Positioned(
              left: 6,
              bottom: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: index == 0 ? blue : Colors.black.withValues(alpha: .55),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: TText(
                  index == 0 ? 'Sampul' : 'Tersimpan',
                  style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          if (index == 0 && saved)
            Positioned(
              left: 6,
              top: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: .55),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const TText('Tersimpan', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
              ),
            ),
          Positioned(
            top: 5,
            right: 5,
            child: Material(
              color: Colors.black.withValues(alpha: .55),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => _removePhoto(index),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.close_rounded, color: Colors.white, size: 15),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _addPhotoTile(double size) {
    return Material(
      color: TW.pale,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: _choosePhotoSource,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: blue.withValues(alpha: .35), width: 1.4),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(color: blue.withValues(alpha: .12), shape: BoxShape.circle),
                child: const Icon(Icons.add_a_photo_rounded, color: blue, size: 20),
              ),
              const SizedBox(height: 6),
              TText(_photos.isEmpty ? 'Tambah Foto' : 'Tambah Lagi',
                  style: const TextStyle(color: blue, fontSize: 10.5, fontWeight: FontWeight.w800)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _formCard({
    required int step,
    required String title,
    required String hint,
    required bool done,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: TW.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: done ? green.withValues(alpha: .35) : TW.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: done ? green : blue.withValues(alpha: .12),
                  shape: BoxShape.circle,
                ),
                child: done
                    ? const Icon(Icons.check_rounded, color: Colors.white, size: 17)
                    : TText('$step', style: const TextStyle(color: blue, fontSize: 13, fontWeight: FontWeight.w900)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TText(title, style: TextStyle(color: TW.ink, fontSize: 14.5, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 1),
                    TText(hint, style: TextStyle(color: TW.muted, fontSize: 11, height: 1.3)),
                  ],
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData? icon) => InputDecoration(
        hintText: tx(hint),
        hintStyle: TextStyle(color: TW.muted, fontSize: 12.5, fontWeight: FontWeight.w400),
        counterStyle: TextStyle(color: TW.muted, fontSize: 11, fontWeight: FontWeight.w600),
        prefixIcon: icon == null ? null : Icon(icon, color: TW.muted, size: 20),
        filled: true,
        fillColor: TW.pale.withValues(alpha: .55),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: TW.line)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: TW.line)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: blue, width: 1.5)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE5484D))),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE5484D), width: 1.5)),
      );
}

class DetailLaporanPage extends StatefulWidget {
  final Map<String, dynamic> report;
  final bool isMine;
  final Future<void> Function()? onEdit;
  final VoidCallback? onDelete;

  const DetailLaporanPage({
    super.key,
    required this.report,
    required this.isMine,
    this.onEdit,
    this.onDelete,
  });

  @override
  State<DetailLaporanPage> createState() => _DetailLaporanPageState();
}

class _DetailLaporanPageState extends State<DetailLaporanPage> {
  static const navy = _kNavy;
  static const blue = _kBlue;
  static const muted = _kMuted;
  static const bg = _kBg;

  int _photoIndex = 0;

  Map<String, dynamic> get report => widget.report;

  // Buka halaman edit, lalu segarkan detail dengan data terbaru.
  Future<void> _edit() async {
    if (widget.onEdit == null) return;
    await widget.onEdit!();
    if (mounted) setState(() => _photoIndex = 0);
  }

  @override
  Widget build(BuildContext context) {
    final status = report['status'] as String? ?? 'Menunggu';
    final photos = report['photos'] as List<Uint8List>? ?? [];
    final imageAsset = report['imageAsset'] as String?;
    final reporter = widget.isMine ? 'Kamu' : (report['reporter'] as String? ?? 'Warga Bandung');
    final topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: TW.page,
      body: CustomScrollView(
        slivers: [
          // FOTO UTAMA
          SliverToBoxAdapter(
            child: SizedBox(
              height: 330 + topInset,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
                    child: GestureDetector(
                      onTap: () => _openViewer(context, photos, imageAsset),
                      child: photos.length > 1
                          ? PageView.builder(
                              itemCount: photos.length,
                              onPageChanged: (i) => setState(() => _photoIndex = i),
                              itemBuilder: (_, i) => Image.memory(photos[i], fit: BoxFit.cover),
                            )
                          : _reportPhoto(photos, imageAsset: imageAsset),
                    ),
                  ),
                  // Gradasi supaya tombol & badge terbaca.
                  IgnorePointer(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x73000000), Color(0x00000000), Color(0x00000000), Color(0x80000000)],
                            stops: [0, .3, .6, 1],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: topInset + 10,
                    left: 14,
                    right: 14,
                    child: Row(
                      children: [
                        _glassButton(Icons.arrow_back_rounded, () => Navigator.pop(context)),
                        const Expanded(
                          child: TText(
                            'Detail Laporan',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900),
                          ),
                        ),
                        if (widget.isMine)
                          PopupMenuButton<String>(
                            onSelected: (v) {
                              if (v == 'edit') _edit();
                              if (v == 'delete') _confirmDelete(context);
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(value: 'edit', child: TText('Edit Laporan')),
                              PopupMenuItem(value: 'delete', child: TText('Hapus Laporan')),
                            ],
                            child: _glassIcon(Icons.more_vert_rounded),
                          )
                        else
                          _glassButton(Icons.zoom_out_map_rounded, () => _openViewer(context, photos, imageAsset)),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 18,
                    bottom: 18,
                    child: _StatusBadge(status: status, solid: true),
                  ),
                  Positioned(
                    right: 18,
                    bottom: 16,
                    child: photos.length > 1
                        ? Row(
                            children: List.generate(
                              photos.length,
                              (i) => AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: const EdgeInsets.only(left: 5),
                                width: i == _photoIndex ? 18 : 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: i == _photoIndex ? 1 : .55),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          )
                        : Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: .35),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.touch_app_rounded, color: Colors.white, size: 13),
                                SizedBox(width: 4),
                                TText('Ketuk foto', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // JUDUL & INFO
                _card(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TText(
                        report['title'] as String,
                        style: TextStyle(color: TW.ink, fontSize: 20, height: 1.2, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _Avatar(name: reporter, size: 34),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TText(reporter, style: TextStyle(color: TW.ink, fontSize: 13, fontWeight: FontWeight.w800)),
                                TText('Pelapor', style: TextStyle(color: TW.muted, fontSize: 10.5)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(child: _infoTile(Icons.location_on_rounded, 'Lokasi', report['address'] as String)),
                          const SizedBox(width: 10),
                          Expanded(child: _infoTile(Icons.access_time_rounded, 'Waktu', report['date'] as String? ?? 'Baru saja')),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // DESKRIPSI
                _card(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionTitle(Icons.description_rounded, 'Deskripsi Laporan'),
                      const SizedBox(height: 10),
                      TText(
                        report['description'] as String? ?? 'Tidak ada deskripsi.',
                        style: TextStyle(color: TW.muted, fontSize: 13.5, height: 1.6),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // RIWAYAT STATUS
                _card(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionTitle(Icons.timeline_rounded, 'Riwayat Status'),
                      const SizedBox(height: 14),
                      ..._timeline(status),
                    ],
                  ),
                ),

                if (widget.isMine) ...[
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: widget.onEdit == null ? null : _edit,
                          icon: const Icon(Icons.edit_rounded, size: 19),
                          label: const TText('Edit Laporan', style: TextStyle(fontWeight: FontWeight.w800)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: blue,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            side: const BorderSide(color: blue),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => _confirmDelete(context),
                          icon: const Icon(Icons.delete_outline_rounded, size: 19),
                          label: const TText('Hapus', style: TextStyle(fontWeight: FontWeight.w800)),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFFFE7EB),
                            foregroundColor: const Color(0xFFD7354D),
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }

  // Timeline: langkah yang sudah lewat dicentang, langkah aktif diberi warna.
  List<Widget> _timeline(String status) {
    final steps = <(String, String)>[
      ('Menunggu', 'Laporan diterima dan menunggu verifikasi.'),
      ('Proses', 'Laporan sedang ditindaklanjuti petugas.'),
      if (status == 'Ditolak')
        ('Ditolak', 'Laporan tidak dapat ditindaklanjuti.')
      else
        ('Selesai', 'Laporan telah selesai ditangani.'),
    ];
    final current = switch (status) {
      'Menunggu' => 0,
      'Proses' => 1,
      _ => 2,
    };
    return List.generate(steps.length, (i) {
      final done = i <= current;
      final isCurrent = i == current;
      final color = done ? _statusColor(steps[i].$1) : const Color(0xFFC9D5E5);
      final last = i == steps.length - 1;
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 28,
              child: Column(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: done ? color : TW.surface,
                      shape: BoxShape.circle,
                      border: Border.all(color: color, width: 2),
                      boxShadow: isCurrent
                          ? [BoxShadow(color: color.withValues(alpha: .35), blurRadius: 10)]
                          : null,
                    ),
                    child: done
                        ? Icon(
                            steps[i].$1 == 'Ditolak' ? Icons.close_rounded : Icons.check_rounded,
                            color: Colors.white,
                            size: 16,
                          )
                        : null,
                  ),
                  if (!last)
                    Expanded(
                      child: Container(
                        width: 2,
                        margin: const EdgeInsets.symmetric(vertical: 3),
                        color: i < current ? _statusColor(steps[i + 1].$1) : TW.pale,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: last ? 0 : 18, top: 3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        TText(
                          steps[i].$1,
                          style: TextStyle(
                            color: done ? color : TW.muted,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        if (isCurrent) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: .12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: TText('Saat ini', style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w800)),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    TText(steps[i].$2, style: TextStyle(color: TW.muted, fontSize: 11.5, height: 1.4)),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  void _openViewer(BuildContext context, List<Uint8List> photos, String? imageAsset) {
    if (photos.isEmpty && (imageAsset == null || imageAsset.isEmpty)) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => _PhotoViewerPage(
          photos: photos,
          imageAsset: imageAsset,
          initialIndex: _photoIndex,
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const TText('Hapus laporan?'),
        content: const TText('Laporan ini akan dihapus dari daftar lokal aplikasi.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const TText('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFD7354D)),
            onPressed: () {
              Navigator.pop(dialogContext);
              widget.onDelete?.call();
            },
            child: const TText('Hapus'),
          ),
        ],
      ),
    );
  }

  Widget _glassIcon(IconData icon) => Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: .28),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withValues(alpha: .25)),
        ),
        child: Icon(icon, color: Colors.white, size: 21),
      );

  Widget _glassButton(IconData icon, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: _glassIcon(icon),
      );

  Widget _card(Widget child) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: TW.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: TW.line),
        ),
        child: child,
      );

  Widget _sectionTitle(IconData icon, String title) => Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: TW.pale,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, color: blue, size: 17),
          ),
          const SizedBox(width: 9),
          TText(title, style: TextStyle(color: TW.ink, fontSize: 15, fontWeight: FontWeight.w900)),
        ],
      );

  Widget _infoTile(IconData icon, String label, String value) => Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: TW.pale,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: blue, size: 14),
                const SizedBox(width: 4),
                TText(label, style: TextStyle(color: TW.muted, fontSize: 10, fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 5),
            TText(
              value,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: TW.ink, fontSize: 11.5, height: 1.35, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      );
}

// Tampilan foto layar penuh (bisa di-zoom).
class _PhotoViewerPage extends StatelessWidget {
  final List<Uint8List> photos;
  final String? imageAsset;
  final int initialIndex;

  const _PhotoViewerPage({required this.photos, this.imageAsset, this.initialIndex = 0});

  @override
  Widget build(BuildContext context) {
    Widget zoom(Widget child) => InteractiveViewer(minScale: 1, maxScale: 4, child: Center(child: child));
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const TText('Foto Laporan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
      ),
      body: photos.isNotEmpty
          ? PageView.builder(
              controller: PageController(initialPage: initialIndex),
              itemCount: photos.length,
              itemBuilder: (_, i) => zoom(Image.memory(photos[i], fit: BoxFit.contain)),
            )
          : zoom(twImage(imageAsset!, fit: BoxFit.contain)),
    );
  }
}

class _ReportTipsSheet extends StatelessWidget {
  const _ReportTipsSheet();

  @override
  Widget build(BuildContext context) {
    const tips = [
      ('Ambil foto yang jelas', 'Pastikan tumpukan sampah dan kondisi sekitarnya terlihat.'),
      ('Tulis lokasi secara spesifik', 'Sebutkan nama jalan, kelurahan, atau patokan terdekat.'),
      ('Jelaskan masalahnya', 'Ceritakan kondisi, perkiraan waktu kejadian, dan dampaknya.'),
      ('Pastikan laporan sesuai kondisi', 'Laporkan kejadian yang benar-benar kamu temui.'),
    ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TText('Tips Membuat Laporan', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: TW.ink)),
            const SizedBox(height: 15),
            ...tips.map((t) => Padding(
              padding: const EdgeInsets.only(bottom: 13),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.check_circle_rounded, color: Color(0xFF176BFF), size: 22),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    TText(t.$1, style: TextStyle(fontWeight: FontWeight.w900, color: TW.ink)),
                    const SizedBox(height: 3),
                    TText(t.$2, style: TextStyle(color: TW.muted, fontSize: 12, height: 1.4)),
                  ])),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  final bool solid;
  const _StatusBadge({required this.status, this.solid = false});

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: solid ? TW.surface : color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(20),
        boxShadow: solid
            ? [BoxShadow(color: Colors.black.withValues(alpha: .12), blurRadius: 8, offset: const Offset(0, 2))]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_statusIcon(status), color: color, size: 12),
          const SizedBox(width: 4),
          TText(status, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  const _EmptyState({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: TW.surface, borderRadius: BorderRadius.circular(20)),
        child: Column(
          children: [
            Icon(Icons.inbox_rounded, size: 44, color: TW.muted),
            const SizedBox(height: 9),
            TText(title, style: TextStyle(color: TW.ink, fontWeight: FontWeight.w900)),
            const SizedBox(height: 5),
            TText(subtitle, textAlign: TextAlign.center, style: TextStyle(color: TW.muted, fontSize: 12)),
          ],
        ),
      );
}

class _ReportSearchDelegate extends SearchDelegate<void> {
  final List<Map<String, dynamic>> reports;
  final void Function(Map<String, dynamic>) onSelect;
  _ReportSearchDelegate({required this.reports, required this.onSelect});

  @override
  List<Widget>? buildActions(BuildContext context) => [
        IconButton(onPressed: () => query = '', icon: const Icon(Icons.clear_rounded)),
      ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
        onPressed: () => close(context, null),
        icon: const Icon(Icons.arrow_back_rounded),
      );

  @override
  Widget buildResults(BuildContext context) => _build(context);
  @override
  Widget buildSuggestions(BuildContext context) => _build(context);

  Widget _build(BuildContext context) {
    final filtered = reports.where((r) =>
      (r['title'] as String).toLowerCase().contains(query.toLowerCase()) ||
      (r['address'] as String).toLowerCase().contains(query.toLowerCase())).toList();
    if (filtered.isEmpty) return const _EmptyState(title: 'Laporan tidak ditemukan', subtitle: 'Coba kata kunci lain.');
    return ListView(
      children: filtered.map((r) => ListTile(
        title: TText(r['title'] as String),
        subtitle: TText(r['address'] as String),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () {
          close(context, null);
          onSelect(r);
        },
      )).toList(),
    );
  }
}

/// Untuk Laporan Saya: tampilkan foto asli yang diunggah, lalu aset demo.
/// Laporan Warga Lainnya juga menampilkan foto aset pada data contoh.
Widget _reportPhoto(List<Uint8List> photos, {String? imageAsset}) {
  if (photos.isNotEmpty) {
    return Image.memory(photos.first, fit: BoxFit.cover);
  }

  Widget iconFallback() => Container(
        color: TW.pale,
        alignment: Alignment.center,
        child: const Icon(
          Icons.delete_sweep_rounded,
          color: Color(0xFF3983F7),
          size: 46,
        ),
      );

  if (imageAsset != null && imageAsset.isNotEmpty) {
    return twImage(imageAsset,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stackTrace) {
        debugPrint('TrashWise gagal memuat $imageAsset: $error');
        return iconFallback();
      },
    );
  }
  return iconFallback();
}

Color _statusColor(String status) {
  switch (status) {
    case 'Menunggu':
      return const Color(0xFFED5666);
    case 'Proses':
      return const Color(0xFFEC9C22);
    case 'Selesai':
      return const Color(0xFF16A77A);
    case 'Ditolak':
      return const Color(0xFFD83B52);
    default:
      return const Color(0xFF176BFF);
  }
}

IconData _statusIcon(String status) {
  switch (status) {
    case 'Menunggu':
      return Icons.access_time_rounded;
    case 'Proses':
      return Icons.hourglass_top_rounded;
    case 'Selesai':
      return Icons.check_circle_rounded;
    case 'Ditolak':
      return Icons.cancel_rounded;
    default:
      return Icons.info_rounded;
  }
}

// ============================================================
// WARNA & WIDGET BERSAMA LAPORAN WARGA
// ============================================================

const Color _kNavy = Color(0xFF10264F);
const Color _kBlue = Color(0xFF176BFF);
const Color _kMuted = Color(0xFF7184A7);
const Color _kBg = Color(0xFFF1F7FF);

PreferredSizeWidget _reportAppBar(BuildContext context, String title) => AppBar(
      backgroundColor: TW.page,
      foregroundColor: TW.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
      ),
      title: TText(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
    );

class _StatusFilterChip extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _StatusFilterChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = label == 'Semua' ? _kBlue : _statusColor(label);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? color : TW.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? color : TW.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TText(
              label,
              style: TextStyle(
                color: selected ? Colors.white : TW.ink,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: selected ? Colors.white.withValues(alpha: .25) : color.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: TText(
                '$count',
                style: TextStyle(
                  color: selected ? Colors.white : color,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String name;
  final double size;

  const _Avatar({required this.name, this.size = 28});

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: [Color(0xFF2477F3), Color(0xFF20C4C8)]),
      ),
      child: TText(
        initial,
        style: TextStyle(color: Colors.white, fontSize: size * .42, fontWeight: FontWeight.w900),
      ),
    );
  }
}

class _PhotoCountPill extends StatelessWidget {
  final int count;
  const _PhotoCountPill({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: .4),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.photo_library_rounded, color: Colors.white, size: 12),
          const SizedBox(width: 4),
          TText('$count', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
