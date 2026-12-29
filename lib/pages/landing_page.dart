import 'dart:ui';

import 'package:flutter/material.dart';
import '../theme/trashwise_theme.dart';
import '../services/app_language.dart';
import '../widgets/background.dart';
import 'signup_page.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  static const Color _accent = Color(0xFFD9EEFF); // Biru es.
  static const Color _mint = Color(0xFF9FF0CF); // Aksen hijau lembut.

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: buildTrashWiseTheme(Brightness.dark),
      child: Scaffold(
        body: Background(
          child: Stack(
            children: [
              // Vignette tipis: atas & bawah sedikit lebih gelap supaya teks
              // lebih terbaca, tengah tetap transparan memperlihatkan foto.
              const Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x66071A32),
                          Color(0x00071A32),
                          Color(0x00071A32),
                          Color(0x8C071A32),
                        ],
                        stops: [0.0, 0.25, 0.6, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
              // Cahaya lembut di belakang headline.
              Positioned.fill(
                child: IgnorePointer(
                  child: Align(
                    alignment: const Alignment(0, -0.1),
                    child: Container(
                      width: 320,
                      height: 320,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFF4FA3FF).withValues(alpha: 0.22),
                            const Color(0xFF4FA3FF).withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              LayoutBuilder(
                builder: (context, constraints) =>
                    _buildContent(context, constraints),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, BoxConstraints constraints) {
    final width = constraints.maxWidth;
    final height = constraints.maxHeight;
    final isWide = width >= 700;
    final compact = height < 690;
    final topInset = MediaQuery.paddingOf(context).top;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final sidePadding = isWide ? 48.0 : 22.0;

    // Ruang layar tetap penuh, namun tetap bisa di-scroll pada HP kecil.
    final contentHeight = height < 600 ? 600.0 : height;
    final headingSize = isWide ? 46.0 : (width < 360 ? 26.0 : 30.0);
    final subtitleSize = isWide ? 16.0 : 13.5;

    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      child: SizedBox(
        height: contentHeight,
        width: double.infinity,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            sidePadding,
            topInset + 18,
            sidePadding,
            bottomInset + 22,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // LOGO (kiri atas): hanya teks dengan font baru.
              _FadeSlideIn(
                delay: 0,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const TText(
                      'TrashWise',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Transform.rotate(
                      angle: -0.28,
                      child: const Icon(
                        Icons.eco_rounded,
                        color: _mint,
                        size: 17,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // HEADLINE: susunan tiga baris tetap sama.
                        _FadeSlideIn(
                          delay: 160,
                          child: TText(
                            tr(context, 'Bersama', 'Together'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: isWide ? 34 : headingSize - 4,
                              fontWeight: FontWeight.w500,
                              letterSpacing: -0.6,
                              color: Colors.white.withValues(alpha: 0.92),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        _FadeSlideIn(
                          delay: 220,
                          child: TText(
                            tr(context, 'Membangun Budaya', 'Building a Culture'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: headingSize,
                              height: 1.15,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1.1,
                              shadows: const [
                                Shadow(
                                  color: Color(0x40000000),
                                  blurRadius: 18,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        _FadeSlideIn(
                          delay: 280,
                          // FittedBox menjaga baris ini tetap satu baris
                          // di layar sempit (otomatis mengecil sedikit).
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TText(
                                tr(context, 'Bersih yang ', 'of a Cleaner, '),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: headingSize,
                                  height: 1.2,
                                  letterSpacing: -1.1,
                                  fontWeight: FontWeight.w800,
                                  shadows: const [
                                    Shadow(
                                      color: Color(0x40000000),
                                      blurRadius: 18,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                              ),
                              // "Lebih Cerdas." dengan gradasi biru es → mint.
                              ShaderMask(
                                blendMode: BlendMode.srcIn,
                                shaderCallback: (bounds) =>
                                    const LinearGradient(
                                  colors: [_accent, _mint],
                                ).createShader(bounds),
                                child: TText(
                                  tr(context, 'Lebih Cerdas.', 'Smarter Future.'),
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: headingSize,
                                    height: 1.2,
                                    letterSpacing: -1.0,
                                    fontStyle: FontStyle.italic,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          ),
                        ),
                        SizedBox(height: compact ? 18 : 24),

                        _FadeSlideIn(
                          delay: 360,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: TText(
                              tr(
                                context,
                                'Solusi digital yang memudahkan pengelolaan sampah secara lebih cerdas, terpadu, dan berkelanjutan.',
                                'A digital solution that makes waste management smarter, more connected, and sustainable.',
                              ),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.86),
                                fontSize: subtitleSize,
                                height: 1.65,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: compact ? 26 : 34),

                        // TOMBOL KACA "Get Started" → SignUpPage.
                        _FadeSlideIn(
                          delay: 440,
                          child: _GetStartedButton(
                            width: isWide ? 250 : 214,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const SignUpPage(),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Menjaga hero tetap terasa berada di tengah halaman.
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// WIDGET PENDUKUNG
// ============================================================

class _GetStartedButton extends StatelessWidget {
  final double width;
  final VoidCallback onTap;

  const _GetStartedButton({required this.width, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(40),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4FA3FF).withValues(alpha: 0.28),
            blurRadius: 28,
            spreadRadius: -4,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(40),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            width: width,
            height: 58,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(40),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.20),
                  Colors.white.withValues(alpha: 0.06),
                ],
              ),
              border: Border.all(
                color: LandingPage._accent.withValues(alpha: 0.75),
                width: 1.2,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(40),
                splashColor: Colors.white.withValues(alpha: 0.12),
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(26, 0, 7, 0),
                  child: Row(
                    children: [
                      const Expanded(
                        child: TText(
                          'Get Started',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                      Container(
                        height: 44,
                        width: 44,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Colors.white, LandingPage._accent],
                          ),
                        ),
                        child: const Icon(
                          Icons.arrow_forward_rounded,
                          size: 21,
                          color: Color(0xFF0C2947),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Animasi masuk sederhana: memudar + naik sedikit.
class _FadeSlideIn extends StatelessWidget {
  final Widget child;
  final int delay;

  const _FadeSlideIn({required this.child, required this.delay});

  @override
  Widget build(BuildContext context) {
    const duration = 650;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: duration + delay),
      curve: Interval(delay / (duration + delay), 1, curve: Curves.easeOutCubic),
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, (1 - t) * 14), child: child),
      ),
      child: child,
    );
  }
}
