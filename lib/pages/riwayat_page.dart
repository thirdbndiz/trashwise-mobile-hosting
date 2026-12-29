import 'dart:async';
import 'package:flutter/material.dart';
import '../services/activity_history.dart';
import '../services/app_language.dart';
import '../theme/trashwise_theme.dart';

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  static const blue = Color(0xFF1677FF);
  static const navy = Color(0xFF0C2947);
  static const green = Color(0xFF22A46B);

  final history = HistoryCubit.instance;

  String selectedFilter = 'all';
  String keyword = '';

  final filters = [
    'all',
    'quiz',
    'news',
    'market',
    'report',
    'scanner',
    'points',
  ];

  String t(String id, String en) => tr(context, id, en);

  Color get ink => TrashWisePalette.ink(context);
  Color get muted => TrashWisePalette.muted(context);
  Color get surface => TrashWisePalette.surface(context);
  Color get pale => TrashWisePalette.pale(context);
  Color get line => TrashWisePalette.dark(context)
      ? const Color(0xFF26384F)
      : const Color(0xFFE3ECF7);

  StreamSubscription<HistoryState>? _historySub;

  @override
  void initState() {
    super.initState();
    history.refresh();
    _historySub = history.stream.listen((_) => refreshHistory());
  }

  void refreshHistory() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _historySub?.cancel();
    super.dispose();
  }

  // ==================================================
  // LABEL, IKON, WARNA KATEGORI
  // ==================================================

  String categoryLabel(String category) {
    switch (category) {
      case 'all':
        return t('Semua', 'All');
      case 'quiz':
        return 'TrashPedia';
      case 'news':
        return 'Warta Sampah';
      case 'market':
        return 'ReMarket';
      case 'report':
        return t('Laporan Warga', 'Citizen Reports');
      case 'scanner':
        return 'AI Scanner';
      case 'points':
        return t('Poin', 'Points');
      default:
        return category;
    }
  }

  IconData categoryIcon(String category) {
    switch (category) {
      case 'all':
        return Icons.apps_rounded;
      case 'quiz':
        return Icons.menu_book_rounded;
      case 'news':
        return Icons.article_rounded;
      case 'market':
        return Icons.shopping_bag_rounded;
      case 'report':
        return Icons.campaign_rounded;
      case 'scanner':
        return Icons.document_scanner_rounded;
      default:
        return Icons.stars_rounded;
    }
  }

  Color categoryColor(String category) {
    switch (category) {
      case 'quiz':
        return const Color(0xFF17A687);
      case 'news':
        return blue;
      case 'market':
        return const Color(0xFF8364CF);
      case 'report':
        return const Color(0xFFE8993E);
      case 'scanner':
        return const Color(0xFF14A3C7);
      case 'all':
        return blue;
      default:
        return const Color(0xFFF2A516);
    }
  }

  String localizedValue(Map<String, dynamic> item, String key) {
    return t(
      item['${key}Id']?.toString() ?? '',
      item['${key}En']?.toString() ?? '',
    );
  }

  DateTime? parseDate(Map<String, dynamic> item) =>
      DateTime.tryParse(item['date'].toString())?.toLocal();

  String formatTime(DateTime date) =>
      MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(date));

  String formatDate(String value) {
    final date = DateTime.tryParse(value)?.toLocal();
    if (date == null) return '-';
    final localization = MaterialLocalizations.of(context);
    return '${localization.formatShortDate(date)} • ${formatTime(date)}';
  }

  // Label grup: Hari ini / Kemarin / tanggal lengkap.
  String groupLabel(DateTime? date) {
    if (date == null) return t('Lainnya', 'Other');
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return t('Hari ini', 'Today');
    if (diff == 1) return t('Kemarin', 'Yesterday');
    return MaterialLocalizations.of(context).formatFullDate(date);
  }

  List<Map<String, dynamic>> get filteredHistory {
    return history.items.where((item) {
      final category = item['category'];
      final points = item['points'] as int? ?? 0;

      if (selectedFilter == 'points') {
        if (points == 0) return false;
      } else if (selectedFilter != 'all') {
        if (category != selectedFilter) return false;
      }

      final query = keyword.trim().toLowerCase();
      if (query.isEmpty) return true;

      final searchText = [
        item['titleId'],
        item['titleEn'],
        item['summaryId'],
        item['summaryEn'],
        categoryLabel(category.toString()),
      ].join(' ').toLowerCase();

      return searchText.contains(query);
    }).toList();
  }

  int get earnedPoints => history.items.fold<int>(0, (sum, item) {
        final p = item['points'] as int? ?? 0;
        return p > 0 ? sum + p : sum;
      });

  // ==================================================
  // BANNER RIWAYAT
  // ==================================================

  Widget buildBanner() {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [navy, blue],
        ),
        boxShadow: [
          BoxShadow(
            color: blue.withValues(alpha: .22),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(right: -30, top: -40, child: _circle(140, .08)),
          Positioned(right: 60, bottom: -50, child: _circle(100, .06)),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .15),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.history_rounded, color: Colors.white, size: 25),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TText(
                            t('Jejak Aksi Baikmu', 'Your Impact Journey'),
                            style: const TextStyle(fontSize: 19, color: Colors.white, fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 3),
                          TText(
                            t('Semua aktivitasmu di satu tempat.', 'All your activities in one place.'),
                            style: const TextStyle(fontSize: 12, color: Color(0xFFDEF2FF)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    _bannerStat('${history.items.length}', t('Aktivitas', 'Activities'), Icons.bolt_rounded),
                    const SizedBox(width: 8),
                    _bannerStat('+$earnedPoints', t('Poin didapat', 'Points earned'), Icons.trending_up_rounded),
                    const SizedBox(width: 8),
                    _bannerStat('${history.balance}', t('Saldo poin', 'Balance'), Icons.stars_rounded),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _circle(double size, double alpha) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: alpha),
        ),
      );

  Widget _bannerStat(String value, String label, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 10, 8, 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .13),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white.withValues(alpha: .14)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: const Color(0xFF9FE3FF), size: 16),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: TText(
                value,
                style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900),
              ),
            ),
            TText(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.white.withValues(alpha: .8), fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  // ==================================================
  // SEARCH BAR
  // ==================================================

  Widget buildSearch() {
    return TextField(
      onChanged: (value) => setState(() => keyword = value),
      style: TextStyle(color: ink, fontSize: 14),
      decoration: InputDecoration(
        hintText: t('Cari riwayat aktivitas...', 'Search activities...'),
        hintStyle: TextStyle(color: muted, fontSize: 13),
        prefixIcon: const Icon(Icons.search_rounded, color: blue),
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: blue, width: 1.4),
        ),
      ),
    );
  }

  // ==================================================
  // FILTER KATEGORI
  // ==================================================

  Widget buildFilters() {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = filters[index];
          final selected = selectedFilter == filter;
          final color = categoryColor(filter);
          return GestureDetector(
            onTap: () => setState(() => selectedFilter = filter),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 13),
              decoration: BoxDecoration(
                color: selected ? blue : surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: selected ? blue : line),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(categoryIcon(filter), size: 15, color: selected ? Colors.white : color),
                  const SizedBox(width: 6),
                  TText(
                    categoryLabel(filter),
                    style: TextStyle(
                      color: selected ? Colors.white : ink,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ==================================================
  // CARD AKTIVITAS (gaya timeline)
  // ==================================================

  Widget buildActivityCard(Map<String, dynamic> item, {required bool isLast}) {
    final category = item['category'].toString();
    final accent = categoryColor(category);
    final points = item['points'] as int? ?? 0;
    final date = parseDate(item);
    final done = item['statusId'] == 'Selesai';

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // garis timeline
          SizedBox(
            width: 44,
            child: Column(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: .13),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(categoryIcon(category), color: accent, size: 22),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: line,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
              child: Material(
                color: surface,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => showActivityDetail(item),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: line),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TText(
                                categoryLabel(category),
                                style: TextStyle(color: accent, fontSize: 11, fontWeight: FontWeight.w800),
                              ),
                            ),
                            if (date != null)
                              TText(formatTime(date), style: TextStyle(color: muted, fontSize: 10.5)),
                          ],
                        ),
                        const SizedBox(height: 5),
                        TText(
                          localizedValue(item, 'title'),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: ink, fontWeight: FontWeight.w800, fontSize: 13.5, height: 1.3),
                        ),
                        const SizedBox(height: 4),
                        TText(
                          localizedValue(item, 'summary'),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: muted, fontSize: 11.5, height: 1.4),
                        ),
                        const SizedBox(height: 9),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: (done ? green : accent).withValues(alpha: .1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.circle, size: 6, color: done ? green : accent),
                                  const SizedBox(width: 5),
                                  TText(
                                    localizedValue(item, 'status'),
                                    style: TextStyle(
                                      color: done ? green : accent,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            if (points != 0)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: (points > 0 ? green : Colors.redAccent).withValues(alpha: .1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: TText(
                                  '${points > 0 ? '+' : ''}$points ${t('poin', 'pts')}',
                                  style: TextStyle(
                                    color: points > 0 ? green : Colors.redAccent,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            Icon(Icons.chevron_right_rounded, size: 20, color: muted),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Mengelompokkan aktivitas per hari.
  List<Widget> buildGroupedList(List<Map<String, dynamic>> activities) {
    final groups = <String, List<Map<String, dynamic>>>{};
    for (final item in activities) {
      groups.putIfAbsent(groupLabel(parseDate(item)), () => []).add(item);
    }
    final widgets = <Widget>[];
    groups.forEach((label, items) {
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 10, top: 4),
          child: Row(
            children: [
              TText(label, style: TextStyle(color: ink, fontSize: 13, fontWeight: FontWeight.w800)),
              const SizedBox(width: 10),
              Expanded(child: Divider(color: line, height: 1)),
            ],
          ),
        ),
      );
      for (var i = 0; i < items.length; i++) {
        widgets.add(buildActivityCard(items[i], isLast: i == items.length - 1));
      }
      widgets.add(const SizedBox(height: 18));
    });
    return widgets;
  }

  // ==================================================
  // DETAIL AKTIVITAS
  // ==================================================

  void showActivityDetail(Map<String, dynamic> item) {
    final category = item['category'].toString();
    final accent = categoryColor(category);
    final points = item['points'] as int? ?? 0;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: .13),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(categoryIcon(category), size: 27, color: accent),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TText(
                            categoryLabel(category),
                            style: TextStyle(color: accent, fontSize: 12, fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 3),
                          TText(
                            localizedValue(item, 'title'),
                            style: TextStyle(color: ink, fontSize: 17, height: 1.3, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(child: _detailTile(Icons.event_rounded, t('Tanggal', 'Date'), formatDate(item['date'].toString()))),
                    const SizedBox(width: 10),
                    Expanded(child: _detailTile(Icons.flag_rounded, t('Status', 'Status'), localizedValue(item, 'status'))),
                  ],
                ),
                if (points != 0) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: (points > 0 ? green : Colors.redAccent).withValues(alpha: .1),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.stars_rounded, color: points > 0 ? green : Colors.redAccent, size: 20),
                        const SizedBox(width: 8),
                        TText(
                          '${points > 0 ? '+' : ''}$points ${t('poin', 'points')}',
                          style: TextStyle(
                            color: points > 0 ? green : Colors.redAccent,
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                TText(
                  t('Detail Aktivitas', 'Activity Details'),
                  style: TextStyle(color: ink, fontWeight: FontWeight.w800, fontSize: 15),
                ),
                const SizedBox(height: 8),
                TText(
                  localizedValue(item, 'detail'),
                  style: TextStyle(color: muted, fontSize: 13.5, height: 1.6),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: blue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    onPressed: () => Navigator.pop(sheetContext),
                    child: TText(t('Tutup', 'Close'), style: const TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _detailTile(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: pale.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: blue),
              const SizedBox(width: 5),
              TText(label, style: TextStyle(color: muted, fontSize: 11, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 5),
          TText(value, style: TextStyle(color: ink, fontWeight: FontWeight.w800, fontSize: 12.5)),
        ],
      ),
    );
  }

  // ==================================================
  // EMPTY STATE
  // ==================================================

  Widget buildEmptyState() {
    final isEmpty = history.items.isEmpty;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 20),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: line),
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: blue.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.history_toggle_off_rounded, size: 38, color: blue),
          ),
          const SizedBox(height: 18),
          TText(
            isEmpty
                ? t('Belum Ada Aktivitas', 'No Activity Yet')
                : t('Riwayat Tidak Ditemukan', 'No Results'),
            textAlign: TextAlign.center,
            style: TextStyle(color: ink, fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          TText(
            isEmpty
                ? t(
                    'Mulai mengerjakan kuis, membaca berita, atau menggunakan fitur TrashWise.',
                    'Take a quiz, read articles, or explore TrashWise features.',
                  )
                : t(
                    'Coba kata kunci atau kategori lainnya.',
                    'Try a different keyword or category.',
                  ),
            textAlign: TextAlign.center,
            style: TextStyle(color: muted, fontSize: 13, height: 1.5),
          ),
        ],
      ),
    );
  }

  // ==================================================
  // BUILD PAGE
  // ==================================================

  @override
  Widget build(BuildContext context) {
    final activities = filteredHistory;

    return ColoredBox(
      color: TrashWisePalette.page(context),
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 15, 20, 110),
              children: [
                Center(
                  child: TText(
                    t('Riwayat Aktivitas', 'Activity History'),
                    style: TextStyle(color: ink, fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: 20),
                buildBanner(),
                const SizedBox(height: 18),
                buildSearch(),
                const SizedBox(height: 14),
                buildFilters(),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: TText(
                        t('Aktivitas Terbaru', 'Recent Activity'),
                        style: TextStyle(color: ink, fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: pale,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: TText(
                        '${activities.length} ${t('aktivitas', 'activities')}',
                        style: const TextStyle(color: blue, fontSize: 11, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (activities.isEmpty) buildEmptyState() else ...buildGroupedList(activities),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
