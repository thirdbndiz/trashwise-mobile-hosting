import 'package:flutter/material.dart';
import 'translations_en.dart';
import '../cubits/language_cubit.dart';
export '../cubits/language_cubit.dart';

String tr(BuildContext context, String indonesia, String english) =>
    (Localizations.maybeLocaleOf(context)?.languageCode ??
                LanguageCubit.instance.state.languageCode) ==
            'en'
        ? english
        : indonesia;

// ============================================================
// TERJEMAHAN OTOMATIS UNTUK SEMUA HALAMAN
// Semua teks yang tampil lewat [TText] diterjemahkan ke bahasa
// Inggris saat bahasa aplikasi = English. Kamus ada di
// translations_en.dart; teks berisi angka/nama memakai pola di bawah.
// ============================================================

bool get _isEnglish =>
    LanguageCubit.instance.state.languageCode == 'en';

final Map<String, String> _txCache = {};
Map<String, String>? _upperIndex;

/// Terjemahkan teks Indonesia ke Inggris (jika bahasa = English).
String tx(String text) {
  if (!_isEnglish || text.isEmpty) return text;
  final cached = _txCache[text];
  if (cached != null) return cached;
  final result = _translate(text);
  if (_txCache.length > 3000) _txCache.clear();
  _txCache[text] = result;
  return result;
}

String _translate(String text) {
  final direct = kEnglishStrings[text];
  if (direct != null) return direct;

  final trimmed = text.trim();
  if (trimmed != text) {
    final t = kEnglishStrings[trimmed];
    if (t != null) return text.replaceFirst(trimmed, t);
  }

  // Teks yang ditampilkan dalam huruf kapital (toUpperCase()).
  if (text == text.toUpperCase() && RegExp(r'[A-Z]').hasMatch(text)) {
    _upperIndex ??= {
      for (final e in kEnglishStrings.entries) e.key.toUpperCase(): e.value.toUpperCase(),
    };
    final up = _upperIndex![text];
    if (up != null) return up;
  }

  for (final rule in _rules) {
    final m = rule.key.firstMatch(text);
    if (m != null) return rule.value(m);
  }
  return text;
}

String _g(Match m, int i) => m.group(i) ?? '';
String _gt(Match m, int i) => tx(m.group(i) ?? '');
String _plural(String n, String one, String many) => n == '1' ? one : many;

const _months = {
  'Jan': 'Jan', 'Feb': 'Feb', 'Mar': 'Mar', 'Apr': 'Apr', 'Mei': 'May', 'Jun': 'Jun',
  'Jul': 'Jul', 'Agu': 'Aug', 'Agt': 'Aug', 'Sep': 'Sep', 'Okt': 'Oct', 'Nov': 'Nov', 'Des': 'Dec',
};

