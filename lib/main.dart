import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'cubits/history_cubit.dart';
import 'cubits/language_cubit.dart';
import 'cubits/theme_cubit.dart';
import 'pages/landing_page.dart';
import 'theme/trashwise_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Muat pilihan tema & bahasa yang tersimpan (SharedPreferences).
  await Future.wait([
    ThemeCubit.instance.load(),
    LanguageCubit.instance.load(),
  ]);
  runApp(const TrashWiseApp());
}

class TrashWiseApp extends StatelessWidget {
  const TrashWiseApp({super.key});

  @override
  Widget build(BuildContext context) {
    // State management: semua Cubit disediakan di sini untuk seluruh aplikasi.
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>.value(value: ThemeCubit.instance),
        BlocProvider<LanguageCubit>.value(value: LanguageCubit.instance),
        BlocProvider<HistoryCubit>.value(value: HistoryCubit.instance),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, selectedTheme) => BlocBuilder<LanguageCubit, Locale>(
          builder: (context, selectedLanguage) => MaterialApp(
            title: 'TrashWise',
            debugShowCheckedModeBanner: false,
            theme: buildTrashWiseTheme(Brightness.light),
            darkTheme: buildTrashWiseTheme(Brightness.dark),
            themeMode: selectedTheme,
            locale: selectedLanguage,
            supportedLocales: const [Locale('id'), Locale('en')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            home: const LandingPage(),
          ),
        ),
      ),
    );
  }
}
