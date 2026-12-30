import '../services/trashwise_api.dart';
import 'dart:ui';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/activity_history.dart';
import 'package:flutter/material.dart';
import 'remarket_page.dart';
import 'trashpedia_page.dart';
import 'laporanwarga_page.dart';
import 'warta_sampah_page.dart';
import 'ai_scanner_page.dart';
import 'titik_wise.dart';
import 'profile_page.dart';
import 'riwayat_page.dart';
import '../services/app_language.dart';
import '../theme/trashwise_theme.dart';
import '../services/dummy_auth.dart';

class HomePage extends StatefulWidget {
  final DummyUser user;

  const HomePage({super.key, required this.user});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const navy = Color(0xFF0C2947);
  static const blue = Color(0xFF1677FF);

  final searchController = TextEditingController();
  int selectedNav = 0;

  final features = const [
    {
      'title': 'ReMarket',
      'description': 'Tukar, jual, atau beli\nbarang daur ulang berkualitas.',
      'image': 'assets/logo remarket.png',
    },
    {
      'title': 'TitikWise',
      'description': 'Temukan lokasi bank sampah\nterdekat di Bandung.',
      'image': 'assets/logo titikwise.png',
    },
    {
      'title': 'AI Scanner',
      'description': 'Scan sampah dan kenali\njenisnya.',
      'image': 'assets/logo ai scanner.png',
    },
    {
      'title': 'TrashPedia',
      'description': 'Pelajari materi edukasi dan\nikuti kuis interaktif.',
      'image': 'assets/logo trashpedia.png',
    },
    {
      'title': 'Warta Sampah',
      'description': 'Informasi terbaru seputar\nlingkungan dan persampahan.',
      'image': 'assets/logo warta sampah.png',
    },
    {
      'title': 'Laporan Warga',
      'description': 'Laporkan masalah sampah\ndi sekitar Anda.',
      'image': 'assets/logo laporan warga.png',
    },
  ];

  final List<Map<String,dynamic>> news = [
    {
      'category': 'Pengangkutan',
      'title':
          'Keterlambatan Pengangkutan Sampah di Beberapa Wilayah Kota Bandung',
      'date': '20 Sep 2026',
      'summary': 'Kenali penyebab keterlambatan pengangkutan dan langkah yang dapat dilakukan warga.',
      'content': 'Keterlambatan pengangkutan sampah dapat terjadi karena sejumlah faktor, seperti kepadatan lalu lintas, perubahan rute, kondisi armada, maupun peningkatan volume sampah. Warga diimbau untuk tetap memilah sampah dari rumah dan mengikuti informasi jadwal pengangkutan yang tersedia. Apabila terjadi penumpukan dalam waktu lama, warga dapat menyampaikan laporan melalui fitur Laporan Warga di TrashWise agar informasi lokasi dan kondisi dapat ditindaklanjuti.',
      'icon': Icons.local_shipping_outlined,
      'color': Color(0xFF1677FF),
      'imageAsset': 'assets/berita pengangkutan.jpg',
    },
    {
      'category': 'Lingkungan',
      'title': 'Antisipasi Sampah Saat Musim Hujan di Kota Bandung',
      'date': '15 Sep 2026',
      'summary': 'Persiapkan pengelolaan sampah rumah tangga saat curah hujan meningkat.',
      'content': 'Musim hujan dapat meningkatkan risiko sampah terbawa aliran air dan menyumbat saluran drainase. Masyarakat dapat mengurangi risiko tersebut dengan tidak membuang sampah sembarangan, memastikan tempat sampah tertutup, serta memilah sampah organik dan anorganik. Sampah yang masih memiliki nilai guna dapat disalurkan melalui bank sampah atau dimanfaatkan kembali agar tidak berakhir mencemari lingkungan.',
      'icon': Icons.eco_outlined,
      'color': Color(0xFF39A96B),
      'imageAsset': 'assets/berita musim hujan.jpg',
    },
    {
      'category': 'Persampahan',
      'title': 'Imbauan Pemilahan Sampah untuk Masyarakat Bandung',
      'date': '12 Sep 2026',
      'summary': 'Mulai kebiasaan memilah sampah organik, anorganik, dan residu dari rumah.',
      'content': 'Pemilahan sampah dari sumber merupakan langkah sederhana yang membantu proses pengelolaan berikutnya. Pisahkan sampah organik seperti sisa makanan dan daun, sampah anorganik yang dapat didaur ulang seperti kertas, plastik, dan logam, serta sampah residu yang tidak dapat dimanfaatkan kembali. Pastikan sampah dalam kondisi sesuai ketentuan penerimaan bank sampah sebelum disetorkan.',
      'icon': Icons.article_outlined,
      'color': Color(0xFF1677FF),
      'imageAsset': 'assets/berita pemilahan.jpg',
    },
  ];

