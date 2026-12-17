import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/mock_data.dart';
import '../theme.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';
import '../widgets/project_menu_sheet.dart';
import 'avance_screen.dart';
import 'global_menu_screen.dart';

/// Tablero del proyecto (pantalla principal).
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _budget = false;
  bool _weekly = false;
  int _headerPage = 0;
  bool _allDrivers = false;
  final Set<String> _openAreas = {'Ingeniería'};
  final _pageController = PageController(viewportFraction: 0.84);

  ProgressSummary get _summary => summaryFor(budget: _budget, weekly: _weekly);

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _openAvance() => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => AvanceScreen(budget: _budget, weekly: _weekly),
      ));

  void _openGlobalMenu() => Navigator.of(context).push(MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => const GlobalMenuScreen(),
      ));

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Column(
          children: [
            // Franja azul detrás de la barra de estado.
            Container(height: MediaQuery.paddingOf(context).top, color: AppColors.navy),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _header()),
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _PinnedBar(height: 59, child: _toggles()),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(0, 18, 0, 24),
                    sliver: SliverList.list(children: [
                      _headersSection(),
                      const SizedBox(height: 26),
                      _indicesSection(),
                      const SizedBox(height: 26),
                      _driversSection(),
                      const SizedBox(height: 26),
                      _avanceSection(),
                      const SizedBox(height: 26),
                      _areasSection(),
                    ]),
                  ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: ProjectBottomNav(onMore: () => showProjectMenu(context)),
      ),
    );
  }

  // ───────────────────────── Encabezado azul ─────────────────────────

  Widget _header() {
    final s = _summary;
    return Container(
      color: AppColors.navy,
      padding: const EdgeInsets.fromLTRB(4, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Volver a proyectos',
                onPressed: () => showMock(context, 'Lista de proyectos: pantalla de ejemplo, sin implementar'),
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              ),
              const SizedBox(width: 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('PROYECTO',
                        style: TextStyle(fontSize: 11, letterSpacing: .66, color: AppColors.headerMuted)),
                    ValueListenableBuilder<String>(
                      valueListenable: currentProject,
                      builder: (_, name, __) => Text(
                        name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              Semantics(
                button: true,
                label: 'Menú global y perfil',
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _openGlobalMenu,
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.avatarBg,
                    child: Text(currentUser.initials,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.navy)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 5,
                    child: _GlassBox(
                      onTap: _openAvance,
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_weekly ? 'Avance físico semanal' : 'Avance físico real',
                              style: const TextStyle(fontSize: 11, color: AppColors.headerMuted)),
                          const SizedBox(height: 4),
                          Text(s.real,
                              style: const TextStyle(
                                  fontSize: 26, fontWeight: FontWeight.w700, height: 1.1, color: Colors.white)),
                          const SizedBox(height: 4),
                          DeltaPill('${s.deviation} vs previsto', good: false),
                          const SizedBox(height: 4),
                          const Sparkline(),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 4,
                    child: Column(
                      children: [
                        Expanded(
                          child: Row(children: [
                            Expanded(child: _statusTile('${statusCounts.criticas}', 'Críticas', const Color(0xFFFF8A8A))),
                            const SizedBox(width: 8),
                            Expanded(child: _statusTile('${statusCounts.alertas}', 'Alertas', const Color(0xFFF5B94A))),
                          ]),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: Row(children: [
                            Expanded(child: _statusTile('${statusCounts.enMeta}', 'En meta', const Color(0xFF8EDB7C))),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _GlassBox(
                                onTap: () => showProjectMenu(context),
                                child: const _TileContent(value: '···', label: 'Vistas', color: Colors.white),
                              ),
                            ),
                          ]),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusTile(String value, String label, Color color) => _GlassBox(
        onTap: () => showMock(context, 'Filtro "$label" ($value): vista de ejemplo, sin implementar'),
        child: _TileContent(value: value, label: label, color: color),
      );

  Widget _toggles() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: const BoxDecoration(
          color: AppColors.bg,
          border: Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            Expanded(
              child: SegmentedToggle(
                options: const ['Forecast', 'Mgmt Budget'],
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
      );

  // ───────────────────────── Headers (carrusel) ─────────────────────────

  Widget _headersSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              const Expanded(child: SectionTitle('Headers')),
              Text('${_headerPage + 1} de ${headerKpis.length}',
                  style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 196,
          child: PageView.builder(
            controller: _pageController,
            padEnds: false,
            itemCount: headerKpis.length,
            onPageChanged: (i) => setState(() => _headerPage = i),
            itemBuilder: (_, i) => Padding(
              padding: const EdgeInsets.only(left: 16),
              child: _HeaderCard(kpi: headerKpis[i]),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < headerKpis.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _headerPage ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == _headerPage ? AppColors.navy : const Color(0xFFB9C3D3),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ],
        ),
      ],
    );
  }

  // ───────────────────────── Índices de performance ─────────────────────────

  Widget _indicesSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionTitle('Índices de performance'),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var i = 0; i < performanceIndices.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(child: _indexTile(performanceIndices[i])),
              ],
            ],
          ),
          const SizedBox(height: 10),
          const Note('Tocá un índice para ver E / P / C / PEM y el detalle.'),
        ],
      ),
    );
  }

  Widget _indexTile(PerformanceIndex idx) => AppCard(
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
        onTap: () => _showIndex(idx),
        child: Column(
          children: [
            Text(idx.name,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.navy)),
            const SizedBox(height: 4),
            SizedBox(
              width: 80,
              height: 56,
              child: Stack(
                children: [
                  Align(alignment: Alignment.topCenter, child: SemiGauge(fraction: idx.fraction, color: idx.status.strong)),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Text(idx.value,
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: idx.status.text)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 2),
            Text(idx.scope,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: AppColors.muted)),
            const SizedBox(height: 4),
            Text(idx.delta, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
      );

  void _showIndex(PerformanceIndex idx) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('${idx.name} · ${idx.scope}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  ),
                  Text(idx.value,
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: idx.status.text)),
                ],
              ),
              const SizedBox(height: 4),
              Text('Variación vs. anterior: ${idx.delta}',
                  style: const TextStyle(fontSize: 13, color: AppColors.muted)),
              const SizedBox(height: 16),
              Row(
                children: [
                  for (var i = 0; i < idx.parts.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.bg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(idx.parts[i].label,
                                style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                            const SizedBox(height: 2),
                            Text(idx.parts[i].value,
                                style: TextStyle(
                                    fontSize: 20, fontWeight: FontWeight.w700, color: idx.parts[i].status.text)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              const Note('E = Ingeniería · P = Procura · C = Construcción · PEM = Puesta en marcha'),
            ],
          ),
        ),
      ),
    );
  }

  // ───────────────────────── Drivers ─────────────────────────

  Widget _driversSection() {
    final visible = _allDrivers ? drivers : drivers.take(4).toList();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(child: SectionTitle('Drivers')),
              TextButton(
                onPressed: () => setState(() => _allDrivers = !_allDrivers),
                child: Text(_allDrivers ? 'Ver menos' : 'Ver los ${drivers.length}',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          AppCard(
            child: AnimatedSize(
              duration: const Duration(milliseconds: 200),
              alignment: Alignment.topCenter,
              child: Column(
                children: [
                  for (var i = 0; i < visible.length; i++) ...[
                    if (i > 0) const HDivider(),
                    _driverRow(visible[i]),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _driverRow(Driver d) => InkWell(
        onTap: () => _showDriver(d),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(d.area, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                    Text(d.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(d.value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: d.status.text)),
                  const SizedBox(height: 2),
                  DeltaPill(d.delta, good: d.deltaGood),
                ],
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.chevron),
            ],
          ),
        ),
      );

  void _showDriver(Driver d) {
    Widget field(String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(child: Text(label, style: const TextStyle(color: AppColors.muted))),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        );
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(d.area, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              Text(d.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(d.value, style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: d.status.text)),
                  const SizedBox(width: 10),
                  DeltaPill(d.delta, good: d.deltaGood),
                ],
              ),
              const SizedBox(height: 8),
              const HDivider(),
              field('Meta', d.target),
              const HDivider(),
              field('Responsable', d.owner),
              const HDivider(),
              field('Última actualización', '29 abr 26'),
              const SizedBox(height: 8),
              const Note('Datos de ejemplo.'),
            ],
          ),
        ),
      ),
    );
  }

  // ───────────────────────── Avance físico ─────────────────────────

  Widget _avanceSection() {
    final s = _summary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(child: SectionTitle('Avance físico')),
                TextButton.icon(
                  onPressed: _openAvance,
                  icon: const Icon(Icons.open_in_full_rounded, size: 14),
                  label: const Text('Expandir', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(child: StatBlock(label: 'Real', value: s.real)),
                const SizedBox(width: 8),
                Expanded(child: StatBlock(label: 'Previsto', value: s.plan)),
                const SizedBox(width: 8),
                Expanded(child: StatBlock(label: 'Desvío', value: s.deviation, color: AppColors.red)),
              ],
            ),
            const SizedBox(height: 12),
            ProgressChart(
              data: periods.sublist(periods.length - 10),
              height: 90,
              showAxes: false,
              showCumulative: !_weekly,
            ),
            const SizedBox(height: 12),
            ChartLegend(showCumulative: !_weekly),
            const SizedBox(height: 10),
            const HDivider(),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text.rich(TextSpan(
                    style: const TextStyle(fontSize: 13),
                    children: [
                      const TextSpan(text: 'Mayor desvío: '),
                      TextSpan(text: s.worstPhase, style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  )),
                ),
                Text(s.worstDelta,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.red)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ───────────────────────── Primarios por área ─────────────────────────

  Widget _areasSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionTitle('Primarios por área'),
          const SizedBox(height: 10),
          AppCard(
            child: Column(
              children: [
                for (final area in areas) _areaTile(area),
                InkWell(
                  onTap: () => showMock(context, 'Estas áreas todavía están en desarrollo'),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${areasInDevelopment.length} áreas en desarrollo (${areasInDevelopment.join(', ')})',
                            style: const TextStyle(fontSize: 13, color: AppColors.muted),
                          ),
                        ),
                        const Icon(Icons.expand_more_rounded, size: 20, color: AppColors.muted),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Note('Secundarios, Tableros BI y Personalizar quedan solo en la versión web.'),
        ],
      ),
    );
  }

  Widget _areaTile(Area area) {
    final open = _openAreas.contains(area.name);
    final n = area.indicators.length;
    return Column(
      children: [
        InkWell(
          onTap: () => setState(() => open ? _openAreas.remove(area.name) : _openAreas.add(area.name)),
          child: Container(
            color: open ? AppColors.rowHighlight : null,
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(area.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                ),
                if (!open) ...[
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(color: area.status.strong, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 10),
                ],
                Text(open ? '$n ${n == 1 ? 'indicador' : 'indicadores'}' : '$n',
                    style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                const SizedBox(width: 8),
                Icon(open ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                    size: 20, color: AppColors.muted),
              ],
            ),
          ),
        ),
        const HDivider(),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          child: open
              ? Column(
                  children: [
                    for (final ind in area.indicators)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: const BoxDecoration(
                          border: Border(bottom: BorderSide(color: AppColors.divider)),
                        ),
                        child: Row(
                          children: [
                            Expanded(child: Text(ind.name, style: const TextStyle(fontSize: 14))),
                            Text('${ind.value} ${ind.trend}',
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: ind.status.text)),
                            const SizedBox(width: 8),
                            RatingBadge(ind.rating),
                          ],
                        ),
                      ),
                  ],
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

// ───────────────────────── Piezas del encabezado ─────────────────────────

class _GlassBox extends StatelessWidget {
  const _GlassBox({required this.child, required this.onTap, this.padding = EdgeInsets.zero});
  final Widget child;
  final VoidCallback onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.glass,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.glassBorder),
      ),
      child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
    );
  }
}

class _TileContent extends StatelessWidget {
  const _TileContent({required this.value, required this.label, required this.color});
  final String value, label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: color)),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.white)),
        ],
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.kpi});
  final HeaderKpi kpi;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(kpi.title,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.navy)),
              ),
              RatingBadge(kpi.rating),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(kpi.value,
                    style: TextStyle(fontSize: 34, fontWeight: FontWeight.w700, height: 1, color: kpi.status.text)),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(kpi.delta, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  const Text('vs. anterior', style: TextStyle(fontSize: 11, color: AppColors.muted)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(kpi.details, style: const TextStyle(fontSize: 12, color: AppColors.body, height: 1.5)),
          const Spacer(),
          Text(kpi.updated, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
        ],
      ),
    );
  }
}

class _PinnedBar extends SliverPersistentHeaderDelegate {
  _PinnedBar({required this.child, required this.height});
  final Widget child;
  final double height;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) =>
      SizedBox.expand(child: child);

  @override
  bool shouldRebuild(_PinnedBar oldDelegate) => true;
}
