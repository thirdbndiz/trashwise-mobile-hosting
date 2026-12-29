import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trashwise_mobile/pages/ai_scanner_page.dart';

const plasticGroup = <String, dynamic>{
  'label_model': ['plastic'],
  'confidence': 55.03,
  'kategori': {
    'id_kategori_sampah': 1,
    'nama_kategori': 'Plastik',
    'deskripsi': 'Sampah berbahan plastik yang dapat didaur ulang.',
  },
  'rekomendasi': [
    {'judul': 'Pisahkan Sampah Plastik', 'deskripsi': 'Pisahkan plastik berdasarkan jenisnya.'},
    {'judul': 'Daur Ulang Plastik', 'deskripsi': 'Cacah dan olah plastik.'},
    {'judul': 'Kreasi Produk dari Plastik', 'deskripsi': 'Manfaatkan botol bekas.'},
    {'judul': 'Kurangi Pencemaran Plastik', 'deskripsi': 'Kelola plastik dengan baik.'},
  ],
  'status_mapping': 'berhasil',
};

const trashGroup = <String, dynamic>{
  'label_model': 'trash',
  'confidence': 22.23,
  'kategori': null,
  'rekomendasi': [],
  'status_mapping': 'belum_terhubung',
};

Future<void> showResult(WidgetTester tester, Map<String, dynamic> data) async {
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(body: AIScannerResultSheet(data: data)),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Renders real prediction, candidates and primary recommendations', (tester) async {
    await showResult(tester, {
      'prediksi_utama': {
        'label_model': 'plastic',
        'nama_kategori': 'Plastik',
        'confidence': 55.03,
      },
      'kandidat_prediksi': [
        {'label': 'plastic', 'confidence': 55.03},
        {'label': 'trash', 'confidence': 22.23},
        {'label': 'cardboard', 'confidence': 12.58},
      ],
      'analisis_rekomendasi': [plasticGroup, trashGroup],
    });
    expect(find.text('Plastik'), findsWidgets);
    expect(find.textContaining('55.0%'), findsNWidgets(2));
    expect(find.text('trash (22.2%)'), findsOneWidget);
    expect(find.text('cardboard (12.6%)'), findsOneWidget);
    expect(find.text('Pisahkan Sampah Plastik'), findsWidgets);
    expect(find.text('Kurangi Pencemaran Plastik'), findsWidgets);
    expect(find.textContaining('status_mapping'), findsNothing);
    expect(find.text('Tutup'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Unmapped primary category remains separate from alternatives', (tester) async {
    await showResult(tester, {
      'prediksi_utama': {'label_model': 'trash', 'nama_kategori': null, 'confidence': 64.5},
      'kandidat_prediksi': [
        {'label': 'trash', 'confidence': 64.5},
        {'label': 'plastic', 'confidence': 30.0},
      ],
      'analisis_rekomendasi': [trashGroup, plasticGroup],
    });
    expect(find.text('trash'), findsWidgets);
    expect(find.text('Belum ada rekomendasi untuk hasil prediksi utama ini.'), findsOneWidget);
    expect(find.text('Rekomendasi kategori lain'), findsOneWidget);
    expect(find.text('Pisahkan Sampah Plastik'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