final List<MapEntry<RegExp, String Function(Match)>> _rules = [
  MapEntry(RegExp(r'^(.*) · (\d+) menit baca$'), (m) => '${tx(_g(m, 1))} · ${_g(m, 2)} min read'),
  MapEntry(RegExp(r'^(\d+) menit baca$'), (m) => '${_g(m, 1)} min read'),
  MapEntry(RegExp(r'^(\d+) mnt$'), (m) => '${_g(m, 1)} min'),
  MapEntry(RegExp(r'^± (\d+) menit$'), (m) => '± ${_g(m, 1)} min'),
  MapEntry(RegExp(r'^(\d+) menit$'), (m) => '${_g(m, 1)} min'),
  MapEntry(RegExp(r'^(\d{1,2}) (Jan|Feb|Mar|Apr|Mei|Jun|Jul|Agu|Agt|Sep|Okt|Nov|Des) (\d{4})(.*)$'),
      (m) => '${_g(m, 1)} ${_months[_g(m, 2)]} ${_g(m, 3)}${_g(m, 4)}'),
  MapEntry(RegExp(r'^(\d+) (menit|jam|hari|minggu|bulan) yang lalu$'), (m) {
    final n = _g(m, 1);
    final unit = switch (_g(m, 2)) {
      'menit' => _plural(n, 'minute', 'minutes'),
      'jam' => _plural(n, 'hour', 'hours'),
      'hari' => _plural(n, 'day', 'days'),
      'minggu' => _plural(n, 'week', 'weeks'),
      _ => _plural(n, 'month', 'months'),
    };
    return '$n $unit ago';
  }),
  MapEntry(RegExp(r'^(\d+) artikel$'), (m) => '${_g(m, 1)} ${_plural(_g(m, 1), 'article', 'articles')}'),
  MapEntry(RegExp(r'^(\d+) artikel tersedia\. Baca kabar dan tips untuk membantu menjaga Bandung tetap bersih\.$'),
      (m) => '${_g(m, 1)} articles available. Read news and tips to help keep Bandung clean.'),
  MapEntry(RegExp(r'^Fitur (.+) sedang disiapkan\.$'), (m) => 'The ${_g(m, 1)} feature is coming soon.'),
  // Laporan Warga
  MapEntry(RegExp(r'^Laporan diperbarui: (.+)$'), (m) => 'Report updated: ${_gt(m, 1)}'),
  MapEntry(RegExp(r'^(\d+) laporan$'), (m) => '${_g(m, 1)} ${_plural(_g(m, 1), 'report', 'reports')}'),
  MapEntry(RegExp(r'^Dilaporkan oleh (.+)$'), (m) => 'Reported by ${_gt(m, 1)}'),
  MapEntry(RegExp(r'^Kamu sudah membuat (\d+) laporan lingkungan\.$'),
      (m) => 'You have made ${_g(m, 1)} environmental ${_plural(_g(m, 1), 'report', 'reports')}.'),
  MapEntry(RegExp(r'^Sisa (\d+) foto lagi\.$'), (m) => '${_g(m, 1)} more ${_plural(_g(m, 1), 'photo', 'photos')} allowed.'),
  MapEntry(RegExp(r'^Gagal memilih foto: (.+)$'), (m) => 'Failed to select photo: ${_g(m, 1)}'),
  MapEntry(RegExp(r'^(\d+)/(\d+) lengkap$'), (m) => '${_g(m, 1)}/${_g(m, 2)} complete'),
  // ReMarket
  MapEntry(RegExp(r'^(\d+) produk favorit$'), (m) => '${_g(m, 1)} favorite ${_plural(_g(m, 1), 'product', 'products')}'),
  MapEntry(RegExp(r'^(\d+) produk ditambahkan ke keranjang$'), (m) => '${_g(m, 1)} ${_plural(_g(m, 1), 'product', 'products')} added to cart'),
  MapEntry(RegExp(r'^(\d+) produk di keranjang$'), (m) => '${_g(m, 1)} ${_plural(_g(m, 1), 'product', 'products')} in cart'),
  MapEntry(RegExp(r'^Pilih Semua \((\d+)\)$'), (m) => 'Select All (${_g(m, 1)})'),
  MapEntry(RegExp(r'^\((\d+) produk\)$'), (m) => '(${_g(m, 1)} ${_plural(_g(m, 1), 'product', 'products')})'),
  MapEntry(RegExp(r'^Checkout berhasil! (\d+) poin digunakan\.$'), (m) => 'Checkout successful! ${_g(m, 1)} points used.'),
  MapEntry(RegExp(r'^(.+) dihapus dari favorit$'), (m) => '${_gt(m, 1)} removed from favorites'),
  MapEntry(RegExp(r'^(.+) ditambahkan ke favorit$'), (m) => '${_gt(m, 1)} added to favorites'),
  MapEntry(RegExp(r'^Pengelola Bank Sampah ([^.]+)$'), (m) => '${_g(m, 1)} Waste Bank Management'),
  MapEntry(RegExp(r'^Bank Sampah ([^.]+)$'), (m) => '${_g(m, 1)} Waste Bank'),
  MapEntry(RegExp(r'^(.+) ditambahkan ke keranjang$'), (m) => '${_gt(m, 1)} added to cart'),
  MapEntry(RegExp(r'^(\+ ?)?(\d+) poin$'), (m) => '${_g(m, 1)}${_g(m, 2)} pts'),
  // TitikWise
  MapEntry(RegExp(r'^(\d+) lokasi$'), (m) => '${_g(m, 1)} ${_plural(_g(m, 1), 'location', 'locations')}'),
  MapEntry(RegExp(r'^Berjarak sekitar (.+) km dari lokasimu$'), (m) => 'About ${_g(m, 1)} km from your location'),
  MapEntry(RegExp(r'^(\d+) layanan$'), (m) => '${_g(m, 1)} ${_plural(_g(m, 1), 'service', 'services')}'),
  // TrashPedia
  MapEntry(RegExp(r'^Materi Level (\d+)$'), (m) => 'Level ${_g(m, 1)} Lessons'),
  MapEntry(RegExp(r'^(\d+) materi$'), (m) => '${_g(m, 1)} ${_plural(_g(m, 1), 'lesson', 'lessons')}'),
  MapEntry(RegExp(r'^Lanjut ke Level (\d+)$'), (m) => 'Continue to Level ${_g(m, 1)}'),
  MapEntry(RegExp(r'^Selesaikan semua materi Level (\d+) terlebih dahulu\.$'), (m) => 'Complete all Level ${_g(m, 1)} lessons first.'),
  MapEntry(RegExp(r'^Selesaikan semua kuis Level (\d+) terlebih dahulu\.$'), (m) => 'Complete all Level ${_g(m, 1)} quizzes first.'),
  MapEntry(RegExp(r'^Selesaikan Kuis (\d+) terlebih dahulu\.$'), (m) => 'Complete Quiz ${_g(m, 1)} first.'),
  MapEntry(RegExp(r'^(\d+)/(\d+) kuis selesai$'), (m) => '${_g(m, 1)}/${_g(m, 2)} quizzes completed'),
  MapEntry(RegExp(r'^(\d+)/(\d+) selesai$'), (m) => '${_g(m, 1)}/${_g(m, 2)} completed'),
  MapEntry(RegExp(r'^MATERI (\d+) DARI (\d+)$'), (m) => 'LESSON ${_g(m, 1)} OF ${_g(m, 2)}'),
  MapEntry(RegExp(r'^Kuis Level (\d+)$'), (m) => 'Level ${_g(m, 1)} Quiz'),
  MapEntry(RegExp(r'^Kuis (\d+) selesai$'), (m) => 'Quiz ${_g(m, 1)} completed'),
  MapEntry(RegExp(r'^Kuis (\d+) · Level (\d+)$'), (m) => 'Quiz ${_g(m, 1)} · Level ${_g(m, 2)}'),
  MapEntry(RegExp(r'^KUIS (\d+) · LEVEL (\d+)$'), (m) => 'QUIZ ${_g(m, 1)} · LEVEL ${_g(m, 2)}'),
  MapEntry(RegExp(r'^Kuis (\d+)$'), (m) => 'Quiz ${_g(m, 1)}'),
  MapEntry(RegExp(r'^Soal (\d+) dari (\d+)$'), (m) => 'Question ${_g(m, 1)} of ${_g(m, 2)}'),
  MapEntry(RegExp(r'^(\d+) dari (\d+) jawaban benar$'), (m) => '${_g(m, 1)} of ${_g(m, 2)} correct answers'),
  MapEntry(RegExp(r'^(\d+) dari (\d+)$'), (m) => '${_g(m, 1)} of ${_g(m, 2)}'),
  MapEntry(RegExp(r'^Jawaban benar: ([A-Z])\. (.+)$'), (m) => 'Correct answer: ${_g(m, 1)}. ${_gt(m, 2)}'),
  MapEntry(RegExp(r'^Jawaban yang tepat: (.+)$'), (m) => 'The right answer: ${_gt(m, 1)}'),
  MapEntry(RegExp(r'^Belum tepat\. Jawaban yang benar: (.+)$'), (m) => 'Not quite. The correct answer: ${_gt(m, 1)}'),
  MapEntry(RegExp(r'^Permainan selesai: (.+)$'), (m) => 'Game completed: ${_gt(m, 1)}'),
  MapEntry(RegExp(r'^Sampah ke-(\d+) dari (\d+)$'), (m) => 'Waste ${_g(m, 1)} of ${_g(m, 2)}'),
  MapEntry(RegExp(r'^(\d+) sampah$'), (m) => '${_g(m, 1)} ${_plural(_g(m, 1), 'item', 'items')}'),
  MapEntry(RegExp(r'^(\d+) misi berhasil$'), (m) => '${_g(m, 1)} ${_plural(_g(m, 1), 'mission', 'missions')} completed'),
  MapEntry(RegExp(r'^Misi (\d+) dari (\d+)$'), (m) => 'Mission ${_g(m, 1)} of ${_g(m, 2)}'),
  MapEntry(RegExp(r'^Lanjut ke (.+)$'), (m) => 'Continue to ${_gt(m, 1)}'),
  MapEntry(RegExp(r'^PERTANYAAN (\d+)$'), (m) => 'QUESTION ${_g(m, 1)}'),
];

/// Pengganti [Text] yang otomatis menerjemahkan isinya.
/// Bisa dipakai dengan `const` seperti Text biasa.
class TText extends Text {
  const TText(
    super.data, {
    super.key,
    super.style,
    super.strutStyle,
    super.textAlign,
    super.textDirection,
    super.locale,
    super.softWrap,
    super.overflow,
    super.textScaler,
    super.maxLines,
    super.semanticsLabel,
    super.textWidthBasis,
    super.textHeightBehavior,
    super.selectionColor,
  });

  @override
  Widget build(BuildContext context) {
    // Membuat widget ikut dibangun ulang saat bahasa diganti.
    Localizations.maybeLocaleOf(context);
    return Text(
      tx(data ?? ''),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      textScaler: textScaler,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
    );
  }
}
