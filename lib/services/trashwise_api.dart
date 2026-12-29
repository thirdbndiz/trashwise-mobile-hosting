import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class ApiError implements Exception {
  final String message;
  final int status;
  const ApiError(this.message, [this.status = 0]);
  bool get unsupported => status == 404 || status == 501;
  @override
  String toString() => message;
}

class TWApi {
  static String? token;
  static int? userId;
  static const configured = String.fromEnvironment('TRASHWISE_API_URL', defaultValue: 'https://trashwise-pi.app.sikc.net');
  static const webConfigured = String.fromEnvironment('TRASHWISE_WEB_URL', defaultValue: 'https://trashwise.app.sikc.net');
  static String get base => configured.replaceFirst(RegExp(r'/$'), '');
  static String get webBase => webConfigured.replaceFirst(RegExp(r'/$'), '');
  static bool get connected => token != null;
  static Map<String,String> get headers => {'Accept':'application/json', if(token != null) 'Authorization':'Bearer $token'};
  static Uri uri(String path) => Uri.parse('$base$path');
  static String media(String? path, {bool website = false}) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http://') || path.startsWith('https://')) {
      final u = Uri.parse(path);
      if (u.host == 'localhost' || u.host == '127.0.0.1') {
        return '${website ? webBase : base}${u.path}${u.hasQuery ? '?'+u.query : ''}';
      }
      return path;
    }
    if (path.startsWith('assets/')) return path;
    final clean = path.replaceFirst(RegExp(r'^/+'), '').replaceAll('\\', '/');
    if (website) {
      return '$webBase/${clean.startsWith('storage/') || clean.startsWith('images/') || clean.startsWith('warta-media/') ? clean : 'storage/$clean'}';
    }
    return '$base/$clean';
  }
  static Map<String,dynamic> map(dynamic value) => value is Map ? Map<String,dynamic>.from(value) : <String,dynamic>{};
  static List<Map<String,dynamic>> rows(dynamic value) => value is List ? value.whereType<Map>().map((e)=>Map<String,dynamic>.from(e)).toList() : [];
  static int number(dynamic v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;
  static String str(dynamic v, [String fallback = '']) => v?.toString() ?? fallback;
  static Map<String,dynamic> _decode(http.Response response) {
    dynamic value;
    try { value=jsonDecode(utf8.decode(response.bodyBytes)); } catch (_) { throw ApiError('Respons server tidak valid (${response.statusCode}).', response.statusCode); }
    final result=map(value);
    if (response.statusCode < 200 || response.statusCode >= 300 || result['status']=='error') {
      throw ApiError(response.statusCode==401 ? 'Sesi berakhir. Silakan masuk kembali.' : str(result['message'] ?? result['detail'], 'Permintaan gagal'),response.statusCode);
    }
    return result;
  }
  static Future<Map<String,dynamic>> request(String method,String path,[Map<String,dynamic>? data]) async {
    try {
      final req=http.Request(method,uri(path));
      req.headers.addAll(headers);
      if(data!=null) { req.headers['Content-Type']='application/json';req.body=jsonEncode(data); }
      final response=await http.Response.fromStream(await req.send().timeout(const Duration(seconds: 35))).timeout(const Duration(seconds: 35));
      return _decode(response);
    } on ApiError { rethrow; } catch (_) { throw ApiError('Tidak dapat menghubungi backend di $base. Periksa koneksi.'); }
  }
  static Future<Map<String,dynamic>> get(String path)=>request('GET',path);
  static Future<Map<String,dynamic>> post(String path,[Map<String,dynamic>? body])=>request('POST',path,body);
  static Future<Map<String,dynamic>> put(String path,Map<String,dynamic> body)=>request('PUT',path,body);
  static Future<Map<String,dynamic>> delete(String path)=>request('DELETE',path);
  static Future<Map<String,dynamic>> multipart(String method,String path,{Map<String,String> fields=const {},String? fileField,List<Uint8List> files=const [],String extension='jpg'}) async {
    try {
      final req=http.MultipartRequest(method,uri(path))..headers.addAll(headers)..fields.addAll(fields);
      for (int i=0;i<files.length;i++){final b=files[i]; final png=b.length>4 && b[0]==137 && b[1]==80; final webp=b.length>12 && b[8]==87 && b[9]==69; final ext=png?'png':webp?'webp':'jpg'; req.files.add(http.MultipartFile.fromBytes(fileField!,b,filename:'photo_$i.$ext',contentType:MediaType('image',png?'png':webp?'webp':'jpeg')));}
      final result=await http.Response.fromStream(await req.send().timeout(const Duration(seconds: 180))).timeout(const Duration(seconds: 180));
      return _decode(result);
    } on ApiError { rethrow; } catch (_) { throw const ApiError('Gagal mengirim file atau koneksi terputus.'); }
  }
  static String uuid() {
    final rng=Random.secure(); final bytes=List<int>.generate(16,(_)=>rng.nextInt(256));
    bytes[6]=(bytes[6]&15)|64; bytes[8]=(bytes[8]&63)|128;
    final h=bytes.map((e)=>e.toRadixString(16).padLeft(2,'0')).join();
    return '${h.substring(0,8)}-${h.substring(8,12)}-${h.substring(12,16)}-${h.substring(16,20)}-${h.substring(20)}';
  }
  static String plain(dynamic v) => str(v).replaceAll(RegExp(r'<(script|style)\b[^>]*>[\s\S]*?</\1>',caseSensitive:false),'').replaceAll(RegExp(r'</(p|div|li|h[1-6])>|<br\s*/?>',caseSensitive:false),'\n').replaceAll(RegExp(r'<[^>]*>'),'').replaceAll('&nbsp;',' ').replaceAll('&amp;','&').replaceAll('&lt;','<').replaceAll('&gt;','>').trim();
}
Widget twImage(String path,{BoxFit fit=BoxFit.cover,AlignmentGeometry alignment=Alignment.center,FilterQuality filterQuality=FilterQuality.medium,double? width,double? height,Widget Function(BuildContext,Object,StackTrace?)? errorBuilder}) {
  Widget err(BuildContext c,Object e,StackTrace? s)=>errorBuilder?.call(c,e,s)??const Center(child:Icon(Icons.image_outlined,size:38,color:Colors.blueGrey));
  return path.startsWith('http') ? Image.network(path,fit:fit,alignment:alignment,filterQuality:filterQuality,width:width,height:height,errorBuilder:err) :
    path.isEmpty ? errPlaceholder(width,height) : Image.asset(path,fit:fit,alignment:alignment,filterQuality:filterQuality,width:width,height:height,errorBuilder:err);
}
Widget errPlaceholder(double? w,double? h)=>SizedBox(width:w,height:h,child:const Center(child:Icon(Icons.image_outlined,size:38,color:Colors.blueGrey)));

Map<String,dynamic> wartaMap(Map<String,dynamic> r) {
  final image=TWApi.media(TWApi.str(r['url_gambar']??r['cover_path']),website:true);
  final body=TWApi.plain(r['body_html']??r['body']??r['excerpt']);
  return {'id':r['id_artikel']??r['id'],'category':TWApi.str(r['nama_kategori'],'Lingkungan'),
    'title':TWApi.str(r['judul']??r['title']),'date':TWApi.str(r['published_at']).split('T').first,
    'summary':TWApi.plain(r['ringkasan']??r['excerpt']),'content':body,'body':body.split(RegExp(r'\n+')).where((s)=>s.trim().isNotEmpty).toList(),
    'image':image,'imageAsset':image,'views':TWApi.str(r['views_count'],'â€”'),'icon':Icons.article_outlined,'color':const Color(0xFF1677FF)};
}

