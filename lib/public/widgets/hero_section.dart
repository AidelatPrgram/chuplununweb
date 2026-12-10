import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/constants/app_constants.dart';
import 'product_image.dart';

class HeroSection extends StatelessWidget {
  const HeroSection({
    required this.onMenuTap,
    required this.onOrderTap,
    required this.hasWhatsapp,
    super.key,
  });

  final VoidCallback onMenuTap;
  final VoidCallback onOrderTap;
  final bool hasWhatsapp;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 900;
    final phone = width < 560;
    final heroWidth = width < AppConstants.pageMaxWidth
        ? width - 40
        : AppConstants.pageMaxWidth - 40;
    final heroHeight = compact ? (phone ? 340.0 : 320.0) : 420.0;
    final imageWidth = heroWidth * (phone ? .50 : .42);
    final copyWidth = heroWidth * (phone ? .80 : .68);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppConstants.pageMaxWidth,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(26),
            child: SizedBox(
              height: heroHeight,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.asset(
                      'assets/images/hero_background.png',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const ColoredBox(color: AppConstants.charcoal),
                    ),
                  ),
                  Positioned(
                    top: compact ? (phone ? 34 : 24) : 0,
                    right: 0,
                    bottom: compact ? (phone ? 34 : 24) : 0,
                    width: imageWidth,
                    child:
                        ProductImage(
                              imageUrl:
                                  'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=1100',
                              height: compact
                                  ? heroHeight - (phone ? 68 : 48)
                                  : heroHeight,
                              borderRadius: 0,
                            )
                            .animate()
                            .fadeIn(duration: 650.ms)
                            .scale(begin: const Offset(.96, .96)),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            AppConstants.charcoal.withValues(alpha: .98),
                            AppConstants.charcoal.withValues(alpha: .88),
                            AppConstants.charcoal.withValues(alpha: .52),
                            AppConstants.charcoal.withValues(alpha: .06),
                          ],
                          stops: const [0, .48, .76, 1],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: compact ? (phone ? 18 : 24) : 48,
                    top: 0,
                    bottom: 0,
                    width: copyWidth,
                    child: Center(
                      child: _HeroCopy(
                        onMenuTap: onMenuTap,
                        onOrderTap: onOrderTap,
                        hasWhatsapp: hasWhatsapp,
                        compact: compact,
                        small: phone,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({
    required this.onMenuTap,
    required this.onOrderTap,
    required this.hasWhatsapp,
    required this.compact,
    required this.small,
  });

  final VoidCallback onMenuTap;
  final VoidCallback onOrderTap;
  final bool hasWhatsapp;
  final bool compact;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          decoration: BoxDecoration(
            color: AppConstants.primary,
            borderRadius: BorderRadius.circular(999),
          ),
          child: const Text(
            'ANTOJOS HECHOS AL MOMENTO',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.35,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text.rich(
          TextSpan(
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              color: Colors.white,
              fontSize: small ? 28 : compact ? 34 : 52,
            ),
            children: const [
              TextSpan(text: 'Chuplundun...\n'),
              TextSpan(
                text: "¡Pa' dentro!",
                style: TextStyle(color: AppConstants.accent),
              ),
            ],
          ),
        ).animate().fadeIn(duration: 600.ms).slideX(begin: -.05),
        SizedBox(height: small ? 12 : 18),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: small ? 250 : 450),
          child: const Text(
            'Hamburguesas, perros y antojos recién preparados para ti.',
            style: TextStyle(color: Colors.white70, fontSize: 16, height: 1.45),
          ),
        ),
        SizedBox(height: small ? 16 : 24),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            FilledButton.icon(
              onPressed: onMenuTap,
              icon: const Icon(Icons.restaurant_menu),
              label: const Text('Ver menú'),
            ),
            FilledButton.icon(
              onPressed: onOrderTap,
              icon: Icon(
                hasWhatsapp ? Icons.chat : Icons.shopping_cart_outlined,
              ),
              label: Text(hasWhatsapp ? 'Pedir por WhatsApp' : 'Ver carrito'),
              style: FilledButton.styleFrom(
                backgroundColor: hasWhatsapp
                    ? AppConstants.whatsappGreen
                    : AppConstants.ink,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
