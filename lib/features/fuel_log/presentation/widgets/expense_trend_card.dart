import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/fuel_log.dart';
import '../../data/fuel_log_formatter.dart';
import '../../data/expense_aggregation.dart';

class ExpenseTrendCard extends StatefulWidget {
  const ExpenseTrendCard({super.key, required this.logs, required this.month});
  final List<FuelLog> logs;
  final DateTime month;
  @override
  State<ExpenseTrendCard> createState() => _ExpenseTrendCardState();
}

class _ExpenseTrendCardState extends State<ExpenseTrendCard> {
  int? selectedDay;
  @override
  Widget build(BuildContext context) {
    final amounts = ExpenseAggregation.daily(widget.logs, widget.month);
    final days = amounts.length;
    final day = (selectedDay ?? 1).clamp(1, days);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tren pengeluaran harian',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const Padding(padding: EdgeInsets.only(bottom: 4)),
            const Text('Geser atau ketuk grafik untuk memilih tanggal.'),
            const Padding(padding: EdgeInsets.only(bottom: 16)),
            Text(
              'Tanggal $day · ${FuelLogFormatter.rupiah(amounts[day - 1])}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.primaryNavy,
              ),
            ),
            const Padding(padding: EdgeInsets.only(bottom: 12)),
            LayoutBuilder(
              builder: (context, constraints) {
                void select(Offset position) {
                  final width = constraints.maxWidth;
                  if (width <= 0) return;
                  final fraction =
                      ((position.dx - 12) / math.max(1, width - 24)).clamp(
                        0.0,
                        1.0,
                      );
                  setState(
                    () => selectedDay = (fraction * (days - 1)).round() + 1,
                  );
                }

                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (details) => select(details.localPosition),
                  onHorizontalDragUpdate: (details) =>
                      select(details.localPosition),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints.tightFor(
                      height: 165,
                      width: double.infinity,
                    ),
                    child: CustomPaint(
                      painter: _TrendPainter(amounts, day - 1),
                    ),
                  ),
                );
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [const Text('1'), Text('$days')],
            ),
            Slider(
              value: day.toDouble(),
              min: 1,
              max: days.toDouble(),
              divisions: days - 1,
              label: 'Tanggal $day',
              onChanged: (value) => setState(() => selectedDay = value.round()),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter(this.amounts, this.selected);
  final List<int> amounts;
  final int selected;
  @override
  void paint(Canvas canvas, Size size) {
    const left = 12.0, top = 12.0, bottom = 12.0;
    final width = math.max(1.0, size.width - left * 2);
    final height = math.max(1.0, size.height - top - bottom);
    final maxValue = math.max(1, amounts.reduce(math.max));
    final grid = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = top + height * i / 3;
      canvas.drawLine(Offset(left, y), Offset(left + width, y), grid);
    }
    Offset point(int i) => Offset(
      left + width * i / (amounts.length - 1),
      top + height * (1 - amounts[i] / maxValue),
    );
    final path = Path()..moveTo(point(0).dx, point(0).dy);
    for (var i = 1; i < amounts.length; i++) {
      final p = point(i);
      path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.secondaryTeal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round,
    );
    final p = point(selected);
    canvas.drawLine(
      Offset(p.dx, top),
      Offset(p.dx, top + height),
      Paint()..color = AppColors.primaryNavy.withValues(alpha: 0.2),
    );
    canvas.drawCircle(p, 6, Paint()..color = AppColors.primaryNavy);
    canvas.drawCircle(p, 3, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _TrendPainter old) =>
      old.selected != selected || old.amounts.toString() != amounts.toString();
}