  final _sampleNews = <Map<String,dynamic>>[];
  List<Map<String,dynamic>> _mergeNews(List<Map<String,dynamic>> real) {
    final titles=real.map((a)=>TWApi.str(a['title']).trim().toLowerCase()).toSet();
    return [
      ...real,
      for (final a in _sampleNews)
        if (!titles.contains(TWApi.str(a['title']).trim().toLowerCase()))
          {...a,'demo':true,'id':null,'title':"Contoh · ${a['title']}",
            'image':a['imageAsset'],'views':'—','body':<String>[TWApi.str(a['content'])]},
    ];
  }
  @override
  void initState(){
    super.initState();
    _sampleNews.addAll(news.map((a)=>Map<String,dynamic>.from(a)));
    final initial=_mergeNews([]);
    news..clear()..addAll(initial);
    _refreshHome();
  }
  Future<void> _refreshHome() async {
    HistoryCubit.instance.refresh();
    try {
      final list=TWApi.rows((await TWApi.get('/warta/sinkron/artikel?limit=20'))['data']).map(wartaMap).toList();
      if(mounted){
        final merged=_mergeNews(list);
        setState(()=>news..clear()..addAll(merged));
      }
    }catch(e){if(mounted)debugPrint('Warta homepage: $e');}
  }
  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // ============================================================
  // NAVIGASI FITUR
  // ============================================================

