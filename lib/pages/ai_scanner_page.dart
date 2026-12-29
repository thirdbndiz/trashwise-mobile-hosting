import '../services/trashwise_api.dart';
import '../services/activity_history.dart';
import '../services/app_language.dart';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../theme/trashwise_theme.dart';
import 'package:image_picker/image_picker.dart';

class AIScannerPage extends StatefulWidget {
  const AIScannerPage({super.key});

  @override
  State<AIScannerPage> createState() => _AIScannerPageState();
}

class _AIScannerPageState extends State<AIScannerPage> {
  static const navy = Color(0xFF0C2947);
  static const blue = Color(0xFF1677FF);

  final ImagePicker _picker = ImagePicker();
  XFile? _selectedImage;
  Uint8List? _selectedImageBytes;
  bool _isAnalyzing = false;

  Future<void> _pickImage(ImageSource source) async {
    try {
      final image = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1600,
      );

      if (image == null) return;

      // Read image bytes for compatibility with Flutter Web and Android.
      final bytes = await image.readAsBytes();

      if (!mounted) return;
      setState(() {
        _selectedImage = image;
        _selectedImageBytes = bytes;
        _isAnalyzing = false;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: TText(
            'Tidak dapat membuka kamera atau galeri. Periksa izin aplikasi.',
          ),
        ),
      );
    }
  }

  Future<void> _analyzeImage() async {
    if(_selectedImageBytes==null || _isAnalyzing)return;
    setState(()=>_isAnalyzing=true);
    try {
      final r=await TWApi.multipart('POST','/ai-scanner/predict',fileField:'file',files:[_selectedImageBytes!]);
      final d=TWApi.map(r['data']); final p=TWApi.map(d['prediksi_utama']);
      final rec=d['analisis_rekomendasi'];
      if(!mounted)return;
      await HistoryCubit.instance.refresh();
      if(!mounted)return;
      showModalBottomSheet<void>(context:context,isScrollControlled:true,showDragHandle:true,builder:(c)=>SafeArea(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[
        const Text('Hasil AI Scanner',style:TextStyle(fontWeight:FontWeight.bold,fontSize:22)),
        const SizedBox(height:12),Text(TWApi.str(p['nama_kategori']??p['label_model']),style:const TextStyle(fontSize:19,fontWeight:FontWeight.bold)),
        Text('Confidence: ${p['confidence']}'),const SizedBox(height:16),
        Text(rec is Map ? rec.entries.map((e)=>'${e.key}: ${e.value}').join('\n\n') : TWApi.str(rec,'Tidak ada rekomendasi.')),
      ]))));
    }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}
    finally {if(mounted)setState(()=>_isAnalyzing=false);}
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = _selectedImage != null;
    return Scaffold(
      backgroundColor: TW.page,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            // HEADER (senada dengan ReMarket, TitikWise, dll.)
            Row(
              children: [
                IconButton(
                  tooltip: 'Kembali',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 38, minHeight: 40),
                  onPressed: () => Navigator.maybePop(context),
                  icon: Icon(Icons.arrow_back_ios_new_rounded, color: TW.ink, size: 20),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: TText(
                    'AI Scanner',
                    style: TextStyle(color: TW.ink, fontSize: 23, fontWeight: FontWeight.w900),
                  ),
                ),
                Material(
                  color: TW.pale,
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: 'Tips',
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: TText('Foto satu jenis sampah dengan cahaya yang cukup.')),
                    ),
                    icon: Icon(Icons.lightbulb_outline_rounded, color: TW.ink, size: 24),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // BANNER FOTO
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: SizedBox(
                height: 250,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      'assets/bandung homepage.jpg',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const ColoredBox(color: navy),
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x400C2947), Color(0x1A0C2947), Color(0x990C2947), Color(0xF50C2947)],
                          stops: [0.0, 0.25, 0.55, 1.0],
                        ),
                      ),
                    ),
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
                            Icon(Icons.auto_awesome_rounded, color: Color(0xFF9FF0CF), size: 15),
                            SizedBox(width: 6),
                            TText('Pindai Pintar', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
                          ],
                        ),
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
                            'Kenali Sampahmu\ndengan AI',
                            style: TextStyle(color: Color(0xFFDEF2FF), fontSize: 26, height: 1.2, fontWeight: FontWeight.w900),
                          ),
                          SizedBox(height: 10),
                          TText(
                            'Ambil foto atau pilih gambar sampah untuk memulai proses pemindaian.',
                            style: TextStyle(color: Colors.white, fontSize: 13, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // FOTO SAMPAH
            Row(
              children: [
                Expanded(
                  child: TText('Foto Sampah', style: TextStyle(color: TW.ink, fontSize: 18, fontWeight: FontWeight.w900)),
                ),
                if (hasImage)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF16A779).withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle_rounded, color: Color(0xFF16A779), size: 14),
                        SizedBox(width: 4),
                        TText('Siap dipindai', style: TextStyle(color: Color(0xFF16A779), fontSize: 11, fontWeight: FontWeight.w900)),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: hasImage ? null : () => _pickImage(ImageSource.camera),
              child: Container(
                height: 280,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: TW.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: TW.line),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (!hasImage)
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 84,
                            height: 84,
                            decoration: BoxDecoration(
                              color: blue.withValues(alpha: .1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.add_a_photo_rounded, color: blue, size: 38),
                          ),
                          const SizedBox(height: 14),
                          TText('Belum ada gambar', style: TextStyle(color: TW.ink, fontWeight: FontWeight.w900, fontSize: 16)),
                          const SizedBox(height: 5),
                          TText('Ketuk untuk membuka kamera', style: TextStyle(color: TW.muted, fontSize: 12)),
                        ],
                      )
                    else ...[
                      Image.memory(
                        _selectedImageBytes!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Center(
                          child: Icon(Icons.broken_image_outlined, color: TW.muted, size: 48),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Material(
                          color: Colors.black.withValues(alpha: .5),
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => setState(() {
                              _selectedImage = null;
                              _selectedImageBytes = null;
                            }),
                            child: const Padding(
                              padding: EdgeInsets.all(7),
                              child: Icon(Icons.close_rounded, color: Colors.white, size: 20),
                            ),
                          ),
                        ),
                      ),
                    ],
                    // Bingkai pemindai di keempat sudut.
                    IgnorePointer(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: CustomPaint(
                          painter: _ScanFramePainter(color: hasImage ? Colors.white : blue.withValues(alpha: .55)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _sourceButton(Icons.photo_camera_rounded, 'Kamera', 'Ambil foto baru', () => _pickImage(ImageSource.camera)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _sourceButton(Icons.photo_library_rounded, 'Galeri', 'Pilih dari HP', () => _pickImage(ImageSource.gallery)),
                ),
              ],
            ),
            const SizedBox(height: 22),

            // TIPS
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: TW.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: TW.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(color: const Color(0xFFFFF3D6), borderRadius: BorderRadius.circular(11)),
                        child: const Icon(Icons.tips_and_updates_rounded, color: Color(0xFFDE9A19), size: 19),
                      ),
                      const SizedBox(width: 10),
                      TText('Tips mendapatkan hasil terbaik',
                          style: TextStyle(color: TW.ink, fontWeight: FontWeight.w900, fontSize: 14)),
                    ],
                  ),
                  const SizedBox(height: 13),
                  const _TipRow(icon: Icons.center_focus_strong_rounded, text: 'Pastikan objek sampah terlihat jelas.'),
                  const _TipRow(icon: Icons.wb_sunny_rounded, text: 'Gunakan pencahayaan yang cukup.'),
                  const _TipRow(icon: Icons.filter_1_rounded, text: 'Fokuskan kamera pada satu jenis sampah.'),
                ],
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton.icon(
                onPressed: _isAnalyzing ? null : _analyzeImage,
                icon: const Icon(Icons.auto_awesome_rounded),
                label: const TText('Pindai Sampah', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                style: FilledButton.styleFrom(
                  backgroundColor: blue,
                  disabledBackgroundColor: const Color(0xFFB6D4FA),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sourceButton(IconData icon, String title, String subtitle, VoidCallback onTap) {
    return Material(
      color: TW.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: TW.line),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: blue.withValues(alpha: .1), borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: blue, size: 21),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TText(title, style: TextStyle(color: TW.ink, fontSize: 13.5, fontWeight: FontWeight.w900)),
                    TText(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: TW.muted, fontSize: 10.5)),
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

// Bingkai sudut ala pemindai kamera.
class _ScanFramePainter extends CustomPainter {
  final Color color;
  const _ScanFramePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const len = 30.0;
    const r = 14.0;
    final w = size.width, h = size.height;
    final corners = [
      Path()..moveTo(0, len)..lineTo(0, r)..quadraticBezierTo(0, 0, r, 0)..lineTo(len, 0),
      Path()..moveTo(w - len, 0)..lineTo(w - r, 0)..quadraticBezierTo(w, 0, w, r)..lineTo(w, len),
      Path()..moveTo(0, h - len)..lineTo(0, h - r)..quadraticBezierTo(0, h, r, h)..lineTo(len, h),
      Path()..moveTo(w - len, h)..lineTo(w - r, h)..quadraticBezierTo(w, h, w, h - r)..lineTo(w, h - len),
    ];
    for (final c in corners) {
      canvas.drawPath(c, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ScanFramePainter oldDelegate) => oldDelegate.color != color;
}

class _TipRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _TipRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: const Color(0xFF16A779).withValues(alpha: .12),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, color: const Color(0xFF16A779), size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TText(text, style: TextStyle(color: TW.muted, fontSize: 12.5, height: 1.4)),
          ),
        ],
      ),
    );
  }
}
