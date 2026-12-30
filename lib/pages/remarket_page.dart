import '../services/trashwise_api.dart';
import 'dart:async';
import '../services/activity_history.dart';
import '../services/app_language.dart';
import 'package:flutter/material.dart';
import '../theme/trashwise_theme.dart';

class ReMarketPage extends StatefulWidget {
  final VoidCallback? onBack;

  const ReMarketPage({super.key, this.onBack});

  @override
  State<ReMarketPage> createState() => _ReMarketPageState();
}

class _ReMarketPageState extends State<ReMarketPage> {
  static const navy = Color(0xFF0C2947);
  static const blue = Color(0xFF1677FF);
  static const lightBlue = Color(0xFFDEF2FF);
  static const background = Color(0xFFF5FAFF);

  final searchController = TextEditingController();
  int selectedCategory = 0;
  String sortBy = 'Terbaru';
  bool showCart = false;
  bool showFavorites = false;
  int get availablePoints => HistoryCubit.instance.balance;

  final categories = <Map<String,dynamic>>[
    {'name': 'Semua', 'icon': Icons.grid_view_rounded},
    {'name': 'Dekorasi Rumah', 'icon': Icons.chair_outlined},
    {'name': 'Tas & Aksesori', 'icon': Icons.shopping_bag_outlined},
    {'name': 'Alat Tulis', 'icon': Icons.edit_outlined},
    {'name': 'Fashion', 'icon': Icons.checkroom_outlined},
    {'name': 'Lainnya', 'icon': Icons.more_horiz},
  ];

  final _demoCatalog = <Map<String, dynamic>>[
    {
      'name': 'Tas Anyaman Koran',
      'seller': 'Kreasi Hijau Bandung',
      'price': 75000,
      'category': 'Tas & Aksesori',
      'image': 'assets/produk_tas_koran.jpg',
      'icon': Icons.shopping_bag_outlined,
      'favorite': false,
      'quantity': 0,
      'selected': true,
    },
    {
      'name': 'Pot Tanaman Botol Bekas',
      'seller': 'EcoCraft BDG',
      'price': 25000,
      'category': 'Dekorasi Rumah',
      'image': 'assets/produk_pot_botol.jpg',
      'icon': Icons.local_florist_outlined,
      'favorite': false,
      'quantity': 0,
      'selected': true,
    },
    {
      'name': 'Notebook Daur Ulang',
      'seller': 'PaperCycle',
      'price': 30000,
      'category': 'Alat Tulis',
      'image': 'assets/produk_notebook.jpg',
      'icon': Icons.menu_book_outlined,
      'favorite': false,
      'quantity': 0,
      'selected': true,
    },
    {
      'name': 'Meja Kecil Serbaguna',
      'seller': 'ReForm',
      'price': 150000,
      'category': 'Dekorasi Rumah',
      'image': 'assets/produk_meja.jpg',
      'icon': Icons.table_restaurant_outlined,
      'favorite': false,
      'quantity': 0,
      'selected': true,
    },
  ];

  final products = <Map<String, dynamic>>[];
  final _categoryDefaults = <Map<String, dynamic>>[];
  bool _isDemo(Map<String,dynamic> p) => p['demo'] == true || TWApi.number(p['id']) <= 0;
  String _productLabel(Map<String,dynamic> p) =>
      _isDemo(p) ? "Contoh · ${p['name']}" : TWApi.str(p['name']);
  List<Map<String,dynamic>> _mergeDemo(List<Map<String,dynamic>> real) {
    final names = real.map((p) => TWApi.str(p['name']).trim().toLowerCase()).toSet();
    return [
      ...real,
      for (final sample in _demoCatalog)
        if (!names.contains(TWApi.str(sample['name']).trim().toLowerCase()))
          {...sample, 'demo': true, 'quantity': 0,
            'favorite': products.any((p) => _isDemo(p) && p['name']==sample['name'] && p['favorite']==true)},
    ];
  }

