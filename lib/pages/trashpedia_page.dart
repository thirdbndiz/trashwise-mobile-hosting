import 'connected_pedia.dart';
import '../services/activity_history.dart';
import '../services/app_language.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../theme/trashwise_theme.dart';
import 'package:flutter/services.dart';

class TrashPediaPage extends StatefulWidget {
  const TrashPediaPage({super.key});

  @override
  State<TrashPediaPage> createState() => _TrashPediaPageState();
}

class _TrashPediaPageState extends State<TrashPediaPage> {
  static const navy = Color(0xFF0C2947);
  static const blue = Color(0xFF1677FF);
  static const pale = Color(0xFFDEF2FF);
  static const bg = Color(0xFFF4FAFF);

  int selectedTab = 0;
  int selectedMaterialLevel = 0;
  final Map<int, Set<int>> completedLessonIndexes = {0: <int>{}};
  final Set<String> completedQuizzes = <String>{};
  final Set<String> claimedQuizPoints = <String>{};
  int earnedGamePoints = 0;
  final Set<String> completedGames = <String>{};

  // File ilustrasi boleh langsung disimpan di assets/ dengan nama asli.
  List<String> _illustrationAssets = [];

  Future<void> _loadIllustrationAssets() async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final paths = manifest.listAssets().where((path) {
        final lower = path.toLowerCase();
        return lower.startsWith('assets/') &&
            (lower.endsWith('.jpg') ||
             lower.endsWith('.jpeg') ||
             lower.endsWith('.png') ||
             lower.endsWith('.webp'));
      }).toList();
      if (!mounted) return;
      setState(() => _illustrationAssets = paths);
      debugPrint('TrashPedia: ${paths.length} aset gambar ditemukan.');
    } catch (error) {
      debugPrint('TrashPedia: gagal membaca daftar aset: $error');
    }
  }

  String _normalizeImageName(String input) => input
      .toLowerCase()
      .replaceAll(RegExp(r'\.(jpg|jpeg|png|webp)$'), '')
      .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
      .trim();

  String? _findIllustration(String title, String mode) {
    // Empat foto permainan disimpan langsung dalam folder assets/.
    // Path ini eksplisit supaya tidak tertukar dengan gambar materi.
    if (mode == 'game') {
      const gameImages = <String, String>{
        'Pilah Sampah': 'assets/game pilah sampah.jpg',
        'Memory Sampah': 'assets/game memory sampah.jpg',
        'Jelajah Bandung': 'assets/game jelajah bandung.jpg',
        'Tantangan Waktu': 'assets/game tantangan waktu.jpg',
      };
      final gameImage = gameImages[title];
      if (gameImage != null) return gameImage;
    }
    // Gambar materi Level 1 - 5 dipetakan langsung ke judul materi.
    if (mode == 'lesson') {
      const lessonImages = <String, String>{
        'Pengenalan Sampah': 'assets/materi pengenalan sampah.jpg',
        'Sampah Organik': 'assets/materi sampah organik.jpg',
        'Sampah Anorganik': 'assets/materi sampah anorganik.jpg',
        'Dampak Sampah': 'assets/materi dampak sampah.jpg',
        'Pentingnya Memilah Sampah': 'assets/pentingnya memilah sampah.jpg',
        'Mengenal Simbol Daur Ulang': 'assets/mengenal simbol daur ulang.jpg',
        'Proses Daur Ulang': 'assets/proses daur ulang.jpg',
        'Mengurangi Sampah dari Rumah': 'assets/mengurangi sampah dari rumah.jpg',
        'Mengenal Bank Sampah': 'assets/mengenal bank sampah.jpg',
        'Menabung Sampah': 'assets/menabung sampah.jpg',
        'Ekonomi Sirkular': 'assets/ekonomi sirkular.jpg',
        'Manfaat untuk Masyarakat': 'assets/manfaat untuk masyarakat.jpg',
        'Teknologi Pengelolaan Sampah': 'assets/teknologi pengelolaan sampah.jpg',
        'Pemantauan Digital': 'assets/pemantauan digital.jpg',
        'Inovasi Daur Ulang': 'assets/inovasi daur ulang.jpg',
        'Peran AI dan Data': 'assets/peran ai dan data.jpg',
        'Aksi Ramah Lingkungan': 'assets/aksi ramah lingkungan.jpg',
        'Smart Waste Management': 'assets/smart waste management.jpg',
        'Kolaborasi Warga': 'assets/kolaborasi warga.jpg',
        'Rencana Aksi Pribadi': 'assets/rencana aksi pribadi.jpg',
      };
      final lessonImage = lessonImages[title];
      if (lessonImage != null) return lessonImage;
    }
    final normalizedTitle = _normalizeImageName(title);
    final candidates = _illustrationAssets.where((path) {
      final normalizedPath = _normalizeImageName(path.split('/').last);
      return !normalizedPath.startsWith('logo') &&
          !normalizedPath.startsWith('news') &&
          !normalizedPath.startsWith('report') &&
          !normalizedPath.startsWith('berita') &&
          !normalizedPath.startsWith('produk') &&
          !normalizedPath.startsWith('item') &&
          !normalizedPath.startsWith('titikwise') &&
          !normalizedPath.startsWith('soal') &&
          !normalizedPath.startsWith('misi') &&
          !normalizedPath.startsWith('sampul') &&
          !normalizedPath.startsWith('bandung');
    }).toList();

    // Exact title filename or title plus suffix, e.g. 'sampah organik.jpg'.
    for (final path in candidates) {
      final name = _normalizeImageName(path.split('/').last);
      if (name == normalizedTitle || name.startsWith('$normalizedTitle ')) {
        return path;
      }
    }

    // Helpful aliases for topic-based images without renaming files.
    final aliases = <String, List<String>>{
      'pengenalan sampah': ['pengenalan sampah', 'materi sampah'],
      'sampah organik': ['sampah organik', 'organik'],
      'sampah anorganik': ['sampah anorganik', 'anorganik'],
      'dampak sampah': ['dampak sampah', 'pencemaran sampah'],
      'pilah sampah': ['pilah sampah', 'pemilahan'],
      'memory sampah': ['memory sampah', 'memori sampah'],
      'jelajah bandung': ['jelajah bandung'],
      'tantangan waktu': ['tantangan waktu'],
    };
    for (final alias in aliases[normalizedTitle] ?? const <String>[]) {
      for (final path in candidates) {
        final name = _normalizeImageName(path.split('/').last);
        if (name == alias || name.startsWith('$alias ')) return path;
      }
    }
    // No specific image found; don't display a broken-image glyph.
    return null;
  }

  String _quizId(int levelIndex, int quizIndex) => '$levelIndex-$quizIndex';

  @override
  void initState() {
    super.initState();
    _loadIllustrationAssets();
    for (final item in HistoryCubit.instance.items) {
      final key = item['rewardKey'] as String?;
      if (key == null) continue;
      if (key.startsWith('quiz:')) {
        final id = key.substring(5);
        completedQuizzes.add(id);
        claimedQuizPoints.add(id);
      } else if (key.startsWith('lesson:')) {
        final parts = key.substring(7).split('-');
        if (parts.length == 2) {
          final level = int.tryParse(parts[0]);
          final lesson = int.tryParse(parts[1]);
          if (level != null && lesson != null) {
            completedLessonIndexes.putIfAbsent(level, () => <int>{}).add(lesson);
          }
        }
      } else if (key.startsWith('game:')) {
        completedGames.add(key.substring(5));
        earnedGamePoints += item['points'] as int? ?? 0;
      }
    }
  }

  bool _isQuizLevelUnlocked(int levelIndex) {
    if (levelIndex == 0) return true;
    for (var quizIndex = 0; quizIndex < quizzes.length; quizIndex++) {
      if (!completedQuizzes.contains(_quizId(levelIndex - 1, quizIndex))) {
        return false;
      }
    }
    return true;
  }

  final levels = const [
    {'title': 'Dasar Pengelolaan Sampah', 'short': 'Dasar Pengelolaan\nSampah', 'desc': 'Kenali apa itu sampah, jenis-jenisnya, dan dampaknya bagi lingkungan.', 'points': 250},
    {'title': 'Pemilahan dan Daur Ulang Sampah', 'short': 'Pemilahan dan\nDaur Ulang Sampah', 'desc': 'Pelajari cara memilah sampah dan mengenal proses daur ulang.', 'points': 250},
    {'title': 'Bank Sampah dan Ekonomi Sirkular', 'short': 'Bank Sampah dan\nEkonomi Sirkular', 'desc': 'Kenali manfaat bank sampah dan penggunaan kembali sumber daya.', 'points': 300},
    {'title': 'Inovasi dan Teknologi Pengelolaan Sampah', 'short': 'Inovasi dan Teknologi\nPengelolaan Sampah', 'desc': 'Pelajari inovasi yang membantu pengelolaan sampah lebih efektif.', 'points': 350},
    {'title': 'Aksi & Smart Waste Management', 'short': 'Aksi & Smart Waste\nManagement', 'desc': 'Terapkan kebiasaan dan teknologi untuk lingkungan yang lebih bersih.', 'points': 400},
  ];

  final lessons = const [
    {'title': 'Pengenalan Sampah', 'desc': 'Kenali apa itu sampah, jenis-jenisnya, dan dampaknya bagi lingkungan.', 'icon': Icons.delete_outline},
    {'title': 'Sampah Organik', 'desc': 'Pelajari karakteristik, cara pengolahan, dan manfaat sampah organik.', 'icon': Icons.eco_outlined},
    {'title': 'Sampah Anorganik', 'desc': 'Ketahui jenis, cara pemilahan, dan proses daur ulang sampah anorganik.', 'icon': Icons.recycling},
    {'title': 'Dampak Sampah', 'desc': 'Pahami dampak sampah terhadap lingkungan, kesehatan, dan kehidupan sehari-hari.', 'icon': Icons.public},
  ];

  final lessonsByLevel = const [
    [
      {'title': 'Pengenalan Sampah', 'desc': 'Kenali apa itu sampah, jenis-jenisnya, dan dampaknya bagi lingkungan.', 'icon': Icons.delete_outline},
      {'title': 'Sampah Organik', 'desc': 'Pelajari karakteristik, cara pengolahan, dan manfaat sampah organik.', 'icon': Icons.eco_outlined},
      {'title': 'Sampah Anorganik', 'desc': 'Ketahui jenis, cara pemilahan, dan proses daur ulang sampah anorganik.', 'icon': Icons.recycling},
      {'title': 'Dampak Sampah', 'desc': 'Pahami dampak sampah terhadap lingkungan, kesehatan, dan kehidupan sehari-hari.', 'icon': Icons.public},
    ],
    [
      {'title': 'Pentingnya Memilah Sampah', 'desc': 'Pelajari cara memisahkan sampah berdasarkan jenisnya.', 'icon': Icons.delete_sweep_outlined},
      {'title': 'Mengenal Simbol Daur Ulang', 'desc': 'Kenali simbol daur ulang pada kemasan dan barang sehari-hari.', 'icon': Icons.recycling},
      {'title': 'Proses Daur Ulang', 'desc': 'Pahami tahapan mengubah sampah menjadi bahan yang dapat digunakan kembali.', 'icon': Icons.autorenew},
      {'title': 'Mengurangi Sampah dari Rumah', 'desc': 'Terapkan kebiasaan reduce, reuse, dan recycle di rumah.', 'icon': Icons.home_outlined},
    ],
    [
      {'title': 'Mengenal Bank Sampah', 'desc': 'Ketahui fungsi dan cara kerja bank sampah di lingkungan.', 'icon': Icons.storefront_outlined},
      {'title': 'Menabung Sampah', 'desc': 'Pelajari cara menyetorkan sampah terpilah dan memperoleh nilai manfaat.', 'icon': Icons.savings_outlined},
      {'title': 'Ekonomi Sirkular', 'desc': 'Pahami cara menjaga material tetap bernilai melalui penggunaan kembali.', 'icon': Icons.sync},
      {'title': 'Manfaat untuk Masyarakat', 'desc': 'Kenali manfaat bank sampah bagi warga dan lingkungan.', 'icon': Icons.groups_outlined},
    ],
    [
      {'title': 'Teknologi Pengelolaan Sampah', 'desc': 'Kenali teknologi yang membantu proses pengelolaan sampah.', 'icon': Icons.devices_outlined},
      {'title': 'Pemantauan Digital', 'desc': 'Pelajari bagaimana data membantu pengambilan keputusan lingkungan.', 'icon': Icons.query_stats},
      {'title': 'Inovasi Daur Ulang', 'desc': 'Kenali inovasi untuk mengolah material bekas menjadi produk baru.', 'icon': Icons.lightbulb_outline},
      {'title': 'Peran AI dan Data', 'desc': 'Pahami pemanfaatan kecerdasan buatan dan data dalam pengelolaan sampah.', 'icon': Icons.auto_awesome},
    ],
    [
      {'title': 'Aksi Ramah Lingkungan', 'desc': 'Mulai kebiasaan sederhana untuk menjaga kebersihan lingkungan.', 'icon': Icons.eco_outlined},
      {'title': 'Smart Waste Management', 'desc': 'Kenali pendekatan cerdas untuk pengelolaan sampah perkotaan.', 'icon': Icons.location_city_outlined},
      {'title': 'Kolaborasi Warga', 'desc': 'Pahami pentingnya kerja sama masyarakat dalam mengurangi sampah.', 'icon': Icons.groups_outlined},
      {'title': 'Rencana Aksi Pribadi', 'desc': 'Susun langkah nyata untuk mengurangi sampah dalam kehidupan sehari-hari.', 'icon': Icons.checklist_outlined},
    ],
  ];

  List<Map<String, dynamic>> get currentLessons =>
      lessonsByLevel[selectedMaterialLevel];

  Set<int> get currentCompletedLessons =>
      completedLessonIndexes[selectedMaterialLevel] ?? <int>{};

  bool _isLevelUnlocked(int level) {
    if (level == 0) return true;
    return List.generate(level, (i) => i).every(
      (previous) =>
          (completedLessonIndexes[previous]?.length ?? 0) >=
          lessonsByLevel[previous].length,
    );
  }

  final quizzes = const [
    {'title': 'Apa itu Sampah?', 'icon': Icons.description_outlined},
    {'title': 'Jenis-Jenis Sampah', 'icon': Icons.delete_outline},
    {'title': 'Dampak Sampah', 'icon': Icons.recycling},
    {'title': 'Cara Pengelolaan Sampah', 'icon': Icons.public},
    {'title': 'Yuk Jaga Lingkungan!', 'icon': Icons.spa_outlined},
  ];

  final games = const [
    {'title': 'Pilah Sampah', 'desc': 'Seret dan letakkan sampah ke tempat yang benar.', 'time': '± 5 menit', 'points': 100, 'icon': Icons.delete_sweep_outlined, 'color': Color(0xFF42B9F5)},
    {'title': 'Memory Sampah', 'desc': 'Cocokkan kartu pasangan jenis sampah yang sama.', 'time': '± 5 menit', 'points': 100, 'icon': Icons.grid_view_rounded, 'color': Color(0xFF40B6E8)},
    {'title': 'Jelajah Bandung', 'desc': 'Bantu warga membersihkan lingkungan Kota Bandung.', 'time': '± 7 menit', 'points': 150, 'icon': Icons.location_city_outlined, 'color': Color(0xFF58BE79)},
    {'title': 'Tantangan Waktu', 'desc': 'Jawab pertanyaan seputar sampah dalam waktu terbatas.', 'time': '3 menit', 'points': 100, 'icon': Icons.timer_outlined, 'color': Color(0xFF5BB7E8)},
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 760;
    return Scaffold(
      backgroundColor: TW.page,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _hero(wide)),
            SliverToBoxAdapter(child: _tabs()),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(wide ? 34 : 20, 20, wide ? 34 : 20, 28),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: ConnectedPediaContent(
                    key:ValueKey(selectedTab),tab:selectedTab,
                    fallback:selectedTab==0?_materials(wide):selectedTab==1?_quizzes(wide):_games(wide),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Banner utama dipakai oleh Materi, Kuis, dan Permainan.
  // Semua konten berada dalam layout responsif, sehingga kartu poin tidak
  // bertabrakan dengan judul saat dibuka di layar HP.
  Widget _hero(bool wide) {
    final title = selectedTab == 0
        ? 'TrashPedia'
        : selectedTab == 1
            ? 'Kuis'
            : 'Permainan Interaktif';
    final subtitle = selectedTab == 0
        ? 'Belajar pengelolaan sampah dengan materi yang terstruktur untuk meningkatkan kepedulian lingkungan di Kota Bandung.'
        : selectedTab == 1
            ? 'Uji pemahamanmu tentang pengelolaan sampah dan dapatkan poin!'
            : 'Belajar sambil bermain untuk mengenal jenis dan cara mengelola sampah.';

    return Padding(
      padding: EdgeInsets.fromLTRB(wide ? 34 : 14, 10, wide ? 34 : 14, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header terpisah supaya banner tidak terlalu penuh.
          SizedBox(
            height: 46,
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.arrow_back_ios_new_rounded,
                      size: 20, color: TW.ink),
                  tooltip: 'Kembali',
                ),
                TText('TrashPedia',
                    style: TextStyle(color: TW.ink, fontSize: 21,
                        fontWeight: FontWeight.w900)),
                const Spacer(),
                CircleAvatar(
                  radius: 20,
                  backgroundColor: TW.pale,
                  child: Icon(Icons.menu_book_rounded, color: TW.ink, size: 21),
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SizedBox(
              height: wide ? 290 : 275,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/bandung homepage.jpg',
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                    errorBuilder: (_, __, ___) => const ColoredBox(color: navy),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          navy.withValues(alpha: .54),
                          navy.withValues(alpha: .52),
                          navy.withValues(alpha: .96),
                        ],
                        stops: const [0.0, .37, 1.0],
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(wide ? 24 : 19),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 11, vertical: 7),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: .17),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: .24),
                                ),
                              ),
                              child: TText(
                                selectedTab == 0
                                    ? 'MATERI EDUKASI'
                                    : selectedTab == 1
                                        ? 'KUIS INTERAKTIF'
                                        : 'PERMAINAN EDUKASI',
                                style: const TextStyle(
                                  color: Colors.white, fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: .5,
                                ),
                              ),
                            ),
                            const Spacer(),
                            // Saldo selalu ada di seluruh tab.
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF07539A)
                                    .withValues(alpha: .94),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: const Color(0xFF9AD7FF)
                                      .withValues(alpha: .65),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.stars_rounded,
                                      color: Color(0xFFFFC928), size: 26),
                                  const SizedBox(width: 6),
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const TText('Poin Saya',
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 11)),
                                      TText(
                                        '${HistoryCubit.instance.balance}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        TText(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: wide ? 33 : 29,
                            fontWeight: FontWeight.w900,
                            height: 1.08,
                          ),
                        ),
                        const SizedBox(height: 9),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 470),
                          child: TText(
                            subtitle,
                            maxLines: wide ? 3 : 4,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              height: 1.43,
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
        ],
      ),
    );
  }

  Widget _tabs() {
    final labels = ['Materi Edukasi', 'Kuis', 'Permainan'];
    final icons = [
      Icons.menu_book_rounded,
      Icons.quiz_rounded,
      Icons.sports_esports_rounded,
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
      child: Row(
        children: List.generate(labels.length, (i) {
          final active = selectedTab == i;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: i == 2 ? 0 : 8),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => setState(() => selectedTab = i),
                  borderRadius: BorderRadius.circular(19),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    height: 74,
                    padding: const EdgeInsets.symmetric(
                        vertical: 10, horizontal: 3),
                    decoration: BoxDecoration(
                      color: active ? blue : TW.surface,
                      borderRadius: BorderRadius.circular(19),
                      border: Border.all(
                        color: active ? blue : TW.line,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: blue.withValues(alpha: active ? .15 : .05),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icons[i],
                            color: active ? Colors.white : TW.ink, size: 23),
                        const SizedBox(height: 5),
                        TText(
                          labels[i],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: active ? Colors.white : TW.ink,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _materials(bool wide) {
    final lessons = currentLessons;
    final doneCount = currentCompletedLessons.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TText('Level Belajarmu', style: TextStyle(color: TW.ink, fontSize: 25, fontWeight: FontWeight.w900)),
        const SizedBox(height: 5),
        TText('Selesaikan materi secara berurutan untuk membuka level berikutnya.', style: TextStyle(color: TW.muted, fontSize: 13, height: 1.4)),
        const SizedBox(height: 18),
        _levelProgress(),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(child: TText('Materi Level ${selectedMaterialLevel + 1}', style: TextStyle(color: TW.ink, fontSize: 23, fontWeight: FontWeight.w900))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(color: TW.pale, borderRadius: BorderRadius.circular(20)),
              child: Row(children: [
                Icon(Icons.library_books_outlined, color: TW.ink, size: 18),
                const SizedBox(width: 6),
                TText('${lessons.length} materi', style: TextStyle(color: TW.ink, fontWeight: FontWeight.w800)),
              ]),
            ),
          ],
        ),
        const SizedBox(height: 5),
        TText(levels[selectedMaterialLevel]['desc'] as String, style: TextStyle(color: TW.muted, fontSize: 13)),
        const SizedBox(height: 14),
        ...List.generate(lessons.length, (i) => _lessonCard(i, wide)),
        if (doneCount == lessons.length && selectedMaterialLevel < levels.length - 1) ...[
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => setState(() => selectedMaterialLevel++),
              icon: const Icon(Icons.lock_open_rounded),
              label: TText('Lanjut ke Level ${selectedMaterialLevel + 2}'),
              style: ElevatedButton.styleFrom(
                backgroundColor: blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _levelProgress() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 17, 12, 18),
      decoration: BoxDecoration(
        color: TW.pale,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TText(
            'Perjalanan Belajar',
            style: TextStyle(
              color: TW.ink,
              fontWeight: FontWeight.w900,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = constraints.maxWidth / levels.length;
              return SizedBox(
                height: 105,
                child: Stack(
                  children: [
                    // Garis penghubung berada di belakang lingkaran level.
                    Positioned(
                      top: 17,
                      left: itemWidth / 2,
                      right: itemWidth / 2,
                      child: Container(
                        height: 2,
                        color: const Color(0xFFD1E5F7),
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: List.generate(levels.length, (i) {
                        final unlocked = _isLevelUnlocked(i);
                        final done = completedLessonIndexes[i]?.length ==
                            lessonsByLevel[i].length;
                        final selected = selectedMaterialLevel == i;

                        return SizedBox(
                          width: itemWidth,
                          child: InkWell(
                            onTap: () {
                              if (!unlocked) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: TText(
                                      'Selesaikan semua materi Level $i terlebih dahulu.',
                                    ),
                                  ),
                                );
                                return;
                              }
                              setState(() => selectedMaterialLevel = i);
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Column(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: done
                                        ? const Color(0xFF18A86B)
                                        : selected
                                            ? blue
                                            : const Color(0xFFAEB9C8),
                                  ),
                                  child: Center(
                                    // Nomor level tetap terlihat walaupun terkunci.
                                    child: done
                                        ? const Icon(
                                            Icons.check,
                                            color: Colors.white,
                                            size: 17,
                                          )
                                        : TText(
                                            '${i + 1}',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w900,
                                              fontSize: 13,
                                            ),
                                          ),
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 1),
                                  child: TText(
                                    levels[i]['short'] as String,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: selected
                                          ? blue
                                          : TW.muted,
                                      fontSize: 9,
                                      height: 1.2,
                                      fontWeight: selected
                                          ? FontWeight.w800
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                    // Gembok ditempatkan di tengah garis antarlevel,
                    // bukan menggantikan nomor atau label level.
                    for (int i = 0; i < levels.length - 1; i++)
                      if (!_isLevelUnlocked(i + 1))
                        Positioned(
                          left: itemWidth * (i + 1) - 7,
                          top: 10,
                          child: Container(
                            width: 14,
                            height: 16,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: TW.pale,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Icon(
                              Icons.lock,
                              color: TW.muted,
                              size: 12,
                            ),
                          ),
                        ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // Thumbnail otomatis mencari gambar sesuai nama materi pada assets/.
  // Tidak menggunakan file bernomor atau subfolder khusus.
  Widget _playfulThumb({
    required String title,
    required String mode,
    required bool wide,
    bool completed = false,
    bool locked = false,
  }) {
    final width = mode == 'game'
        ? (wide ? 180.0 : 100.0)
        : (wide ? 130.0 : 82.0);
    final height = mode == 'game'
        ? (wide ? 145.0 : 108.0)
        : (wide ? 108.0 : 82.0);
    final path = _findIllustration(title, mode);
    return ClipRRect(
      borderRadius: BorderRadius.circular(17),
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (path != null)
              Image.asset(
                path,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  debugPrint('TrashPedia gagal memuat $path: $error');
                  return _noImageThumb(mode);
                },
              )
            else
              _noImageThumb(mode),
            if (locked)
              ColoredBox(
                color: const Color(0xFFF2F5F9).withValues(alpha: .55),
              ),
            if (locked)
              Center(
                child: Icon(Icons.lock_rounded,
                    size: 24, color: TW.muted),
              ),
            if (completed)
              const Positioned(
                top: 5,
                right: 5,
                child: Icon(Icons.check_circle_rounded,
                    color: Color(0xFF168F64), size: 21),
              ),
          ],
        ),
      ),
    );
  }

  Widget _noImageThumb(String mode) => ColoredBox(
    color: TW.pale,
    child: Center(
      child: Icon(
        mode == 'game' ? Icons.extension_rounded : Icons.menu_book_rounded,
        color: const Color(0xFF1677FF),
        size: 27,
      ),
    ),
  );

  Widget _lessonCard(int index, bool wide) {
    final item = currentLessons[index];
    final done = currentCompletedLessons.contains(index);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: TW.surface,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => _openLesson(index),
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Row(
              children: [
                _playfulThumb(
                  title: item['title'] as String,
                  mode: 'lesson',
                  wide: wide,
                  completed: done,
                ),
                const SizedBox(width: 13),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  TText(item['title'] as String, style: TextStyle(color: TW.ink, fontWeight: FontWeight.w900, fontSize: 14)),
                  const SizedBox(height: 5),
                  TText(item['desc'] as String, maxLines: 3, overflow: TextOverflow.ellipsis, style: TextStyle(color: TW.muted, fontSize: 11, height: 1.35)),
                  const SizedBox(height: 9),
                  Row(children: [
                    Icon(Icons.schedule, color: TW.ink, size: 17),
                    const SizedBox(width: 5),
                    TText('10 menit', style: TextStyle(color: TW.ink, fontSize: 11)),
                    const SizedBox(width: 13),
                    const Icon(Icons.stars_rounded, color: Color(0xFFFFB900), size: 19),
                    const SizedBox(width: 4),
                    TText(done ? 'Selesai' : '+ 50 poin', style: TextStyle(color: done ? const Color(0xFF0B9B62) : TW.ink, fontSize: 11, fontWeight: FontWeight.w900)),
                  ]),
                ])),
                const SizedBox(width: 4),
                Icon(done ? Icons.check_circle : Icons.chevron_right, color: done ? const Color(0xFF0B9B62) : TW.ink, size: 25),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _quizzes(bool wide) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      TText('Pilih Level Kuis', style: TextStyle(color: TW.ink, fontSize: 25, fontWeight: FontWeight.w900)),
      const SizedBox(height: 5),
      TText('Setiap level memiliki 5 kuis. Selesaikan kuis secara berurutan untuk membuka kuis dan level berikutnya.', style: TextStyle(color: TW.muted, fontSize: 14, height: 1.4)),
      const SizedBox(height: 16),
      ...List.generate(levels.length, (i) {
        final unlocked = _isQuizLevelUnlocked(i);
        final doneCount = List.generate(quizzes.length, (q) => q)
            .where((q) => completedQuizzes.contains(_quizId(i, q))).length;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Material(
            color: TW.surface,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {
                if (!unlocked) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: TText('Selesaikan semua kuis Level $i terlebih dahulu.')));
                  return;
                }
                _openQuiz(i);
              },
              child: Padding(
                padding: const EdgeInsets.all(13),
                child: Row(children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      width: wide ? 130 : 82,
                      height: wide ? 108 : 82,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            'assets/kuis level ${i + 1}.png',
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: TW.pale,
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.quiz_rounded,
                                color: blue,
                                size: 35,
                              ),
                            ),
                          ),
                          if (!unlocked)
                            Container(
                              color: const Color(0xFFEEF3FA)
                                  .withValues(alpha: .48),
                            ),
                          if (doneCount == quizzes.length)
                            const Positioned(
                              right: 5,
                              bottom: 5,
                              child: Icon(
                                Icons.check_circle_rounded,
                                color: Color(0xFF149E75),
                                size: 22,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4), decoration: BoxDecoration(color: TW.pale, borderRadius: BorderRadius.circular(9)), child: TText('Level ${i + 1}', style: TextStyle(color: TW.ink, fontWeight: FontWeight.w800, fontSize: 11))),
                    const SizedBox(height: 6),
                    TText(levels[i]['title'] as String, style: TextStyle(color: TW.ink, fontSize: 13, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 7),
                    Row(children: [Icon(Icons.description_outlined, color: TW.muted, size: 16), const SizedBox(width: 4), TText('$doneCount/${quizzes.length} kuis selesai', style: TextStyle(color: TW.muted, fontSize: 11)), const SizedBox(width: 10), Icon(Icons.schedule, color: TW.muted, size: 16), const SizedBox(width: 4), TText('± 10 menit', style: TextStyle(color: TW.muted, fontSize: 11))]),
                    const SizedBox(height: 7),
                    Row(children: [
                      Icon(unlocked ? (doneCount == quizzes.length ? Icons.check_circle : Icons.stars_rounded) : Icons.lock, color: unlocked ? const Color(0xFFFFB900) : TW.muted, size: 18),
                      const SizedBox(width: 5),
                      TText(!unlocked ? 'Selesaikan level sebelumnya' : doneCount == quizzes.length ? 'Semua kuis selesai' : '+ 50 poin per kuis', style: TextStyle(color: unlocked ? TW.ink : TW.muted, fontSize: 11, fontWeight: FontWeight.w800)),
                    ]),
                  ])),
                  Icon(unlocked ? Icons.chevron_right : Icons.lock_outline, color: TW.ink, size: 25),
                ]),
              ),
            ),
          ),
        );
      }),
    ]);
  }

  Widget _games(bool wide) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      TText('Pilih Permainan', style: TextStyle(color: TW.ink, fontSize: 25, fontWeight: FontWeight.w900)),
      const SizedBox(height: 5),
      TText('Mainkan permainan berikut dan kumpulkan poin!', style: TextStyle(color: TW.muted, fontSize: 14)),
      const SizedBox(height: 16),
      ...List.generate(games.length, (i) {
        final game = games[i];
        final color = game['color'] as Color;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Material(
            color: TW.surface,
            borderRadius: BorderRadius.circular(22),
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: () => _openGame(i),
              child: Padding(
                padding: const EdgeInsets.all(13),
                child: Row(children: [
                  _playfulThumb(
                    title: game['title'] as String,
                    mode: 'game',
                    wide: wide,
                  ),
                  const SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    TText(game['title'] as String, style: TextStyle(color: TW.ink, fontSize: 16, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 6),
                    TText(game['desc'] as String, style: TextStyle(color: TW.muted, fontSize: 12, height: 1.4)),
                    const SizedBox(height: 13),
                    Wrap(spacing: 12, runSpacing: 7, children: [
                      Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.schedule, color: TW.ink, size: 18), const SizedBox(width: 5), TText(game['time'] as String, style: TextStyle(color: TW.muted, fontSize: 11))]),
                      Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.stars_rounded, color: Color(0xFFFFB900), size: 20), const SizedBox(width: 4), TText('+ ${game['points']} poin', style: TextStyle(color: TW.ink, fontWeight: FontWeight.w900, fontSize: 11))]),
                    ]),
                  ])),
                  Icon(Icons.chevron_right, color: TW.ink, size: 27),
                ]),
              ),
            ),
          ),
        );
      }),
    ]);
  }

  void _openLesson(int index) {
    final levelAtOpen = selectedMaterialLevel;
    final item = lessonsByLevel[levelAtOpen][index];
    Navigator.push(context, MaterialPageRoute(builder: (_) => _LessonDetailPage(
      title: item['title'] as String,
      description: item['desc'] as String,
      index: index,
      onComplete: () {
        if (!mounted) return;
        setState(() {
          completedLessonIndexes.putIfAbsent(levelAtOpen, () => <int>{});
          completedLessonIndexes[levelAtOpen]!.add(index);
          HistoryCubit.instance.record(
            category: 'quiz',
            titleId: 'Materi selesai', titleEn: 'Lesson completed',
            summaryId: item['title'] as String, summaryEn: item['title'] as String,
            points: 50, rewardKey: 'lesson:$levelAtOpen-$index',
          );
          if (completedLessonIndexes[levelAtOpen]!.length == lessonsByLevel[levelAtOpen].length &&
              levelAtOpen < levels.length - 1) {
            completedLessonIndexes.putIfAbsent(levelAtOpen + 1, () => <int>{});
            selectedMaterialLevel = levelAtOpen + 1;
          }
        });
      },
    )));
  }

  void _openQuiz(int level) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => _QuizListPage(
      level: level,
      title: levels[level]['title'] as String,
      quizzes: quizzes,
      isCompleted: (quizIndex) => completedQuizzes.contains(_quizId(level, quizIndex)),
      isUnlocked: (quizIndex) => quizIndex == 0 || completedQuizzes.contains(_quizId(level, quizIndex - 1)),
      onOpenQuiz: (quizIndex) async {
        await Navigator.push(context, MaterialPageRoute(builder: (_) => _QuizPage(
          level: level + 1,
          quizIndex: quizIndex,
          title: quizzes[quizIndex]['title'] as String,
          onComplete: () {
            if (!mounted) return;
            setState(() {
              final id = _quizId(level, quizIndex);
              completedQuizzes.add(id);
              claimedQuizPoints.add(id);
            });
          },
        )));
      },
    )));
  }

  void _openGame(int index) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => _GamePage(
      title: games[index]['title'] as String,
      description: games[index]['desc'] as String,
      points: games[index]['points'] as int,
      onReward: () {
        if (!mounted) return;
        final gameTitle = games[index]['title'] as String;
        setState(() {
          if (completedGames.add(gameTitle)) {
            earnedGamePoints += games[index]['points'] as int;
          }
        });
      },
    )));
  }
}