  void openFeature(String title) {
    if (title == 'ReMarket') {
      setState(() => selectedNav = 3);
      return;
    }

    if (title == 'TitikWise') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const TitikWisePage(),
        ),
      );
      return;
    }

    if (title == 'TrashPedia') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const TrashPediaPage(),
        ),
      );
      return;
    }

    if (title == 'Warta Sampah') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const WartaSampahPage(),
        ),
      ).then((_)=>_refreshHome());
      return;
    }

    if (title == 'Laporan Warga') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const LaporanWargaPage(),
        ),
      );
      return;
    }

    if (title == 'AI Scanner') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const AIScannerPage(),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: TText('Fitur $title sedang disiapkan.'),
      ),
    );
  }

  // ============================================================
  // PENCARIAN FITUR
  // ============================================================

  void handleSearch(String value) {
    if (value.trim().isEmpty) return;

    final query = value.toLowerCase().trim();

    final match = features.where(
      (feature) =>
          feature['title']!.toLowerCase().contains(query),
    );

    if (match.isNotEmpty) {
      openFeature(match.first['title']!);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: TText(tr(context, 'Fitur atau informasi belum ditemukan.',
              'Feature or information not found.')),
        ),
      );
    }
  }

  void openNews(Map<String,dynamic> item) {
    Navigator.push(context,MaterialPageRoute(builder:(_)=>WartaDetailPage(article:item))).then((_)=>_refreshHome());
  }
  void openAllNews(){openFeature('Warta Sampah');}
  String _featureDescription(String title, String fallback) => switch (title) {
    'ReMarket' => tr(context, fallback,
        'Trade, sell or buy quality\nrecycled products.'),
    'TitikWise' => tr(context, fallback,
        'Find nearby waste banks\nin Bandung.'),
    'AI Scanner' => tr(context, fallback,
        'Scan waste and identify\nits material.'),
    'TrashPedia' => tr(context, fallback,
        'Explore learning modules\nand interactive quizzes.'),
    'Warta Sampah' => tr(context, fallback,
        'Stay informed about\nwaste and the environment.'),
    'Laporan Warga' => tr(context, fallback,
        'Report waste problems\nin your neighborhood.'),
    _ => fallback,
  };

  // ============================================================
  // HOMEPAGE HERO — foto Gedung Sate penuh selebar layar.
  // Atas: logo, sapaan pengguna, saldo poin. Bawah: label & headline.
  // Kolom pencarian menempel melayang di tepi bawah banner.
  // ============================================================
  Widget _buildHeroBanner(bool isWide, double side) {
    final media = MediaQuery.of(context); // context State = luar removePadding
    final narrow = media.size.width < 370;
    final topInset = media.padding.top;
    final headlineSize = isWide ? 32.0 : (narrow ? 24.0 : 27.0);
    final bannerHeight = topInset + (isWide ? 320.0 : (narrow ? 286.0 : 300.0));
    const searchOverlap = 29.0;

    return SizedBox(
      height: bannerHeight + searchOverlap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: bannerHeight,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/bandung homepage.jpg',
                    fit: BoxFit.cover,
                    alignment: const Alignment(0.0, -0.15),
                    errorBuilder: (_, __, ___) =>
                        const ColoredBox(color: Color(0xFF284563)),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.0, 0.32, 0.55, 1.0],
                        colors: [
                          navy.withValues(alpha: .58),
                          navy.withValues(alpha: .10),
                          navy.withValues(alpha: .38),
                          navy,
                        ],
                      ),
                    ),
                  ),

                  // LOGO + SAPAAN + SALDO
                  Positioned(
                    top: topInset + 16,
                    left: side,
                    right: side,
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: const Icon(Icons.eco_rounded, size: 23, color: navy),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TText(
                                '${tr(context, 'Halo', 'Hi')}, ${_firstName(widget.user.name)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -.2,
                                ),
                              ),
                              const SizedBox(height: 1),
                              TText(
                                tr(context, 'Selamat datang di TrashWise', 'Welcome to TrashWise'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: .82),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        BlocBuilder<HistoryCubit, HistoryState>(
                          builder: (context, history) => _heroGlass(
                            padding: const EdgeInsets.fromLTRB(8, 7, 12, 7),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.stars_rounded, color: Color(0xFFFFD34D), size: 19),
                                const SizedBox(width: 5),
                                TText(
                                  '${history.balance} ${tr(context, 'poin', 'pts')}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // LABEL + HEADLINE
                  Positioned(
                    left: side,
                    right: side,
                    bottom: searchOverlap + 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white.withValues(alpha: .45)),
                          ),
                          child: TText(
                            tr(context, 'KOTA BANDUNG, LEBIH BERSIH', 'A CLEANER BANDUNG'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              letterSpacing: .9,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TText(
                          tr(context, 'Mulai dari Kita,', 'It Starts With Us,'),
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: headlineSize,
                            letterSpacing: -.6,
                            height: 1.12,
                          ),
                        ),
                        // Gradasi biru: biru es → biru langit → biru TrashWise.
                        ShaderMask(
                          blendMode: BlendMode.srcIn,
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [
                              Color(0xFFE2F2FF),
                              Color(0xFF8DD0FF),
                              Color(0xFF4C9DFF),
                            ],
                            stops: [0.0, 0.5, 1.0],
                          ).createShader(bounds),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: TText(
                              tr(context, 'Mulai dari TrashWise!', 'It Starts With TrashWise!'),
                              maxLines: 1,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: headlineSize,
                                letterSpacing: -.6,
                                height: 1.15,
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
          ),

          // SEARCH melayang di tepi bawah banner
          Positioned(
            left: side,
            right: side,
            bottom: 0,
            child: _buildSearchBar(),
          ),
        ],
      ),
    );
  }

  // Panel kaca transparan untuk elemen di atas foto.
  Widget _heroGlass({required Widget child, required EdgeInsetsGeometry padding}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .16),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white.withValues(alpha: .24)),
          ),
          child: child,
        ),
      ),
    );
  }

  String _firstName(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.isEmpty || parts.first.isEmpty ? tr(context, 'Warga', 'there') : parts.first;
  }

  Widget _buildSearchBar() {
    final dark = TrashWisePalette.dark(context);
    return Container(
      height: 58,
      decoration: BoxDecoration(
        color: TrashWisePalette.surface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: dark
              ? Colors.white.withValues(alpha: .13)
              : const Color(0xFFD6E5F5),
        ),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: dark ? .30 : .14),
            offset: const Offset(0, 10),
            blurRadius: 24,
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 14),
          Icon(
            Icons.search_rounded,
            color: TrashWisePalette.ink(context),
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: searchController,
              onSubmitted: handleSearch,
              textInputAction: TextInputAction.search,
              style: TextStyle(
                fontSize: 14,
                color: TrashWisePalette.ink(context),
              ),
              decoration: InputDecoration(
                isDense: true,
                hintText: tr(
                  context,
                  'Cari informasi, lokasi, atau fitur...',
                  'Search information, places, or features...',
                ),
                hintStyle: TextStyle(
                  color: TrashWisePalette.muted(context),
                  fontSize: 13,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(6),
            child: Material(
              color: blue,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => handleSearch(searchController.text),
                child: SizedBox(
                  width: 45,
                  height: 45,
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 23,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BUILD HOMEPAGE
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 700;
    final horizontalPadding = isWide ? 36.0 : 20.0;

    return PopScope(
      canPop: selectedNav == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && selectedNav != 0) {
          setState(() => selectedNav = 0);
        }
      },
      child: Scaffold(
        backgroundColor: TrashWisePalette.page(context),
        body: IndexedStack(
          index: const [0, 1, 3, 4].indexOf(selectedNav),
          children: [
            _buildHomeBody(isWide, horizontalPadding),
            const RiwayatPage(),
            ReMarketPage(onBack: () => setState(() => selectedNav = 0)),
            ProfilePage(user: widget.user),
          ],
        ),
        bottomNavigationBar: _buildBottomNavigation(),
      ),
    );
  }

  Widget _buildHomeBody(bool isWide, double horizontalPadding) {
    return MediaQuery.removePadding(
        context: context,
        removeTop: true,
        child: CustomScrollView(
          slivers: [
            // ==================================================
            // HERO (selebar layar) DAN SEARCH BAR MELAYANG
            // ==================================================

            SliverToBoxAdapter(
              child: Builder(
                builder: (_) => _buildHeroBanner(isWide, horizontalPadding),
              ),
            ),

            // ==================================================
            // FEATURE GRID
            // ==================================================

            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                26,
                horizontalPadding,
                0,
              ),
              sliver: SliverGrid(
                gridDelegate:
                    SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: isWide ? 24 : 8,
                  mainAxisSpacing: 20,
                  childAspectRatio: isWide ? 0.95 : 0.70,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final feature = features[index];

                    return InkWell(
                      onTap: () =>
                          openFeature(feature['title']!),
                      borderRadius: BorderRadius.circular(18),
                      child: Column(
                        children: [
                          Container(
                            width: isWide ? 112 : 94,
                            height: isWide ? 112 : 94,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: TrashWisePalette.pale(context),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: navy.withValues(alpha: 0.06),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Image.asset(
                              feature['image']!,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) =>
                                  const Icon(
                                Icons.image_not_supported_outlined,
                                color: blue,
                                size: 38,
                              ),
                            ),
                          ),
                          const SizedBox(height: 9),
                          TText(
                            feature['title']!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: null,
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Expanded(
                            child: TText(
                              _featureDescription(feature['title']!, feature['description']!),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFF7186A6),
                                fontSize: 10,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                  childCount: features.length,
                ),
              ),
            ),

            // ==================================================
            // BERITA TERBARU
            // ==================================================

            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  26,
                  horizontalPadding,
                  14,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TText(
                            tr(context, 'Berita Terbaru', 'Latest News'),
                            style: TextStyle(
                              color: TrashWisePalette.ink(context),
                              fontSize: 21,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 3),
                          TText(
                            tr(context, 'Info terkini seputar sampah di Bandung',
                                'Latest waste updates in Bandung'),
                            style: TextStyle(
                              color: TrashWisePalette.muted(context),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Material(
                      color: TrashWisePalette.pale(context),
                      borderRadius: BorderRadius.circular(20),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: openAllNews,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TText(
                                tr(context, 'Lihat Semua', 'See All'),
                                style: const TextStyle(color: blue, fontSize: 12, fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(width: 3),
                              const Icon(Icons.arrow_forward_rounded, color: blue, size: 15),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: SizedBox(
                height: isWide ? 318 : 296,
                child: ListView.separated(
                  padding: EdgeInsets.fromLTRB(horizontalPadding, 0, horizontalPadding, 14),
                  scrollDirection: Axis.horizontal,
                  itemCount: news.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (context, index) => SizedBox(
                    width: isWide ? 300 : 250,
                    child: NewsCard(
                      item: news[index],
                      onTap: () => openNews(news[index]),
                    ),
                  ),
                ),
              ),
            ),

            const SliverToBoxAdapter(
              child: SizedBox(height: 12),
            ),
          ],
        ),
    );
  }

  // ============================================================
  // BOTTOM NAVIGATION — pil melayang, ikon dalam lingkaran + label.
  // ============================================================

  Widget _buildBottomNavigation() {
    final dark = TrashWisePalette.dark(context);
    return Container(
      color: TrashWisePalette.page(context),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 10),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
          child: Container(
            height: 74,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: TrashWisePalette.surface(context),
              borderRadius: BorderRadius.circular(30),
              border: dark ? Border.all(color: Colors.white.withValues(alpha: .08)) : null,
              boxShadow: [
                BoxShadow(
                  color: navy.withValues(alpha: dark ? .35 : .14),
                  blurRadius: 26,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: [
                _navItem(Icons.home_rounded, tr(context, 'Beranda', 'Home'), 0),
                _navItem(Icons.history_rounded, tr(context, 'Riwayat', 'History'), 1),
                _navItem(
                  Icons.document_scanner_outlined,
                  tr(context, 'Pindai', 'Scan'),
                  -1,
                  onTap: () => openFeature('AI Scanner'),
                ),
                _navItem(Icons.shopping_cart_outlined, 'ReMarket', 3),
                _navItem(Icons.person_outline_rounded, tr(context, 'Profil', 'Profile'), 4),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // BOTTOM NAVIGATION ITEM
  // index -1 = tombol Pindai (selalu biru).
  // ============================================================

  Widget _navItem(
    IconData icon,
    String label,
    int index, {
    VoidCallback? onTap,
  }) {
    final dark = TrashWisePalette.dark(context);
    final isScan = index == -1;
    final active = selectedNav == index;
    final activeBg = dark ? blue : navy;

    final Color circle = isScan ? blue : (active ? activeBg : Colors.transparent);
    final Color iconColor = (isScan || active) ? Colors.white : TrashWisePalette.muted(context);
    final Color labelColor = isScan
        ? blue
        : (active ? (dark ? Colors.white : navy) : TrashWisePalette.muted(context));

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap ??
            () {
              FocusManager.instance.primaryFocus?.unfocus();
              setState(() => selectedNav = index);
              if(index==0)_refreshHome();
            },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: circle,
                shape: BoxShape.circle,
                boxShadow: isScan
                    ? [
                        BoxShadow(
                          color: blue.withValues(alpha: .35),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ]
                    : null,
              ),
              child: Icon(icon, size: isScan ? 21 : 22, color: iconColor),
            ),
            const SizedBox(height: 4),
            TText(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: (active || isScan) ? FontWeight.w900 : FontWeight.w600,
                color: labelColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


// ============================================================
// UTIL BERITA
// ============================================================

int _readMinutes(Map<String, dynamic> article) {
  final text = '${article['summary'] ?? ''} ${article['content'] ?? ''}';
  final words = text.trim().split(RegExp(r'\s+')).length;
  return (words / 180).ceil().clamp(1, 30).toInt();
}

// Memecah isi berita menjadi beberapa paragraf (±2 kalimat per paragraf).
List<String> _paragraphsOf(String content) {
  final sentences = content
      .split(RegExp(r'(?<=\.)\s+'))
      .where((s) => s.trim().isNotEmpty)
      .toList();
  final result = <String>[];
  for (var i = 0; i < sentences.length; i += 2) {
    result.add(sentences.skip(i).take(2).join(' '));
  }
  return result.isEmpty ? [content] : result;
}

Widget _newsImage(Map<String, dynamic> item, {double iconSize = 40}) {
  final accent = item['color'] as Color;
  return twImage(
    item['imageAsset'] as String,
    fit: BoxFit.cover,
    errorBuilder: (_, __, ___) => Container(
      color: accent.withValues(alpha: 0.12),
      alignment: Alignment.center,
      child: Icon(item['icon'] as IconData, color: accent, size: iconSize),
    ),
  );
}

// ============================================================
// KARTU BERITA (carousel beranda)
// ============================================================

class NewsCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback onTap;

  const NewsCard({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final accent = item['color'] as Color;
    final dark = TrashWisePalette.dark(context);
    return Container(
      decoration: BoxDecoration(
        color: TrashWisePalette.surface(context),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: dark ? const Color(0xFF26384F) : const Color(0xFFE6EEF7),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0C2947).withValues(alpha: dark ? .2 : .06),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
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
                height: 132,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _newsImage(item),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x00000000), Color(0x00000000), Color(0x73000000)],
                          stops: [0, .5, 1],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 10,
                      top: 10,
                      child: _CategoryChip(label: item['category'] as String, color: accent, solid: true),
                    ),
                    Positioned(
                      left: 12,
                      bottom: 9,
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today_rounded, size: 11, color: Colors.white),
                          const SizedBox(width: 5),
                          TText(
                            item['date'] as String,
                            style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TText(
                        item['title'] as String,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: TrashWisePalette.ink(context),
                          fontSize: 13.5,
                          height: 1.3,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TText(
                        item['summary'] as String,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: TrashWisePalette.muted(context),
                          fontSize: 11,
                          height: 1.4,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Icon(Icons.schedule_rounded, size: 13, color: TrashWisePalette.muted(context)),
                          const SizedBox(width: 4),
                          TText(
                            '${_readMinutes(item)} menit baca',
                            style: TextStyle(color: TrashWisePalette.muted(context), fontSize: 10.5),
                          ),
                          const Spacer(),
                          TText(
                            'Baca',
                            style: TextStyle(color: accent, fontSize: 11.5, fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(width: 2),
                          Icon(Icons.arrow_forward_rounded, size: 14, color: accent),
                        ],
                      ),
                    ],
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

class _CategoryChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool solid;

  const _CategoryChip({required this.label, required this.color, this.solid = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: solid ? Colors.white : color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30),
        boxShadow: solid
            ? [BoxShadow(color: Colors.black.withValues(alpha: .12), blurRadius: 8, offset: const Offset(0, 2))]
            : null,
      ),
      child: TText(
        label,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w800),
      ),
    );
  }
}

// ============================================================
// DETAIL BERITA
// ============================================================

class NewsDetailPage extends StatelessWidget {
  final Map<String, dynamic> article;
  final List<Map<String, dynamic>> allArticles;

  const NewsDetailPage({
    super.key,
    required this.article,
    this.allArticles = const [],
  });

  static const navy = Color(0xFF0C2947);
  static const blue = Color(0xFF1677FF);

  void _openRelated(BuildContext context, Map<String, dynamic> item) {
    HistoryCubit.instance.openArticle(item['title'] as String);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => NewsDetailPage(article: item, allArticles: allArticles),
      ),
    );
  }

  void _openPhoto(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white, elevation: 0),
          body: InteractiveViewer(
            minScale: 1,
            maxScale: 4,
            child: Center(child: Image.asset(article['imageAsset'] as String, fit: BoxFit.contain)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = article['color'] as Color;
    final page = TrashWisePalette.page(context);
    final ink = TrashWisePalette.ink(context);
    final muted = TrashWisePalette.muted(context);
    final paragraphs = _paragraphsOf(article['content'] as String);
    final related = allArticles.where((a) => a['title'] != article['title']).toList();

    Widget glassButton(IconData icon, VoidCallback onTap) => Material(
          color: Colors.black.withValues(alpha: .28),
          shape: CircleBorder(side: BorderSide(color: Colors.white.withValues(alpha: .25))),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(width: 40, height: 40, child: Icon(icon, color: Colors.white, size: 20)),
          ),
        );

    return Scaffold(
      backgroundColor: page,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: navy,
            foregroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: glassButton(Icons.arrow_back_rounded, () => Navigator.pop(context)),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: GestureDetector(
                onTap: () => _openPhoto(context),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _newsImage(article, iconSize: 76),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x80000000), Color(0x00000000), Color(0x00000000), Color(0x990C2947)],
                          stops: [0, .3, .55, 1],
                        ),
                      ),
                    ),
                    // Lekukan panel isi berita.
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: -1,
                      child: Container(
                        height: 26,
                        decoration: BoxDecoration(
                          color: page,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: 40,
                      child: Row(
                        children: [
                          _CategoryChip(label: article['category'] as String, color: accent, solid: true),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: .35),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.zoom_out_map_rounded, color: Colors.white, size: 13),
                                SizedBox(width: 5),
                                TText('Lihat foto', style: TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w700)),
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
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                TText(
                  article['title'] as String,
                  style: TextStyle(color: ink, fontSize: 23, height: 1.25, fontWeight: FontWeight.w900, letterSpacing: -.3),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(colors: [Color(0xFF1677FF), Color(0xFF26B9D1)]),
                      ),
                      child: const Icon(Icons.eco_rounded, color: Colors.white, size: 18),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TText('Redaksi TrashWise', style: TextStyle(color: ink, fontSize: 12.5, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 2),
                          TText(
                            '${article['date']} · ${_readMinutes(article)} menit baca',
                            style: TextStyle(color: muted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // RINGKASAN
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: TrashWisePalette.dark(context) ? .16 : .07),
                    borderRadius: BorderRadius.circular(18),
                    border: Border(left: BorderSide(color: accent, width: 4)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.format_quote_rounded, color: accent, size: 20),
                          const SizedBox(width: 4),
                          TText('Ringkasan', style: TextStyle(color: accent, fontSize: 12, fontWeight: FontWeight.w900)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      TText(
                        article['summary'] as String,
                        style: TextStyle(color: ink, fontSize: 14, height: 1.55, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ISI BERITA
                ...paragraphs.map(
                  (p) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: TText(
                      p,
                      style: TextStyle(color: ink.withValues(alpha: .86), fontSize: 14.5, height: 1.75),
                    ),
                  ),
                ),
                const SizedBox(height: 6),

                // TIPS
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF1677FF), Color(0xFF26B9D1)]),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.lightbulb_outline_rounded, color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: TText(
                          'Mulai dari kebiasaan kecil di rumah untuk mendukung lingkungan Kota Bandung yang lebih bersih.',
                          style: TextStyle(color: Colors.white, fontSize: 12, height: 1.45, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),

                // BACA JUGA
                if (related.isNotEmpty) ...[
                  const SizedBox(height: 26),
                  TText('Baca Juga', style: TextStyle(color: ink, fontSize: 17, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 12),
                  ...related.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: NewsListTile(item: item, onTap: () => _openRelated(context, item)),
                    ),
                  ),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// KARTU DAFTAR BERITA (dipakai di halaman daftar & "Baca Juga")
// ============================================================

class NewsListTile extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback onTap;

  const NewsListTile({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final accent = item['color'] as Color;
    final dark = TrashWisePalette.dark(context);
    return Material(
      color: TrashWisePalette.surface(context),
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: dark ? const Color(0xFF26384F) : const Color(0xFFE6EEF7)),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: SizedBox(width: 96, height: 96, child: _newsImage(item, iconSize: 34)),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _CategoryChip(label: item['category'] as String, color: accent),
                    const SizedBox(height: 7),
                    TText(
                      item['title'] as String,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: TrashWisePalette.ink(context),
                        fontSize: 13.5,
                        height: 1.3,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.calendar_today_rounded, size: 11, color: TrashWisePalette.muted(context)),
                        const SizedBox(width: 4),
                        TText(item['date'] as String, style: TextStyle(color: TrashWisePalette.muted(context), fontSize: 10.5)),
                        const SizedBox(width: 10),
                        Icon(Icons.schedule_rounded, size: 12, color: TrashWisePalette.muted(context)),
                        const SizedBox(width: 4),
                        TText('${_readMinutes(item)} mnt', style: TextStyle(color: TrashWisePalette.muted(context), fontSize: 10.5)),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: TrashWisePalette.muted(context)),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// HALAMAN DAFTAR BERITA
// ============================================================

class AllNewsPage extends StatefulWidget {
  final List<Map<String, dynamic>> articles;
  final ValueChanged<Map<String, dynamic>> onArticleTap;

  const AllNewsPage({
    super.key,
    required this.articles,
    required this.onArticleTap,
  });

  @override
  State<AllNewsPage> createState() => _AllNewsPageState();
}

class _AllNewsPageState extends State<AllNewsPage> {
  String _category = 'Semua';

  List<String> get _categories => [
        'Semua',
        ...{for (final a in widget.articles) a['category'] as String},
      ];

  @override
  Widget build(BuildContext context) {
    final ink = TrashWisePalette.ink(context);
    final muted = TrashWisePalette.muted(context);
    final filtered = widget.articles
        .where((a) => _category == 'Semua' || a['category'] == _category)
        .toList();
    final featured = filtered.isNotEmpty ? filtered.first : null;
    final rest = filtered.length > 1 ? filtered.sublist(1) : <Map<String, dynamic>>[];

    return Scaffold(
      backgroundColor: TrashWisePalette.page(context),
      appBar: AppBar(
        backgroundColor: TrashWisePalette.page(context),
        foregroundColor: ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const TText(
          'Warta Sampah',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
        children: [
          TText(
            'Kabar terbaru seputar pengelolaan sampah di Kota Bandung.',
            style: TextStyle(color: muted, fontSize: 12.5, height: 1.4),
          ),
          const SizedBox(height: 14),

          // FILTER KATEGORI
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final c = _categories[index];
                final selected = c == _category;
                return GestureDetector(
                  onTap: () => setState(() => _category = c),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? const Color(0xFF1677FF) : TrashWisePalette.surface(context),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected
                            ? const Color(0xFF1677FF)
                            : (TrashWisePalette.dark(context) ? const Color(0xFF26384F) : const Color(0xFFE1EAF5)),
                      ),
                    ),
                    child: TText(
                      c,
                      style: TextStyle(
                        color: selected ? Colors.white : ink,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),

          if (featured != null) ...[
            // BERITA UTAMA
            GestureDetector(
              onTap: () => widget.onArticleTap(featured),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: SizedBox(
                  height: 220,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _newsImage(featured, iconSize: 60),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x00000000), Color(0x330C2947), Color(0xE60C2947)],
                            stops: [0, .4, 1],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 14,
                        top: 14,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1677FF),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const TText(
                            'TERBARU',
                            style: TextStyle(color: Colors.white, fontSize: 10, letterSpacing: .8, fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 16,
                        right: 16,
                        bottom: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _CategoryChip(
                              label: featured['category'] as String,
                              color: featured['color'] as Color,
                              solid: true,
                            ),
                            const SizedBox(height: 8),
                            TText(
                              featured['title'] as String,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white, fontSize: 17, height: 1.25, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 6),
                            TText(
                              '${featured['date']} · ${_readMinutes(featured)} menit baca',
                              style: TextStyle(color: Colors.white.withValues(alpha: .85), fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 22),
          ],

          if (rest.isNotEmpty) ...[
            Row(
              children: [
                Expanded(
                  child: TText('Berita Lainnya', style: TextStyle(color: ink, fontSize: 16, fontWeight: FontWeight.w900)),
                ),
                TText('${rest.length} artikel', style: TextStyle(color: muted, fontSize: 11.5)),
              ],
            ),
            const SizedBox(height: 12),
            ...rest.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: NewsListTile(item: item, onTap: () => widget.onArticleTap(item)),
              ),
            ),
          ],

          if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Center(
                child: TText('Belum ada berita di kategori ini.', style: TextStyle(color: muted)),
              ),
            ),
        ],
      ),
    );
  }
}