  StreamSubscription<HistoryState>? _historySub;

  @override
  void initState() {
    super.initState();
    _categoryDefaults.addAll(categories);
    products.addAll(_mergeDemo([]));
    _loadCatalog();
    _historySub = HistoryCubit.instance.stream.listen((_) => _refreshPoints());
  }

  void _refreshPoints() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _historySub?.cancel();
    searchController.dispose();
    super.dispose();
  }

  String rupiah(int amount) {
    final value = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < value.length; i++) {
      buffer.write(value[i]);
      final remaining = value.length - i - 1;
      if (remaining > 0 && remaining % 3 == 0) buffer.write('.');
    }
    return 'Rp $buffer';
  }

  int get cartCount => products.fold(
        0,
        (sum, product) => sum + (product['quantity'] as int),
      );

  List<Map<String, dynamic>> get favoriteProducts => products
      .where((product) => product['favorite'] == true)
      .toList();

  int get favoriteCount => favoriteProducts.length;

  bool _loading = true;
  bool _busy = false;
  String? _error;
  String? _checkoutKey;
  Future<void> _loadCatalog() async {
    if (mounted) setState(() { _loading = true; _error = null; });
    final errors = <String>[];
    Future<List<Map<String,dynamic>>?> fetch(String path, String label) async {
      try {
        return TWApi.rows((await TWApi.get(path))['data']);
      } catch (_) {
        errors.add(label);
        return null;
      }
    }
    final responses = await Future.wait([
      fetch('/remarket/sinkron/produk?limit=100', 'katalog'),
      fetch('/remarket/sinkron/keranjang', 'keranjang'),
      fetch('/remarket/sinkron/favorit', 'favorit'),
    ]);
    if (!mounted) return;
    final data = responses[0];
    final cart = responses[1];
    final favorites = responses[2];
    final old = {for (final p in products.where((p) => !_isDemo(p))) TWApi.number(p['id']): p};
    final all = <int,Map<String,dynamic>>{
      for (final row in data ?? <Map<String,dynamic>>[])
        if (TWApi.number(row['id_produk']) > 0) TWApi.number(row['id_produk']):row,
      for (final row in cart ?? <Map<String,dynamic>>[])
        if (TWApi.number(row['id_produk']) > 0) TWApi.number(row['id_produk']):row,
    };
    final real = <Map<String,dynamic>>[];
    if (data == null) real.addAll(old.values.where((p) => !all.containsKey(TWApi.number(p['id']))));
    for (final e in all.entries) {
      final p=e.value; final id=e.key;
      final matches=(cart ?? <Map<String,dynamic>>[]).where((c)=>TWApi.number(c['id_produk'])==id);
      real.add({'id':id,'name':TWApi.str(p['nama_produk']??p['name']),'seller':TWApi.str(p['nama_penjual'],'Penjual TrashWise'),
        'price':TWApi.number(p['harga_poin']??p['price_points'])*100,'category':TWApi.str(p['nama_kategori']??p['category'],'Lainnya'),
        'image':TWApi.media(TWApi.str(p['url_gambar']??p['gambar']),website:true),'icon':Icons.shopping_bag_outlined,
        'favorite':favorites == null ? (old[id]?['favorite']==true) : favorites.any((f)=>TWApi.number(f['id_produk'])==id),
        'quantity':cart == null ? TWApi.number(old[id]?['quantity']) : (matches.isEmpty?0:TWApi.number(matches.first['jumlah'])),
        'selected':old[id]?['selected'] ?? true,'stock':TWApi.number(p['stok']??p['stock'])});
    }
    final merged = _mergeDemo(real);
    setState(() {
      products..clear()..addAll(merged);
      categories..clear()..addAll(_categoryDefaults);
      final existing = categories.map((c)=>c['name']).toSet();
      for (final cat in products.map((p)=>p['category']).toSet()) {
        if (existing.add(cat)) categories.add({'name':cat,'icon':Icons.category_outlined});
      }
      selectedCategory=0; _loading=false;
      _error=errors.isEmpty?null:'Belum dapat memuat ${errors.join(', ')} dari server. Data contoh tetap tersedia.';
    });
    try { await HistoryCubit.instance.refresh(); } catch (_) {}
  }
  Future<void> toggleFavorite(Map<String,dynamic> product) async {
    if (_isDemo(product)) {
      if (mounted) setState(()=>product['favorite']=product['favorite']!=true);
      return;
    }
    if(_busy)return;_busy=true;
    final v=product['favorite']!=true;
    try {
      final path='/remarket/sinkron/favorit/${product['id']}';
      if(v){await TWApi.post(path);}else{await TWApi.delete(path);}
      if(mounted)setState(()=>product['favorite']=v);
    }catch(e){if(mounted)notify(e.toString());}finally{_busy=false;}
  }
  Future<void> _quantity(Map<String,dynamic> p,int quantity) async {
    if (_isDemo(p)) {
      if (mounted) notify('Produk contoh — belum tersedia untuk transaksi.');
      return;
    }
    if(_busy)return;_busy=true;
    try {
      final path='/remarket/sinkron/keranjang/${p['id']}';
      if(quantity<=0){await TWApi.delete(path);}else{await TWApi.put(path,{'jumlah':quantity});}
      if(mounted)setState(() {p['quantity']=quantity;p['selected']=true;});
      _checkoutKey=null;
    }catch(e){if(mounted)notify(e.toString());}finally{_busy=false;}
  }
  Future<void> _removeSelected(List<Map<String,dynamic>> items) async {
    for(final p in items.toList()){await _quantity(p,0);}
  }
  Future<void> _checkout() async {
    if (selectedCartProducts.isEmpty || selectedCartProducts.any(_isDemo)) return;
    if(_busy)return;_busy=true;
    try{
      _checkoutKey??=TWApi.uuid();
      final r=await TWApi.post('/remarket/sinkron/checkout',{'request_id':_checkoutKey,'product_ids':selectedCartProducts.map((p)=>p['id']).toList()});
      _checkoutKey=null;
      await _loadCatalog();
      if(mounted)notify('Pesanan berhasil dikirim ke seller. ID: ${TWApi.map(r['data'])['id_pesanan']}');
    }catch(e){if(mounted)notify(e.toString());}finally{_busy=false;}
  }
  Future<void> _orders() async {
    try{
      final rows=TWApi.rows((await TWApi.get('/remarket/sinkron/pesanan'))['data']);
      if(!mounted)return;
      await showModalBottomSheet<void>(context:context,showDragHandle:true,builder:(c)=>SafeArea(child:ListView(padding:const EdgeInsets.all(16),children:[
        const Text('Pesanan saya',style:TextStyle(fontWeight:FontWeight.bold,fontSize:20)),
        if(rows.isEmpty)const ListTile(title:Text('Belum ada pesanan')),
        for(final r in rows) ListTile(title:Text('Pesanan #${r['id']}'),subtitle:Text('${r['status']} · ${r['total_points']} poin'),trailing:const Icon(Icons.receipt_long_outlined))
      ])));
    }catch(e){if(mounted)notify(e.toString());}
  }

  List<Map<String, dynamic>> get cartProducts => products
      .where((product) => !_isDemo(product) && (product['quantity'] as int) > 0)
      .toList();

  List<Map<String, dynamic>> get selectedCartProducts => cartProducts
      .where((product) => product['selected'] == true)
      .toList();

  bool get allCartSelected =>
      cartProducts.isNotEmpty && cartProducts.every((p) => p['selected'] == true);

  int get selectedCount => selectedCartProducts.length;

  int get subtotal => selectedCartProducts.fold(
        0,
        (sum, product) =>
            sum + (product['price'] as int) * (product['quantity'] as int),
      );

  // Total belanja termasuk ongkos kirim.
  int get totalPayment => subtotal;

  // 1 poin bernilai Rp100. Pembulatan ke atas jika total bukan kelipatan 100.
  int get requiredPoints => (totalPayment / 100).ceil();

  bool get canCheckoutWithPoints =>
      selectedCartProducts.isNotEmpty && availablePoints >= requiredPoints;

  List<Map<String, dynamic>> get filteredProducts {
    final query = searchController.text.toLowerCase().trim();
    final result = products.where((product) {
      final matchesSearch =
          (product['name'] as String).toLowerCase().contains(query) ||
          (product['seller'] as String).toLowerCase().contains(query);
      final matchesCategory = selectedCategory == 0 ||
          product['category'] == categories[selectedCategory]['name'];
      return matchesSearch && matchesCategory;
    }).toList();

    if (sortBy == 'Harga Terendah') {
      result.sort((a, b) =>
          (a['price'] as int).compareTo(b['price'] as int));
    } else if (sortBy == 'Harga Tertinggi') {
      result.sort((a, b) =>
          (b['price'] as int).compareTo(a['price'] as int));
    }
    return result;
  }

  void notify(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: TText(message),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void addToCart(Map<String,dynamic> product) => _quantity(product,TWApi.number(product['quantity'])+1);
  void changeQuantity(Map<String,dynamic> product,int change) => _quantity(product,(TWApi.number(product['quantity'])+change).clamp(0,100).toInt());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TW.page,
      body: SafeArea(
        bottom: false,
        child: showCart
            ? _buildCart()
            : showFavorites
                ? _buildFavorites()
                : _buildCatalog(),
      ),
    );
  }

  Widget _buildCatalog() {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 700;
    final horizontalPadding = isWide ? 36.0 : 20.0;

    return CustomScrollView(
      slivers: [
        // HEADER: navigasi dan keranjang tetap terlihat, terpisah dari banner.
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding, 8, horizontalPadding, 12,
            ),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Kembali',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 38, minHeight: 40),
                  onPressed: () {
                    if (widget.onBack != null) {
                      widget.onBack!();
                    } else {
                      Navigator.maybePop(context);
                    }
                  },
                  icon: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: TW.ink,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: TText(
                    'ReMarket',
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
                    tooltip: 'Favorit',
                    onPressed: () => setState(() => showFavorites = true),
                    icon: Badge(
                      isLabelVisible: favoriteCount > 0,
                      label: TText('$favoriteCount'),
                      child: Icon(
                        Icons.favorite_border,
                        color: TW.ink,
                        size: 25,
                      ),
                    ),
                  ),
                ),
                IconButton(tooltip: "Pesanan",onPressed:_orders,icon:const Icon(Icons.receipt_long_outlined)),
                const SizedBox(width: 8),
                Material(
                  color: TW.pale,
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: 'Keranjang',
                    onPressed: () => setState(() => showCart = true),
                    icon: Badge(
                      isLabelVisible: cartCount > 0,
                      label: TText('$cartCount'),
                      child: Icon(
                        Icons.shopping_cart_outlined,
                        color: TW.ink,
                        size: 26,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // HERO: banner lebih compact, teks dan font asli tetap digunakan.
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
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
                      bottom: 22,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const TText(
                            'Barang Daur Ulang,\nManfaat Lebih Panjang',
                            style: TextStyle(
                              color: lightBlue,
                              fontSize: 26,
                              height: 1.2,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const TText(
                            'Temukan berbagai produk hasil daur ulang '
                            'yang berkualitas, ramah lingkungan, dan '
                            'mendukung ekonomi sirkular di Kota Bandung.',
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
        ),

        // SEARCH + FILTER
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding, 12, horizontalPadding, 20,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: TW.surface,
                      borderRadius: BorderRadius.circular(40),
                      boxShadow: [
                        BoxShadow(
                          color: blue.withValues(alpha: 0.10),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: searchController,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: tx('Cari produk daur ulang...'),
                        prefixIcon: Icon(Icons.search, color: TW.ink),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 17),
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
                    onPressed: _showSortDialog,
                    icon: Icon(Icons.tune, color: TW.ink),
                  ),
                ),
              ],
            ),
          ),
        ),

        if (_loading || _error != null)
          SliverToBoxAdapter(child: Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 4),
            child: _loading ? const LinearProgressIndicator() : Row(children: [
              Expanded(child: Text(_error!, style: TextStyle(color: TW.muted, fontSize: 12))),
              TextButton(onPressed: _loadCatalog, child: const Text('Muat ulang')),
            ]),
          )),
        // CATEGORIES
        SliverToBoxAdapter(
          child: SizedBox(
            height: 126,
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                final active = selectedCategory == index;
                return GestureDetector(
                  onTap: () => setState(() => selectedCategory = index),
                  child: SizedBox(
                    width: 88,
                    child: Column(
                      children: [
                        Container(
                          width: 65,
                          height: 65,
                          decoration: BoxDecoration(
                            color: TW.pale,
                            shape: BoxShape.circle,
                            border: active
                                ? Border.all(color: blue, width: 1.5)
                                : null,
                          ),
                          child: Icon(
                            category['icon'] as IconData,
                            color: active ? blue : TW.ink,
                            size: 29,
                          ),
                        ),
                        const SizedBox(height: 9),
                        TText(
                          category['name'] as String,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: active ? blue : TW.ink,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        // PRODUCT TITLE
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding, 18, horizontalPadding, 14,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TText(
                    'Produk Pilihan',
                    style: TextStyle(
                      color: TW.ink,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                DropdownButton<String>(
                  value: sortBy,
                  underline: const SizedBox(),
                  borderRadius: BorderRadius.circular(16),
                  items: const [
                    DropdownMenuItem(value: 'Terbaru', child: TText('Terbaru')),
                    DropdownMenuItem(
                      value: 'Harga Terendah',
                      child: TText('Harga Terendah'),
                    ),
                    DropdownMenuItem(
                      value: 'Harga Tertinggi',
                      child: TText('Harga Tertinggi'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => sortBy = value);
                  },
                ),
              ],
            ),
          ),
        ),

        // PRODUCTS
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isWide ? 3 : 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 14,
              childAspectRatio: isWide ? 0.88 : 0.70,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) => _buildProductCard(filteredProducts[index]),
              childCount: filteredProducts.length,
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 30)),
      ],
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    return Container(
      decoration: BoxDecoration(
        color: TW.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 6,
            child: Stack(
              fit: StackFit.expand,
              children: [
                twImage(product['image'] as String,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: TW.pale,
                    child: Icon(
                      product['icon'] as IconData,
                      color: blue,
                      size: 52,
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: CircleAvatar(
                    backgroundColor: TW.surface,
                    radius: 18,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => toggleFavorite(product),
                      icon: Icon(
                        (product['favorite'] as bool)
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: (product['favorite'] as bool)
                            ? Colors.red
                            : TW.ink,
                        size: 21,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TText(
                    _productLabel(product),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: TW.ink,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.home_outlined, size: 15, color: TW.ink),
                      const SizedBox(width: 4),
                      Expanded(
                        child: TText(
                          product['seller'] as String,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: TW.muted,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: TText(
                            rupiah(product['price'] as int),
                            style: TextStyle(
                              color: TW.ink,
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () => addToCart(product),
                        icon: const Icon(
                          Icons.add_shopping_cart,
                          color: blue,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // FAVORIT
  Widget _buildFavorites() {
    final items = favoriteProducts;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              IconButton(
                onPressed: () => setState(() => showFavorites = false),
                icon: Icon(Icons.arrow_back_ios_new, color: TW.ink),
              ),
              Expanded(
                child: TText(
                  'Favorit Saya',
                  style: TextStyle(
                    color: TW.ink,
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Keranjang',
                onPressed: () => setState(() => showCart = true),
                icon: Badge(
                  isLabelVisible: cartCount > 0,
                  label: TText('$cartCount'),
                  child: Icon(Icons.shopping_cart_outlined, color: TW.ink),
                ),
              ),
              IconButton(
                tooltip: 'Hapus semua favorit',
                onPressed: items.isEmpty
                    ? null
                    : () async {
                        for (final product in items.toList()) {
                          if (product['favorite'] == true) await toggleFavorite(product);
                        }
                      },
                icon: Icon(Icons.delete_outline, color: TW.ink),
              ),
            ],
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFFE4E8),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.favorite_border,
                            size: 48,
                            color: Colors.red,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TText(
                          'Belum ada produk favorit',
                          style: TextStyle(
                            color: TW.ink,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TText(
                          'Ketuk ikon hati pada produk untuk menyimpannya di sini.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: TW.muted,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: blue,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () =>
                              setState(() => showFavorites = false),
                          icon: const Icon(Icons.storefront_outlined),
                          label: const TText(
                            'Jelajahi Produk',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 30),
                  children: [
                    // RINGKASAN FAVORIT
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: TW.pale,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: Color(0xFFFFE4E8),
                            child: Icon(Icons.favorite, color: Colors.red),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TText(
                                  '${items.length} produk favorit',
                                  style: TextStyle(
                                    color: TW.ink,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                TText(
                                  'Simpan produk daur ulang yang kamu suka.',
                                  style: TextStyle(
                                    color: TW.muted,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () async {
                              final realItems = items.where((p)=>!_isDemo(p)).toList();
                              if (realItems.isEmpty) {
                                if (mounted) notify('Produk contoh tidak dapat ditransaksikan.');
                                return;
                              }
                              for (final product in realItems) {
                                await _quantity(product,TWApi.number(product['quantity'])+1);
                              }
                            },
                            child: const TText(
                              'Tambah\nsemua',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: blue,
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    ...items.map(_buildFavoriteItem),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildFavoriteItem(Map<String, dynamic> product) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: TW.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 96,
              height: 96,
              child: twImage(product['image'] as String,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: TW.pale,
                  child: Icon(
                    product['icon'] as IconData,
                    color: blue,
                    size: 40,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TText(
                  _productLabel(product),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: TW.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.home_outlined, size: 14, color: TW.ink),
                    const SizedBox(width: 4),
                    Expanded(
                      child: TText(
                        product['seller'] as String,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: TW.muted,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                TText(
                  rupiah(product['price'] as int),
                  style: TextStyle(
                    color: TW.ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 34,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: blue,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(11),
                            ),
                          ),
                          onPressed: () => addToCart(product),
                          icon: const Icon(Icons.add_shopping_cart, size: 17),
                          label: const FittedBox(
                            child: TText(
                              'Keranjang',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 34,
                      height: 34,
                      child: Material(
                        color: const Color(0xFFFFE4E8),
                        borderRadius: BorderRadius.circular(11),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(11),
                          onTap: () => toggleFavorite(product),
                          child: const Tooltip(
                            message: 'Hapus dari favorit',
                            child: Icon(
                              Icons.favorite,
                              color: Colors.red,
                              size: 19,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // CART
  Widget _buildCart() {
    final items = cartProducts;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              IconButton(
                onPressed: () => setState(() => showCart = false),
                icon: Icon(Icons.arrow_back_ios_new, color: TW.ink),
              ),
              Expanded(
                child: TText(
                  'Keranjang Saya',
                  style: TextStyle(
                    color: TW.ink,
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Kosongkan keranjang',
                onPressed: items.isEmpty
                    ? null
                    : () => _removeSelected(cartProducts),
                icon: Icon(Icons.delete_outline, color: TW.ink),
              ),
            ],
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.shopping_cart_outlined, size: 65, color: blue),
                      SizedBox(height: 12),
                      TText(
                        'Keranjang kamu masih kosong',
                        style: TextStyle(color: TW.ink, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  children: [
                    // INFORMASI KERANJANG
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: TW.pale,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Color(0xFFCBE4FF),
                            child: Icon(Icons.shopping_cart, color: TW.ink),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TText(
                                  '${items.length} produk di keranjang',
                                  style: TextStyle(
                                    color: TW.ink,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                TText(
                                  'Yuk, selesaikan pesananmu sebelum kehabisan!',
                                  style: TextStyle(
                                    color: TW.muted, fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // PRODUK DI KERANJANG
                    ...items.map((product) {
                      final isSelected = product['selected'] == true;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
                        decoration: BoxDecoration(
                          color: TW.surface,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: navy.withValues(alpha: 0.035),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Checkbox(
                              value: isSelected,
                              activeColor: blue,
                              onChanged: (value) => setState(() {
                                product['selected'] = value ?? false;
                              }),
                            ),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: twImage(product['image'] as String,
                                width: 92,
                                height: 104,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  width: 92,
                                  height: 104,
                                  color: TW.pale,
                                  child: Icon(product['icon'] as IconData, color: blue, size: 32),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: TText(
                                          _productLabel(product),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: TW.ink,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () => _quantity(product,0),
                                        child: Padding(
                                          padding: EdgeInsets.only(left: 4, bottom: 4),
                                          child: Icon(Icons.delete_outline, color: TW.ink, size: 20),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(Icons.home_outlined, color: TW.ink, size: 14),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: TText(
                                          product['seller'] as String,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: TW.muted, fontSize: 10,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE4F8F1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.eco, color: Color(0xFF169B62), size: 13),
                                        const SizedBox(width: 4),
                                        Flexible(
                                          child: TText(
                                            product['category'] as String,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Color(0xFF16875A),
                                              fontSize: 9,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 7),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: Alignment.centerLeft,
                                          child: TText(
                                            rupiah(product['price'] as int),
                                            style: TextStyle(
                                              color: TW.ink,
                                              fontSize: 16,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: TW.pale,
                                          borderRadius: BorderRadius.circular(20),
                                          border: Border.all(color: TW.line),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            InkWell(
                                              onTap: () => changeQuantity(product, -1),
                                              child: Padding(
                                                padding: EdgeInsets.all(3),
                                                child: Icon(Icons.remove, color: TW.ink, size: 16),
                                              ),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.symmetric(horizontal: 8),
                                              child: TText(
                                                '${product['quantity']}',
                                                style: TextStyle(color: TW.ink, fontSize: 12),
                                              ),
                                            ),
                                            InkWell(
                                              onTap: () => changeQuantity(product, 1),
                                              child: Padding(
                                                padding: EdgeInsets.all(3),
                                                child: Icon(Icons.add, color: TW.ink, size: 16),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),

                    // PILIH SEMUA / HAPUS DIPILIH
                    Row(
                      children: [
                        Checkbox(
                          value: allCartSelected,
                          activeColor: blue,
                          onChanged: (value) => setState(() {
                            for (final product in items) {
                              product['selected'] = value ?? false;
                            }
                          }),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() {
                              for (final product in items) {
                                product['selected'] = !allCartSelected;
                              }
                            }),
                            child: TText(
                              'Pilih Semua (${items.length})',
                              style: TextStyle(color: TW.ink, fontSize: 12),
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: selectedCartProducts.isEmpty
                              ? null
                              : () => _removeSelected(selectedCartProducts),
                          icon: const Icon(Icons.delete_outline, size: 19),
                          label: const TText('Hapus Dipilih'),
                          style: TextButton.styleFrom(foregroundColor: navy),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // RINGKASAN BELANJA
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: TW.surface,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(color: navy.withValues(alpha: 0.035), blurRadius: 10),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TText(
                            'Ringkasan Belanja',
                            style: TextStyle(color: TW.ink, fontSize: 18, fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(child: TText('Subtotal', style: TextStyle(color: TW.ink))),
                              TText('(${selectedCartProducts.length} produk)', style: TextStyle(color: TW.muted)),
                              const SizedBox(width: 8),
                              TText(rupiah(subtotal), style: TextStyle(color: TW.ink, fontWeight: FontWeight.w700)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(child: TText('Ongkos Kirim', style: TextStyle(color: TW.ink))),
                              TText('Rp 0', style: TextStyle(color: TW.ink)),
                            ],
                          ),
                          const Divider(height: 24),
                          Row(
                            children: [
                              Expanded(
                                child: TText('Total Pembayaran', style: TextStyle(color: TW.ink, fontWeight: FontWeight.w900)),
                              ),
                              TText(
                                rupiah(subtotal),
                                style: const TextStyle(color: blue, fontSize: 18, fontWeight: FontWeight.w900),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // METODE PEMBAYARAN: POIN TRASHWISE SAJA
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: TW.surface,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TText(
                            'Metode Pembayaran',
                            style: TextStyle(
                              color: TW.ink,
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(13),
                            decoration: BoxDecoration(
                              color: TW.pale,
                              border: Border.all(color: blue, width: 1.3),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.savings_outlined, color: blue, size: 25),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      TText(
                                        'Poin TrashWise',
                                        style: TextStyle(
                                          color: TW.ink,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      TText(
                                        'Bayar pesanan menggunakan poin TrashWise',
                                        style: TextStyle(
                                          color: TW.muted,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.check_circle, color: blue, size: 20),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TText(
                                  'Poin tersedia',
                                  style: TextStyle(color: TW.ink, fontSize: 12),
                                ),
                              ),
                              TText(
                                '$availablePoints poin',
                                style: const TextStyle(
                                  color: blue,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TText(
                                  'Poin yang dibutuhkan',
                                  style: TextStyle(color: TW.ink, fontSize: 12),
                                ),
                              ),
                              TText(
                                '$requiredPoints poin',
                                style: TextStyle(
                                  color: canCheckoutWithPoints ? blue : Colors.red,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          TText(
                            '1 poin = Rp100',
                            style: TextStyle(
                              color: TW.muted,
                              fontSize: 10,
                            ),
                          ),
                          if (selectedCartProducts.isNotEmpty && !canCheckoutWithPoints) ...[
                            const SizedBox(height: 8),
                            const TText(
                              'Poin kamu belum cukup untuk membayar pesanan ini.',
                              style: TextStyle(color: Colors.red, fontSize: 11),
                            ),
                          ],
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
                            decoration: BoxDecoration(
                              color: TW.pale,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TText(
                                    'Total Pembayaran',
                                    style: TextStyle(
                                      color: TW.ink,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: TText(
                                      '$requiredPoints poin',
                                      style: const TextStyle(
                                        color: blue,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w900,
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
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        onPressed: selectedCartProducts.isEmpty
                            ? null
                            : !canCheckoutWithPoints
                                ? () => notify('Poin TrashWise kamu tidak cukup.')
                                : _checkout,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: blue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                        child: TText(
                          'Checkout (${selectedCartProducts.length})  →',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _quantityButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 29,
        height: 29,
        decoration: BoxDecoration(
          color: TW.pale,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(icon, size: 17, color: TW.ink),
      ),
    );
  }



  void _showSortDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: TW.surface,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TText(
                'Urutkan Produk',
                style: TextStyle(
                  color: TW.ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              ...[
                'Terbaru',
                'Harga Terendah',
                'Harga Tertinggi',
              ].map((option) => ListTile(
                    title: TText(option),
                    trailing: sortBy == option
                        ? const Icon(Icons.check_circle, color: blue)
                        : null,
                    onTap: () {
                      setState(() => sortBy = option);
                      Navigator.pop(context);
                    },
                  )),
            ],
          ),
        ),
      ),
    );
  }

}