class _LessonDetailPage extends StatelessWidget {
  final String title;
  final String description;
  final int index;
  final VoidCallback onComplete;

  const _LessonDetailPage({
    required this.title,
    required this.description,
    required this.index,
    required this.onComplete,
  });

  static const navy = Color(0xFF0C2947);
  static const blue = Color(0xFF1677FF);
  static const pale = Color(0xFFE3F3FF);
  static const muted = Color(0xFF637FA5);
  static const green = Color(0xFF159B70);

  Map<String, dynamic> get _content {
    final name = title.toLowerCase();

    if (name.contains('organik')) {
      return {
        'icon': Icons.eco_rounded,
        'tag': 'KENALI JENIS SAMPAH',
        'intro': 'Sampah organik berasal dari makhluk hidup dan umumnya dapat terurai secara alami. Jika dipilah dengan benar, sebagian sampah ini bisa dimanfaatkan kembali.',
        'sections': [
          {
            'title': 'Apa itu sampah organik?',
            'body': 'Sampah organik berasal dari bahan alami, seperti tumbuhan dan sisa makanan. Contohnya kulit buah, sisa sayuran, ampas kopi, dan daun kering. Lama penguraian bergantung pada bahan serta kondisi lingkungannya.',
            'examples': ['Kulit buah dan sisa sayuran', 'Daun atau bunga yang gugur', 'Sisa makanan yang tidak tercampur bahan berbahaya'],
          },
          {
            'title': 'Bagaimana cara mengelolanya?',
            'body': 'Pisahkan sampah organik dari plastik, logam, kaca, dan material lain. Sampah organik tertentu dapat diolah menjadi kompos dengan metode yang sesuai. Hindari mencampurkan bahan yang tidak cocok untuk proses pengomposan.',
            'examples': ['Sediakan wadah khusus sampah organik', 'Pisahkan dari kemasan plastik', 'Pelajari pengomposan sesuai jenis bahan'],
          },
        ],
        'fact': 'Sampah organik yang terpilah dapat menjadi bahan untuk pengomposan, bukan selalu harus berakhir sebagai sampah tercampur.',
        'action': 'Mulai hari ini, pisahkan kulit buah dan sisa sayuran dari sampah lainnya.',
      };
    }

    if (name.contains('anorganik') || name.contains('daur ulang') || name.contains('simbol')) {
      return {
        'icon': Icons.recycling_rounded,
        'tag': 'GUNAKAN KEMBALI',
        'intro': 'Sampah anorganik mencakup berbagai material yang perlu dipilah agar dapat digunakan kembali atau masuk ke jalur daur ulang yang sesuai.',
        'sections': [
          {
            'title': 'Kenali material anorganik',
            'body': 'Plastik, logam, kaca, dan kertas tertentu memiliki karakteristik yang berbeda. Tidak semua jenis plastik atau kemasan dapat diproses oleh setiap fasilitas daur ulang, sehingga penting untuk memeriksa ketentuan tempat pengumpulan.',
            'examples': ['Botol plastik dan kemasan tertentu', 'Kaleng logam', 'Kertas atau kardus yang masih layak diproses'],
          },
          {
            'title': 'Persiapkan sebelum disalurkan',
            'body': 'Pisahkan material berdasarkan jenisnya dan kosongkan sisa isi kemasan. Ikuti petunjuk pengelola bank sampah atau fasilitas daur ulang karena persyaratan penerimaan bisa berbeda-beda.',
            'examples': ['Kosongkan kemasan terlebih dahulu', 'Pisahkan berdasarkan jenis material', 'Setorkan hanya material yang diterima pengelola'],
          },
        ],
        'fact': 'Pemilahan membantu material yang masih bernilai masuk ke proses pemanfaatan yang lebih tepat.',
        'action': 'Pilih satu jenis kemasan di rumah dan pisahkan dari sampah sisa makanan.',
      };
    }

    if (name.contains('bank sampah') || name.contains('menabung sampah') || name.contains('ekonomi sirkular')) {
      return {
        'icon': Icons.storefront_rounded,
        'tag': 'KELOLA BERSAMA',
        'intro': 'Bank sampah membantu masyarakat mengumpulkan sampah terpilah agar material yang masih memiliki nilai dapat dimanfaatkan kembali.',
        'sections': [
          {
            'title': 'Mengenal bank sampah',
            'body': 'Bank sampah merupakan sarana pengumpulan sampah yang telah dipilah. Jenis material yang diterima, jadwal penyetoran, pencatatan, dan mekanisme imbal balik mengikuti kebijakan masing-masing pengelola.',
            'examples': ['Cari lokasi bank sampah terdekat', 'Periksa jenis sampah yang diterima', 'Tanyakan jadwal dan ketentuan penyetoran'],
          },
          {
            'title': 'Mengapa perlu berpartisipasi?',
            'body': 'Partisipasi warga membantu mengurangi sampah tercampur dan meningkatkan peluang pemanfaatan material. Kebiasaan ini juga mendorong kerja sama antara masyarakat dan pengelola lingkungan.',
            'examples': ['Kumpulkan material dalam kondisi sesuai ketentuan', 'Ikuti aturan pengelola', 'Ajak keluarga memilah sampah'],
          },
        ],
        'fact': 'Jenis material yang diterima dan nilai tukarnya dapat berbeda pada setiap bank sampah.',
        'action': 'Cari tahu lokasi bank sampah terdekat dan tanyakan jenis material yang mereka terima.',
      };
    }

    if (name.contains('teknologi') || name.contains('digital') || name.contains('inovasi') || name.contains('smart waste') || name.contains('ai')) {
      return {
        'icon': Icons.memory_rounded,
        'tag': 'INOVASI LINGKUNGAN',
        'intro': 'Teknologi dan data dapat membantu pengelolaan sampah menjadi lebih terukur, terarah, dan mudah dievaluasi.',
        'sections': [
          {
            'title': 'Peran teknologi dalam pengelolaan sampah',
            'body': 'Teknologi dapat mendukung pencatatan laporan, penyebaran informasi, pemantauan, dan pengenalan jenis sampah. Manfaatnya bergantung pada kualitas data serta bagaimana sistem digunakan oleh masyarakat dan pengelola.',
            'examples': ['Pencatatan laporan secara digital', 'Pemantauan informasi pengelolaan', 'Pengenalan jenis material dengan bantuan teknologi'],
          },
          {
            'title': 'Mengenal Smart Waste Management',
            'body': 'Smart Waste Management memanfaatkan informasi dan teknologi untuk membantu proses pengelolaan sampah. Dalam konteks kota cerdas, data dapat membantu menentukan prioritas, mengidentifikasi masalah, dan mendukung koordinasi berbagai pihak.',
            'examples': ['Menggunakan data untuk evaluasi', 'Melaporkan masalah melalui aplikasi', 'Mendukung keputusan berbasis informasi'],
          },
        ],
        'fact': 'Laporan warga yang memiliki informasi lokasi dan kondisi yang jelas dapat membantu pengelola memahami masalah di lapangan.',
        'action': 'Saat menemukan masalah sampah, sampaikan laporan yang jelas dan sertakan lokasi yang tepat.',
      };
    }

    if (name.contains('aksi') || name.contains('kolaborasi') || name.contains('rencana aksi')) {
      return {
        'icon': Icons.volunteer_activism_rounded,
        'tag': 'MULAI DARI DIRI SENDIRI',
        'intro': 'Lingkungan yang bersih membutuhkan kebiasaan yang konsisten serta kerja sama antara warga, komunitas, dan pengelola.',
        'sections': [
          {
            'title': 'Mulai dari kebiasaan kecil',
            'body': 'Mengurangi barang sekali pakai, menggunakan kembali barang yang masih layak, dan memilah sampah adalah langkah yang dapat dimulai dari rumah. Pilih kebiasaan yang realistis agar dapat dilakukan secara konsisten.',
            'examples': ['Membawa botol minum sendiri', 'Menggunakan tas belanja ulang pakai', 'Memilah sampah di rumah'],
          },
          {
            'title': 'Ajak lingkungan sekitar',
            'body': 'Pengelolaan sampah lebih mudah dilakukan ketika warga dan pengelola saling bekerja sama. Informasi yang jelas membantu semua pihak mengetahui masalah dan tindakan yang perlu dilakukan.',
            'examples': ['Berbagi informasi pemilahan', 'Mengikuti kegiatan kebersihan', 'Melaporkan tumpukan sampah yang mengganggu'],
          },
        ],
        'fact': 'Kebiasaan yang dilakukan secara konsisten lebih mudah menjadi bagian dari rutinitas sehari-hari.',
        'action': 'Tentukan satu kebiasaan ramah lingkungan yang akan kamu lakukan mulai hari ini.',
      };
    }

    if (name.contains('dampak')) {
      return {
        'icon': Icons.public_rounded,
        'tag': 'PAHAMI DAMPAKNYA',
        'intro': 'Sampah yang tidak dikelola dengan baik dapat mengganggu lingkungan, kesehatan, dan kenyamanan masyarakat.',
        'sections': [
          {
            'title': 'Dampak terhadap lingkungan',
            'body': 'Sampah yang dibuang sembarangan dapat mengotori lingkungan dan mencemari tanah atau air. Sampah yang menyumbat saluran juga dapat menghambat aliran air dan meningkatkan risiko genangan.',
            'examples': ['Saluran air tersumbat', 'Lingkungan terlihat kotor', 'Pencemaran tanah dan air'],
          },
          {
            'title': 'Dampak terhadap masyarakat',
            'body': 'Tumpukan sampah dapat menimbulkan bau, mengurangi kenyamanan ruang publik, dan menciptakan kondisi yang tidak sehat jika dibiarkan. Penanganan perlu dilakukan sesuai jenis masalah dan kewenangan pihak terkait.',
            'examples': ['Bau tidak sedap', 'Aktivitas warga terganggu', 'Kebersihan ruang publik menurun'],
          },
        ],
        'fact': 'Mencegah sampah masuk ke saluran air merupakan salah satu langkah menjaga lingkungan permukiman.',
        'action': 'Buang sampah pada tempatnya dan laporkan tumpukan sampah yang mengganggu.',
      };
    }

    if (name.contains('memilah') || name.contains('mengurangi sampah') || name.contains('3r')) {
      return {
        'icon': Icons.delete_sweep_rounded,
        'tag': 'KEBIASAAN BAIK',
        'intro': 'Pemilahan membantu memisahkan sampah berdasarkan karakteristiknya sehingga penanganan berikutnya lebih tepat.',
        'sections': [
          {
            'title': 'Mengapa sampah perlu dipilah?',
            'body': 'Sampah organik, plastik, logam, kaca, dan material lain membutuhkan cara penanganan yang berbeda. Jika tercampur, proses pengumpulan dan pemanfaatan kembali bisa menjadi lebih sulit.',
            'examples': ['Pisahkan sampah organik', 'Kumpulkan material yang dapat didaur ulang', 'Ikuti aturan pemilahan setempat'],
          },
          {
            'title': 'Terapkan prinsip 3R',
            'body': 'Reduce berarti mengurangi timbulan sampah, reuse berarti menggunakan kembali barang yang masih layak, dan recycle berarti mendaur ulang material melalui proses yang sesuai.',
            'examples': ['Kurangi kemasan sekali pakai', 'Gunakan kembali wadah yang layak', 'Salurkan material ke fasilitas yang menerima'],
          },
        ],
        'fact': 'Mengurangi sampah sejak awal dapat mengurangi jumlah material yang harus ditangani pada tahap berikutnya.',
        'action': 'Terapkan satu langkah reduce, reuse, atau recycle dalam aktivitas harianmu.',
      };
    }

    return {
      'icon': Icons.menu_book_rounded,
      'tag': 'DASAR PENGELOLAAN SAMPAH',
      'intro': 'Memahami sampah adalah langkah awal untuk membangun kebiasaan pengelolaan lingkungan yang lebih baik.',
      'sections': [
        {
          'title': 'Apa itu sampah?',
          'body': 'Sampah adalah sisa kegiatan sehari-hari manusia dan/atau proses alam yang berbentuk padat. Sampah perlu dikelola agar tidak mencemari lingkungan dan mengganggu kehidupan masyarakat.',
          'examples': ['Sisa makanan', 'Kemasan plastik', 'Kertas dan kardus bekas'],
        },
        {
          'title': 'Mengapa sampah harus dikelola?',
          'body': 'Pengelolaan sampah membantu menjaga kebersihan lingkungan, mengurangi pencemaran, dan memanfaatkan kembali material yang masih memiliki nilai guna. Penanganan yang tepat juga membantu mengurangi sampah yang tercampur.',
          'examples': ['Buang sampah pada tempatnya', 'Pilah berdasarkan jenis', 'Kurangi barang sekali pakai'],
        },
      ],
      'fact': 'Sampah yang dipilah dengan benar lebih mudah diarahkan ke metode penanganan yang sesuai.',
      'action': 'Amati jenis sampah yang paling sering kamu hasilkan dan coba pisahkan mulai hari ini.',
    };
  }

