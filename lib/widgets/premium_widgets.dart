import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class GlassKpiCard extends StatefulWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final String? badgeText;
  final VoidCallback? onTap;

  const GlassKpiCard({
    super.key,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accent,
    this.badgeText,
    this.onTap,
  });

  @override
  State<GlassKpiCard> createState() => _GlassKpiCardState();
}

class _GlassKpiCardState extends State<GlassKpiCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = AppPalette.isDark(context);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    AppPalette.darkSurface,
                    Color.lerp(AppPalette.darkSurface, widget.accent, 0.08)!,
                  ]
                : [
                    AppPalette.lightSurface,
                    Color.lerp(AppPalette.lightSurface, widget.accent, 0.04)!,
                  ],
          ),
          border: Border.all(
            color: _hovered
                ? widget.accent.withValues(alpha: 0.5)
                : AppPalette.border(context),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: widget.accent.withValues(alpha: _hovered ? 0.14 : 0.05),
              blurRadius: _hovered ? 22 : 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: widget.onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: widget.accent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(widget.icon, color: widget.accent, size: 18),
                      ),
                      const Spacer(),
                      if (widget.badgeText != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: widget.accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            widget.badgeText!,
                            style: TextStyle(
                              color: widget.accent,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    widget.title,
                    style: TextStyle(
                      color: AppPalette.muted(context),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.value,
                    style: AppTheme.tabular(TextStyle(
                      color: AppPalette.text(context),
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    )),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.subtitle,
                    style: TextStyle(
                      color: AppPalette.muted(context),
                      fontSize: 11.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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

class PremiumCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;

  const PremiumCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppPalette.surface(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor ?? AppPalette.border(context)),
        boxShadow: AppPalette.cardShadow(context),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Material(
          type: MaterialType.transparency,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const StatusPill({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  factory StatusPill.forDocStatus(String status, {bool isOverdue = false}) {
    if (isOverdue && status != 'paid' && status != 'cancelled') {
      return const StatusPill(
        label: 'Overdue',
        color: AppPalette.rose,
        icon: Icons.warning_amber_rounded,
      );
    }
    switch (status.toLowerCase()) {
      case 'paid':
      case 'cleared':
      case 'converted':
      case 'accepted':
        return StatusPill(
          label: status[0].toUpperCase() + status.substring(1),
          color: AppPalette.emerald,
          icon: Icons.check_circle_outline_rounded,
        );
      case 'partial':
      case 'deposited':
      case 'pending':
        return StatusPill(
          label: status[0].toUpperCase() + status.substring(1),
          color: AppPalette.amber,
          icon: Icons.schedule_rounded,
        );
      case 'unpaid':
      case 'bounced':
      case 'rejected':
      case 'cancelled':
        return StatusPill(
          label: status[0].toUpperCase() + status.substring(1),
          color: AppPalette.rose,
          icon: Icons.error_outline_rounded,
        );
      default:
        return StatusPill(
          label: status.isEmpty
              ? 'Open'
              : status[0].toUpperCase() + status.substring(1),
          color: AppPalette.cobalt,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12.5, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class ProBadge extends StatelessWidget {
  final String text;
  const ProBadge({super.key, this.text = 'PRO UNLOCKED'});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppPalette.crimson, AppPalette.indigo],
        ),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textCol = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: AppPalette.text(context),
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 2),
              Text(
                subtitle!,
                style: TextStyle(
                  color: AppPalette.muted(context),
                  fontSize: 12.5,
                ),
              ),
            ],
          ],
        );
        if (trailing == null) return textCol;
        if (constraints.maxWidth < 540) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              textCol,
              const SizedBox(height: 10),
              trailing!,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: textCol),
            const SizedBox(width: 12),
            ConstrainedBox(
              constraints:
                  BoxConstraints(maxWidth: constraints.maxWidth * 0.55),
              child: trailing!,
            ),
          ],
        );
      },
    );
  }
}

