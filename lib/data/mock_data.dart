// Todos los datos de la app son de ejemplo (mock). No hay backend.
// Para conectar una API real, reemplazar estas constantes por un repositorio.

import 'package:flutter/foundation.dart';

import '../theme.dart';

/// Formatea un número con coma decimal (es-AR).
String fmt(double v, [int decimals = 1]) =>
    v.toStringAsFixed(decimals).replaceAll('.', ',');

// ───────────────────────── Usuario y proyectos ─────────────────────────

const currentUser = (initials: 'JR', name: 'Juan Rimazza', role: 'Administrador');

const projects = [
  'TGS - Altamira',
  'Gasoducto Norte · Tramo II',
  'Planta Compresora Sur',
  'Parque Solar Cuyo',
];

/// Proyecto seleccionado (se cambia desde el menú global).
final currentProject = ValueNotifier<String>(projects.first);

const departments = ['RR. HH.', 'Finanzas', 'Calidad', 'Compras'];

// ───────────────────────── Encabezado ─────────────────────────

const statusCounts = (criticas: 8, alertas: 5, enMeta: 7);

class ProgressSummary {
  const ProgressSummary({
    required this.real,
    required this.plan,
    required this.deviation,
    required this.worstPhase,
    required this.worstDelta,
  });
  final String real, plan, deviation, worstPhase, worstDelta;
}

/// Resumen de avance según los selectores Forecast/Budget y Acumulado/Semanal.
ProgressSummary summaryFor({required bool budget, required bool weekly}) {
  if (weekly) {
    return budget
        ? const ProgressSummary(real: '0,90%', plan: '1,12%', deviation: '−0,22%', worstPhase: 'COM & PEM', worstDelta: '−0,41%')
        : const ProgressSummary(real: '0,90%', plan: '1,00%', deviation: '−0,10%', worstPhase: 'COM & PEM', worstDelta: '−0,28%');
  }
  return budget
      ? const ProgressSummary(real: '98,52%', plan: '98,71%', deviation: '−0,19%', worstPhase: 'COM & PEM', worstDelta: '−3,10%')
      : const ProgressSummary(real: '98,52%', plan: '98,59%', deviation: '−0,07%', worstPhase: 'COM & PEM', worstDelta: '−2,94%');
}

// ───────────────────────── Headers ─────────────────────────

class HeaderKpi {
  const HeaderKpi({
    required this.title,
    required this.rating,
    required this.value,
    required this.status,
    required this.delta,
    required this.details,
    required this.updated,
  });
  final String title, rating, value, delta, details, updated;
  final Status status;
}

const headerKpis = [
  HeaderKpi(
    title: 'Índice de Frecuencia',
    rating: 'AAA',
    value: '0,00',
    status: Status.good,
    delta: '0,00 ↓',
    details: 'ACDP: 1\nHH trabajadas: 5,03 MM HH',
    updated: 'Actualizado 30 may 26',
  ),
  HeaderKpi(
    title: 'PF Margen bruto real',
    rating: 'AAA',
    value: '3%',
    status: Status.bad,
    delta: '0,20 ↓',
    details: 'Mg Br real: 5%\nMg Br forecast: 3%',
    updated: 'Actualizado 29 abr 26',
  ),
  HeaderKpi(
    title: 'Caja (DAN)',
    rating: 'B',
    value: '700,0',
    status: Status.neutral,
    delta: '−0,09 ↓',
    details: 'Disponibilidades: 540,0 KUSD\nDeudas y créditos financieros: 477,0 KUSD',
    updated: 'Actualizado 29 mar 26',
  ),
];

// ───────────────────────── Índices de performance ─────────────────────────

class IndexPart {
  const IndexPart(this.label, this.value, this.status);
  final String label, value;
  final Status status;
}

class PerformanceIndex {
  const PerformanceIndex({
    required this.name,
    required this.value,
    required this.scope,
    required this.delta,
    required this.fraction,
    required this.status,
    required this.parts,
  });
  final String name, value, scope, delta;

  /// Cuánto se llena el medidor (0 a 1).
  final double fraction;
  final Status status;

  /// Desglose E / P / C / PEM.
  final List<IndexPart> parts;
}

