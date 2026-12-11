import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/fuel_log.dart';
import '../../data/fuel_log_formatter.dart';
import '../../data/expense_aggregation.dart';

class ExpensePieCard extends StatefulWidget {
  const ExpensePieCard({super.key, required this.logs});
  final List<FuelLog> logs;
  @override
  State<ExpensePieCard> createState() => _ExpensePieCardState();
}

class _ExpensePieCardState extends State<ExpensePieCard> {
  bool byFuel = true;
  String? selected;

  @override
  Widget build(BuildContext context) {
    final groups = ExpenseAggregation.groups(widget.logs, byFuel: byFuel);
    final entries = groups.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = entries.fold<int>(0, (sum, item) => sum + item.value);
    final active = entries.any((e) => e.key == selected) ? selected : null;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Komposisi pengeluaran',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const Padding(padding: EdgeInsets.only(bottom: 4)),
            const Text('Pilih kategori untuk melihat rinciannya.'),
            const Padding(padding: EdgeInsets.only(bottom: 12)),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('Jenis BBM')),
                ButtonSegment(value: false, label: Text('Kendaraan')),
              ],
              selected: {byFuel},
              onSelectionChanged: (value) => setState(() {
                byFuel = value.first;
                selected = null;
              }),
            ),
            const Padding(padding: EdgeInsets.only(bottom: 20)),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints.tightFor(
                  width: 190,
                  height: 190,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(190, 190),
                      painter: _PiePainter(
                        entries.map((e) => e.value).toList(),
                        entries.indexWhere((e) => e.key == active),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          active == null ? 'Total' : 'Dipilih',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Text(
                          FuelLogFormatter.rupiah(
                            active == null ? total : groups[active]!,
                          ),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const Padding(padding: EdgeInsets.only(bottom: 16)),
            ...List.generate(entries.length, (i) {
              final entry = entries[i];
              return Semantics(
                selected: active == entry.key,
                button: true,
                child: InkWell(
                  onTap: () => setState(
                    () => selected = active == entry.key ? null : entry.key,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 4,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: AppColors
                                .reportChart[i % AppColors.reportChart.length],
                            shape: BoxShape.circle,
                          ),
                        ),
                        const Padding(padding: EdgeInsets.only(right: 10)),
                        Expanded(
                          child: Text(
                            entry.key,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          '${(entry.value / total * 100).toStringAsFixed(1)}%  ·  ${FuelLogFormatter.rupiah(entry.value)}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _PiePainter extends CustomPainter {
  _PiePainter(this.values, this.selected);
  final List<int> values;
  final int selected;
  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold<int>(0, (a, b) => a + b);
    if (total == 0) return;
    var start = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      final sweep = 2 * math.pi * values[i] / total;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = i == selected ? 25 : 19
        ..color = AppColors.reportChart[i % AppColors.reportChart.length]
            .withValues(alpha: selected < 0 || selected == i ? 1 : 0.35);
      canvas.drawArc(
        Rect.fromCircle(center: size.center(Offset.zero), radius: 76),
        start,
        sweep,
        false,
        paint,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _PiePainter old) =>
      old.values.toString() != values.toString() || old.selected != selected;
}
