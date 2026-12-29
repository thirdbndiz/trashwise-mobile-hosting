// Compatibility model name retained so original screens do not need redesign.
import 'trashwise_api.dart';
class DummyUser {
  int id; String name; String email; String phone;
  String get localHistoryEmail => email.trim().toLowerCase();
  DummyUser({required this.id,required this.name,required this.email,required this.phone});
}
class DummyAuth {
  static Future<String?> register({required String name,required String email,required String password,required String phone}) async {
    try { await TWApi.post('/users/',{'name':name.trim(),'email':email.trim().toLowerCase(),'phone':phone.trim(),'password':password});return null; }
    catch(e){return e.toString();}
  }
  static Future<DummyUser?> login({required String email,required String password}) async {
    TWApi.token=null;TWApi.userId=null;
    final result=await TWApi.post('/auth/login',{'email':email.trim().toLowerCase(),'password':password});
    final data=TWApi.map(result['data']);
    if(data['role']!='warga') throw const ApiError('Aplikasi mobile hanya untuk warga.');
    TWApi.token=TWApi.str(result['access_token']);TWApi.userId=TWApi.number(data['id']);
    return DummyUser(id:TWApi.userId!,name:TWApi.str(data['name']),email:TWApi.str(data['email']),phone:TWApi.str(data['phone']));
  }
  static Future<String?> updateProfile({required DummyUser user,required String name,required String email,required String phone,String? currentPassword}) async {
    try {
      final old=TWApi.map((await TWApi.get('/profil/'))['data']);
      await TWApi.multipart('PUT','/profil/update',fields:{'name':name.trim(),'email':email.trim(),'phone':phone.trim(),'bio':TWApi.str(old['bio']),if(currentPassword!=null)'current_password':currentPassword});
      user.name=name.trim();user.email=email.trim();user.phone=phone.trim();return null;
    } catch(e){return e.toString();}
  }
  static void logout(){TWApi.token=null;TWApi.userId=null;}
}