class EmptyStateView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? ctaLabel;
  final VoidCallback? onCta;

  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.ctaLabel,
    this.onCta,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppPalette.primaryAccent(context).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 32, color: AppPalette.primaryAccent(context)),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                color: AppPalette.text(context),
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              message,
              style: TextStyle(color: AppPalette.muted(context), fontSize: 13),
              textAlign: TextAlign.center,
            ),
            if (ctaLabel != null && onCta != null) ...[
              const SizedBox(height: 14),
              ElevatedButton.icon(
                onPressed: onCta,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(ctaLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ChartPoint {
  final String label;
  final double primary;
  final double secondary;
  const ChartPoint(this.label, this.primary, this.secondary);
}

class ExecutiveAreaChart extends StatefulWidget {
  final List<ChartPoint> data;
  final String primaryLabel;
  final String secondaryLabel;
  final Color primaryColor;
  final Color secondaryColor;

  const ExecutiveAreaChart({
    super.key,
    required this.data,
    this.primaryLabel = 'Sales',
    this.secondaryLabel = 'Purchases & Expense',
    this.primaryColor = AppPalette.cobalt,
    this.secondaryColor = AppPalette.crimson,
  });

  @override
  State<ExecutiveAreaChart> createState() => _ExecutiveAreaChartState();
}

class _ExecutiveAreaChartState extends State<ExecutiveAreaChart> {
  int? _hoverIdx;

  @override
  Widget build(BuildContext context) {
    if (widget.data.isEmpty) {
      return const SizedBox(
          height: 200, child: Center(child: Text('No chart data')));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _legendDot(context, widget.primaryColor, widget.primaryLabel),
            _legendDot(context, widget.secondaryColor, widget.secondaryLabel),
            if (_hoverIdx != null && _hoverIdx! < widget.data.length)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppPalette.surfaceAlt(context),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppPalette.border(context)),
                ),
                child: Text(
                  '${widget.data[_hoverIdx!].label}: ${AppFormatters.compactCurrency(widget.data[_hoverIdx!].primary)} vs ${AppFormatters.compactCurrency(widget.data[_hoverIdx!].secondary)}',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppPalette.text(context),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 195,
          width: double.infinity,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return GestureDetector(
                onTapDown: (d) => _updateHover(d.localPosition.dx, constraints.maxWidth),
                child: MouseRegion(
                  onHover: (e) => _updateHover(e.localPosition.dx, constraints.maxWidth),
                  onExit: (_) => setState(() => _hoverIdx = null),
                  child: CustomPaint(
                    painter: _AreaChartPainter(
                      data: widget.data,
                      primaryColor: widget.primaryColor,
                      secondaryColor: widget.secondaryColor,
                      gridColor: AppPalette.border(context),
                      textColor: AppPalette.muted(context),
                      hoverIndex: _hoverIdx,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _updateHover(double dx, double width) {
    if (widget.data.length <= 1) return;
    final usable = width - 48;
    final rel = ((dx - 40) / usable).clamp(0.0, 1.0);
    final idx = (rel * (widget.data.length - 1)).round();
    if (_hoverIdx != idx) {
      setState(() => _hoverIdx = idx);
    }
  }

  Widget _legendDot(BuildContext context, Color c, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: c, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: AppPalette.muted(context),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _AreaChartPainter extends CustomPainter {
  final List<ChartPoint> data;
  final Color primaryColor;
  final Color secondaryColor;
  final Color gridColor;
  final Color textColor;
  final int? hoverIndex;

  _AreaChartPainter({
    required this.data,
    required this.primaryColor,
    required this.secondaryColor,
    required this.gridColor,
    required this.textColor,
    this.hoverIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 42.0;
    const rightPad = 12.0;
    const topPad = 12.0;
    const bottomPad = 24.0;

    final chartW = max(10.0, size.width - leftPad - rightPad);
    final chartH = max(10.0, size.height - topPad - bottomPad);

    double maxVal = 1000;
    for (final p in data) {
      maxVal = max(maxVal, max(p.primary, p.secondary));
    }
    maxVal *= 1.15;

    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.65)
      ..strokeWidth = 1;

    // 4 horizontal grid lines
    for (int i = 0; i <= 3; i++) {
      final y = topPad + chartH * (i / 3);
      canvas.drawLine(Offset(leftPad, y), Offset(leftPad + chartW, y), gridPaint);
      final val = maxVal * (1 - i / 3);
      final tp = TextPainter(
        text: TextSpan(
          text: AppFormatters.compactCurrency(val).replaceAll('₹', ''),
          style: TextStyle(color: textColor, fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(2, y - 6));
    }

    List<Offset> toPoints(bool primary) {
      if (data.length == 1) {
        final v = primary ? data[0].primary : data[0].secondary;
        final y = topPad + chartH - (v / maxVal) * chartH;
        return [Offset(leftPad, y), Offset(leftPad + chartW, y)];
      }
      return List.generate(data.length, (i) {
        final x = leftPad + (i / (data.length - 1)) * chartW;
        final v = primary ? data[i].primary : data[i].secondary;
        final y = topPad + chartH - (v / maxVal) * chartH;
        return Offset(x, y);
      });
    }

    void drawSmoothSeries(List<Offset> pts, Color color, bool fill) {
      if (pts.isEmpty) return;
      final linePath = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (int i = 0; i < pts.length - 1; i++) {
        final midX = (pts[i].dx + pts[i + 1].dx) / 2;
        linePath.cubicTo(
          midX,
          pts[i].dy,
          midX,
          pts[i + 1].dy,
          pts[i + 1].dx,
          pts[i + 1].dy,
        );
      }
      if (fill) {
        final areaPath = Path.from(linePath)
          ..lineTo(pts.last.dx, topPad + chartH)
          ..lineTo(pts.first.dx, topPad + chartH)
          ..close();
        final fillPaint = Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: 0.25),
              color.withValues(alpha: 0.01),
            ],
          ).createShader(Rect.fromLTWH(leftPad, topPad, chartW, chartH));
        canvas.drawPath(areaPath, fillPaint);
      }

      final strokePaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(linePath, strokePaint);
    }

    final secPts = toPoints(false);
    final priPts = toPoints(true);

    drawSmoothSeries(secPts, secondaryColor, false);
    drawSmoothSeries(priPts, primaryColor, true);

    // X labels
    for (int i = 0; i < data.length; i++) {
      if (data.length > 8 && i % 2 != 0 && i != data.length - 1) continue;
      final x = data.length == 1
          ? leftPad + chartW / 2
          : leftPad + (i / (data.length - 1)) * chartW;
      final tp = TextPainter(
        text: TextSpan(
          text: data[i].label,
          style: TextStyle(color: textColor, fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(x - tp.width / 2, topPad + chartH + 6));
    }

    // Hover indicator
    if (hoverIndex != null && hoverIndex! < priPts.length) {
      final p1 = priPts[hoverIndex!];
      final p2 = secPts[hoverIndex!];
      canvas.drawLine(
        Offset(p1.dx, topPad),
        Offset(p1.dx, topPad + chartH),
        Paint()
          ..color = primaryColor.withValues(alpha: 0.4)
          ..strokeWidth = 1.2,
      );
      canvas.drawCircle(p1, 5, Paint()..color = primaryColor);
      canvas.drawCircle(p1, 2.5, Paint()..color = Colors.white);
      canvas.drawCircle(p2, 4.5, Paint()..color = secondaryColor);
    }
  }

  @override
  bool shouldRepaint(covariant _AreaChartPainter oldDelegate) => true;
}

class DonutSlice {
  final String label;
  final double value;
  final Color color;
  const DonutSlice(this.label, this.value, this.color);
}

class CashFlowDonutChart extends StatelessWidget {
  final List<DonutSlice> slices;
  final String centerTitle;
  final String centerValue;

  const CashFlowDonutChart({
    super.key,
    required this.slices,
    required this.centerTitle,
    required this.centerValue,
  });

  @override
  Widget build(BuildContext context) {
    final total = slices.fold<double>(0, (s, e) => s + e.value);
    return Row(
      children: [
        SizedBox(
          width: 136,
          height: 136,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(136, 136),
                painter: _DonutPainter(
                  slices: slices,
                  emptyColor: AppPalette.border(context),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    centerTitle,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: AppPalette.muted(context),
                    ),
                  ),
                  Text(
                    centerValue,
                    style: AppTheme.tabular(TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppPalette.text(context),
                    )),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: slices.map((s) {
              final pct = total > 0 ? (s.value / total * 100) : 0.0;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: s.color,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        s.label,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppPalette.text(context),
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '${pct.toStringAsFixed(0)}%',
                      style: AppTheme.tabular(TextStyle(
                        fontSize: 11.5,
                        color: AppPalette.muted(context),
                        fontWeight: FontWeight.w600,
                      )),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<DonutSlice> slices;
  final Color emptyColor;

  _DonutPainter({required this.slices, required this.emptyColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 10;
    final rect = Rect.fromCircle(center: center, radius: radius);
    const stroke = 16.0;

    final total = slices.fold<double>(0, (s, e) => s + e.value);
    if (total <= 0) {
      canvas.drawArc(
        rect,
        0,
        2 * pi,
        false,
        Paint()
          ..color = emptyColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke,
      );
      return;
    }

    double start = -pi / 2;
    for (final s in slices) {
      if (s.value <= 0) continue;
      final sweep = (s.value / total) * 2 * pi;
      canvas.drawArc(
        rect,
        start + 0.03,
        max(0.02, sweep - 0.06),
        false,
        Paint()
          ..color = s.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) => true;
}
