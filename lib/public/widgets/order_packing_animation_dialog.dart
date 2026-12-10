import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';

class OrderPackingAnimationDialog extends StatefulWidget {
  const OrderPackingAnimationDialog({super.key});

  @override
  State<OrderPackingAnimationDialog> createState() =>
      _OrderPackingAnimationDialogState();
}

class _OrderPackingAnimationDialogState
    extends State<OrderPackingAnimationDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _closeTimer;
  bool _canPop = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    )..addStatusListener(_onAnimationStatus);
    _controller.forward();
  }

  void _onAnimationStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _closeTimer = Timer(const Duration(milliseconds: 550), () {
      if (!mounted) return;
      setState(() => _canPop = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop();
      });
    });
  }

  @override
  void dispose() {
    _closeTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _canPop,
      child: Dialog.fullscreen(
        backgroundColor: Colors.transparent,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxWidth: 360),
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
                decoration: BoxDecoration(
                  color: AppConstants.card,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppConstants.line),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x44000000),
                      blurRadius: 28,
                      offset: Offset(0, 12),
                    ),
                  ],
                ),
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    final progress = Curves.easeInOutCubic.transform(
                      _controller.value,
                    );
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 240,
                          height: 210,
                          child: Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, 0.001)
                              ..rotateY(
                                math.sin(_controller.value * math.pi * 2) *
                                    0.07,
                              )
                              ..rotateZ(
                                math.sin(_controller.value * math.pi) * 0.025,
                              ),
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: CustomPaint(
                                    painter: _PackingBoxPainter(progress),
                                  ),
                                ),
                                Positioned(
                                  left: 74,
                                  top: 113,
                                  width: 68,
                                  height: 42,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      border: Border.all(
                                        color: AppConstants.line,
                                      ),
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(2),
                                      child: Image.asset(
                                        'assets/images/chuplundun_logo.png',
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          progress < 0.92
                              ? 'Empacando tu pedido...'
                              : '¡Pedido empacado!',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: AppConstants.ink,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Preparando el mensaje para el restaurante',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppConstants.mutedInk),
                        ),
                        const SizedBox(height: 18),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 7,
                            backgroundColor: AppConstants.softOrange,
                            valueColor: const AlwaysStoppedAnimation(
                              AppConstants.primary,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PackingBoxPainter extends CustomPainter {
  const _PackingBoxPainter(this.progress);

  final double progress;

  static const _rearFlapOpen = [
    Offset(82, 61),
    Offset(196, 63),
    Offset(205, 18),
    Offset(104, 12),
  ];
  static const _rearFlapClosed = [
    Offset(82, 61),
    Offset(196, 63),
    Offset(157, 84),
    Offset(44, 84),
  ];
  static const _frontFlapOpen = [
    Offset(44, 84),
    Offset(157, 84),
    Offset(171, 116),
    Offset(58, 110),
  ];
  static const _frontFlapClosed = [
    Offset(44, 84),
    Offset(157, 84),
    Offset(196, 63),
    Offset(82, 61),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawOval(
      const Rect.fromLTWH(38, 173, 174, 24),
      Paint()..color = const Color(0x22000000),
    );

    _drawPolygon(canvas, const [
      Offset(44, 84),
      Offset(82, 61),
      Offset(196, 63),
      Offset(157, 84),
    ], Paint()..color = const Color(0xFF35383D));
    _drawPolygon(
      canvas,
      const [
        Offset(157, 84),
        Offset(196, 63),
        Offset(196, 154),
        Offset(157, 175),
      ],
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF777D83), Color(0xFF4A4E54)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(const Rect.fromLTWH(157, 63, 39, 112)),
    );
    _drawPolygon(
      canvas,
      const [
        Offset(44, 84),
        Offset(157, 84),
        Offset(157, 175),
        Offset(44, 175),
      ],
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFF6A00), Color(0xFFE44800)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(const Rect.fromLTWH(44, 84, 113, 91)),
    );

    final rearFlap = _interpolate(_rearFlapOpen, _rearFlapClosed, progress);
    _drawPolygon(canvas, rearFlap, Paint()..color = const Color(0xFF9A9EA3));
    final frontFlap = _interpolate(_frontFlapOpen, _frontFlapClosed, progress);
    _drawPolygon(
      canvas,
      frontFlap,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF36393E), Color(0xFF696E74)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(const Rect.fromLTWH(44, 60, 127, 56)),
    );

    final seamPaint = Paint()
      ..color = const Color(0x66A52D00)
      ..strokeWidth = 2;
    canvas.drawLine(const Offset(151, 92), const Offset(151, 168), seamPaint);
    canvas.drawLine(const Offset(184, 75), const Offset(184, 160), seamPaint);
    canvas.drawLine(const Offset(46, 167), const Offset(155, 167), seamPaint);
  }

  static List<Offset> _interpolate(
    List<Offset> start,
    List<Offset> end,
    double t,
  ) {
    return [
      for (var index = 0; index < start.length; index++)
        Offset.lerp(start[index], end[index], t)!,
    ];
  }

  static void _drawPolygon(Canvas canvas, List<Offset> points, Paint paint) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_PackingBoxPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
