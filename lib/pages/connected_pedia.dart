import 'dart:async';
import 'package:flutter/material.dart';
import '../services/trashwise_api.dart';
import '../services/activity_history.dart';
import '../theme/trashwise_theme.dart';

void apiNotice(BuildContext context,Object e) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));
class _DataList extends StatefulWidget {
  final String path;
  final Widget Function(List<Map<String,dynamic>>,VoidCallback) builder;
  final Widget? fallback;
  const _DataList({super.key,required this.path,required this.builder,this.fallback});
  @override State<_DataList> createState()=>_DataListState();
}
class _DataListState extends State<_DataList>{
  late Future<Map<String,dynamic>> future;
  @override void initState(){super.initState();future=TWApi.get(widget.path);}
  void reload(){if(mounted)setState(()=>future=TWApi.get(widget.path));}
  @override void didUpdateWidget(covariant _DataList old){super.didUpdateWidget(old);if(old.path!=widget.path)reload();}
  @override Widget build(BuildContext context)=>FutureBuilder<Map<String,dynamic>>(future:future,builder:(c,s){
    if(s.connectionState==ConnectionState.waiting)return const Padding(padding:EdgeInsets.all(36),child:Center(child:CircularProgressIndicator()));
    if(s.hasError){
      if(const bool.fromEnvironment('TRASHWISE_ALLOW_LOCAL_DEMO', defaultValue: false) && s.error is ApiError && (s.error as ApiError).unsupported && widget.fallback!=null)return Column(children:[const Text('Mode demo lokal â€” tidak tersimpan ke server'),widget.fallback!]);
      return Column(children:[Text(s.error.toString()),TextButton(onPressed:reload,child:const Text('Coba lagi'))]);
    }
    return widget.builder(TWApi.rows(s.data?['data']),reload);
  });
}
Widget _card(String title,String subtitle,IconData icon,VoidCallback? tap,{String image=''})=>Card(
  margin:const EdgeInsets.symmetric(vertical:6),color:TW.surface,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(18)),
  child:ListTile(contentPadding:const EdgeInsets.all(12),leading:ClipRRect(borderRadius:BorderRadius.circular(12),child:SizedBox(width:56,height:56,child:image.isEmpty?Icon(icon,color:const Color(0xFF1677FF),size:32):twImage(image))),
    title:Text(title,style:TextStyle(fontWeight:FontWeight.w800,color:TW.ink)),subtitle:Text(subtitle,style:TextStyle(color:TW.muted)),trailing:Icon(tap==null?Icons.lock_outline:Icons.chevron_right),onTap:tap));
