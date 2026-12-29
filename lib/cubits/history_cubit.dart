import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/trashwise_api.dart';

@immutable
class HistoryState {
  const HistoryState(this.items,[this.balance=0]);
  final List<Map<String,dynamic>> items;
  final int balance;
}
class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit._():super(const HistoryState([]));
  static final instance=HistoryCubit._();
  List<Map<String,dynamic>> get items=>state.items;
  int get balance=>state.balance;
  Future<void> load(String email) async { await refresh(); }
  Future<void> refresh() async {
    if(!TWApi.connected)return;
    final token=TWApi.token;
    try {
      final result=await TWApi.get('/riwayat/?limit=100');
      if(token!=TWApi.token)return;
      emit(HistoryState(TWApi.rows(result['data']),TWApi.number(result['saldo_poin'])));
    } catch(e) {
      debugPrint('Riwayat backend: $e');
      try {
        final r=await TWApi.get('/remarket/sinkron/poin');
        if(token==TWApi.token)emit(HistoryState(state.items,TWApi.number(TWApi.map(r['data'])['saldo_poin'])));
      } catch(_){}
    }
  }
  void clearSession()=>emit(const HistoryState([]));
  bool hasReward(String key)=>false;
  int record({required String category,required String titleId,required String titleEn,required String summaryId,required String summaryEn,String? detailId,String? detailEn,String statusId='Selesai',String statusEn='Completed',int points=0,String? rewardKey,String? eventKey}) { refresh();return 0; }
  void openArticle(String title){refresh();}
}
