import '../services/trashwise_api.dart';
import '../services/activity_history.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import '../services/app_language.dart';
import '../services/dummy_auth.dart';
import '../theme/trashwise_theme.dart';
import 'login_page.dart';

/// Keeps the original TrashWise navigation and uses the same light/dark palette.
class ProfilePage extends StatefulWidget {
  final DummyUser user;
  const ProfilePage({super.key, required this.user});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool get isDark => TrashWisePalette.dark(context);
  Color get ink => TrashWisePalette.ink(context);
  Color get muted => TrashWisePalette.muted(context);
  Color get surface => TrashWisePalette.surface(context);
  String t(String id, String en) => tr(context, id, en);

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: TText(message)));
  }

  InputDecoration _editFieldDecoration(String label, IconData icon) {
    final radius = BorderRadius.circular(16);
    final idle = isDark ? const Color(0xFF2B3E57) : const Color(0xFFE1EAF5);
    return InputDecoration(
      labelText: tx(label),
      floatingLabelBehavior: FloatingLabelBehavior.auto,
      labelStyle: TextStyle(color: muted, fontSize: 13),
      floatingLabelStyle: const TextStyle(color: TrashWisePalette.blue, fontWeight: FontWeight.w700),
      prefixIcon: Padding(
        padding: const EdgeInsets.only(left: 12, right: 8),
        child: Icon(icon, color: TrashWisePalette.blue, size: 20),
      ),
      prefixIconConstraints: const BoxConstraints(minWidth: 40),
      filled: true,
      fillColor: isDark ? const Color(0xFF122033) : const Color(0xFFF5F9FE),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 17),
      border: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: idle)),
      enabledBorder: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: idle)),
      focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: const BorderSide(color: TrashWisePalette.blue, width: 1.5)),
      errorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: const BorderSide(color: Color(0xFFD64555))),
      focusedErrorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: const BorderSide(color: Color(0xFFD64555), width: 1.5)),
    );
  }

  String _initialsOf(String name) {
    final value = name.trim().split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    return value.isNotEmpty ? value : 'TW';
  }

  Widget _avatar(String name, double radius, {bool ring = false}) {
    return Container(
      padding: EdgeInsets.all(ring ? 3 : 0),
      decoration: ring
          ? const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [Color(0xFF9FE3FF), Colors.white]),
            )
          : null,
      child: Container(
        width: radius * 2,
        height: radius * 2,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1677FF), Color(0xFF26B9D1)],
          ),
        ),
        child: TText(
          _initialsOf(name),
          style: TextStyle(color: Colors.white, fontSize: radius * .62, fontWeight: FontWeight.w900),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    TWApi.get('/profil/').then((r) {
      final d=TWApi.map(r['data']);
      if(mounted) setState(() {widget.user.name=TWApi.str(d['name']);widget.user.email=TWApi.str(d['email']);widget.user.phone=TWApi.str(d['phone']);});
    }).catchError((Object e) { if(mounted) _toast(e.toString()); });
  }

  Future<void> _editProfile() async {
    final formKey = GlobalKey<FormState>();
    var name = widget.user.name;
    var email = widget.user.email;
    var phone = widget.user.phone;
    var formError = '';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, updateSheet) => SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              22, 0, 22, MediaQuery.viewInsetsOf(sheetContext).bottom + 22,
            ),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // HEADER + PRATINJAU AVATAR
                    Center(
                      child: Column(
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              _avatar(name, 38),
                              Positioned(
                                right: -2,
                                bottom: -2,
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: surface,
                                    shape: BoxShape.circle,
                                  ),
                                  padding: const EdgeInsets.all(3),
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      color: TrashWisePalette.blue,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.edit_rounded, color: Colors.white, size: 13),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TText(t('Kelola Profil', 'Manage Profile'),
                              style: TextStyle(color: ink, fontSize: 20, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          TText(
                            t('Perbarui data akunmu, lalu simpan perubahan.',
                                'Update your account details, then save.'),
                            textAlign: TextAlign.center,
                            style: TextStyle(color: muted, fontSize: 12.5),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    _fieldLabel(t('Informasi Pribadi', 'Personal Information')),
                    TextFormField(
                      initialValue: name,
                      textCapitalization: TextCapitalization.words,
                      style: TextStyle(color: ink, fontWeight: FontWeight.w600),
                      decoration: _editFieldDecoration(
                        t('Nama Lengkap', 'Full Name'), Icons.person_outline_rounded,
                      ),
                      onChanged: (value) => updateSheet(() => name = value),
                      validator: (value) => (value ?? '').trim().isEmpty
                          ? t('Nama wajib diisi.', 'Name is required.') : null,
                    ),
                    const SizedBox(height: 16),
                    _fieldLabel(t('Kontak', 'Contact')),
                    TextFormField(
                      initialValue: email,
                      keyboardType: TextInputType.emailAddress,
                      style: TextStyle(color: ink, fontWeight: FontWeight.w600),
                      decoration: _editFieldDecoration('Email', Icons.mail_outline_rounded),
                      onChanged: (value) => email = value,
                      validator: (value) {
                        final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                            .hasMatch((value ?? '').trim());
                        return valid ? null : t('Format email tidak valid.',
                            'Please enter a valid email address.');
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      initialValue: phone,
                      keyboardType: TextInputType.phone,
                      style: TextStyle(color: ink, fontWeight: FontWeight.w600),
                      decoration: _editFieldDecoration(
                        t('Nomor Telepon', 'Phone Number'), Icons.phone_outlined,
                      ),
                      onChanged: (value) => phone = value,
                      validator: (value) => (value ?? '').trim().isEmpty
                          ? t('Nomor telepon wajib diisi.', 'Phone number is required.')
                          : null,
                    ),
                    if (formError.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD64555).withValues(alpha: .1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline_rounded, color: Color(0xFFD64555), size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TText(formError,
                                  style: const TextStyle(color: Color(0xFFD64555), fontSize: 12, fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: ink,
                              side: BorderSide(color: isDark ? const Color(0xFF2B3E57) : const Color(0xFFDCE6F2)),
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            ),
                            onPressed: () => Navigator.pop(sheetContext),
                            child: TText(t('Batal', 'Cancel'), style: const TextStyle(fontWeight: FontWeight.w700)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: TrashWisePalette.blue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            ),
                            onPressed: () async {
                              if (!formKey.currentState!.validate()) return;
                              String? currentPassword;
                              if (email.trim().toLowerCase() != widget.user.email.toLowerCase()) {
                                currentPassword = await showDialog<String>(context: sheetContext, builder: (dialog) { String pw = ""; return AlertDialog(title: const Text("Konfirmasi password"),content: TextField(obscureText:true,onChanged:(v)=>pw=v),actions:[TextButton(onPressed:()=>Navigator.pop(dialog),child:const Text("Batal")),FilledButton(onPressed:()=>Navigator.pop(dialog,pw),child:const Text("Lanjut"))]); });
                                if (currentPassword == null) return;
                              }
                              final error = await DummyAuth.updateProfile(
                                user: widget.user,
                                name: name,
                                email: email,
                                phone: phone,
                                currentPassword: currentPassword,
                              );
                              if (error != null) {
                                if (sheetContext.mounted) updateSheet(() => formError = error);
                                return;
                              }
                              if (!mounted || !sheetContext.mounted) return;
                              setState(() {});
                              Navigator.pop(sheetContext);
                              _toast(t('Profil berhasil diperbarui.',
                                  'Profile updated successfully.'));
                            },
                            icon: const Icon(Icons.check_rounded, size: 19),
                            label: TText(t('Simpan Perubahan', 'Save Changes'),
                                style: const TextStyle(fontWeight: FontWeight.w800)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _fieldLabel(String text) => Padding(
        padding: const EdgeInsets.only(left: 2, bottom: 8),
        child: TText(text.toUpperCase(),
            style: TextStyle(color: muted, fontSize: 10.5, letterSpacing: .8, fontWeight: FontWeight.w800)),
      );

  void _selectLanguage() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 5, 22, 25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TText(t('Bahasa Aplikasi', 'App Language'),
                  style: TextStyle(color: ink, fontSize: 19,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 5),
              TText(t('Pilih bahasa yang ingin digunakan.',
                      'Choose your preferred language.'),
                  style: TextStyle(color: muted, fontSize: 13)),
              const SizedBox(height: 14),
              _languageChoice(sheetContext, 'id', 'Bahasa Indonesia'),
              _languageChoice(sheetContext, 'en', 'English'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _languageChoice(BuildContext sheetContext, String code, String label) {
    final selected = LanguageCubit.instance.state.languageCode == code;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(Icons.language_rounded,
          color: selected ? TrashWisePalette.blue : muted),
      title: TText(label,
          style: TextStyle(color: ink, fontWeight: FontWeight.w700)),
      trailing: Icon(selected ? Icons.check_circle_rounded : Icons.circle_outlined,
          color: selected ? TrashWisePalette.blue : muted),
      onTap: () {
        Navigator.pop(sheetContext);
        context.read<LanguageCubit>().setLanguage(code);
      },
    );
  }

  void _selectTheme() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 5, 22, 25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TText(t('Tampilan Aplikasi', 'Appearance'),
                  style: TextStyle(color: ink, fontSize: 19,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 5),
              TText(t('Pilih tema yang paling nyaman untukmu.',
                      'Choose the appearance you prefer.'),
                  style: TextStyle(color: muted, fontSize: 13)),
              const SizedBox(height: 13),
              _themeChoice(sheetContext, ThemeMode.light,
                  t('Mode Terang', 'Light Mode'),
                  t('Tampilan putih dan biru', 'Clean white and blue'),
                  Icons.light_mode_outlined),
              _themeChoice(sheetContext, ThemeMode.dark,
                  t('Mode Gelap', 'Dark Mode'),
                  t('Nyaman di ruangan redup', 'Comfortable in dim lighting'),
                  Icons.dark_mode_outlined),
              _themeChoice(sheetContext, ThemeMode.system,
                  t('Ikuti Sistem', 'System Default'),
                  t('Sesuai pengaturan perangkat', 'Use device preferences'),
                  Icons.settings_brightness_outlined),
            ],
          ),
        ),
      ),
    );
  }

  Widget _themeChoice(BuildContext sheetContext, ThemeMode mode,
      String title, String description, IconData icon) {
    final selected = ThemeCubit.instance.state == mode;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: selected ? TrashWisePalette.blue : muted),
      title: TText(title,
          style: TextStyle(color: ink, fontWeight: FontWeight.w700)),
      subtitle: TText(description, style: TextStyle(color: muted, fontSize: 12)),
      trailing: Icon(selected ? Icons.check_circle_rounded : Icons.circle_outlined,
          color: selected ? TrashWisePalette.blue : muted),
      onTap: () {
        Navigator.pop(sheetContext);
        context.read<ThemeCubit>().setMode(mode);
      },
    );
  }

  void _about() => showAboutDialog(
    context: context,
    applicationName: 'TrashWise',
    applicationVersion: '1.0.0',
    applicationIcon: const Icon(Icons.eco_rounded,
        size: 36, color: TrashWisePalette.blue),
    children: [
      TText(t('TrashWise membantu warga Bandung mengenali, memilah, '
          'dan mengelola sampah melalui AI Scanner, TitikWise, ReMarket, '
          'TrashPedia, Warta Sampah, dan Laporan Warga.',
          'TrashWise helps Bandung residents identify, sort, and manage '
          'waste with AI Scanner, TitikWise, ReMarket, TrashPedia, '
          'Warta Sampah, and Citizen Reports.')),
    ],
  );

  void _help() => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: surface,
    builder: (sheetContext) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 5, 22, 26),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TText(t('Pusat Bantuan', 'Help Center'),
                  style: TextStyle(fontSize: 19, color: ink,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              _helpItem(t('Bagaimana cara mengenali sampah?',
                      'How can I identify waste?'),
                  t('Buka AI Scanner, lalu pilih atau ambil foto sampah.',
                      'Open AI Scanner, then take or select a photo of the waste.')),
              _helpItem(t('Bagaimana cara mencari bank sampah?',
                      'How can I find a waste bank?'),
                  t('Buka TitikWise untuk melihat lokasi bank sampah terdekat. '
                          'Pendaftaran pengelola bank sampah dilakukan melalui website.',
                      'Open TitikWise to find nearby waste banks. Waste bank '
                          'owners register through the website.')),
              _helpItem(t('Bagaimana cara mendapat poin?',
                      'How do I earn points?'),
                  t('Ikuti materi dan kuis TrashPedia. Integrasi poin '
                          'ke backend masih dalam pengembangan.',
                      'Complete TrashPedia lessons and quizzes. Backend '
                          'point integration is still being developed.')),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _helpItem(String question, String answer) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TText(question, style: TextStyle(color: ink, fontWeight: FontWeight.w800)),
        const SizedBox(height: 5),
        TText(answer, style: TextStyle(color: muted, height: 1.4)),
      ],
    ),
  );

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: TText(t('Keluar dari TrashWise?', 'Log out of TrashWise?')),
        content: TText(t('Kamu akan kembali ke halaman masuk.',
            'You will return to the login screen.')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false),
              child: TText(t('Batal', 'Cancel'))),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true),
              child: TText(t('Keluar', 'Log Out'))),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      DummyAuth.logout();
      HistoryCubit.instance.clearSession();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (_) => false,
      );
    }
  }

  Widget _tile(IconData icon, String label, VoidCallback action,
      {String? trailing, String? subtitle, Color color = TrashWisePalette.blue}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: action,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: isDark ? .2 : .11),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TText(label,
                        style: TextStyle(color: ink, fontSize: 13.5, fontWeight: FontWeight.w700)),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      TText(subtitle, style: TextStyle(color: muted, fontSize: 11)),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: TrashWisePalette.pale(context),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: TText(trailing,
                      style: const TextStyle(color: TrashWisePalette.blue, fontSize: 11, fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 6),
              ],
              Icon(Icons.chevron_right_rounded, size: 22, color: muted),
            ],
          ),
        ),
      ),
    );
  }

  Widget _section(String label, List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 22, 4, 10),
        child: TText(label.toUpperCase(),
            style: TextStyle(color: muted, fontSize: 11, letterSpacing: .8,
                fontWeight: FontWeight.w800)),
      ),
      Container(
        padding: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isDark ? const Color(0xFF26384F) : const Color(0xFFE6EEF7)),
        ),
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              children[i],
              if (i != children.length - 1)
                Divider(height: 1, indent: 64, endIndent: 14,
                    color: isDark ? const Color(0xFF293A50)
                        : const Color(0xFFF0F3F7)),
            ],
          ],
        ),
      ),
    ],
  );

  Widget _profileStat(String value, String label, IconData icon) => Expanded(
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF9FE3FF), size: 18),
            const SizedBox(height: 5),
            TText(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900)),
            const SizedBox(height: 1),
            TText(label, style: TextStyle(color: Colors.white.withValues(alpha: .8), fontSize: 10.5)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final selected = ThemeCubit.instance.state;
    final themeLabel = switch (selected) {
      ThemeMode.dark => t('Gelap', 'Dark'),
      ThemeMode.system => t('Sistem', 'System'),
      ThemeMode.light => t('Terang', 'Light'),
    };
    final languageLabel =
        LanguageCubit.instance.state.languageCode == 'en'
            ? 'English' : 'Indonesia';
    final history = HistoryCubit.instance;
    final reportCount = history.items.where((i) => i['category'] == 'report').length;
    final divider = Container(width: 1, height: 36, color: Colors.white.withValues(alpha: .18));

    return ColoredBox(
      color: TrashWisePalette.page(context),
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 110),
              children: [
                Center(child: TText(t('Profil', 'Profile'),
                    style: TextStyle(color: ink, fontSize: 19,
                        fontWeight: FontWeight.w800))),
                const SizedBox(height: 20),

                // KARTU PROFIL
                Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [TrashWisePalette.navy, TrashWisePalette.blue],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: TrashWisePalette.blue.withValues(alpha: .22),
                        blurRadius: 22,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -40,
                        top: -50,
                        child: Container(
                          width: 160,
                          height: 160,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: .07),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                _avatar(widget.user.name, 32, ring: true),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      TText(widget.user.name, maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(color: Colors.white, fontSize: 18,
                                              fontWeight: FontWeight.w800)),
                                      const SizedBox(height: 3),
                                      TText(widget.user.email, maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(color: Colors.white.withValues(alpha: .82), fontSize: 12)),
                                      if (widget.user.phone.trim().isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        TText(widget.user.phone, maxLines: 1,
                                            style: TextStyle(color: Colors.white.withValues(alpha: .7), fontSize: 11.5)),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: .12),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: Colors.white.withValues(alpha: .14)),
                              ),
                              child: Row(
                                children: [
                                  _profileStat('${history.balance}', t('Poin', 'Points'), Icons.stars_rounded),
                                  divider,
                                  _profileStat('${history.items.length}', t('Aktivitas', 'Activities'), Icons.bolt_rounded),
                                  divider,
                                  _profileStat('$reportCount', t('Laporan', 'Reports'), Icons.campaign_rounded),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              width: double.infinity,
                              height: 46,
                              child: FilledButton.icon(
                                onPressed: _editProfile,
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: TrashWisePalette.blue,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                                icon: const Icon(Icons.edit_rounded, size: 18),
                                label: TText(t('Edit Profil', 'Edit Profile'),
                                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                _section(t('Akun', 'Account'), [
                  _tile(Icons.person_outline_rounded,
                      t('Kelola Profil', 'Manage Profile'), _editProfile,
                      subtitle: t('Nama, email, dan nomor telepon', 'Name, email, and phone')),
                  _tile(Icons.language_rounded,
                      t('Bahasa', 'Language'), _selectLanguage,
                      trailing: languageLabel, color: const Color(0xFF17A687)),
                ]),
                _section(t('Preferensi', 'Preferences'), [
                  _tile(isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
                      t('Tema', 'Theme'), _selectTheme,
                      trailing: themeLabel, color: const Color(0xFF8364CF)),
                  _tile(Icons.info_outline_rounded,
                      t('Tentang TrashWise', 'About TrashWise'), _about,
                      color: const Color(0xFF14A3C7)),
                ]),
                _section(t('Bantuan', 'Support'), [
                  _tile(Icons.help_outline_rounded,
                      t('Pusat Bantuan', 'Help Center'), _help,
                      subtitle: t('Pertanyaan yang sering diajukan', 'Frequently asked questions'),
                      color: const Color(0xFFE8993E)),
                ]),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: _logout,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFE05461),
                      backgroundColor: const Color(0xFFE05461).withValues(alpha: isDark ? .12 : .06),
                      side: BorderSide(color: const Color(0xFFE05461).withValues(alpha: .35)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    icon: const Icon(Icons.logout_rounded, size: 19),
                    label: TText(t('Keluar Akun', 'Log Out'),
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: TText('TrashWise v1.0.0',
                      style: TextStyle(color: muted, fontSize: 11)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
