import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/mock_data.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';

/// Detalle de avance físico: gráfico interactivo y tabla por fase.
class AvanceScreen extends StatefulWidget {
  const AvanceScreen({super.key, this.budget = false, this.weekly = false});

  /// Estado inicial de los selectores, heredado del tablero.
  final bool budget, weekly;

  @override
  State<AvanceScreen> createState() => _AvanceScreenState();
}

class _AvanceScreenState extends State<AvanceScreen> {
  late bool _budget = widget.budget;
  late bool _weekly = widget.weekly;
  int _range = chartRanges.length - 1; // "Todo"
  int? _selected = 4; // 15/12/26, como el tooltip del prototipo

  List<Period> get _visible => periods.sublist(periods.length - chartRanges[_range].$2);

  @override
  Widget build(BuildContext context) {
    final summary = summaryFor(budget: _budget, weekly: _weekly);
    final visible = _visible;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Column(
          children: [
            // Encabezado
            Container(
              color: AppColors.navy,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 6, 16, 12),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Volver al tablero',
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ValueListenableBuilder<String>(
                              valueListenable: currentProject,
                              builder: (_, name, __) => Text(name,
                                  style: const TextStyle(fontSize: 11, color: AppColors.headerMuted)),
                            ),
                            const Text('Avance físico',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                          ],
                        ),
                      ),
                      const Text('29 abr 26', style: TextStyle(fontSize: 12, color: AppColors.headerMuted)),
                    ],
                  ),
                ),
              ),
            ),

            // Selectores
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SegmentedToggle(
                      options: const ['Forecast', 'Upd. Budget'],
                      selected: _budget ? 1 : 0,
                      onChanged: (i) => setState(() => _budget = i == 1),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SegmentedToggle(
                      options: const ['Acumulado', 'Semanal'],
                      selected: _weekly ? 1 : 0,
                      onChanged: (i) => setState(() => _weekly = i == 1),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  // Totales
                  Row(
                    children: [
                      for (final (label, value, color) in [
                        ('Real', summary.real, AppColors.text),
                        ('Previsto', summary.plan, AppColors.text),
                        ('Desvío', summary.deviation, AppColors.red),
                      ]) ...[
                        Expanded(
                          child: AppCard(
                            padding: const EdgeInsets.all(10),
                            child: StatBlock(label: label, value: value, color: color),
                          ),
                        ),
                        if (label != 'Desvío') const SizedBox(width: 8),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Gráfico
                  AppCard(
                    padding: const EdgeInsets.fromLTRB(10, 14, 10, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ProgressChart(
                          data: visible,
                          height: 240,
                          showCumulative: !_weekly,
                          selected: _selected != null && _selected! < visible.length ? _selected : null,
                          onSelect: (i) => setState(() => _selected = i),
                        ),
                        const SizedBox(height: 6),
                        const HDivider(),
                        Row(
                          children: [
                            for (var i = 0; i < chartRanges.length; i++)
                              Expanded(
                                child: InkWell(
                                  onTap: () => setState(() {
                                    _range = i;
                                    _selected = chartRanges[i].$2 - 1;
                                  }),
                                  child: Container(
                                    height: 40,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      border: Border(
                                        bottom: BorderSide(
                                          width: 2,
                                          color: i == _range ? AppColors.navy : Colors.transparent,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      chartRanges[i].$1,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: i == _range ? FontWeight.w700 : FontWeight.w500,
                                        color: i == _range ? AppColors.navy : AppColors.muted,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: ChartLegend(
                            showCumulative: !_weekly,
                            cumulativeLabel: 'Acumulado (eje der.)',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Row(
                    children: [
                      Icon(Icons.screen_rotation_rounded, size: 16, color: AppColors.muted),
                      SizedBox(width: 6),
                      Expanded(child: Note('Tocá o arrastrá sobre el gráfico. Girá el teléfono para verlo más ancho.')),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Por fase
                  const SectionTitle('Por fase'),
                  const SizedBox(height: 10),
                  AppCard(
                    child: Column(
                      children: [
                        _PhaseRow.header(),
                        for (final p in phases) _PhaseRow(phase: p),
                        _PhaseRow.total(summary),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhaseRow extends StatelessWidget {
  const _PhaseRow({required this.phase}) : _kind = 0, _summary = null;
  const _PhaseRow._header() : phase = null, _kind = 1, _summary = null;
  const _PhaseRow._total(ProgressSummary s) : phase = null, _kind = 2, _summary = s;

  factory _PhaseRow.header() => const _PhaseRow._header();
  factory _PhaseRow.total(ProgressSummary s) => _PhaseRow._total(s);

  final PhaseProgress? phase;
  final int _kind;
  final ProgressSummary? _summary;

  @override
  Widget build(BuildContext context) {
    Widget cell(String text, {TextStyle? style, int flex = 10}) => Expanded(
          flex: flex,
          child: Text(text, textAlign: TextAlign.right, style: style),
        );

    switch (_kind) {
      case 1:
        const s = TextStyle(fontSize: 11, color: AppColors.muted);
        return Container(
          color: AppColors.rowHighlight,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              const Expanded(flex: 16, child: Text('Fase', style: s)),
              cell('Real', style: s),
              cell('Prev.', style: s),
              cell('Δ', style: s),
            ],
          ),
        );
      case 2:
        final t = _summary!;
        const s = TextStyle(fontSize: 13, fontWeight: FontWeight.w700);
        return Container(
          color: AppColors.totalRow,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              const Expanded(flex: 16, child: Text('Total proyecto', style: s)),
              cell(t.real, style: s),
              cell(t.plan, style: s),
              cell(t.deviation, style: s.copyWith(color: AppColors.red)),
            ],
          ),
        );
      default:
        final p = phase!;
        const s = TextStyle(fontSize: 13);
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.divider)),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                    Text('Pond. ${p.weight}', style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                  ],
                ),
              ),
              cell(p.real, style: s),
              cell(p.plan, style: s),
              cell(p.delta, style: s.copyWith(fontWeight: FontWeight.w600, color: p.status.text)),
            ],
          ),
        );
    }
  }
}
