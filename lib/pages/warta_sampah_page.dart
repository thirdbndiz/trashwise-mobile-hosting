import '../services/trashwise_api.dart';
import '../services/activity_history.dart';
import '../services/app_language.dart';

import 'package:flutter/material.dart';
import '../theme/trashwise_theme.dart';

class WartaSampahPage extends StatefulWidget {
  const WartaSampahPage({super.key});

  @override
  State<WartaSampahPage> createState() => _WartaSampahPageState();
}

class _WartaSampahPageState extends State<WartaSampahPage> {
  static const navy = Color(0xFF0C2947);
  static const blue = Color(0xFF1677FF);
  static const lightBlue = Color(0xFFDEF2FF);
  static const background = Color(0xFFF5FAFF);

  final searchController = TextEditingController();
  int selectedCategory = 0;

  final categories = <Map<String,dynamic>>[
    {'title': 'Semua', 'icon': Icons.grid_view_rounded},
    {'title': 'Pengangkutan', 'icon': Icons.local_shipping_outlined},
    {'title': 'Persampahan', 'icon': Icons.article_outlined},
    {'title': 'Lingkungan', 'icon': Icons.eco_outlined},
  ];

  final List<Map<String, dynamic>> articles = [
    {
      'category': 'Pengangkutan',
      'title': 'Keterlambatan Pengangkutan Sampah di Beberapa Wilayah Kota Bandung',
      'summary': 'Sejumlah wilayah di Kota Bandung mengalami keterlambatan pengangkutan sampah akibat peningkatan volume sampah pada pekan ini.',
      'date': '20 Sep 2026',
      'views': '2.3K',
      'image': 'assets/berita_pengangkutan.jpg',
      'icon': Icons.local_shipping_outlined,
      'body': [
        'Dinas Lingkungan Hidup (DLH) Kota Bandung menyampaikan bahwa terjadi keterlambatan pengangkutan sampah di beberapa wilayah akibat peningkatan volume sampah yang cukup signifikan dalam beberapa hari terakhir.',
        'Peningkatan volume sampah ini dapat dipengaruhi aktivitas rumah tangga dan usaha serta kondisi cuaca. Penyesuaian jadwal dan armada merupakan salah satu upaya yang dapat dilakukan agar proses pengangkutan berjalan lebih baik.',
        'Masyarakat diimbau untuk tetap membuang sampah pada tempatnya dan memisahkan sampah sesuai jenisnya guna memudahkan proses pengelolaan.'
      ],
    },
    {
      'category': 'Persampahan',
      'title': 'Penumpukan Sampah di Area Permukiman Dikeluhkan Warga',
      'summary': 'Warga mengeluhkan penumpukan sampah di beberapa area permukiman yang terjadi dalam beberapa hari terakhir.',
      'date': '18 Sep 2026',
      'views': '1.9K',
      'image': 'assets/berita_penumpukan.jpg',
      'icon': Icons.delete_outline,
      'body': [
        'Penumpukan sampah di area permukiman dapat mengganggu kenyamanan warga dan membuat lingkungan terlihat kurang terawat.',
        'Warga dapat membantu mengurangi dampaknya dengan memilah sampah dari rumah, menggunakan tempat sampah yang sesuai, dan melaporkan titik penumpukan melalui kanal pengaduan yang tersedia.',
        'Kolaborasi warga, pengelola lingkungan, dan petugas kebersihan diperlukan agar penanganan sampah lebih terarah.'
      ],
    },
    {
      'category': 'Lingkungan',
      'title': 'Antisipasi Sampah Saat Musim Hujan di Kota Bandung',
      'summary': 'Musim hujan dapat meningkatkan risiko sampah menyumbat saluran air dan menumpuk di lingkungan.',
      'date': '15 Sep 2026',
      'views': '1.7K',
      'image': 'assets/berita_hujan.jpg',
      'icon': Icons.eco_outlined,
      'body': [
        'Saat musim hujan, sampah yang terbawa aliran air dapat menyumbat saluran drainase dan mengganggu aliran air.',
        'Masyarakat dapat melakukan langkah sederhana seperti tidak membuang sampah ke selokan, membersihkan area sekitar rumah, dan memisahkan sampah yang masih dapat didaur ulang.',
        'Kebiasaan menjaga kebersihan lingkungan perlu dilakukan bersama dan secara berkelanjutan.'
      ],
    },
    {
      'category': 'Persampahan',
      'title': 'Imbauan Pemilahan Sampah untuk Masyarakat Bandung',
      'summary': 'Masyarakat diimbau memilah sampah dari rumah agar proses pengelolaan dan daur ulang lebih mudah.',
      'date': '12 Sep 2026',
      'views': '1.6K',
      'image': 'assets/berita_pemilahan.jpg',
      'icon': Icons.recycling_outlined,
      'body': [
        'Pemilahan sampah dari rumah membantu memisahkan material yang masih dapat digunakan kembali dari sampah residu.',
        'Warga dapat mulai dengan memisahkan sampah organik, material anorganik yang dapat didaur ulang, dan residu.',
        'Langkah sederhana yang dilakukan secara rutin dapat mendukung pengelolaan sampah yang lebih bertanggung jawab.'
      ],
    },
    {
      'category': 'Persampahan',
      'title': 'Kondisi TPA Sarimukti dan Upaya Pengelolaan Sampah',
      'summary': 'Pengelolaan sampah membutuhkan peran bersama dari masyarakat hingga fasilitas pengolahan.',
      'date': '10 Sep 2026',
      'views': '1.4K',
      'image': 'assets/berita_tpa.jpg',
      'icon': Icons.recycling,
      'body': [
        'Tempat pemrosesan akhir merupakan salah satu bagian dalam sistem pengelolaan sampah. Pengurangan sampah dari sumbernya tetap penting agar beban pengolahan dapat ditekan.',
        'Masyarakat dapat berkontribusi melalui pemilahan, penggunaan kembali barang, pengomposan sampah organik, dan penyaluran material yang dapat didaur ulang.',
        'Pengelolaan sampah yang lebih baik memerlukan dukungan kebiasaan warga dan kerja sama berbagai pihak.'
      ],
    },
  ];

