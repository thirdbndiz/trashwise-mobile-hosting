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
    final imageBytes = _selectedImageBytes;
    if (imageBytes == null || _isAnalyzing) return;
    setState(() => _isAnalyzing = true);
    try {
      final response = await TWApi.multipart(
        'POST',
        '/ai-scanner/predict',
        fileField: 'file',
        files: [imageBytes],
      );
      final data = TWApi.map(response['data']);
      if (data.isEmpty) {
        throw const ApiError('Hasil pemindaian belum tersedia.');
      }
      if (!mounted) return;
      await HistoryCubit.instance.refresh();
      if (!mounted) return;

      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        useSafeArea: true,
        backgroundColor: TW.surface,
        constraints: const BoxConstraints(maxWidth: 680),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        builder: (_) => AIScannerResultSheet(data: data),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _isAnalyzing = false);
    }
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

/// Displays the real prediction and recommendation fields returned by FastAPI.
/// No prediction scores, categories, or recommendations are hardcoded.
class AIScannerResultSheet extends StatelessWidget {
  const AIScannerResultSheet({super.key, required this.data});

  final Map<String, dynamic> data;
  static const _green = Color(0xFF239E78);

  String _text(dynamic value) => value?.toString().trim() ?? '';

  String _localized(String indonesia, String english) =>
      LanguageCubit.instance.isEnglish ? english : indonesia;

  String _percent(dynamic value) {
    final number = value is num ? value.toDouble() : double.tryParse(_text(value));
    if (number == null || !number.isFinite) return '—';
    return '${number.toStringAsFixed(1)}%';
  }

  List<String> _labels(dynamic value) {
    if (value is List) {
      return value.map(_text).where((label) => label.isNotEmpty).toList();
    }
    final label = _text(value);
    return label.isEmpty ? <String>[] : <String>[label];
  }

  String _categoryName(Map<String, dynamic> group) =>
      _text(TWApi.map(group['kategori'])['nama_kategori']);

  Widget _heading(String id, String en) => Text(
        _localized(id, en),
        style: TextStyle(
          color: TW.ink,
          fontSize: 15,
          fontWeight: FontWeight.w800,
        ),
      );

  Widget _candidateChip(Map<String, dynamic> candidate) {
    final label = _text(candidate['label']);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: TW.pale,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Text(
        '$label (${_percent(candidate['confidence'])})',
        style: TextStyle(
          color: TW.ink,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _recommendation(Map<String, dynamic> recommendation) {
    final title = _text(recommendation['judul']);
    final description = _text(recommendation['deskripsi']);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: TW.page,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: TW.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title.isNotEmpty)
            TText(
              title,
              style: TextStyle(
                color: TW.ink,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          if (title.isNotEmpty && description.isNotEmpty)
            const SizedBox(height: 5),
          if (description.isNotEmpty)
            TText(
              description,
              style: TextStyle(
                color: TW.muted,
                fontSize: 13,
                height: 1.45,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prediction = TWApi.map(data['prediksi_utama']);
    final label = _text(prediction['label_model']);
    final category = _text(prediction['nama_kategori']);
    final candidates = TWApi.rows(data['kandidat_prediksi'])
        .where((candidate) => _text(candidate['label']).isNotEmpty)
        .toList();
    final groups = TWApi.rows(data['analisis_rekomendasi']);

    Map<String, dynamic>? primaryGroup;
    for (final group in groups) {
      final isPrimaryLabel =
          label.isNotEmpty && _labels(group['label_model']).contains(label);
      final isPrimaryCategory =
          category.isNotEmpty && _categoryName(group) == category;
      if (isPrimaryLabel || isPrimaryCategory) {
        primaryGroup = group;
        break;
      }
    }

    final groupCategory =
        TWApi.map(primaryGroup == null ? null : primaryGroup['kategori']);
    final groupName = _text(groupCategory['nama_kategori']);
    final description = _text(groupCategory['deskripsi']);
    final recommendations = TWApi.rows(
      primaryGroup == null ? null : primaryGroup['rekomendasi'],
    );
    final otherGroups = groups.where((group) {
      return !identical(group, primaryGroup) &&
          _categoryName(group).isNotEmpty &&
          TWApi.rows(group['rekomendasi']).isNotEmpty;
    }).toList();

    final title = category.isNotEmpty
        ? category
        : groupName.isNotEmpty
            ? groupName
            : label.isNotEmpty
                ? label
                : _localized('Tidak diketahui', 'Unknown');

    final confidenceLabel = _localized('Keyakinan AI', 'AI confidence');
    final classLabel = _localized('Kelas', 'Class');
    final confidence = _percent(prediction['confidence']);

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .79,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 4, 22, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: _green.withValues(alpha: .12),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.verified_rounded,
                            color: _green,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TText(
                                title,
                                style: TextStyle(
                                  color: TW.ink,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                label.isEmpty
                                    ? '$confidenceLabel: $confidence'
                                    : '$confidenceLabel: $confidence • $classLabel $label',
                                style: const TextStyle(
                                  color: _green,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (description.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      TText(
                        description,
                        style: TextStyle(
                          color: TW.muted,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ],
                    if (candidates.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      _heading('Kandidat Prediksi', 'Prediction Candidates'),
                      const SizedBox(height: 9),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: candidates.map(_candidateChip).toList(),
                      ),
                    ],
                    const SizedBox(height: 22),
                    _heading('Rekomendasi Pengelolaan', 'Waste Management Recommendations'),
                    const SizedBox(height: 10),
                    if (recommendations.isEmpty)
                      Text(
                        _localized(
                          'Belum ada rekomendasi untuk hasil prediksi utama ini.',
                          'No recommendations are available for this primary prediction yet.',
                        ),
                        style: TextStyle(color: TW.muted, height: 1.45),
                      )
                    else
                      ...recommendations.map(_recommendation),
                    if (otherGroups.isNotEmpty)
                      Theme(
                        data: Theme.of(context).copyWith(
                          dividerColor: Colors.transparent,
                        ),
                        child: ExpansionTile(
                          tilePadding: EdgeInsets.zero,
                          childrenPadding: EdgeInsets.zero,
                          textColor: TW.ink,
                          collapsedTextColor: TW.ink,
                          iconColor: TW.muted,
                          collapsedIconColor: TW.muted,
                          title: Text(
                            _localized(
                              'Rekomendasi kategori lain',
                              'Other category recommendations',
                            ),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          children: [
                            for (final group in otherGroups) ...[
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: TText(
                                    _categoryName(group),
                                    style: TextStyle(
                                      color: TW.ink,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                              ...TWApi.rows(group['rekomendasi'])
                                  .map(_recommendation),
                            ],
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF1677FF),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const TText(
                    'Tutup',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