const performanceIndices = [
  PerformanceIndex(
    name: 'SPI',
    value: '0,40',
    scope: 'Global',
    delta: '−0,03 ↓',
    fraction: 0.20,
    status: Status.bad,
    parts: [
      IndexPart('E', '0,92', Status.warn),
      IndexPart('P', '0,35', Status.bad),
      IndexPart('C', '0,38', Status.bad),
      IndexPart('PEM', '0,21', Status.bad),
    ],
  ),
  PerformanceIndex(
    name: 'CPI',
    value: '1',
    scope: 'Engineering',
    delta: '−0,02 ↓',
    fraction: 0.50,
    status: Status.good,
    parts: [
      IndexPart('E', '1,00', Status.good),
      IndexPart('P', '1,04', Status.good),
      IndexPart('C', '0,98', Status.warn),
      IndexPart('PEM', '0,97', Status.warn),
    ],
  ),
  PerformanceIndex(
    name: 'PF HH',
    value: '0,96',
    scope: 'Global',
    delta: '−0,04 ↓',
    fraction: 0.48,
    status: Status.warn,
    parts: [
      IndexPart('E', '0,92', Status.warn),
      IndexPart('P', '1,01', Status.good),
      IndexPart('C', '0,95', Status.warn),
      IndexPart('PEM', '0,90', Status.bad),
    ],
  ),
];

// ───────────────────────── Drivers ─────────────────────────

class Driver {
  const Driver({
    required this.area,
    required this.name,
    required this.value,
    required this.status,
    required this.delta,
    required this.deltaGood,
    required this.target,
    required this.owner,
  });
  final String area, name, value, delta, target, owner;
  final Status status;
  final bool deltaGood;
}

const drivers = [
  Driver(area: 'Supply Chain', name: 'SPI inicio gestiones MI', value: '1,1', status: Status.good, delta: '+2% ↑', deltaGood: true, target: '≥ 1,00', owner: 'Jefatura de Compras'),
  Driver(area: 'Supply Chain', name: 'Cump. presupuesto MI', value: '0,94', status: Status.bad, delta: '−0,06 ↓', deltaGood: false, target: '≥ 1,00', owner: 'Jefatura de Compras'),
  Driver(area: 'RR. HH.', name: 'Headcount BC / WC', value: '100 / 35', status: Status.good, delta: '−1,8% ↑', deltaGood: true, target: '105 / 36', owner: 'Recursos Humanos'),
  Driver(area: 'Gs. Equipos', name: 'Factor de uso', value: '74%', status: Status.warn, delta: '−11% ↓', deltaGood: false, target: '≥ 85%', owner: 'Gestión de Equipos'),
  Driver(area: 'MASS', name: 'Horas de capacitación', value: '1.240 h', status: Status.good, delta: '+6% ↑', deltaGood: true, target: '1.200 h', owner: 'MASS'),
  Driver(area: 'Calidad', name: 'No conformidades abiertas', value: '12', status: Status.warn, delta: '+3 ↑', deltaGood: false, target: '≤ 8', owner: 'Calidad'),
  Driver(area: 'Economics', name: 'Certificación mensual', value: '86%', status: Status.warn, delta: '−4% ↓', deltaGood: false, target: '≥ 95%', owner: 'Control de Gestión'),
  Driver(area: 'Operaciones', name: 'Disponibilidad equipos críticos', value: '91%', status: Status.good, delta: '+1% ↑', deltaGood: true, target: '≥ 90%', owner: 'Operaciones'),
];

// ───────────────────────── Primarios por área ─────────────────────────

class AreaIndicator {
  const AreaIndicator(this.name, this.value, this.trend, this.rating, this.status);
  final String name, value, trend, rating;
  final Status status;
}

class Area {
  const Area(this.name, this.status, this.indicators);
  final String name;
  final Status status;
  final List<AreaIndicator> indicators;
}