class ConnectedPediaContent extends StatelessWidget{
  final int tab;
  final Widget? fallback;
  const ConnectedPediaContent({super.key,required this.tab,this.fallback});
  @override Widget build(BuildContext context) {
    final path=tab==0?'/trashpedia/materi/mobile':tab==1?'/trashpedia/level':'/trashpedia/permainan/';
    return _DataList(key:ValueKey(path),path:path,fallback:fallback,builder:(rows,reload)=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Row(children:[Expanded(child:Text(tab==0?'Materi edukasi':tab==1?'Level kuis':'Permainan',style:TextStyle(fontSize:20,fontWeight:FontWeight.w900,color:TW.ink))),IconButton(tooltip:'Muat ulang',onPressed:reload,icon:const Icon(Icons.refresh))]),
      if(rows.isEmpty)const Padding(padding:EdgeInsets.all(24),child:Text('Belum ada konten aktif dari admin.')),
      if(tab==0) for(final level in rows)...[
        Padding(padding:const EdgeInsets.symmetric(vertical:12),child:Text('${level['nama_level']} Â· ${level['materi_selesai']}/${level['total_materi']}',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:17))),
        for(final m in TWApi.rows(level['materi'])) _card(TWApi.str(m['judul_materi']),'${m['deskripsi']??''}\n${m['status_progres']=='selesai'?'Selesai':'${m['poin_reward']} poin'}',Icons.menu_book_outlined,m['akses']==true?()async{
          await Navigator.push(context,MaterialPageRoute(builder:(_)=>_Lesson(id:TWApi.number(m['id_materi']))));reload();
        }:null,image:TWApi.media(TWApi.str(m['gambar_sampul'])))
      ],
      if(tab==1)for(final level in rows)_card(TWApi.str(level['nama_level']),'${level['status']??''} Â· Level ${level['nomor_level']}',Icons.quiz_outlined,level['status']=='terkunci'?null:()async{
        await Navigator.push(context,MaterialPageRoute(builder:(_)=>_QuizList(level:level)));reload();
      }),
      if(tab==2)for(final game in rows)_card(TWApi.str(game['nama_permainan']),'${game['deskripsi']}\n${game['poin_reward']} poin Â· ${game['jumlah_item']} tugas',Icons.sports_esports_outlined,()async{
        try{
          final session=TWApi.map((await TWApi.post('/trashpedia/permainan/${game['id_permainan']}/mulai'))['data']);
          if(!context.mounted)return;
          await Navigator.push(context,MaterialPageRoute(builder:(_)=>_GameSession(session:session)));reload();
        }catch(e){if(context.mounted)apiNotice(context,e);}
      })
    ]));
  }
}
class _Lesson extends StatefulWidget{
  final int id;
  const _Lesson({required this.id});
  @override State<_Lesson> createState()=>_LessonState();
}
class _LessonState extends State<_Lesson>{
  late final Future<Map<String,dynamic>> data=TWApi.get('/trashpedia/materi/${widget.id}/detail');
  bool busy=false;
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Materi TrashPedia')),body:FutureBuilder<Map<String,dynamic>>(future:data,builder:(c,s){
    if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
    if(s.hasError)return Center(child:Text(s.error.toString()));
    final m=TWApi.map(s.data?['data']);
    return ListView(padding:const EdgeInsets.all(20),children:[
      if(TWApi.str(m['gambar_sampul']).isNotEmpty)ClipRRect(borderRadius:BorderRadius.circular(18),child:SizedBox(height:180,child:twImage(TWApi.media(TWApi.str(m['gambar_sampul']))))),
      const SizedBox(height:16),Text(TWApi.str(m['judul_materi']),style:const TextStyle(fontWeight:FontWeight.w900,fontSize:24)),
      const SizedBox(height:12),Text(TWApi.plain(m['konten_materi']),style:const TextStyle(height:1.65,fontSize:15)),
      const SizedBox(height:24),FilledButton(onPressed:busy?null:()async{
        setState(()=>busy=true);
        try{
          final r=TWApi.map((await TWApi.post('/trashpedia/materi/${widget.id}/selesai'))['data']);
          await HistoryCubit.instance.refresh();if(!mounted)return;
          apiNotice(context,'Materi selesai. +${r['poin_diperoleh']} poin');Navigator.pop(context);
        }catch(e){if(mounted)apiNotice(context,e);}finally{if(mounted)setState(()=>busy=false);}
      },child:Text(m['status_progres']=='selesai'?'Selesai membaca':'Tandai selesai'))
    ]);
  }));
}
class _QuizList extends StatelessWidget{
  final Map<String,dynamic> level;
  const _QuizList({required this.level});
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(TWApi.str(level['nama_level']))),body:SingleChildScrollView(padding:const EdgeInsets.all(18),child:_DataList(path:'/trashpedia/level/${level['id_level']}/kuis',builder:(rows,reload)=>Column(children:[
    if(rows.isEmpty)const Text('Belum ada kuis aktif'),
    for(final q in rows)_card(TWApi.str(q['judul_kuis']),'${q['jumlah_soal']} soal Â· ${q['status']}',Icons.quiz,q['status']=='terkunci'?null:()async{
      try{
        final r=await TWApi.get('/trashpedia/kuis/${q['id_kuis']}/soal');
        if(!context.mounted)return;
        await Navigator.push(context,MaterialPageRoute(builder:(_)=>_QuizSession(id:TWApi.number(q['id_kuis']),title:TWApi.str(q['judul_kuis']),questions:TWApi.rows(r['data']))));reload();
      }catch(e){if(context.mounted)apiNotice(context,e);}
    })
  ]))));
}
class _QuizSession extends StatefulWidget{
  final int id;final String title;final List<Map<String,dynamic>> questions;
  const _QuizSession({required this.id,required this.title,required this.questions});
  @override State<_QuizSession> createState()=>_QuizSessionState();
}
class _QuizSessionState extends State<_QuizSession>{
  final Map<int,int> selections={};bool busy=false;
  Future<void> submit()async{
    setState(()=>busy=true);
    try{
      final r=await TWApi.post('/trashpedia/kuis/${widget.id}/submit',{'jawaban':selections.entries.map((e)=>{'id_soal':e.key,'id_pilihan':e.value}).toList()});
      await HistoryCubit.instance.refresh();if(!mounted)return;
      final hasil=TWApi.map(r['hasil']),poin=TWApi.map(r['poin']);
      await showDialog<void>(context:context,builder:(c)=>AlertDialog(title:const Text('Kuis selesai!'),content:Text('Skor: ${hasil['skor']}\nJawaban benar: ${hasil['jumlah_benar']}\nPoin: +${poin['diperoleh']}'),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Tutup'))]));
      if(mounted)Navigator.pop(context);
    }catch(e){if(mounted)apiNotice(context,e);}finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(widget.title)),body:ListView(padding:const EdgeInsets.all(18),children:[
    LinearProgressIndicator(value:widget.questions.isEmpty?0:selections.length/widget.questions.length),
    for(final q in widget.questions)Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(TWApi.str(q['pertanyaan']),style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16)),
      for(final p in TWApi.rows(q['pilihan'])) RadioListTile<int>(title:Text(TWApi.str(p['teks'])),value:TWApi.number(p['id_pilihan']),groupValue:selections[TWApi.number(q['id_soal'])],onChanged:busy?null:(v)=>setState(()=>selections[TWApi.number(q['id_soal'])]=v!))
    ]))),
    FilledButton(onPressed:!busy&&widget.questions.isNotEmpty&&selections.length==widget.questions.length?submit:null,child:const Text('Kirim jawaban'))
  ]));
}
class _GameSession extends StatefulWidget{
  final Map<String,dynamic> session;
  const _GameSession({required this.session});
  @override State<_GameSession> createState()=>_GameSessionState();
}
class _GameSessionState extends State<_GameSession>{
  late final tasks=TWApi.rows(widget.session['tugas']);
  late final String code=TWApi.str(widget.session['kode_permainan']);
  late final int total=TWApi.number(widget.session['total_tugas']);
  final Map<int,Map<String,dynamic>> answers={};
  final Set<int> matched={};int? first;int? other;Timer? timer;int? seconds;bool busy=false;bool finished=false;
  @override void initState(){super.initState();if(widget.session['batas_waktu_detik']!=null){seconds=TWApi.number(widget.session['batas_waktu_detik']);timer=Timer.periodic(const Duration(seconds:1),(t){if(!mounted||finished){t.cancel();return;}setState(()=>seconds=seconds!-1);if(seconds!<=0){t.cancel();submit();}});}}
  @override void dispose(){timer?.cancel();super.dispose();}
  Future<void> submit()async{
    if(busy||finished)return;setState(()=>busy=true);
    try{
      final r=TWApi.map((await TWApi.post('/trashpedia/permainan/${widget.session['id_permainan']}/submit',{'token_sesi':widget.session['token_sesi'],'jawaban':answers.values.toList()}))['data']);
      finished=true;timer?.cancel();await HistoryCubit.instance.refresh();if(!mounted)return;
      await showDialog<void>(context:context,builder:(c)=>AlertDialog(title:const Text('Hasil permainan'),content:Text('Skor: ${r['skor']}\nBenar: ${r['tugas_benar']}/${r['total_tugas']}\nPoin: +${r['poin_diperoleh']}'),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Tutup'))]));
      if(mounted)Navigator.pop(context);
    }catch(e){if(mounted)apiNotice(context,e);}finally{if(mounted)setState(()=>busy=false);}
  }
  void chooseCard(Map<String,dynamic> card){
    final id=TWApi.number(card['id_tugas']);if(busy||matched.contains(id)||first==id||other!=null)return;
    if(first==null){setState(()=>first=id);return;}
    final a=first!; final prev=tasks.firstWhere((e)=>TWApi.number(e['id_tugas'])==a);
    setState(()=>other=id);
    if(prev['name']==card['name']){
      setState((){matched.addAll([a,id]);answers[a]={'id_tugas':a,'pasangan':id};first=null;other=null;});
    }else{Future.delayed(const Duration(milliseconds:850),(){if(mounted)setState((){first=null;other=null;});});}
  }
  String picture(Map<String,dynamic> t)=>TWApi.media(TWApi.str(t['url_gambar']??t['image']));
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(TWApi.str(widget.session['nama_permainan'])),actions:[if(seconds!=null)Padding(padding:const EdgeInsets.all(16),child:Text('${seconds}s',style:const TextStyle(fontWeight:FontWeight.bold)))]),body:ListView(padding:const EdgeInsets.all(18),children:[
    LinearProgressIndicator(value:total==0?0:answers.length/total),
    const SizedBox(height:16),
    if(code=='memory_sampah')GridView.count(crossAxisCount:4,shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),children:[
      for(final t in tasks)Builder(builder:(c){final id=TWApi.number(t['id_tugas']);final visible=matched.contains(id)||first==id||other==id;return Card(child:InkWell(onTap:()=>chooseCard(t),child:visible?Column(mainAxisAlignment:MainAxisAlignment.center,children:[Expanded(child:twImage(picture(t))),Text(TWApi.str(t['name']),maxLines:1,overflow:TextOverflow.ellipsis)]):const Center(child:Icon(Icons.question_mark,color:Colors.blue))));})
    ])else for(final t in tasks)Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      if(picture(t).isNotEmpty)SizedBox(height:100,child:twImage(picture(t),fit:BoxFit.contain)),
      Text(TWApi.str(t['name']??t['q']??t['title']),style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16)),
      if(t['story']!=null)Text(TWApi.str(t['story'])),
      if(code=='pilah_sampah')for(final category in ['Organik','Anorganik'])RadioListTile<String>(title:Text(category),value:category,groupValue:answers[TWApi.number(t['id_tugas'])]?['kategori'] as String?,onChanged:busy?null:(v)=>setState(()=>answers[TWApi.number(t['id_tugas'])]={'id_tugas':t['id_tugas'],'kategori':v}))
      else for(final pair in ((t['options'] as List?)??[]).asMap().entries)RadioListTile<int>(title:Text('${pair.value}'),value:pair.key,groupValue:answers[TWApi.number(t['id_tugas'])]?['pilihan'] as int?,onChanged:busy?null:(v)=>setState(()=>answers[TWApi.number(t['id_tugas'])]={'id_tugas':t['id_tugas'],'pilihan':v}))
    ]))),
    FilledButton(onPressed:!busy&&!finished&&(answers.length==total||seconds==0)?submit:null,child:const Text('Kirim hasil'))
  ]));
}

