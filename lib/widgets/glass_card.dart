import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class GlassCard extends StatefulWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
  });

  @override
  State<GlassCard> createState() => _GlassCardState();
}

class _GlassCardState extends State<GlassCard> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: ThemeController.comfortMode,
      builder: (context, isComfort, child) {
        final primary =
            isComfort ? ComfortColors.primary : AppColors.modernLavender;

        final accent =
            isComfort ? ComfortColors.champagne : AppColors.perfectStorm;

        final surface =
            isComfort ? ComfortColors.surface : AppColors.deepseaCore;

        final border = isComfort ? ComfortColors.border : AppColors.darkSea;

        return MouseRegion(
          cursor: widget.onTap != null
              ? SystemMouseCursors.click
              : MouseCursor.defer,
          onEnter: (_) {
            if (widget.onTap != null) {
              setState(() => isHovered = true);
            }
          },
          onExit: (_) {
            if (widget.onTap != null) {
              setState(() => isHovered = false);
            }
          },
          child: AnimatedScale(
            scale: isHovered ? 1.018 : 1.0,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: primary.withValues(
                      alpha: isComfort
                          ? (isHovered ? 0.19 : 0.10)
                          : (isHovered ? 0.24 : 0.13),
                    ),
                    blurRadius: isHovered ? 28 : 18,
                    spreadRadius: isHovered ? 2 : 0,
                    offset: const Offset(0, 7),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: 8,
                    sigmaY: 8,
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: widget.onTap,
                      borderRadius: BorderRadius.circular(24),
                      splashColor: accent.withValues(alpha: 0.16),
                      highlightColor: primary.withValues(alpha: 0.08),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        padding: widget.padding,
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: isHovered ? accent : border,
                            width: isHovered ? 1.7 : 1.2,
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: isComfort
                                ? [
                                    ComfortColors.surface,
                                    ComfortColors.elevatedSurface,
                                  ]
                                : [
                                    AppColors.deepseaCore,
                                    AppColors.oceanicNoir,
                                  ],
                          ),
                        ),
                        child: widget.child,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