const areas = [
  Area('Ingeniería', Status.warn, [
    AreaIndicator('PF HH', '0,92', '↓', 'BBB', Status.warn),
    AreaIndicator('SPI · Camino crítico', '0,54', '↑', 'BB', Status.bad),
  ]),
  Area('Supply Chain', Status.warn, [
    AreaIndicator('Cump. presupuesto MI', '0,94', '↓', 'BBB', Status.bad),
    AreaIndicator('SPI inicio gestiones MI', '1,10', '↑', 'AA', Status.good),
    AreaIndicator('Plazo medio de compra', '32 d', '↓', 'A', Status.warn),
    AreaIndicator('OC emitidas a tiempo', '88%', '↑', 'A', Status.warn),
    AreaIndicator('Recepción en obra', '0,97', '↑', 'AA', Status.good),
  ]),
  Area('MASS', Status.good, [
    AreaIndicator('Índice de Frecuencia', '0,00', '→', 'AAA', Status.good),
    AreaIndicator('Índice de Gravedad', '0,00', '→', 'AAA', Status.good),
    AreaIndicator('Observaciones cerradas', '96%', '↑', 'AA', Status.good),
    AreaIndicator('Capacitación', '1.240 h', '↑', 'AA', Status.good),
    AreaIndicator('Auditorías', '4 / 4', '→', 'AAA', Status.good),
  ]),
  Area('Operaciones', Status.bad, [
    AreaIndicator('Factor de uso equipos', '74%', '↓', 'B', Status.bad),
  ]),
  Area('Economics', Status.bad, [
    AreaIndicator('PF Margen bruto', '3%', '↓', 'B', Status.bad),
    AreaIndicator('Certificación mensual', '86%', '↓', 'BB', Status.warn),
    AreaIndicator('Caja (DAN)', '700,0', '↓', 'B', Status.bad),
    AreaIndicator('Cobranzas vencidas', '18%', '↑', 'B', Status.bad),
    AreaIndicator('Desvío de costos', '−4,1%', '↓', 'BB', Status.bad),
  ]),
];

const areasInDevelopment = [
  'Precomisionado',
  'COM & PEM',
  'Calidad',
  'Adm. Contractual',
  'RRHH',
];

// ───────────────────────── Avance físico ─────────────────────────

class Period {
  const Period(this.label, this.real, this.plan, this.cumulative);

  /// Fecha de corte de la quincena (dd/mm/aa).
  final String label;

  /// Avance del período, en %.
  final double real, plan;

  /// Avance real acumulado, en %.
  final double cumulative;
}

const periods = [
  Period('15/10/26', 8.0, 12.8, 41.0),
  Period('31/10/26', 5.3, 12.8, 58.0),
  Period('15/11/26', 4.3, 3.6, 69.5),
  Period('30/11/26', 3.7, 11.4, 77.0),
  Period('15/12/26', 15.8, 4.4, 86.0),
  Period('31/12/26', 12.3, 8.5, 91.5),
  Period('15/01/27', 8.0, 2.1, 94.0),
  Period('31/01/27', 6.2, 4.0, 95.6),
  Period('15/02/27', 2.1, 3.2, 96.5),
  Period('28/02/27', 7.0, 5.5, 97.3),
  Period('15/03/27', 4.4, 4.0, 97.9),
  Period('31/03/27', 3.0, 2.3, 98.2),
  Period('15/04/27', 1.8, 1.4, 98.4),
  Period('30/04/27', 0.9, 1.0, 98.52),
];

/// Filtros de rango del gráfico: etiqueta y cantidad de quincenas.
const chartRanges = [
  ('1M', 2),
  ('3M', 6),
  ('6M', 12),
  ('1A', 14),
  ('Todo', 14),
];

class PhaseProgress {
  const PhaseProgress(this.name, this.weight, this.real, this.plan, this.delta, this.status);
  final String name, weight, real, plan, delta;
  final Status status;
}

const phases = [
  PhaseProgress('Ingeniería', '1,56%', '100%', '100%', '0,00%', Status.neutral),
  PhaseProgress('Supply Chain', '—', '1,04%', '1,04%', '0,00%', Status.neutral),
  PhaseProgress('Construcción', '—', '90,2%', '90,2%', '0,00%', Status.neutral),
  PhaseProgress('Precomisionado', '—', '2,2%', '2,2%', '0,00%', Status.neutral),
  PhaseProgress('COM & PEM', '—', '10,85%', '13,79%', '−2,94%', Status.bad),
];

// ───────────────────────── Menú del proyecto ─────────────────────────

const projectViews = [
  'Var fcast',
  'Penalties',
  'Critical Phases',
  'Milestones',
  'Indirects',
  'Others',
];