  final _samples = <Map<String,dynamic>>[];
  final _categoryDefaults = <Map<String,dynamic>>[];
  List<Map<String,dynamic>> _mergeDemo(List<Map<String,dynamic>> real) {
    final titles=real.map((a)=>TWApi.str(a['title']).trim().toLowerCase()).toSet();
    return [
      ...real,
      for (final sample in _samples)
        if (!titles.contains(TWApi.str(sample['title']).trim().toLowerCase()))
          {...sample,'demo':true,'id':null,'title':"Contoh · ${sample['title']}",'views':'—'},
    ];
  }
  bool loading=true;
  String? loadError;
  @override
  void initState(){
    super.initState();
    _samples.addAll(articles.map((a)=>Map<String,dynamic>.from(a)));
    _categoryDefaults.addAll(categories);
    final initial=_mergeDemo([]);
    articles..clear()..addAll(initial);
    _loadArticles();
  }
  Future<void> _loadArticles() async {
    if (mounted) setState(() { loading=true;loadError=null; });
    try {
      final rows=TWApi.rows((await TWApi.get('/warta/sinkron/artikel?limit=100'))['data']).map(wartaMap).toList();
      if (!mounted) return;
      final merged=_mergeDemo(rows);
      setState(() {
        articles..clear()..addAll(merged);
        categories..clear()..addAll(_categoryDefaults);
        final existing=categories.map((c)=>c['title']).toSet();
        for (final cat in articles.map((a)=>a['category']).toSet()) {
          if(existing.add(cat)) categories.add({'title':cat,'icon':Icons.article_outlined});
        }
        selectedCategory=0;loading=false;loadError=null;
      });
    } catch (_) {
      if(mounted)setState(()=>loadError='Artikel server belum dapat dimuat. Artikel contoh tetap tersedia.');
    } finally {
      if(mounted)setState(()=>loading=false);
    }
  }
  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get filteredArticles {
    final query = searchController.text.trim().toLowerCase();
    return articles.where((article) {
      final categoryMatch = selectedCategory == 0 ||
          article['category'] == categories[selectedCategory]['title'];
      final searchMatch = query.isEmpty ||
          (article['title'] as String).toLowerCase().contains(query) ||
          (article['summary'] as String).toLowerCase().contains(query) ||
          (article['category'] as String).toLowerCase().contains(query);
      return categoryMatch && searchMatch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 760;
    final horizontal = isWide ? 34.0 : 18.0;

    return Scaffold(
      backgroundColor: TW.page,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            if (loading || loadError != null)
              SliverToBoxAdapter(child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                child: loading ? const LinearProgressIndicator() : Row(children: [
                  Expanded(child: Text(loadError!,style: TextStyle(color: TW.muted,fontSize:12))),
                  TextButton(onPressed:_loadArticles,child:const Text('Muat ulang')),
                ]),
              )),
            // Header terpisah agar tidak bertabrakan dengan foto banner.
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 12),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Kembali',
                      onPressed: () {
                        if (Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                        }
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 38,
                        minHeight: 42,
                      ),
                      icon: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: TW.ink,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: TText(
                        'TrashWise',
                        style: TextStyle(
                          color: TW.ink,
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: TW.pale,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.eco_outlined, color: TW.ink, size: 22),
                    ),
                  ],
                ),
              ),
            ),
            // Banner lebih ringkas, tulisan berada di bagian bawah foto.
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontal),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: SizedBox(
                    height: isWide ? 310 : 280,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          'assets/bandung homepage.jpg',
                          fit: BoxFit.cover,
                          alignment: Alignment.center,
                          errorBuilder: (_, __, ___) =>
                              const ColoredBox(color: navy),
                        ),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0x1A0C2947),
                                Color(0x990C2947),
                                Color(0xF50C2947),
                              ],
                              stops: [0.0, 0.47, 1.0],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 20,
                          right: 20,
                          bottom: 23,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.30),
                                  ),
                                ),
                                child: const TText(
                                  'WARTA SAMPAH',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 11),
                              TText(
                                'Berita & Informasi untuk Bandung yang Lebih Bersih',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: isWide ? 32 : 23,
                                  fontWeight: FontWeight.w900,
                                  height: 1.15,
                                ),
                              ),
                              const SizedBox(height: 7),
                              const TText(
                                'Dapatkan berita dan informasi penting seputar kondisi dan '
                                'permasalahan pengelolaan sampah di Kota Bandung.',
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Color(0xFFE5F3FF),
                                  fontSize: 12,
                                  height: 1.4,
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
            // Pencarian sebagai kartu tersendiri, tidak menempel pada banner.
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(horizontal, 14, horizontal, 18),
                child: Container(
                  decoration: BoxDecoration(
                    color: TW.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: TW.line),
                    boxShadow: [
                      BoxShadow(
                        color: navy.withValues(alpha: .05),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: tx('Cari berita...'),
                      hintStyle: TextStyle(color: TW.muted, fontSize: 14),
                      prefixIcon: Icon(Icons.search_rounded, color: TW.ink, size: 24),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 56,
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(horizontal: horizontal),
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final item = categories[index];
                    final active = selectedCategory == index;
                    return InkWell(
                      onTap: () => setState(() => selectedCategory = index),
                      borderRadius: BorderRadius.circular(30),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 17),
                        decoration: BoxDecoration(
                          color: active ? navy : TW.surface,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(color: navy.withValues(alpha: .04), blurRadius: 8, offset: const Offset(0, 3)),
                          ],
                        ),
                        child: Row(
                          children: [
                            Icon(item['icon'] as IconData, color: active ? Colors.white : TW.ink, size: 21),
                            const SizedBox(width: 9),
                            TText(
                              item['title'] as String,
                              style: TextStyle(color: active ? Colors.white : TW.ink, fontSize: 12, fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(horizontal, 18, horizontal, 0),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFE3F4FF), Color(0xFFF0FBFF)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: TW.line),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: TW.surface,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.lightbulb_outline_rounded,
                          color: blue,
                          size: 27,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TText(
                              'Peduli lingkungan dimulai dari informasi',
                              style: TextStyle(
                                color: TW.ink,
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 4),
                            TText(
                              '${filteredArticles.length} artikel tersedia. Baca kabar dan tips untuk membantu menjaga Bandung tetap bersih.',
                              style: TextStyle(
                                color: TW.muted,
                                fontSize: 11,
                                height: 1.4,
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
              padding: EdgeInsets.fromLTRB(horizontal, 18, horizontal, 26),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _articleCard(filteredArticles[index], isWide),
                  ),
                  childCount: filteredArticles.length,
                ),
              ),
            ),
            if (filteredArticles.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: TText('Berita tidak ditemukan.', style: TextStyle(color: TW.ink, fontWeight: FontWeight.w700))),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _articleCard(Map<String, dynamic> article, bool isWide) {
    return Material(
      color: TW.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => WartaDetailPage(article: article)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: SizedBox(
                  width: isWide ? 230 : 112,
                  height: isWide ? 180 : 118,
                  child: twImage(article['image'] as String,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: TW.pale,
                      child: Icon(article['icon'] as IconData, color: blue, size: 42),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                      decoration: BoxDecoration(color: TW.pale, borderRadius: BorderRadius.circular(9)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(article['icon'] as IconData, color: TW.ink, size: 15),
                          const SizedBox(width: 6),
                          Flexible(
                            child: TText(
                              article['category'] as String,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: TW.ink, fontSize: 10, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 7),
                    TText(
                      article['title'] as String,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: TW.ink, fontSize: 15, height: 1.25, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 6),
                    TText(
                      article['summary'] as String,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: TW.muted, fontSize: 11, height: 1.4),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        Icon(Icons.calendar_today_rounded, color: TW.muted, size: 13),
                        const SizedBox(width: 5),
                        Flexible(
                          child: TText(
                            article['date'] as String,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: TW.muted,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.schedule_rounded, color: TW.muted, size: 14),
                        const SizedBox(width: 4),
                        TText(
                          '${_menitBaca(article)} menit baca',
                          style: TextStyle(
                            color: TW.muted,
                            fontSize: 10,
                          ),
                        ),
                        const Spacer(),
                        Icon(Icons.chevron_right_rounded, color: TW.ink, size: 24),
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

class WartaDetailPage extends StatefulWidget {
  final Map<String, dynamic> article;
  const WartaDetailPage({super.key, required this.article});

  @override
  State<WartaDetailPage> createState() => _WartaDetailPageState();
}

class _WartaDetailPageState extends State<WartaDetailPage> {
  static const navy = Color(0xFF0C2947);
  static const blue = Color(0xFF1677FF);
  static const lightBlue = Color(0xFFDEF2FF);
  static const muted = Color(0xFF7186A6);
  bool saved = false;
  double textScale = 1.0;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  bool liked=false;int likes=0;
  Future<void> _like() async {
    final id=widget.article['id'];if(id==null)return;
    try{if(liked)await TWApi.delete('/warta/sinkron/artikel/$id/like');else await TWApi.post('/warta/sinkron/artikel/$id/like');await _loadLikes();}
    catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}
  }
  Future<void> _loadLikes() async {
    try{final d=TWApi.map((await TWApi.get('/warta/sinkron/artikel/${widget.article['id']}/interaksi'))['data']);if(mounted)setState((){liked=TWApi.number(d['liked'])>0;likes=TWApi.number(d['total']);});}catch(_){}
  }
  Future<void> _comments() async {
    final id=widget.article['id'];if(id==null)return;
    try{
      var rows=TWApi.rows((await TWApi.get('/warta/sinkron/artikel/$id/komentar'))['data']);
      if(!mounted)return;
      final controller=TextEditingController();
      await showModalBottomSheet<void>(context:context,isScrollControlled:true,showDragHandle:true,builder:(c)=>StatefulBuilder(builder:(c,update)=>Padding(padding:EdgeInsets.only(bottom:MediaQuery.viewInsetsOf(c).bottom),child:SizedBox(height:400,child:Column(children:[
        const Text('Komentar',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
        Expanded(child:ListView(children:[for(final r in rows)ListTile(title:Text(TWApi.str(r['nama_pengguna'])),subtitle:Text(TWApi.str(r['body'])))])),
        Row(children:[Expanded(child:TextField(controller:controller,decoration:const InputDecoration(hintText:'Tulis komentar'))),IconButton(icon:const Icon(Icons.send),onPressed:()async{
          if(controller.text.trim().isEmpty)return;
          try{await TWApi.post('/warta/sinkron/artikel/$id/komentar',{'body':controller.text.trim()});final updated=TWApi.rows((await TWApi.get('/warta/sinkron/artikel/$id/komentar'))['data']);if(c.mounted)update((){rows=updated;controller.clear();});}catch(e){if(c.mounted)ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(e.toString())));}
        })])
      ])))));
      controller.dispose();
    }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}
  }
  bool detailLoading=true;
  Future<void> _loadDetail() async {
    final id=widget.article['id'];
    if(id==null){if(mounted)setState(()=>detailLoading=false);return;}
    try {
      final detail=TWApi.map((await TWApi.get('/warta/sinkron/artikel/$id'))['data']);
      await TWApi.post('/warta/sinkron/artikel/$id/dibaca');
      final bm=TWApi.rows((await TWApi.get('/warta/sinkron/bookmark'))['data']);
      if(mounted)setState((){widget.article.addAll(wartaMap(detail));saved=bm.any((b)=>b['id_artikel']==id);});
      HistoryCubit.instance.refresh();
      _loadLikes();
    }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}
    finally{if(mounted)setState(()=>detailLoading=false);}
  }
  @override
  Widget build(BuildContext context) {
    if(detailLoading)return Scaffold(appBar:AppBar(),body:const Center(child:CircularProgressIndicator()));
    final article = widget.article;
    final paragraphs = article['body'] as List<String>;
    final words = paragraphs.join(' ').split(RegExp(r'\s+')).length;
    final readMinutes = (words / 180).ceil().clamp(1, 60);

    return Scaffold(
      backgroundColor: TW.page,
      body: CustomScrollView(
        slivers: [
          // FOTO UTAMA
          SliverAppBar(
            expandedHeight: 340,
            pinned: true,
            stretch: true,
            backgroundColor: navy,
            foregroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: _glassButton(Icons.arrow_back_rounded, () => Navigator.pop(context)),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 8, 12, 8),
                child: _glassButton(
                  saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  _toggleSave,
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground],
              background: GestureDetector(
                onTap: () => _openPhoto(article['image'] as String),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    twImage(article['image'] as String,
                      fit: BoxFit.cover,
                      alignment: const Alignment(0, -0.1),
                      errorBuilder: (_, __, ___) => Container(
                        color: TW.pale,
                        child: const Icon(Icons.image_outlined, color: blue, size: 56),
                      ),
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0x80000000),
                            Color(0x00000000),
                            Color(0x00000000),
                            Color(0xCC0C2947),
                          ],
                          stops: [0, .28, .5, 1],
                        ),
                      ),
                    ),
                    // Lekukan putih: panel artikel seolah menumpuk ke foto.
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: -1,
                      child: Container(
                        height: 26,
                        decoration: BoxDecoration(
                          color: TW.surface,
                          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: 42,
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                            decoration: BoxDecoration(
                              color: blue,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(article['icon'] as IconData, color: Colors.white, size: 14),
                                const SizedBox(width: 6),
                                TText(
                                  article['category'] as String,
                                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
                                ),
                              ],
                            ),
                          ),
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

          // ISI ARTIKEL (panel putih yang sedikit menumpuk ke foto)
          SliverToBoxAdapter(
            child: Container(
                color: TW.surface,
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TText(
                      article['title'] as String,
                      style: TextStyle(color: TW.ink, fontSize: 23, height: 1.22, fontWeight: FontWeight.w900, letterSpacing: -.3),
                    ),
                    const SizedBox(height: 14),

                    // META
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
                              TText('Redaksi Warta Sampah', style: TextStyle(color: TW.ink, fontSize: 12.5, fontWeight: FontWeight.w800)),
                              const SizedBox(height: 2),
                              TText(
                                '${article['date']} · $readMinutes menit baca',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: TW.muted, fontSize: 10.5),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // RINGKASAN
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                      decoration: BoxDecoration(
                        color: TW.pale,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: TW.line),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.format_quote_rounded, color: blue, size: 22),
                              SizedBox(width: 4),
                              TText('Ringkasan', style: TextStyle(color: blue, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: .3)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          TText(
                            article['summary'] as String,
                            style: TextStyle(color: TW.muted, fontSize: 13.5, height: 1.55, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // AKSI
                    Row(
                      children: [
                        _pillAction(
                          saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                          saved ? 'Tersimpan' : 'Simpan',
                          _toggleSave,
                          active: saved,
                        ),
                        const Spacer(),
                        _sizeButton('A−', textScale > 0.9, () => setState(() => textScale = (textScale - 0.1).clamp(0.9, 1.3).toDouble())),
                        const SizedBox(width: 6),
                        _sizeButton('A+', textScale < 1.3, () => setState(() => textScale = (textScale + 0.1).clamp(0.9, 1.3).toDouble())),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Divider(color: TW.line, height: 1),
                    const SizedBox(height: 18),

                    // PARAGRAF
                    ...List.generate(paragraphs.length, (index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: TText(
                          paragraphs[index],
                          style: TextStyle(
                            color: TW.ink,
                            fontSize: (index == 0 ? 15.5 : 15) * textScale,
                            height: 1.7,
                            fontWeight: index == 0 ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      );
                    }),

                    Wrap(spacing:12,children:[OutlinedButton.icon(onPressed:_like,icon:Icon(liked?Icons.favorite:Icons.favorite_border),label:Text('$likes suka')),OutlinedButton.icon(onPressed:_comments,icon:const Icon(Icons.chat_bubble_outline),label:const Text('Komentar'))]),
                    // PENUTUP
                    Container(
                      margin: const EdgeInsets.only(top: 6, bottom: 12),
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
                            child: const Icon(Icons.recycling_rounded, color: Colors.white, size: 22),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: TText(
                              'Mulai pilah sampah dari rumah dan bantu Bandung jadi lebih bersih.',
                              style: TextStyle(color: Colors.white, fontSize: 12, height: 1.45, fontWeight: FontWeight.w700),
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

  Future<void> _toggleSave() async {
    final id=widget.article['id'];
    if(id==null)return;
    try{
      if(saved)await TWApi.delete('/warta/sinkron/artikel/$id/bookmark');else await TWApi.post('/warta/sinkron/artikel/$id/bookmark');
      if(mounted)setState(()=>saved=!saved);
    }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}
  }

  void _openPhoto(String path) {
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
            child: Center(child: twImage(path, fit: BoxFit.contain)),
          ),
        ),
      ),
    );
  }

  Widget _glassButton(IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.black.withValues(alpha: .28),
      shape: CircleBorder(side: BorderSide(color: Colors.white.withValues(alpha: .25))),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(width: 40, height: 40, child: Icon(icon, color: Colors.white, size: 20)),
      ),
    );
  }

  Widget _pillAction(IconData icon, String label, VoidCallback onTap, {bool active = false}) {
    return Material(
      color: active ? blue : TW.pale,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: active ? Colors.white : TW.ink, size: 16),
              const SizedBox(width: 5),
              TText(label, style: TextStyle(color: active ? Colors.white : TW.ink, fontSize: 11.5, fontWeight: FontWeight.w800)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sizeButton(String label, bool enabled, VoidCallback onTap) {
    return Material(
      color: enabled ? TW.surface : TW.pale,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: TW.line),
      ),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 36,
          height: 32,
          child: Center(
            child: TText(
              label,
              style: TextStyle(color: enabled ? TW.ink : TW.muted, fontSize: 12, fontWeight: FontWeight.w900),
            ),
          ),
        ),
      ),
    );
  }
}

/// Perkiraan lama baca (±180 kata per menit) dari isi artikel.
int _menitBaca(Map<String, dynamic> article) {
  final body = (article['body'] as List?)?.join(' ') ?? '';
  final words = body.trim().isEmpty ? 0 : body.trim().split(RegExp(r'\s+')).length;
  return (words / 180).ceil().clamp(1, 60).toInt();
}
