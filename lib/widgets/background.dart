
import 'dart:ui';
import 'package:flutter/material.dart';

class Background extends StatelessWidget {
  final Widget child;

  const Background({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Foto Bandung
        Image.asset(
          'assets/kota bandung.jpg',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            // Fallback sementara jika foto belum ditemukan
            return const ColoredBox(
              color: Color(0xFF102B4C),
            );
          },
        ),

        // Blur foto
        Positioned.fill(
          child: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: 3,
                sigmaY: 3,
              ),
              child: const ColoredBox(
                color: Colors.transparent,
              ),
            ),
          ),
        ),

        // Overlay biru gelap
        Positioned.fill(
          child: ColoredBox(
            color: Color(0x99071A32),
          ),
        ),

        SafeArea(child: child),
      ],
    );
  }
}