  @override
  Widget build(BuildContext context) {
    final content = _content;
    final sections = content['sections'] as List<Map<String, dynamic>>;

    return Scaffold(
      backgroundColor: TW.page,
      appBar: AppBar(
        backgroundColor: TW.page,
        foregroundColor: TW.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: TText(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 19),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(18, 8, 18, 24),
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1769E8), Color(0xFF20BBD0)],
              ),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: blue.withValues(alpha: 0.18),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
                      ),
                      child: TText(
                        'MATERI ${index + 1} DARI 4',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.auto_awesome_rounded, color: Color(0xFFFFD96A), size: 25),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TText(
                            content['tag'] as String,
                            style: const TextStyle(
                              color: Color(0xFFC8F2FF),
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 10),
                          TText(
                            title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 27,
                              height: 1.15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.17),
                        borderRadius: BorderRadius.circular(23),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                      ),
                      child: Icon(content['icon'] as IconData, size: 43, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TText(
                  description,
                  style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.6),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.menu_book_rounded, color: Colors.white, size: 23),
                      SizedBox(width: 10),
                      Expanded(
                        child: TText(
                          'Pahami konsepnya, kenali contohnya, lalu praktikkan dalam keseharian.',
                          style: TextStyle(color: Colors.white, fontSize: 11, height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _MaterialSectionHeading(
                  eyebrow: 'MULAI BELAJAR',
                  title: 'Gambaran Materi',
                  icon: Icons.lightbulb_outline_rounded,
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: TW.pale,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: TW.line),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 43,
                        height: 43,
                        decoration: BoxDecoration(color: TW.surface, borderRadius: BorderRadius.circular(14)),
                        child: const Icon(Icons.tips_and_updates_rounded, color: blue, size: 25),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: TText(
                          content['intro'] as String,
                          style: TextStyle(color: TW.ink, fontSize: 13, height: 1.65, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                const _MaterialSectionHeading(
                  eyebrow: 'PELAJARI LEBIH DALAM',
                  title: 'Materi Pembelajaran',
                  icon: Icons.menu_book_rounded,
                ),
                const SizedBox(height: 14),
                ...List.generate(sections.length, (sectionIndex) {
                  final section = sections[sectionIndex];
                  final examples = section['examples'] as List<String>;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 15),
                    padding: const EdgeInsets.all(19),
                    decoration: BoxDecoration(
                      color: TW.surface,
                      borderRadius: BorderRadius.circular(23),
                      border: Border.all(color: TW.line),
                      boxShadow: [
                        BoxShadow(
                          color: navy.withValues(alpha: 0.035),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(color: TW.pale, borderRadius: BorderRadius.circular(12)),
                              child: Center(
                                child: TText(
                                  '${sectionIndex + 1}',
                                  style: const TextStyle(color: blue, fontWeight: FontWeight.w900, fontSize: 17),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 7),
                                child: TText(
                                  section['title'] as String,
                                  style: TextStyle(color: TW.ink, fontSize: 17, fontWeight: FontWeight.w900),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        TText(
                          section['body'] as String,
                          style: TextStyle(color: TW.muted, fontSize: 13, height: 1.8),
                        ),
                        const SizedBox(height: 17),
                        Divider(color: TW.line),
                        const SizedBox(height: 10),
                        TText(
                          'CONTOH DALAM KEHIDUPAN SEHARI-HARI',
                          style: TextStyle(color: TW.muted, fontSize: 9, letterSpacing: 0.7, fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 12),
                        ...examples.map(
                          (example) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.check_circle_rounded, color: green, size: 19),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: TText(
                                    example,
                                    style: TextStyle(color: TW.ink, fontSize: 12, height: 1.5),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(19),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFFFFF5D9), Color(0xFFFFFBEE)]),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: TW.line),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 43,
                        height: 43,
                        decoration: const BoxDecoration(color: Color(0xFFFFE7A4), shape: BoxShape.circle),
                        child: const Icon(Icons.lightbulb_rounded, color: Color(0xFFB77900), size: 25),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const TText(
                              'TAHUKAH KAMU?',
                              style: TextStyle(color: Color(0xFF946200), fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 0.8),
                            ),
                            const SizedBox(height: 8),
                            TText(
                              content['fact'] as String,
                              style: TextStyle(color: TW.muted, fontSize: 13, height: 1.65),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(19),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE1F8ED),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0xFFC4EED9)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.eco_rounded, color: green, size: 24),
                          SizedBox(width: 9),
                          TText('Aksi Nyata', style: TextStyle(color: Color(0xFF08764F), fontSize: 17, fontWeight: FontWeight.w900)),
                        ],
                      ),
                      const SizedBox(height: 11),
                      TText(
                        content['action'] as String,
                        style: TextStyle(color: TW.muted, fontSize: 13, height: 1.7),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 13, 20, 15),
          decoration: BoxDecoration(
            color: TW.surface,
            boxShadow: [
              BoxShadow(color: navy.withValues(alpha: 0.07), blurRadius: 18, offset: const Offset(0, -5)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.stars_rounded, color: Color(0xFFFFB900), size: 21),
                  SizedBox(width: 6),
                  TText(
                    'Selesaikan materi untuk mendapatkan +50 poin',
                    style: TextStyle(color: TW.muted, fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 11),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
                  ),
                  onPressed: () {
                    onComplete();
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.check_circle_outline_rounded),
                  label: const TText(
                    'Tandai Materi Selesai',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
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

class _MaterialSectionHeading extends StatelessWidget {
  final String eyebrow;
  final String title;
  final IconData icon;

  const _MaterialSectionHeading({
    required this.eyebrow,
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 45,
          height: 45,
          decoration: BoxDecoration(
            color: TW.pale,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: const Color(0xFF1677FF), size: 25),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TText(
                eyebrow,
                style: const TextStyle(
                  color: Color(0xFF1677FF),
                  fontSize: 9,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              TText(
                title,
                style: TextStyle(
                  color: TW.ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuizListPage extends StatefulWidget {
  final int level;
  final String title;
  final List<Map<String, dynamic>> quizzes;
  final bool Function(int) isCompleted;
  final bool Function(int) isUnlocked;
  final Future<void> Function(int) onOpenQuiz;

  const _QuizListPage({required this.level, required this.title, required this.quizzes, required this.isCompleted, required this.isUnlocked, required this.onOpenQuiz});

  @override
  State<_QuizListPage> createState() => _QuizListPageState();
}

class _QuizListPageState extends State<_QuizListPage> {
  static const navy = Color(0xFF0C2947);
  static const blue = Color(0xFF1677FF);
  static const green = Color(0xFF159765);
  static const muted = Color(0xFF637FA5);
  static const bg = Color(0xFFF5FAFF);

  @override
  Widget build(BuildContext context) {
    final total = widget.quizzes.length;
    final doneCount = List.generate(total, widget.isCompleted).where((d) => d).length;

    return Scaffold(
      backgroundColor: TW.page,
      appBar: AppBar(
        backgroundColor: TW.page,
        foregroundColor: TW.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: TText('Kuis Level ${widget.level + 1}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
        children: [
          // RINGKASAN
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1677FF), Color(0xFF26B9D1)],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [BoxShadow(color: blue.withValues(alpha: .2), blurRadius: 18, offset: const Offset(0, 8))],
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -30,
                  top: -40,
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .1)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: .2), borderRadius: BorderRadius.circular(20)),
                        child: TText('LEVEL ${widget.level + 1}',
                            style: const TextStyle(color: Colors.white, fontSize: 10.5, letterSpacing: .8, fontWeight: FontWeight.w900)),
                      ),
                      const SizedBox(height: 10),
                      TText(widget.title, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 6),
                      TText(
                        'Selesaikan kuis satu per satu. Kuis berikutnya terbuka setelah kuis sebelumnya selesai.',
                        style: TextStyle(color: Colors.white.withValues(alpha: .9), fontSize: 12, height: 1.45),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: total == 0 ? 0 : doneCount / total,
                                minHeight: 7,
                                color: Colors.white,
                                backgroundColor: Colors.white.withValues(alpha: .25),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          TText('$doneCount/$total selesai',
                              style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w900)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // DAFTAR KUIS
          ...List.generate(total, (i) {
            final unlocked = widget.isUnlocked(i);
            final done = widget.isCompleted(i);
            final quiz = widget.quizzes[i];
            final image = 'assets/sampul kuis ${(i % 5) + 1}.jpg';

            Widget thumb = ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                width: 78,
                height: 78,
                child: Image.asset(
                  image,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: TW.pale,
                    child: Icon(quiz['icon'] as IconData, color: blue, size: 30),
                  ),
                ),
              ),
            );
            if (!unlocked) {
              // Kuis terkunci: gambar dibuat abu-abu + ikon gembok.
              thumb = Stack(
                children: [
                  ColorFiltered(
                    colorFilter: const ColorFilter.matrix([
                      0.33, 0.33, 0.33, 0, 0,
                      0.33, 0.33, 0.33, 0, 0,
                      0.33, 0.33, 0.33, 0, 0,
                      0, 0, 0, 1, 0,
                    ]),
                    child: thumb,
                  ),
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: navy.withValues(alpha: .35),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.lock_rounded, color: Colors.white, size: 26),
                    ),
                  ),
                ],
              );
            } else if (done) {
              thumb = Stack(
                clipBehavior: Clip.none,
                children: [
                  thumb,
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      decoration: BoxDecoration(color: TW.surface, shape: BoxShape.circle),
                      padding: const EdgeInsets.all(2),
                      child: const Icon(Icons.check_circle_rounded, color: green, size: 22),
                    ),
                  ),
                ],
              );
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Material(
                color: TW.surface,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: !unlocked
                      ? () => ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: TText('Selesaikan Kuis $i terlebih dahulu.')),
                          )
                      : () async {
                          await widget.onOpenQuiz(i);
                          if (mounted) setState(() {});
                        },
                  child: Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: done ? green.withValues(alpha: .35) : TW.line),
                    ),
                    child: Row(
                      children: [
                        thumb,
                        const SizedBox(width: 13),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: done ? green.withValues(alpha: .1) : TW.pale,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: TText('Kuis ${i + 1}',
                                    style: TextStyle(color: done ? green : blue, fontSize: 10, fontWeight: FontWeight.w900)),
                              ),
                              const SizedBox(height: 6),
                              TText(quiz['title'] as String,
                                  style: TextStyle(
                                      color: unlocked ? TW.ink : TW.muted, fontWeight: FontWeight.w900, fontSize: 15)),
                              const SizedBox(height: 6),
                              if (done)
                                const TText('Selesai · poin sudah diklaim',
                                    style: TextStyle(color: green, fontSize: 11, fontWeight: FontWeight.w700))
                              else if (unlocked)
                                Row(
                                  children: [
                                    Icon(Icons.help_outline_rounded, size: 13, color: TW.muted),
                                    SizedBox(width: 4),
                                    TText('5 soal', style: TextStyle(color: TW.muted, fontSize: 11)),
                                    SizedBox(width: 10),
                                    Icon(Icons.stars_rounded, size: 14, color: Color(0xFFFFB21A)),
                                    SizedBox(width: 3),
                                    TText('+50 poin',
                                        style: TextStyle(color: Color(0xFFDE9A19), fontSize: 11, fontWeight: FontWeight.w800)),
                                  ],
                                )
                              else
                                TText('Terkunci · selesaikan kuis sebelumnya',
                                    style: TextStyle(color: TW.muted, fontSize: 11)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: done
                                ? green.withValues(alpha: .1)
                                : unlocked
                                    ? const Color(0xFFE7F1FF)
                                    : const Color(0xFFF0F3F7),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            done
                                ? Icons.replay_rounded
                                : unlocked
                                    ? Icons.play_arrow_rounded
                                    : Icons.lock_rounded,
                            color: done ? green : unlocked ? blue : muted,
                            size: 19,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _QuizPage extends StatefulWidget {
  final int level;
  final int quizIndex;
  final String title;
  final VoidCallback onComplete;
  const _QuizPage({required this.level, required this.quizIndex, required this.title, required this.onComplete});

  @override
  State<_QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<_QuizPage> {
  static const navy = Color(0xFF0C2947);
  static const blue = Color(0xFF1677FF);
  static const muted = Color(0xFF637FA5);
  static const bg = Color(0xFFF1F8FF);
  static const green = Color(0xFF159765);
  static const red = Color(0xFFE5484D);

  int question = 0;
  int? selected;
  int score = 0;
  bool submitted = false;
  bool _finished = false;
  int _reward = 0;

  List<Map<String, dynamic>> get questions {
    const quizSets = [
      [
        {'q': 'Manakah contoh sampah organik?', 'options': ['Botol plastik', 'Sisa kulit buah', 'Kaleng minuman', 'Kaca'], 'answer': 1, 'explain': 'Kulit buah berasal dari makhluk hidup dan dapat terurai secara alami.'},
        {'q': 'Mengapa sampah perlu dipilah?', 'options': ['Agar tercampur semua', 'Agar mudah dikelola', 'Agar bertambah banyak', 'Agar sulit didaur ulang'], 'answer': 1, 'explain': 'Pemilahan membantu menentukan cara pengolahan yang sesuai untuk setiap jenis sampah.'},
        {'q': 'Apa yang sebaiknya dilakukan pada botol plastik bersih?', 'options': ['Dibuang ke sungai', 'Dibakar di halaman', 'Dipilah untuk didaur ulang', 'Dikubur bersama sampah lain'], 'answer': 2, 'explain': 'Botol plastik yang dipilah dapat digunakan kembali atau disalurkan ke proses daur ulang.'},
        {'q': 'Apa dampak membuang sampah ke selokan?', 'options': ['Air menjadi lebih bersih', 'Menyumbat aliran air', 'Mengurangi pencemaran', 'Menyuburkan jalan'], 'answer': 1, 'explain': 'Sampah dapat menyumbat drainase dan meningkatkan risiko genangan atau banjir.'},
        {'q': 'Manakah tindakan menjaga lingkungan?', 'options': ['Memakai plastik sekali pakai terus-menerus', 'Membuang sampah sembarangan', 'Memilah sampah sesuai jenisnya', 'Membakar semua sampah'], 'answer': 2, 'explain': 'Memilah sampah membantu proses pengolahan dan mengurangi pencemaran lingkungan.'},
      ],
      [
        {'q': 'Apa yang termasuk sampah anorganik?', 'options': ['Sisa nasi', 'Daun kering', 'Kulit pisang', 'Botol plastik'], 'answer': 3, 'explain': 'Botol plastik termasuk sampah anorganik yang membutuhkan pengelolaan khusus seperti daur ulang.'},
        {'q': 'Contoh sampah B3 rumah tangga adalah ...', 'options': ['Sisa sayuran', 'Baterai bekas', 'Daun gugur', 'Kulit buah'], 'answer': 1, 'explain': 'Baterai bekas dapat mengandung bahan berbahaya sehingga tidak boleh dicampur dengan sampah biasa.'},
        {'q': 'Ke mana sisa makanan sebaiknya diolah?', 'options': ['Menjadi kompos', 'Ke sungai', 'Dibakar bersama plastik', 'Ke saluran air'], 'answer': 0, 'explain': 'Sisa makanan organik dapat diolah menjadi kompos dengan proses yang tepat.'},
        {'q': 'Mengapa baterai tidak boleh dibuang sembarangan?', 'options': ['Membuat tanah lebih subur', 'Bisa mencemari lingkungan', 'Mudah menjadi kompos', 'Tidak memiliki kandungan apa pun'], 'answer': 1, 'explain': 'Bahan di dalam baterai dapat mencemari tanah dan air jika penanganannya tidak tepat.'},
        {'q': 'Sampah kertas yang masih bersih sebaiknya ...', 'options': ['Dibasahi lalu dibuang', 'Dicampur sisa makanan', 'Dikumpulkan untuk didaur ulang', 'Dibakar di ruang tertutup'], 'answer': 2, 'explain': 'Kertas bersih lebih mudah diproses kembali menjadi bahan daur ulang.'},
      ],
      [
        {'q': 'Apa prinsip utama 3R?', 'options': ['Reduce, Reuse, Recycle', 'Remove, Return, Repair', 'Read, Repeat, Record', 'Recycle, Replace, Reject'], 'answer': 0, 'explain': '3R berarti mengurangi sampah, menggunakan kembali barang, dan mendaur ulang.'},
        {'q': 'Contoh reduce dalam kehidupan sehari-hari adalah ...', 'options': ['Membeli barang berlebihan', 'Membawa tas belanja pakai ulang', 'Membuang barang yang masih baik', 'Menggunakan banyak kemasan'], 'answer': 1, 'explain': 'Tas pakai ulang mengurangi kebutuhan kantong plastik sekali pakai.'},
        {'q': 'Menggunakan kembali stoples sebagai wadah merupakan contoh ...', 'options': ['Reduce', 'Reuse', 'Residu', 'Pembakaran'], 'answer': 1, 'explain': 'Reuse adalah memakai kembali barang yang masih layak tanpa langsung membuangnya.'},
        {'q': 'Tujuan mendaur ulang bahan adalah ...', 'options': ['Menambah timbunan sampah', 'Mengotori air', 'Mengolah bahan menjadi produk baru', 'Membuat semua sampah berbahaya'], 'answer': 2, 'explain': 'Daur ulang memproses bahan bekas agar dapat dimanfaatkan kembali sebagai produk atau bahan baru.'},
        {'q': 'Pilihan terbaik sebelum membeli barang baru adalah ...', 'options': ['Memeriksa apakah barang lama masih bisa dipakai', 'Membuang barang lama tanpa alasan', 'Membeli dua kali lebih banyak', 'Memilih kemasan berlapis-lapis'], 'answer': 0, 'explain': 'Memanfaatkan barang yang masih layak dapat mengurangi konsumsi dan timbulan sampah.'},
      ],
      [
        {'q': 'Apa fungsi bank sampah?', 'options': ['Tempat mencampur semua limbah', 'Tempat menyimpan dan mengelola sampah terpilah', 'Tempat membuang limbah ke sungai', 'Tempat membakar sampah terbuka'], 'answer': 1, 'explain': 'Bank sampah mengumpulkan sampah yang telah dipilah agar memiliki nilai guna atau nilai ekonomi.'},
        {'q': 'Mengapa sampah perlu dibersihkan sebelum disetor?', 'options': ['Supaya lebih berat karena air', 'Agar kualitas bahan daur ulang terjaga', 'Agar tercampur dengan sisa makanan', 'Agar tidak bisa diproses'], 'answer': 1, 'explain': 'Sampah yang relatif bersih membantu menjaga kualitas bahan dan memudahkan pengelolaan.'},
        {'q': 'Contoh sampah yang umumnya dapat disetor ke bank sampah adalah ...', 'options': ['Sisa kuah makanan', 'Popok kotor', 'Botol plastik yang sudah dipilah', 'Lumpur selokan'], 'answer': 2, 'explain': 'Botol plastik yang dipilah sesuai ketentuan bank sampah dapat menjadi bahan daur ulang.'},
        {'q': 'Apa manfaat menimbang sampah saat penyetoran?', 'options': ['Mengetahui jumlah sampah yang disetorkan', 'Mengubah plastik menjadi organik', 'Membuat sampah tidak terlihat', 'Menghilangkan kebutuhan pencatatan'], 'answer': 0, 'explain': 'Penimbangan memberi data jumlah setoran yang dapat digunakan untuk pencatatan dan perhitungan nilai.'},
        {'q': 'Siapa yang berperan menjaga keberhasilan bank sampah?', 'options': ['Hanya petugas kebersihan', 'Hanya pemilik toko', 'Warga, pengelola, dan pihak terkait', 'Tidak memerlukan partisipasi siapa pun'], 'answer': 2, 'explain': 'Bank sampah berjalan lebih baik jika warga memilah dan menyetor sampah serta pengelola mengatur pencatatannya.'},
      ],
      [
        {'q': 'Apa dampak sampah plastik di sungai?', 'options': ['Meningkatkan kualitas air', 'Mengganggu ekosistem dan aliran air', 'Menjadi sumber air bersih', 'Menghilangkan seluruh pencemaran'], 'answer': 1, 'explain': 'Sampah plastik dapat mencemari perairan, mengganggu satwa, dan menyumbat aliran.'},
        {'q': 'Mengapa membakar sampah plastik secara terbuka berbahaya?', 'options': ['Menghasilkan udara bersih', 'Dapat menghasilkan asap berbahaya', 'Selalu mengubah plastik menjadi kompos', 'Tidak menimbulkan dampak'], 'answer': 1, 'explain': 'Pembakaran terbuka dapat menghasilkan polutan udara yang berisiko bagi kesehatan dan lingkungan.'},
        {'q': 'Cara tepat mengurangi sampah saat membeli minuman adalah ...', 'options': ['Meminta beberapa gelas plastik', 'Membawa botol minum sendiri', 'Membuang botol di jalan', 'Menggunakan sedotan sebanyak mungkin'], 'answer': 1, 'explain': 'Botol minum pakai ulang membantu mengurangi kemasan sekali pakai.'},
        {'q': 'Apa yang perlu dilakukan ketika melihat tumpukan sampah liar?', 'options': ['Menambah sampah di lokasi', 'Membiarkannya selalu', 'Melaporkan lokasi melalui kanal yang tersedia', 'Mendorong sampah ke selokan'], 'answer': 2, 'explain': 'Laporan dengan lokasi dan informasi yang jelas membantu pihak terkait menindaklanjuti masalah.'},
        {'q': 'Kebiasaan mana yang mendukung kota lebih bersih?', 'options': ['Memilah sampah dan membuangnya pada tempat sesuai', 'Membuang sampah dari kendaraan', 'Mencampur limbah berbahaya dengan organik', 'Membuang sampah ke sungai saat hujan'], 'answer': 0, 'explain': 'Pemilahan dan pembuangan yang benar mendukung pengelolaan sampah yang lebih aman dan tertata.'},
      ],
    ];
    return quizSets[widget.quizIndex % quizSets.length];
  }

  void _nextOrFinish() {
    if (!submitted) {
      setState(() {
        submitted = true;
        if (selected == questions[question]['answer']) score++;
      });
      return;
    }

    if (question < questions.length - 1) {
      setState(() {
        question++;
        selected = null;
        submitted = false;
      });
      return;
    }

    if (_finished) return;
    _finished = true;
    _reward = HistoryCubit.instance.record(
      category: 'quiz', titleId: 'Kuis ${widget.quizIndex + 1} selesai',
      titleEn: 'Quiz ${widget.quizIndex + 1} completed',
      summaryId: 'Level ${widget.level} • $score/${questions.length} jawaban benar',
      summaryEn: 'Level ${widget.level} • $score/${questions.length} correct answers',
      detailId: '${widget.title}\nSoal dijawab: ${questions.length}\nBenar: $score\nSalah: ${questions.length - score}',
      detailEn: '${widget.title}\nQuestions answered: ${questions.length}\nCorrect: $score\nIncorrect: ${questions.length - score}',
      points: 50, rewardKey: 'quiz:${widget.level - 1}-${widget.quizIndex}',
    );
    widget.onComplete();
    final total = questions.length;
    final ratio = total == 0 ? 0.0 : score / total;
    final stars = ratio >= .8 ? 3 : ratio >= .5 ? 2 : ratio > 0 ? 1 : 0;
    final headline = switch (stars) {
      3 => 'Sempurna!',
      2 => 'Kerja bagus!',
      1 => 'Lumayan, terus berlatih!',
      _ => 'Tetap semangat!',
    };
    final message = score == total
        ? 'Kamu menguasai materi ini. Pertahankan!'
        : stars >= 2
            ? 'Terus belajar supaya pemahamanmu makin kuat.'
            : 'Pelajari kembali materinya dan coba lagi ya.';
    final accent = stars >= 2 ? green : stars == 1 ? const Color(0xFFFFB21A) : red;

    Widget statBox(IconData icon, String value, String label, Color color) => Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withValues(alpha: .18)),
            ),
            child: Column(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(height: 5),
                TText(value, style: TextStyle(color: TW.ink, fontSize: 17, fontWeight: FontWeight.w900)),
                const SizedBox(height: 1),
                TText(label, textAlign: TextAlign.center, style: TextStyle(color: TW.muted, fontSize: 10)),
              ],
            ),
          ),
        );

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        backgroundColor: TW.surface,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // HEADER: sampul kuis + bintang
              SizedBox(
                height: 170,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      'assets/sampul kuis ${(widget.quizIndex % 5) + 1}.jpg',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(colors: [Color(0xFF1677FF), Color(0xFF20BBD0)]),
                        ),
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [navy.withValues(alpha: .15), navy.withValues(alpha: .78)],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 18,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(3, (i) {
                          final on = i < stars;
                          return Padding(
                            padding: EdgeInsets.only(left: 4, right: 4, top: i == 1 ? 0 : 10),
                            child: Icon(
                              on ? Icons.star_rounded : Icons.star_outline_rounded,
                              color: on ? const Color(0xFFFFC53D) : Colors.white.withValues(alpha: .55),
                              size: i == 1 ? 50 : 40,
                              shadows: on ? const [Shadow(color: Color(0x66000000), blurRadius: 10)] : null,
                            ),
                          );
                        }),
                      ),
                    ),
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 14,
                      child: Column(
                        children: [
                          TText(
                            widget.title,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 2),
                          TText(
                            'KUIS ${widget.quizIndex + 1} · LEVEL ${widget.level}',
                            style: TextStyle(color: Colors.white.withValues(alpha: .85), fontSize: 10.5, letterSpacing: 1.2, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 22),
                child: Column(
                  children: [
                    TText(headline,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: TW.ink, fontSize: 22, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 6),
                    TText(message,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: TW.muted, fontSize: 13, height: 1.45)),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: TW.pale.withValues(alpha: .6), borderRadius: BorderRadius.circular(18)),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 62,
                            height: 62,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox.expand(
                                  child: CircularProgressIndicator(
                                    value: ratio,
                                    strokeWidth: 7,
                                    strokeCap: StrokeCap.round,
                                    color: accent,
                                    backgroundColor: TW.line,
                                  ),
                                ),
                                TText('${(ratio * 100).round()}%',
                                    style: TextStyle(color: accent, fontSize: 14, fontWeight: FontWeight.w900)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TText('$score dari $total',
                                    style: TextStyle(color: TW.ink, fontSize: 18, fontWeight: FontWeight.w900)),
                                TText('jawaban benar', style: TextStyle(color: TW.muted, fontSize: 12)),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: LinearProgressIndicator(
                                    value: ratio,
                                    minHeight: 6,
                                    color: accent,
                                    backgroundColor: TW.line,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        statBox(Icons.cancel_outlined, '${total - score}', 'Jawaban salah', red),
                        const SizedBox(width: 10),
                        statBox(
                          Icons.stars_rounded,
                          _reward > 0 ? '+$_reward' : '0',
                          _reward > 0 ? 'Poin diperoleh' : 'Poin sudah diklaim',
                          const Color(0xFFFFB21A),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: blue,
                              side: const BorderSide(color: blue),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: () {
                              Navigator.pop(dialogContext);
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => _QuizPage(
                                    level: widget.level,
                                    quizIndex: widget.quizIndex,
                                    title: widget.title,
                                    onComplete: widget.onComplete,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.replay_rounded, size: 19),
                            label: const TText('Ulangi', style: TextStyle(fontWeight: FontWeight.w900)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: blue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: () {
                              Navigator.pop(dialogContext);
                              Navigator.pop(context);
                            },
                            icon: const Icon(Icons.list_alt_rounded, size: 19),
                            label: const TText('Daftar Kuis', style: TextStyle(fontWeight: FontWeight.w900)),
                          ),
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
    );
  }

  // Gambar ilustrasi untuk setiap soal (assets/soal kuis <set>-<nomor>.jpg).
  Widget _questionImage() {
    final set = (widget.quizIndex % 5) + 1;
    final path = 'assets/soal kuis $set-${question + 1}.jpg';
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              child: Image.asset(
                path,
                key: ValueKey(path),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: TW.pale,
                  child: const Icon(Icons.recycling_rounded, color: Color(0xFF19B86A), size: 56),
                ),
              ),
            ),
            Positioned(
              left: 12,
              top: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: TW.surface,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .1), blurRadius: 8, offset: const Offset(0, 2))],
                ),
                child: TText(
                  'Soal ${question + 1} dari ${questions.length}',
                  style: const TextStyle(color: blue, fontSize: 11, fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = questions[question];
    final answerIndex = item['answer'] as int;
    final options = item['options'] as List<String>;
    final isCorrect = submitted && selected == answerIndex;
    final letters = ['A', 'B', 'C', 'D'];

    return Scaffold(
      backgroundColor: TW.page,
      appBar: AppBar(
        backgroundColor: TW.page,
        foregroundColor: TW.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: TText(
          'Kuis ${widget.quizIndex + 1} · Level ${widget.level}',
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 14),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3D6),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.stars_rounded, color: Color(0xFFFFB21A), size: 16),
                const SizedBox(width: 4),
                TText('$score', style: const TextStyle(color: Color(0xFFB7790B), fontSize: 13, fontWeight: FontWeight.w900)),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 22),
                children: [
                  // PROGRES (segmen per soal)
                  Row(
                    children: List.generate(questions.length, (i) {
                      final filled = i < question || (i == question && submitted);
                      final current = i == question && !submitted;
                      return Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          height: 7,
                          margin: EdgeInsets.only(right: i == questions.length - 1 ? 0 : 6),
                          decoration: BoxDecoration(
                            color: filled
                                ? blue
                                : current
                                    ? blue.withValues(alpha: .35)
                                    : const Color(0xFFDCEAF7),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 14),
                  _questionImage(),
                  const SizedBox(height: 16),

                  // PERTANYAAN
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: TW.pale,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: TText(
                      widget.title,
                      style: const TextStyle(color: blue, fontSize: 11, fontWeight: FontWeight.w900),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TText(
                    item['q'] as String,
                    style: TextStyle(color: TW.ink, fontSize: 21, height: 1.3, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 4),
                  TText(
                    submitted ? 'Lihat pembahasan di bawah.' : 'Pilih satu jawaban yang paling tepat.',
                    style: TextStyle(color: TW.muted, fontSize: 12),
                  ),
                  const SizedBox(height: 14),

                  // PILIHAN JAWABAN
                  ...options.asMap().entries.map((entry) {
                    final optionIndex = entry.key;
                    final isSelected = selected == optionIndex;
                    final isAnswer = optionIndex == answerIndex;
                    Color borderColor = const Color(0xFFE2ECF7);
                    Color cardColor = Colors.white;
                    Color badgeColor = const Color(0xFFEEF4FB);
                    Color badgeTextColor = const Color(0xFF49617F);
                    Color textColor = navy;
                    IconData? trailingIcon;

                    if (submitted && isAnswer) {
                      borderColor = green;
                      cardColor = const Color(0xFFE9F9F1);
                      badgeColor = green;
                      badgeTextColor = Colors.white;
                      textColor = const Color(0xFF116B49);
                      trailingIcon = Icons.check_circle_rounded;
                    } else if (submitted && isSelected && !isAnswer) {
                      borderColor = red;
                      cardColor = const Color(0xFFFFF0F0);
                      badgeColor = red;
                      badgeTextColor = Colors.white;
                      textColor = const Color(0xFFB4232A);
                      trailingIcon = Icons.cancel_rounded;
                    } else if (isSelected) {
                      borderColor = blue;
                      cardColor = const Color(0xFFF0F7FF);
                      badgeColor = blue;
                      badgeTextColor = Colors.white;
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: submitted ? null : () => setState(() => selected = optionIndex),
                          borderRadius: BorderRadius.circular(16),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            decoration: BoxDecoration(
                              color: cardColor,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: borderColor, width: isSelected || (submitted && isAnswer) ? 1.6 : 1),
                              boxShadow: [
                                if (!submitted && isSelected)
                                  BoxShadow(color: blue.withValues(alpha: .15), blurRadius: 12, offset: const Offset(0, 4)),
                              ],
                            ),
                            child: Row(
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  width: 36,
                                  height: 36,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: badgeColor,
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  child: TText(
                                    letters[optionIndex],
                                    style: TextStyle(color: badgeTextColor, fontSize: 14, fontWeight: FontWeight.w900),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TText(
                                    entry.value,
                                    style: TextStyle(color: textColor, fontSize: 14.5, height: 1.35, fontWeight: FontWeight.w700),
                                  ),
                                ),
                                if (trailingIcon != null) ...[
                                  const SizedBox(width: 6),
                                  Icon(trailingIcon, color: isAnswer ? green : red, size: 22),
                                ] else
                                  Icon(
                                    isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                                    color: isSelected ? blue : const Color(0xFFC3D2E3),
                                    size: 20,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),

                  // PEMBAHASAN
                  if (submitted) ...[
                    const SizedBox(height: 6),
                    Container(
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: TW.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: (isCorrect ? green : red).withValues(alpha: .3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            color: (isCorrect ? green : red).withValues(alpha: .1),
                            child: Row(
                              children: [
                                Icon(
                                  isCorrect ? Icons.check_circle_rounded : Icons.lightbulb_rounded,
                                  color: isCorrect ? green : red,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TText(
                                    isCorrect ? 'Jawaban kamu benar!' : 'Belum tepat, yuk pelajari lagi',
                                    style: TextStyle(
                                      color: isCorrect ? const Color(0xFF116B49) : red,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                if (isCorrect)
                                  const TText('+1', style: TextStyle(color: green, fontSize: 13, fontWeight: FontWeight.w900)),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (!isCorrect) ...[
                                  TText(
                                    'Jawaban benar: ${letters[answerIndex]}. ${options[answerIndex]}',
                                    style: TextStyle(color: TW.ink, fontSize: 13, fontWeight: FontWeight.w900),
                                  ),
                                  const SizedBox(height: 6),
                                ],
                                TText(
                                  item['explain'] as String,
                                  style: TextStyle(color: TW.muted, fontSize: 13, height: 1.55),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // TOMBOL
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
              decoration: BoxDecoration(
                color: TW.page,
                boxShadow: [
                  BoxShadow(color: navy.withValues(alpha: .05), blurRadius: 12, offset: const Offset(0, -3)),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: blue,
                    disabledBackgroundColor: const Color(0xFFE7EFF8),
                    disabledForegroundColor: const Color(0xFF9AABC0),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: selected == null ? null : _nextOrFinish,
                  icon: Icon(
                    !submitted
                        ? Icons.check_rounded
                        : question < questions.length - 1
                            ? Icons.arrow_forward_rounded
                            : Icons.emoji_events_rounded,
                    size: 20,
                  ),
                  label: TText(
                    !submitted ? 'Jawab' : question < questions.length - 1 ? 'Soal Berikutnya' : 'Lihat Hasil Kuis',
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5),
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

class _GamePage extends StatefulWidget {
  final String title;
  final String description;
  final int points;
  final VoidCallback onReward;

  const _GamePage({
    required this.title,
    required this.description,
    required this.points,
    required this.onReward,
  });

  @override
  State<_GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<_GamePage> {
  static const navy = Color(0xFF0C2947);
  static const blue = Color(0xFF1677FF);
  static const bg = Color(0xFFF4FAFF);
  static const muted = Color(0xFF637FA5);
  static const green = Color(0xFF159B70);
  static const orange = Color(0xFFFFB21A);

  bool finished = false;
  int score = 0;
  static const int timedQuizDuration = 180;
  int remainingSeconds = timedQuizDuration;
  Timer? _countdownTimer;
  int missionIndex = 0;
  int? selectedMissionOption;
  int? firstMemory;
  int? secondMemory;
  int matchedPairs = 0;
  final Map<String, String> sortingAnswers = {};
  final Set<int> matchedCards = {};
  final Set<int> revealedCards = {};

  // Kumpulan semua sampah yang bisa muncul di game. Setiap kali game dibuka,
  // isi dan urutannya diacak supaya pemain tidak bisa menghafal.
  static const List<Map<String, dynamic>> _wastePool = [
    {'name': 'Kulit pisang', 'type': 'Organik', 'image': 'assets/item kulit pisang.png', 'icon': Icons.eco_rounded, 'color': Color(0xFF45B879)},
    {'name': 'Kulit buah', 'type': 'Organik', 'image': 'assets/item kulit buah.png', 'icon': Icons.eco_rounded, 'color': Color(0xFF42B879)},
    {'name': 'Sisa sayuran', 'type': 'Organik', 'image': 'assets/item sisa sayuran.png', 'icon': Icons.grass_rounded, 'color': Color(0xFF45B879)},
    {'name': 'Daun kering', 'type': 'Organik', 'image': 'assets/item daun kering.png', 'icon': Icons.energy_savings_leaf_rounded, 'color': Color(0xFF8BAE3C)},
    {'name': 'Botol plastik', 'type': 'Anorganik', 'image': 'assets/item botol plastik.png', 'icon': Icons.water_drop_rounded, 'color': Color(0xFF1688FF)},
    {'name': 'Kaleng minuman', 'type': 'Anorganik', 'image': 'assets/item kaleng.png', 'icon': Icons.local_drink_rounded, 'color': Color(0xFFEA6268)},
    {'name': 'Kardus bekas', 'type': 'Anorganik', 'image': 'assets/item kardus bekas.png', 'icon': Icons.inventory_2_rounded, 'color': Color(0xFFE8993E)},
    {'name': 'Kertas', 'type': 'Anorganik', 'image': 'assets/item kertas.png', 'icon': Icons.description_rounded, 'color': Color(0xFFFFB21A)},
  ];

  static const int sortingCount = 6; // jumlah sampah di Pilah Sampah
  static const int memoryPairs = 4; // jumlah pasangan di Memory Sampah

  final math.Random _random = math.Random();
  late final List<Map<String, dynamic>> sortingItems;
  late final List<Map<String, dynamic>> memoryCards;

  /// Pilah Sampah: ambil 6 sampah acak (minimal 2 organik & 2 anorganik), urutan acak.
  List<Map<String, dynamic>> _randomSortingItems() {
    final organik = _wastePool.where((e) => e['type'] == 'Organik').toList()..shuffle(_random);
    final anorganik = _wastePool.where((e) => e['type'] == 'Anorganik').toList()..shuffle(_random);
    final picked = <Map<String, dynamic>>[...organik.take(2), ...anorganik.take(2)];
    final rest = [...organik.skip(2), ...anorganik.skip(2)]..shuffle(_random);
    picked.addAll(rest.take(sortingCount - picked.length));
    return picked..shuffle(_random);
  }

  /// Memory Sampah: ambil 4 jenis sampah acak, gandakan, lalu acak posisi kartunya.
  List<Map<String, dynamic>> _randomMemoryCards() {
    final pool = [..._wastePool]..shuffle(_random);
    final chosen = pool.take(memoryPairs).toList();
    return [...chosen, ...chosen]..shuffle(_random);
  }

  // ============================================================
  // JELAJAH BANDUNG — kumpulan misi. Tiap kali dibuka diambil 5 misi
  // acak, urutan & pilihan jawabannya juga diacak.
  // ============================================================
  static const int journeyCount = 5;
  static const int timedCount = 5;

  static const List<Map<String, dynamic>> _missionPool = [
    {
      'place': 'Taman Kota Bandung',
      'image': 'assets/misi jelajah 1.jpg',
      'title': 'Sampah berserakan di taman',
      'story': 'Kamu melihat bungkus makanan dan botol plastik di dekat bangku taman. Apa tindakan terbaik?',
      'options': ['Abaikan karena bukan sampahku', 'Pilah dan buang ke tempat sampah yang sesuai', 'Dorong sampah ke saluran air'],
      'answer': 1,
      'explain': 'Memilah sampah membantu proses daur ulang dan menjaga taman tetap bersih.',
    },
    {
      'place': 'Jalan Braga',
      'image': 'assets/misi jelajah 2.jpg',
      'title': 'Tempat sampah penuh',
      'story': 'Tempat sampah di area ramai sudah penuh. Apa yang sebaiknya kamu lakukan?',
      'options': ['Letakkan sampah di samping tempat sampah', 'Bawa sementara dan cari tempat sampah lain', 'Buang ke pot tanaman'],
      'answer': 1,
      'explain': 'Menyimpan sampah sementara lebih baik daripada membuangnya sembarangan.',
    },
    {
      'place': 'Tepi Sungai Cikapundung',
      'image': 'assets/misi jelajah 3.jpg',
      'title': 'Menemukan sampah di sungai',
      'story': 'Kamu melihat sampah menumpuk di tepi sungai. Apa tindakan yang aman dan tepat?',
      'options': ['Masuk ke sungai tanpa alat keselamatan', 'Laporkan lokasi dan hindari area berbahaya', 'Biarkan sampah hanyut'],
      'answer': 1,
      'explain': 'Pelaporan membantu petugas menindaklanjuti tanpa membahayakan diri sendiri.',
    },
    {
      'place': 'Car Free Day Dago',
      'image': 'assets/report_berserakan.jpg',
      'title': 'Gelas plastik setelah acara',
      'story': 'Setelah Car Free Day, banyak gelas plastik berserakan di trotoar. Apa yang paling tepat kamu lakukan?',
      'options': ['Bawa botol minum sendiri dan buang sampahmu ke tempatnya', 'Tinggalkan karena nanti ada petugas', 'Tendang gelas ke pinggir jalan'],
      'answer': 0,
      'explain': 'Membawa botol minum sendiri mengurangi sampah, dan membuang sampah pada tempatnya meringankan kerja petugas.',
    },
    {
      'place': 'Pasar Kosambi',
      'image': 'assets/sampah organik.jpg',
      'title': 'Sisa sayuran di pasar',
      'story': 'Pedagang punya banyak sisa sayuran dan kulit buah setiap hari. Bagaimana pengelolaan terbaiknya?',
      'options': ['Dicampur dengan plastik lalu dibakar', 'Dipisahkan sebagai sampah organik untuk dikompos', 'Dibuang ke selokan pasar'],
      'answer': 1,
      'explain': 'Sampah organik yang dipisahkan bisa diolah menjadi kompos dan tidak mencemari saluran air.',
    },
    {
      'place': 'Alun-Alun Bandung',
      'image': 'assets/pentingnya memilah sampah.jpg',
      'title': 'Memilih tempat sampah',
      'story': 'Kamu selesai minum dari botol plastik. Ada tempat sampah organik, anorganik, dan residu. Ke mana botolnya dibuang?',
      'options': ['Tempat sampah organik', 'Tempat sampah residu', 'Tempat sampah anorganik'],
      'answer': 2,
      'explain': 'Botol plastik termasuk sampah anorganik yang masih bisa didaur ulang.',
    },
    {
      'place': 'Perumahan Antapani',
      'image': 'assets/sampah menumpuk jalan.jpg',
      'title': 'Tumpukan sampah liar',
      'story': 'Di lahan kosong dekat rumah ada tumpukan sampah liar yang mulai bau. Apa langkah yang tepat?',
      'options': ['Ikut membuang sampah di sana', 'Laporkan lewat Laporan Warga beserta foto dan lokasinya', 'Bakar tumpukan sampahnya'],
      'answer': 1,
      'explain': 'Laporan dengan foto dan lokasi jelas membantu pihak terkait menangani tumpukan sampah dengan aman.',
    },
    {
      'place': 'Jalan Pasteur',
      'image': 'assets/berita musim hujan.jpg',
      'title': 'Selokan tersumbat saat hujan',
      'story': 'Musim hujan tiba dan selokan di depan rumah tersumbat sampah plastik. Apa yang sebaiknya dilakukan?',
      'options': ['Bersihkan bersama warga dan jangan buang sampah ke selokan', 'Tambah sampah agar airnya tertahan', 'Biarkan sampai banjir surut'],
      'answer': 0,
      'explain': 'Selokan yang bersih membantu air mengalir lancar dan mengurangi risiko genangan.',
    },
    {
      'place': 'Bank Sampah Terdekat',
      'image': 'assets/mengenal bank sampah.jpg',
      'title': 'Menabung sampah',
      'story': 'Kamu mengumpulkan botol dan kardus bekas di rumah. Bagaimana cara terbaik menyetorkannya ke bank sampah?',
      'options': ['Setor dalam keadaan kotor dan tercampur', 'Bersihkan, pilah per jenis, lalu setor sesuai jadwal', 'Buang saja ke tempat sampah biasa'],
      'answer': 1,
      'explain': 'Sampah yang bersih dan terpilah lebih mudah diterima dan nilainya lebih baik di bank sampah.',
    },
  ];

  // ============================================================
  // TANTANGAN WAKTU — bank soal. Tiap kali dibuka diambil 5 soal acak,
  // urutan & pilihan jawabannya juga diacak.
  // ============================================================
  static const List<Map<String, dynamic>> _timedPool = [
    {'q': 'Kulit buah termasuk jenis sampah apa?', 'options': ['Organik', 'Anorganik', 'B3'], 'answer': 0, 'image': 'assets/item kulit buah.png', 'icon': Icons.eco_rounded, 'color': Color(0xFF19B86A)},
    {'q': 'Ke mana botol plastik bersih sebaiknya disalurkan?', 'options': ['Ke sungai', 'Ke fasilitas daur ulang', 'Dibakar di halaman'], 'answer': 1, 'image': 'assets/item botol plastik.png', 'icon': Icons.local_drink_rounded, 'color': Color(0xFF1688FF)},
    {'q': 'Apa dampak sampah menyumbat drainase?', 'options': ['Air lebih jernih', 'Risiko genangan meningkat', 'Udara jadi dingin'], 'answer': 1, 'image': null, 'icon': Icons.water_drop_rounded, 'color': Color(0xFF14A3C7)},
    {'q': 'Baterai bekas sebaiknya diperlakukan sebagai apa?', 'options': ['Sampah organik', 'Sampah B3', 'Sisa makanan'], 'answer': 1, 'image': null, 'icon': Icons.battery_alert_rounded, 'color': Color(0xFFEF4444)},
    {'q': 'Apa langkah awal mengelola sampah rumah tangga?', 'options': ['Mencampur semua sampah', 'Memilah berdasarkan jenis', 'Membuang ke selokan'], 'answer': 1, 'image': 'assets/item kardus bekas.png', 'icon': Icons.home_rounded, 'color': Color(0xFFE8993E)},
    {'q': 'Daun kering paling cocok diolah menjadi apa?', 'options': ['Kompos', 'Plastik baru', 'Kaleng'], 'answer': 0, 'image': 'assets/item daun kering.png', 'icon': Icons.energy_savings_leaf_rounded, 'color': Color(0xFF8BAE3C)},
    {'q': 'Kaleng minuman termasuk jenis sampah apa?', 'options': ['Organik', 'Anorganik', 'Residu'], 'answer': 1, 'image': 'assets/item kaleng.png', 'icon': Icons.local_drink_rounded, 'color': Color(0xFFEA6268)},
    {'q': 'Kertas bekas sebaiknya disimpan dalam kondisi seperti apa agar mudah didaur ulang?', 'options': ['Basah dan kotor', 'Kering dan bersih', 'Dicampur sisa makanan'], 'answer': 1, 'image': 'assets/item kertas.png', 'icon': Icons.description_rounded, 'color': Color(0xFFFFB21A)},
    {'q': 'Contoh tindakan reduce (mengurangi) adalah ...', 'options': ['Membawa tas belanja sendiri', 'Membeli air kemasan setiap hari', 'Membuang barang yang masih bagus'], 'answer': 0, 'image': null, 'icon': Icons.shopping_bag_rounded, 'color': Color(0xFF2FA66F)},
    {'q': 'Sisa sayuran termasuk jenis sampah apa?', 'options': ['B3', 'Anorganik', 'Organik'], 'answer': 2, 'image': 'assets/item sisa sayuran.png', 'icon': Icons.grass_rounded, 'color': Color(0xFF45B879)},
    {'q': 'Mengapa membakar sampah plastik tidak dianjurkan?', 'options': ['Menghasilkan asap berbahaya', 'Membuat tanah subur', 'Membuat udara bersih'], 'answer': 0, 'image': null, 'icon': Icons.local_fire_department_rounded, 'color': Color(0xFFE8673E)},
    {'q': 'Kulit pisang yang dibuang ke tempat sampah organik nantinya bisa menjadi ...', 'options': ['Kompos', 'Botol plastik', 'Baterai'], 'answer': 0, 'image': 'assets/item kulit pisang.png', 'icon': Icons.eco_rounded, 'color': Color(0xFF45B879)},
  ];

  late final List<Map<String, dynamic>> missions;
  late final List<Map<String, dynamic>> timedQuestions;

  /// Acak urutan pilihan jawaban dan sesuaikan indeks jawaban benarnya.
  Map<String, dynamic> _shuffleOptions(Map<String, dynamic> item) {
    final options = List<String>.from(item['options'] as List);
    final correctText = options[item['answer'] as int];
    options.shuffle(_random);
    return {
      ...item,
      'options': options,
      'answer': options.indexOf(correctText),
    };
  }

  List<Map<String, dynamic>> _pickRandom(List<Map<String, dynamic>> pool, int count) {
    final list = [...pool]..shuffle(_random);
    return list.take(count).map(_shuffleOptions).toList();
  }

  bool get isSorting => widget.title == 'Pilah Sampah';
  bool get isMemory => widget.title == 'Memory Sampah';
  bool get isJourney => widget.title == 'Jelajah Bandung';
  bool get isTimed => widget.title == 'Tantangan Waktu';

  int get totalTasks => isSorting
      ? sortingItems.length
      : isMemory
          ? memoryCards.length ~/ 2
          : isJourney
              ? missions.length
              : timedQuestions.length;

  int get progressCount => isSorting
      ? sortingAnswers.length
      : isMemory
          ? matchedPairs
          : isJourney
              ? missionIndex
              : missionIndex;

  /// Game yang memakai batas waktu 3 menit.
  bool get hasTimer => isSorting || isMemory || isTimed;

  @override
  void initState() {
    super.initState();
    sortingItems = _randomSortingItems();
    memoryCards = _randomMemoryCards();
    missions = _pickRandom(_missionPool, journeyCount);
    timedQuestions = _pickRandom(_timedPool, timedCount);
    if (hasTimer) _startCountdown();
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || finished) {
        timer.cancel();
        return;
      }
      if (remainingSeconds <= 1) {
        setState(() => remainingSeconds = 0);
        timer.cancel();
        _finishGame();
      } else {
        setState(() => remainingSeconds--);
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _finishGame() {
    if (finished) return;
    _countdownTimer?.cancel();
    setState(() => finished = true);
    final sortedCorrect = sortingAnswers.entries
        .where((e) => sortingItems.any((item) => item['name'] == e.key && item['type'] == e.value))
        .length;
    final resultId = isMemory
        ? '$matchedPairs dari ${memoryCards.length ~/ 2} pasangan ditemukan'
        : isSorting
            ? '$sortedCorrect dari ${sortingItems.length} sampah dipilah benar'
            : isJourney
                ? '$score dari ${missions.length} misi berhasil'
                : '$score dari ${timedQuestions.length} jawaban benar';
    final resultEn = isMemory
        ? '$matchedPairs of ${memoryCards.length ~/ 2} pairs found'
        : isSorting
            ? '$sortedCorrect of ${sortingItems.length} correctly sorted'
            : isJourney
                ? '$score of ${missions.length} missions completed'
                : '$score of ${timedQuestions.length} correct answers';
    final reward = HistoryCubit.instance.record(
      category: 'quiz',
      titleId: 'Permainan selesai: ${widget.title}',
      titleEn: 'Game completed: ${widget.title}',
      summaryId: resultId,
      summaryEn: resultEn,
      points: widget.points,
      rewardKey: 'game:${widget.title}',
    );
    widget.onReward();

    // ---- data untuk tampilan hasil
    final correct = isMemory ? matchedPairs : isSorting ? sortedCorrect : score;
    final total = isMemory
        ? memoryCards.length ~/ 2
        : isSorting
            ? sortingItems.length
            : isJourney
                ? missions.length
                : timedQuestions.length;
    final ratio = total == 0 ? 0.0 : correct / total;
    final stars = ratio >= .8 ? 3 : ratio >= .5 ? 2 : ratio > 0 ? 1 : 0;
    final headline = switch (stars) {
      3 => 'Luar biasa!',
      2 => 'Kerja bagus!',
      1 => 'Lumayan, terus berlatih!',
      _ => 'Tetap semangat!',
    };
    final message = switch (stars) {
      3 => 'Kamu benar-benar paham cara menjaga lingkungan.',
      2 => 'Sedikit lagi menuju hasil sempurna. Ayo coba lagi!',
      1 => 'Pelajari lagi materinya, kamu pasti bisa lebih baik.',
      _ => 'Jangan menyerah, coba ulangi permainannya ya.',
    };
    final accent = stars >= 2 ? green : stars == 1 ? orange : const Color(0xFFE5484D);
    const gameImages = {
      'Pilah Sampah': 'assets/game pilah sampah.jpg',
      'Memory Sampah': 'assets/game memory sampah.jpg',
      'Jelajah Bandung': 'assets/game jelajah bandung.jpg',
      'Tantangan Waktu': 'assets/game tantangan waktu.jpg',
    };
    final unitLabel = isMemory
        ? 'Pasangan'
        : isSorting
            ? 'Dipilah benar'
            : isJourney
                ? 'Misi berhasil'
                : 'Jawaban benar';
    final timeText =
        '${(remainingSeconds ~/ 60).toString().padLeft(2, '0')}:${(remainingSeconds % 60).toString().padLeft(2, '0')}';

    Widget statBox(IconData icon, String value, String label, Color color) => Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withValues(alpha: .18)),
            ),
            child: Column(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(height: 5),
                TText(value, style: TextStyle(color: TW.ink, fontSize: 17, fontWeight: FontWeight.w900)),
                const SizedBox(height: 1),
                TText(label, textAlign: TextAlign.center, style: TextStyle(color: TW.muted, fontSize: 10)),
              ],
            ),
          ),
        );

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        backgroundColor: TW.surface,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // HEADER: foto game + piala
              SizedBox(
                height: 170,
                child: Stack(
                  clipBehavior: Clip.none,
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      gameImages[widget.title] ?? 'assets/game pilah sampah.jpg',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(colors: [Color(0xFF1677FF), Color(0xFF20BBD0)]),
                        ),
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [navy.withValues(alpha: .15), navy.withValues(alpha: .75)],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 18,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(3, (i) {
                          final on = i < stars;
                          return Padding(
                            padding: EdgeInsets.only(left: 4, right: 4, top: i == 1 ? 0 : 10),
                            child: Icon(
                              on ? Icons.star_rounded : Icons.star_outline_rounded,
                              color: on ? const Color(0xFFFFC53D) : Colors.white.withValues(alpha: .55),
                              size: i == 1 ? 50 : 40,
                              shadows: on ? const [Shadow(color: Color(0x66000000), blurRadius: 10)] : null,
                            ),
                          );
                        }),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 16,
                      child: TText(
                        widget.title.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 12, letterSpacing: 1.4, fontWeight: FontWeight.w900),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 22),
                child: Column(
                  children: [
                    TText(headline,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: TW.ink, fontSize: 22, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 6),
                    TText(message,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: TW.muted, fontSize: 13, height: 1.45)),
                    const SizedBox(height: 16),

                    // SKOR
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: TW.pale,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 62,
                            height: 62,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox.expand(
                                  child: CircularProgressIndicator(
                                    value: ratio,
                                    strokeWidth: 7,
                                    strokeCap: StrokeCap.round,
                                    color: accent,
                                    backgroundColor: const Color(0xFFE1EAF5),
                                  ),
                                ),
                                TText('${(ratio * 100).round()}%',
                                    style: TextStyle(color: accent, fontSize: 14, fontWeight: FontWeight.w900)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TText('$correct dari $total',
                                    style: TextStyle(color: TW.ink, fontSize: 18, fontWeight: FontWeight.w900)),
                                TText(unitLabel.toLowerCase(), style: TextStyle(color: TW.muted, fontSize: 12)),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: LinearProgressIndicator(
                                    value: ratio,
                                    minHeight: 6,
                                    color: accent,
                                    backgroundColor: const Color(0xFFE1EAF5),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        if (isTimed)
                          statBox(
                            remainingSeconds == 0 ? Icons.timer_off_rounded : Icons.timer_rounded,
                            remainingSeconds == 0 ? 'Habis' : timeText,
                            remainingSeconds == 0 ? 'Waktu habis' : 'Waktu tersisa',
                            remainingSeconds == 0 ? const Color(0xFFE5484D) : blue,
                          )
                        else
                          statBox(Icons.check_circle_rounded, '$correct', unitLabel, green),
                        const SizedBox(width: 10),
                        statBox(
                          Icons.stars_rounded,
                          reward > 0 ? '+$reward' : '0',
                          reward > 0 ? 'Poin didapat' : 'Poin sudah diklaim',
                          orange,
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // TOMBOL
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: blue,
                              side: const BorderSide(color: blue),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: () {
                              Navigator.pop(dialogContext);
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => _GamePage(
                                    title: widget.title,
                                    description: widget.description,
                                    points: widget.points,
                                    onReward: widget.onReward,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.replay_rounded, size: 19),
                            label: const TText('Main Lagi', style: TextStyle(fontWeight: FontWeight.w900)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: blue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: () {
                              Navigator.pop(dialogContext);
                              Navigator.pop(context);
                            },
                            icon: const Icon(Icons.check_rounded, size: 19),
                            label: const TText('Selesai', style: TextStyle(fontWeight: FontWeight.w900)),
                          ),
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
    );
  }

  void _selectMemory(int index) {
    if (finished || secondMemory != null || matchedCards.contains(index) || revealedCards.contains(index)) return;
    setState(() {
      revealedCards.add(index);
      if (firstMemory == null) {
        firstMemory = index;
      } else {
        secondMemory = index;
        if (memoryCards[firstMemory!]['name'] == memoryCards[secondMemory!]['name']) {
          matchedCards.add(firstMemory!);
          matchedCards.add(secondMemory!);
          matchedPairs++;
          score++;
          firstMemory = null;
          secondMemory = null;
          if (matchedPairs == memoryCards.length ~/ 2) {
            Future<void>.delayed(const Duration(milliseconds: 500), () {
              if (mounted) _finishGame();
            });
          }
        } else {
          Future<void>.delayed(const Duration(milliseconds: 1100), () {
            if (!mounted || finished) return;
            setState(() {
              revealedCards.remove(firstMemory);
              revealedCards.remove(secondMemory);
              firstMemory = null;
              secondMemory = null;
            });
          });
        }
      }
    });
  }

  void _answerMission(int optionIndex) {
    if (selectedMissionOption != null || finished) return;
    final mission = missions[missionIndex];
    setState(() {
      selectedMissionOption = optionIndex;
      if (optionIndex == mission['answer']) score++;
    });
  }

  void _nextMission() {
    if (selectedMissionOption == null) return;
    if (missionIndex == missions.length - 1) {
      _finishGame();
    } else {
      setState(() {
        missionIndex++;
        selectedMissionOption = null;
      });
    }
  }

  void _answerTimedQuestion(int optionIndex) {
    if (selectedMissionOption != null || finished || remainingSeconds <= 0) return;
    setState(() {
      selectedMissionOption = optionIndex;
      if (optionIndex == timedQuestions[missionIndex]['answer']) score++;
    });
  }

  void _nextTimedQuestion() {
    if (selectedMissionOption == null) return;
    if (missionIndex == timedQuestions.length - 1) {
      _finishGame();
    } else {
      setState(() {
        missionIndex++;
        selectedMissionOption = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TW.page,
      appBar: AppBar(
        backgroundColor: TW.page,
        foregroundColor: TW.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: TText(widget.title, style: const TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: [
            // BANNER GAME: kartu bersih, teks di kiri, gambar utuh di kanan.
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: TW.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: TW.line),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0C2947).withValues(alpha: .06),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 4, right: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.fromLTRB(6, 4, 10, 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFB800).withValues(alpha: .14),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.stars_rounded, color: Color(0xFFFFB800), size: 16),
                                const SizedBox(width: 4),
                                TText('+${widget.points} poin',
                                    style: TextStyle(color: TW.ink, fontWeight: FontWeight.w900, fontSize: 11.5)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          TText(
                            widget.title,
                            style: TextStyle(color: TW.ink, fontSize: 20, height: 1.15, fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 5),
                          TText(
                            widget.description,
                            style: TextStyle(color: TW.muted, fontSize: 12, height: 1.45),
                          ),
                        ],
                      ),
                    ),
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: SizedBox(
                      width: 116,
                      height: 116,
                      child: Image.asset(
                        const {
                              'Pilah Sampah': 'assets/game pilah sampah.jpg',
                              'Memory Sampah': 'assets/game memory sampah.jpg',
                              'Jelajah Bandung': 'assets/game jelajah bandung.jpg',
                              'Tantangan Waktu': 'assets/game tantangan waktu.jpg',
                            }[widget.title] ??
                            'assets/game pilah sampah.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => ColoredBox(
                          color: TW.pale,
                          child: const Icon(Icons.sports_esports_rounded, color: Color(0xFF1677FF), size: 40),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (isSorting) _buildSorting(),
            if (isMemory) _buildMemory(),
            if (isJourney) _buildJourney(),
            if (isTimed) _buildTimedQuiz(),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TText(title, style: TextStyle(color: TW.ink, fontSize: 19, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          TText(subtitle, style: TextStyle(color: TW.muted, fontSize: 12, height: 1.5)),
        ],
      ),
    );
  }

  /// Panel hitung mundur untuk Pilah Sampah & Memory Sampah.
  Widget _buildTimerBar() {
    final urgent = remainingSeconds <= 10;
    final color = urgent
        ? const Color(0xFFE5484D)
        : remainingSeconds <= 60
            ? const Color(0xFFE8993E)
            : blue;
    final timeText =
        '${(remainingSeconds ~/ 60).toString().padLeft(2, '0')}:${(remainingSeconds % 60).toString().padLeft(2, '0')}';
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: TW.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: urgent ? color.withValues(alpha: .5) : TW.line),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(urgent ? Icons.alarm_rounded : Icons.timer_outlined, color: color, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TText('Sisa waktu', style: TextStyle(color: TW.muted, fontSize: 11.5)),
                    TText(
                      urgent ? 'Cepat, waktu hampir habis!' : 'Selesaikan sebelum waktu habis',
                      style: TextStyle(color: TW.ink, fontSize: 12.5, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              AnimatedScale(
                scale: urgent && remainingSeconds.isEven ? 1.12 : 1.0,
                duration: const Duration(milliseconds: 300),
                child: TText(
                  timeText,
                  style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: remainingSeconds / timedQuizDuration,
              minHeight: 7,
              color: color,
              backgroundColor: TW.pale,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PILAH SAMPAH — tarik (drag) sampah ke tong yang benar.
  // Tong juga bisa diketuk sebagai alternatif bila sulit menarik.
  // ============================================================
  String? _hoverBin;
  bool? _lastCorrect;
  String _lastMessage = '';
  int _feedbackTick = 0;

  Map<String, dynamic>? get _currentSortItem {
    for (final item in sortingItems) {
      if (!sortingAnswers.containsKey(item['name'])) return item;
    }
    return null;
  }

  void _dropToBin(String name, String bin) {
    if (finished || sortingAnswers.containsKey(name)) return;
    final item = sortingItems.firstWhere((e) => e['name'] == name);
    final correct = item['type'] == bin;
    setState(() {
      sortingAnswers[name] = bin;
      _hoverBin = null;
      _lastCorrect = correct;
      _feedbackTick++;
      final n = tx(name);
      final t = tx(item['type'] as String);
      _lastMessage = correct
          ? tr(context, 'Tepat! $n → $t', 'Correct! $n → $t')
          : tr(context, 'Belum tepat, $n termasuk $t', 'Not quite, $n is $t');
    });
    if (sortingAnswers.length == sortingItems.length) {
      Future.delayed(const Duration(milliseconds: 900), () {
        if (mounted && !finished) _finishGame();
      });
    }
  }

  Widget _buildSorting() {
    final correctCount = sortingAnswers.entries.where((entry) => sortingItems.any((item) => item['name'] == entry.key && item['type'] == entry.value)).length;
    final current = _currentSortItem;
    final allDone = current == null;
    const organikColor = Color(0xFF2FA66F);
    final organikCount = sortingAnswers.values.where((v) => v == 'Organik').length;
    final anorganikCount = sortingAnswers.values.where((v) => v == 'Anorganik').length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTimerBar(),
        _sectionTitle('Tarik ke tong yang benar', 'Seret sampah ke tong Organik atau Anorganik. Bisa juga ketuk tongnya.'),
        Row(
          children: [
            Expanded(child: _statCard('Terpilah', '${sortingAnswers.length}/${sortingItems.length}', Icons.checklist_rounded, blue)),
            const SizedBox(width: 10),
            Expanded(child: _statCard('Benar', '$correctCount', Icons.check_circle_rounded, green)),
          ],
        ),
        const SizedBox(height: 12),

        // ARENA
        Container(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [TW.pale, TW.surface],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: TW.line),
          ),
          child: Column(
            children: [
              // Umpan balik
              SizedBox(
                height: 38,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
                  child: _lastCorrect == null
                      ? TText(
                          'Sampah ke-${sortingAnswers.length + 1} dari ${sortingItems.length}',
                          key: const ValueKey('hint'),
                          style: TextStyle(color: TW.muted, fontSize: 12, fontWeight: FontWeight.w700),
                        )
                      : Container(
                          key: ValueKey(_feedbackTick),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: (_lastCorrect! ? green : const Color(0xFFE5484D)).withValues(alpha: .12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _lastCorrect! ? Icons.check_circle_rounded : Icons.cancel_rounded,
                                size: 17,
                                color: _lastCorrect! ? green : const Color(0xFFE5484D),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  _lastMessage,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: _lastCorrect! ? green : const Color(0xFFE5484D),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 6),

              // Sampah yang sedang dipilah (bisa ditarik)
              SizedBox(
                height: 178,
                child: Center(
                  child: allDone
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.celebration_rounded, color: Color(0xFFFFB21A), size: 46),
                            const SizedBox(height: 8),
                            TText('Semua sampah sudah dipilah!', style: TextStyle(color: TW.ink, fontWeight: FontWeight.w900, fontSize: 15)),
                          ],
                        )
                      : Draggable<String>(
                          key: ValueKey(current['name']),
                          data: current['name'] as String,
                          maxSimultaneousDrags: finished ? 0 : 1,
                          feedback: Material(
                            color: Colors.transparent,
                            child: Transform.rotate(
                              angle: -0.08,
                              child: _sortPiece(current, size: 118, lifted: true),
                            ),
                          ),
                          childWhenDragging: Container(
                            width: 128,
                            height: 128,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: TW.line, width: 2),
                              color: TW.surface.withValues(alpha: .5),
                            ),
                          ),
                          onDragEnd: (_) => setState(() => _hoverBin = null),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _sortPiece(current, size: 128),
                              const SizedBox(height: 8),
                              TText(current['name'] as String, style: TextStyle(color: TW.ink, fontWeight: FontWeight.w900, fontSize: 15)),
                            ],
                          ),
                        ),
                ),
              ),
              if (!allDone)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.keyboard_double_arrow_down_rounded, color: TW.muted, size: 18),
                      const SizedBox(width: 4),
                      TText('Tarik ke tong di bawah', style: TextStyle(color: TW.muted, fontSize: 11.5, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),

              // Tong sampah
              Row(
                children: [
                  Expanded(child: _sortBin('Organik', organikColor, Icons.eco_rounded, organikCount, current)),
                  const SizedBox(width: 14),
                  Expanded(child: _sortBin('Anorganik', blue, Icons.recycling_rounded, anorganikCount, current)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Antrian sampah
        TText('Daftar sampah', style: TextStyle(color: TW.ink, fontWeight: FontWeight.w900, fontSize: 14)),
        const SizedBox(height: 8),
        SizedBox(
          height: 66,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: sortingItems.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final item = sortingItems[i];
              final answer = sortingAnswers[item['name']];
              final isCurrent = current != null && current['name'] == item['name'];
              final ok = answer != null && answer == item['type'];
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 62,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: TW.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    width: isCurrent ? 2 : 1,
                    color: isCurrent
                        ? blue
                        : answer == null
                            ? TW.line
                            : ok
                                ? green
                                : const Color(0xFFE5484D),
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Opacity(
                        opacity: answer == null ? 1 : .45,
                        child: _wasteImage(item, iconSize: 22),
                      ),
                    ),
                    if (answer != null)
                      Align(
                        alignment: Alignment.topRight,
                        child: Icon(
                          ok ? Icons.check_circle_rounded : Icons.cancel_rounded,
                          size: 16,
                          color: ok ? green : const Color(0xFFE5484D),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
        if (allDone) ...[
          const SizedBox(height: 14),
          _primaryButton('Lihat Hasil Permainan', onPressed: finished ? null : _finishGame),
        ],
      ],
    );
  }

  /// Gambar sampah dalam lingkaran (dipakai untuk kartu yang ditarik).
  Widget _sortPiece(Map<String, dynamic> item, {double size = 120, bool lifted = false}) {
    final color = item['color'] as Color;
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * .16),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [Colors.white, color.withValues(alpha: .18)]),
        border: Border.all(color: color.withValues(alpha: .35), width: 2),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: lifted ? .28 : .12),
            blurRadius: lifted ? 26 : 14,
            offset: Offset(0, lifted ? 14 : 6),
          ),
        ],
      ),
      child: _wasteImage(item, iconSize: size * .35),
    );
  }

  /// Tong tujuan (DragTarget). Bisa juga diketuk untuk memilah sampah saat ini.
  Widget _sortBin(String type, Color color, IconData icon, int count, Map<String, dynamic>? current) {
    return DragTarget<String>(
      onWillAcceptWithDetails: (_) {
        if (finished) return false;
        if (_hoverBin != type) setState(() => _hoverBin = type);
        return true;
      },
      onLeave: (_) {
        if (_hoverBin == type) setState(() => _hoverBin = null);
      },
      onAcceptWithDetails: (details) => _dropToBin(details.data, type),
      builder: (context, candidate, rejected) {
        final hovering = _hoverBin == type || candidate.isNotEmpty;
        return GestureDetector(
          onTap: current == null || finished ? null : () => _dropToBin(current['name'] as String, type),
          child: AnimatedScale(
            scale: hovering ? 1.07 : 1.0,
            duration: const Duration(milliseconds: 160),
            child: Column(
              children: [
                // Tutup tong (terangkat saat sampah di atasnya)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  height: 14,
                  margin: EdgeInsets.only(bottom: hovering ? 8 : 3, left: 4, right: 4),
                  transform: Matrix4.rotationZ(hovering ? -0.06 : 0),
                  decoration: BoxDecoration(
                    color: Color.lerp(color, Colors.black, .18),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                ClipPath(
                  clipper: _BinClipper(),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: double.infinity,
                    height: 118,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [color.withValues(alpha: hovering ? 1 : .88), Color.lerp(color, Colors.black, .22)!],
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .22),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(icon, color: Colors.white, size: 25),
                        ),
                        const SizedBox(height: 8),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: TText(type, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14)),
                        ),
                        const SizedBox(height: 2),
                        TText('$count sampah', style: TextStyle(color: Colors.white.withValues(alpha: .85), fontSize: 10.5, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Ilustrasi sampah untuk permainan (assets/item *.png).
  // Jika file gagal dimuat, ikon lama tetap ditampilkan sebagai cadangan.
  Widget _wasteImage(Map<String, dynamic> item, {double iconSize = 28}) {
    final icon = Icon(item['icon'] as IconData, color: item['color'] as Color, size: iconSize);
    final path = item['image'] as String?;
    if (path == null) return Center(child: icon);
    return Image.asset(
      path,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      errorBuilder: (context, error, stackTrace) => Center(child: icon),
    );
  }

  Widget _buildMemory() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTimerBar(),
        _sectionTitle('Temukan pasangan!', 'Ketuk dua kartu untuk mencari gambar sampah yang sama.'),
        Row(
          children: [
            Expanded(child: _statCard('Pasangan', '$matchedPairs/$memoryPairs', Icons.grid_view_rounded, blue)),
            const SizedBox(width: 10),
            Expanded(child: _statCard('Kartu terbuka', '${revealedCards.union(matchedCards).length}', Icons.touch_app_rounded, green)),
          ],
        ),
        const SizedBox(height: 13),
        GridView.builder(
          itemCount: memoryCards.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 11, mainAxisSpacing: 11, childAspectRatio: 1.25),
          itemBuilder: (context, index) {
            final card = memoryCards[index];
            final visible = revealedCards.contains(index) || matchedCards.contains(index);
            final color = card['color'] as Color;
            return InkWell(
              onTap: () => _selectMemory(index),
              borderRadius: BorderRadius.circular(18),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.0, end: visible ? math.pi : 0.0),
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeInOutCubic,
                builder: (context, angle, _) {
                  // Switch faces halfway through the rotation. Correct the
                  // front face orientation so its text is not mirrored.
                  final showFace = angle >= math.pi / 2;
                  final matched = matchedCards.contains(index);
                  return Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.0015)
                      ..rotateY(showFace ? angle - math.pi : angle),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: showFace
                            ? LinearGradient(colors: [color.withValues(alpha: .18), Colors.white])
                            : const LinearGradient(colors: [Color(0xFF1677FF), Color(0xFF26B9D1)]),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: showFace && matched ? green : showFace ? color.withValues(alpha: .5) : Colors.white,
                          width: showFace && matched ? 2 : 1,
                        ),
                        boxShadow: [BoxShadow(color: navy.withValues(alpha: .04), blurRadius: 8, offset: const Offset(0, 3))],
                      ),
                      child: Center(
                        child: showFace
                            ? Stack(children: [
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                                  child: Column(children: [
                                    Expanded(child: _wasteImage(card, iconSize: 32)),
                                    const SizedBox(height: 4),
                                    TText(card['name'] as String, style: TextStyle(color: TW.ink, fontSize: 12, fontWeight: FontWeight.w900)),
                                  ]),
                                ),
                                if (matched)
                                  const Positioned(top: 7, right: 7, child: Icon(Icons.check_circle_rounded, color: green, size: 20)),
                              ])
                            : const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                                Icon(Icons.recycling_rounded, color: Colors.white, size: 34),
                                SizedBox(height: 6),
                                TText('TrashWise', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900)),
                              ]),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: TW.surface, borderRadius: BorderRadius.circular(15)), child: Row(children: [Icon(Icons.lightbulb_outline_rounded, color: orange), SizedBox(width: 9), Expanded(child: TText('Ingat posisi kartu yang sudah kamu buka. Pasangan yang cocok akan tetap terbuka!', style: TextStyle(color: TW.muted, fontSize: 12, height: 1.4)))])),
      ],
    );
  }

  Widget _buildJourney() {
    final mission = missions[missionIndex];
    final options = mission['options'] as List<String>;
    final answer = mission['answer'] as int;
    final answered = selectedMissionOption != null;
    final correct = answered && selectedMissionOption == answer;
    const red = Color(0xFFE5484D);

    // PETA RUTE: titik lokasi dengan status selesai / sekarang / berikutnya.
    Widget routeTracker() {
      final nodes = <Widget>[];
      for (var i = 0; i < missions.length; i++) {
        final done = i < missionIndex || (i == missionIndex && answered);
        final current = i == missionIndex && !answered;
        final color = done ? green : current ? blue : const Color(0xFFC3D2E3);
        nodes.add(
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 4,
                        decoration: BoxDecoration(
                          color: i == 0 ? Colors.transparent : (i <= missionIndex ? green : const Color(0xFFDCE7F3)),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: current ? 40 : 34,
                      height: current ? 40 : 34,
                      decoration: BoxDecoration(
                        color: done || current ? color : TW.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: color, width: 2.5),
                        boxShadow: current
                            ? [BoxShadow(color: blue.withValues(alpha: .35), blurRadius: 12, offset: const Offset(0, 4))]
                            : null,
                      ),
                      child: Icon(
                        done ? Icons.check_rounded : current ? Icons.location_on_rounded : Icons.flag_outlined,
                        color: done || current ? Colors.white : color,
                        size: current ? 22 : 17,
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 4,
                        decoration: BoxDecoration(
                          color: i == missions.length - 1
                              ? Colors.transparent
                              : (i < missionIndex ? green : const Color(0xFFDCE7F3)),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                TText(
                  missions[i]['place'] as String,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: current ? TW.ink : TW.muted,
                    fontSize: 10.5,
                    height: 1.25,
                    fontWeight: current ? FontWeight.w900 : FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
      }
      return Container(
        padding: const EdgeInsets.fromLTRB(4, 14, 4, 12),
        decoration: BoxDecoration(
          color: TW.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: TW.line),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: nodes),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TText('Rute Jelajah', style: TextStyle(color: TW.ink, fontSize: 18, fontWeight: FontWeight.w900)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: green.withValues(alpha: .12), borderRadius: BorderRadius.circular(20)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.emoji_events_rounded, color: green, size: 15),
                  const SizedBox(width: 4),
                  TText('$score misi berhasil',
                      style: const TextStyle(color: green, fontSize: 11, fontWeight: FontWeight.w900)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        routeTracker(),
        const SizedBox(height: 16),

        // ILUSTRASI LOKASI
        ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  layoutBuilder: (current, previous) => Stack(
                    fit: StackFit.expand,
                    children: [...previous, if (current != null) current],
                  ),
                  child: Image.asset(
                    mission['image'] as String? ?? 'assets/misi jelajah 1.jpg',
                    key: ValueKey(missionIndex),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFFE0F6E9), Color(0xFFE0F1FF)])),
                      child: const Icon(Icons.location_city_rounded, color: green, size: 56),
                    ),
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00000000), Color(0x00000000), Color(0xB30C2947)],
                      stops: [0, .45, 1],
                    ),
                  ),
                ),
                Positioned(
                  left: 12,
                  top: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: TW.surface,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .1), blurRadius: 8, offset: const Offset(0, 2))],
                    ),
                    child: TText('Misi ${missionIndex + 1} dari ${missions.length}',
                        style: const TextStyle(color: blue, fontSize: 11, fontWeight: FontWeight.w900)),
                  ),
                ),
                Positioned(
                  left: 14,
                  right: 14,
                  bottom: 12,
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: const BoxDecoration(color: green, shape: BoxShape.circle),
                        child: const Icon(Icons.location_on_rounded, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TText(mission['place'] as String,
                                style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900)),
                            TText(mission['title'] as String,
                                style: TextStyle(color: Colors.white.withValues(alpha: .88), fontSize: 11.5)),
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
        const SizedBox(height: 14),

        // SITUASI
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: TW.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: TW.line),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(color: const Color(0xFFFFF3D6), borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.travel_explore_rounded, color: Color(0xFFDE9A19), size: 21),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const TText('SITUASI',
                        style: TextStyle(color: Color(0xFFDE9A19), fontSize: 10.5, letterSpacing: .8, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 4),
                    TText(mission['story'] as String,
                        style: TextStyle(color: TW.ink, fontSize: 15.5, height: 1.45, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // PILIHAN TINDAKAN
        ...options.asMap().entries.map((entry) {
          final i = entry.key;
          final isChosen = selectedMissionOption == i;
          final isAnswer = answer == i;
          Color border = const Color(0xFFE2ECF7);
          Color fill = Colors.white;
          Color badge = const Color(0xFFEEF4FB);
          Color badgeText = const Color(0xFF49617F);
          Color textColor = navy;
          IconData? trailing;
          if (answered && isAnswer) {
            border = green;
            fill = const Color(0xFFE9F9F1);
            badge = green;
            badgeText = Colors.white;
            textColor = const Color(0xFF116B49);
            trailing = Icons.check_circle_rounded;
          } else if (isChosen && !isAnswer) {
            border = red;
            fill = const Color(0xFFFFF0F0);
            badge = red;
            badgeText = Colors.white;
            textColor = const Color(0xFFB4232A);
            trailing = Icons.cancel_rounded;
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: answered ? null : () => _answerMission(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: fill,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: border, width: answered && (isAnswer || isChosen) ? 1.6 : 1),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: badge, borderRadius: BorderRadius.circular(11)),
                        child: TText(String.fromCharCode(65 + i),
                            style: TextStyle(color: badgeText, fontSize: 14, fontWeight: FontWeight.w900)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TText(entry.value,
                            style: TextStyle(color: textColor, fontSize: 14, height: 1.35, fontWeight: FontWeight.w700)),
                      ),
                      if (trailing != null) ...[
                        const SizedBox(width: 6),
                        Icon(trailing, color: isAnswer ? green : red, size: 22),
                      ] else if (!answered)
                        const Icon(Icons.chevron_right_rounded, color: Color(0xFFC3D2E3), size: 22),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),

        // HASIL MISI
        if (answered)
          Container(
            margin: const EdgeInsets.only(top: 4),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: TW.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: (correct ? green : red).withValues(alpha: .3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  color: (correct ? green : red).withValues(alpha: .1),
                  child: Row(
                    children: [
                      Icon(correct ? Icons.verified_rounded : Icons.lightbulb_rounded, color: correct ? green : red, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TText(
                          correct ? 'Misi berhasil! Lingkungan jadi lebih bersih.' : 'Kurang tepat, ini tindakan yang lebih baik',
                          style: TextStyle(color: correct ? const Color(0xFF116B49) : red, fontSize: 13, fontWeight: FontWeight.w900),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 11, 14, 13),
                  child: TText(mission['explain'] as String,
                      style: TextStyle(color: TW.muted, fontSize: 13, height: 1.55)),
                ),
              ],
            ),
          ),
        const SizedBox(height: 14),
        _primaryButton(
          !answered
              ? 'Pilih Tindakan'
              : missionIndex == missions.length - 1
                  ? 'Selesaikan Jelajah'
                  : 'Lanjut ke ${missions[missionIndex + 1]['place']}',
          onPressed: answered ? _nextMission : null,
        ),
      ],
    );
  }

  Widget _buildTimedQuiz() {
    final item = timedQuestions[missionIndex];
    final options = item['options'] as List<String>;
    final answer = item['answer'] as int;
    final answered = selectedMissionOption != null;
    final correct = answered && selectedMissionOption == answer;
    final urgent = remainingSeconds <= 10;
    final ringColor = urgent
        ? const Color(0xFFFF6B6B)
        : remainingSeconds <= 60
            ? const Color(0xFFFFC53D)
            : const Color(0xFF5BE3A8);
    const red = Color(0xFFE5484D);
    final timeText =
        '${(remainingSeconds ~/ 60).toString().padLeft(2, '0')}:${(remainingSeconds % 60).toString().padLeft(2, '0')}';

    // Ilustrasi kecil per soal (pakai gambar item bila ada).
    final visual = item;
    final vColor = visual['color'] as Color;
    final vImage = visual['image'] as String?;

    Widget statTile(String label, String value, IconData icon) => Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: .14)),
            ),
            child: Row(
              children: [
                Icon(icon, color: const Color(0xFF9FE3FF), size: 17),
                const SizedBox(width: 7),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TText(value, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900)),
                      TText(label, style: TextStyle(color: Colors.white.withValues(alpha: .75), fontSize: 9.5)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // PANEL WAKTU & SKOR
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0C2947), Color(0xFF14365F)],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [BoxShadow(color: navy.withValues(alpha: .18), blurRadius: 18, offset: const Offset(0, 8))],
          ),
          child: Row(
            children: [
              // Cincin hitung mundur
              SizedBox(
                width: 104,
                height: 104,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: remainingSeconds / timedQuizDuration,
                        strokeWidth: 9,
                        strokeCap: StrokeCap.round,
                        color: ringColor,
                        backgroundColor: Colors.white.withValues(alpha: .12),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedScale(
                          scale: urgent && remainingSeconds.isEven ? 1.1 : 1.0,
                          duration: const Duration(milliseconds: 300),
                          child: TText(
                            timeText,
                            style: TextStyle(color: urgent ? ringColor : Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
                          ),
                        ),
                        TText('tersisa', style: TextStyle(color: Colors.white.withValues(alpha: .7), fontSize: 10)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(urgent ? Icons.warning_amber_rounded : Icons.bolt_rounded, color: ringColor, size: 18),
                        const SizedBox(width: 4),
                        Expanded(
                          child: TText(
                            urgent ? 'Cepat, waktu hampir habis!' : 'Jawab secepat & setepat mungkin',
                            style: TextStyle(color: urgent ? ringColor : Colors.white, fontSize: 12, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        statTile('Soal', '${missionIndex + 1}/${timedQuestions.length}', Icons.help_outline_rounded),
                        const SizedBox(width: 8),
                        statTile('Benar', '$score', Icons.check_circle_outline_rounded),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // PENANDA SOAL
        Row(
          children: List.generate(timedQuestions.length, (i) {
            final done = i < missionIndex || (i == missionIndex && answered);
            final current = i == missionIndex && !answered;
            return Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                height: 7,
                margin: EdgeInsets.only(right: i == timedQuestions.length - 1 ? 0 : 6),
                decoration: BoxDecoration(
                  color: done ? blue : current ? blue.withValues(alpha: .35) : const Color(0xFFDCEAF7),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 14),

        // KARTU SOAL
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Container(
            key: ValueKey(missionIndex),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: TW.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: TW.line),
            ),
            child: Row(
              children: [
                Container(
                  width: 70,
                  height: 70,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [vColor.withValues(alpha: .16), Colors.white]),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: vImage == null
                      ? Icon(visual['icon'] as IconData, color: vColor, size: 34)
                      : Image.asset(
                          vImage,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Icon(visual['icon'] as IconData, color: vColor, size: 34),
                        ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TText('PERTANYAAN ${missionIndex + 1}',
                          style: const TextStyle(color: blue, fontSize: 10.5, letterSpacing: .8, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 5),
                      TText(item['q'] as String,
                          style: TextStyle(color: TW.ink, fontSize: 17, height: 1.35, fontWeight: FontWeight.w900)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // PILIHAN
        ...options.asMap().entries.map((entry) {
          final i = entry.key;
          final isChosen = selectedMissionOption == i;
          final isAnswer = answer == i;
          Color border = const Color(0xFFE2ECF7);
          Color fill = Colors.white;
          Color badge = const Color(0xFFEEF4FB);
          Color badgeText = const Color(0xFF49617F);
          Color textColor = navy;
          IconData? trailing;
          if (answered && isAnswer) {
            border = green;
            fill = const Color(0xFFE9F9F1);
            badge = green;
            badgeText = Colors.white;
            textColor = const Color(0xFF116B49);
            trailing = Icons.check_circle_rounded;
          } else if (isChosen && !isAnswer) {
            border = red;
            fill = const Color(0xFFFFF0F0);
            badge = red;
            badgeText = Colors.white;
            textColor = const Color(0xFFB4232A);
            trailing = Icons.cancel_rounded;
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: answered || remainingSeconds <= 0 ? null : () => _answerTimedQuestion(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: fill,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: border, width: answered && (isAnswer || isChosen) ? 1.6 : 1),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: badge, borderRadius: BorderRadius.circular(11)),
                        child: TText(String.fromCharCode(65 + i),
                            style: TextStyle(color: badgeText, fontSize: 14, fontWeight: FontWeight.w900)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TText(entry.value,
                            style: TextStyle(color: textColor, fontSize: 14.5, height: 1.35, fontWeight: FontWeight.w700)),
                      ),
                      if (trailing != null) ...[
                        const SizedBox(width: 6),
                        Icon(trailing, color: isAnswer ? green : red, size: 22),
                      ] else if (!answered)
                        const Icon(Icons.touch_app_rounded, color: Color(0xFFC3D2E3), size: 20),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),

        // UMPAN BALIK
        if (answered)
          Container(
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: (correct ? green : red).withValues(alpha: .1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(correct ? Icons.celebration_rounded : Icons.lightbulb_rounded, color: correct ? green : red, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: TText(
                    correct ? 'Tepat sekali! Skor bertambah.' : 'Belum tepat. Jawaban yang benar: ${options[answer]}',
                    style: TextStyle(color: correct ? const Color(0xFF116B49) : red, fontSize: 13, height: 1.4, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 14),
        _primaryButton(
          !answered
              ? 'Pilih Jawaban'
              : missionIndex == timedQuestions.length - 1
                  ? 'Lihat Hasil'
                  : 'Soal Berikutnya',
          onPressed: answered ? _nextTimedQuestion : null,
        ),
      ],
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(color: TW.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: TW.line)),
      child: Row(children: [
        Container(width: 38, height: 38, decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color, size: 22)),
        const SizedBox(width: 9),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          TText(title, style: TextStyle(color: TW.muted, fontSize: 10)),
          const SizedBox(height: 2),
          TText(value, style: TextStyle(color: TW.ink, fontSize: 16, fontWeight: FontWeight.w900)),
        ])),
      ]),
    );
  }

  Widget _primaryButton(String text, {VoidCallback? onPressed}) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: blue,
          disabledBackgroundColor: const Color(0xFFDCEAF8),
          disabledForegroundColor: const Color(0xFF91A6C0),
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
        child: TText(text, style: const TextStyle(fontWeight: FontWeight.w900)),
      ),
    );
  }
}

/// Bentuk badan tong sampah: sedikit mengecil ke bawah.
class _BinClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const inset = 10.0;
    const r = 14.0;
    final w = size.width, h = size.height;
    return Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w - inset, h - r)
      ..quadraticBezierTo(w - inset, h, w - inset - r, h)
      ..lineTo(inset + r, h)
      ..quadraticBezierTo(inset, h, inset, h - r)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
