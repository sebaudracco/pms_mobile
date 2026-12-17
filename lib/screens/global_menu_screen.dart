import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/mock_data.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Menú global: perfil, idioma, proyecto actual y módulos.
class GlobalMenuScreen extends StatefulWidget {
  const GlobalMenuScreen({super.key});

  @override
  State<GlobalMenuScreen> createState() => _GlobalMenuScreenState();
}

class _GlobalMenuScreenState extends State<GlobalMenuScreen> {
  String _lang = 'EN';
  bool _departmentsOpen = false;

  static const _label = TextStyle(fontSize: 11, letterSpacing: .9, color: AppColors.headerMuted);

  void _changeProject() {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text('Cambiar proyecto', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            ),
            for (final p in projects)
              ListTile(
                title: Text(p),
                trailing: p == currentProject.value
                    ? const Icon(Icons.check_rounded, color: AppColors.navy)
                    : null,
                onTap: () {
                  currentProject.value = p;
                  Navigator.pop(sheetContext);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('Es un prototipo: no hay sesión real que cerrar.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Cerrar sesión')),
        ],
      ),
    );
    if (ok == true && mounted) showMock(context, 'Sesión cerrada (simulado)');
  }

  Widget _navRow(String text, {Widget? trailing, required VoidCallback onTap}) => InkWell(
        onTap: onTap,
        child: Container(
          height: 56,
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Color(0x24FFFFFF))),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(text,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white)),
              ),
              if (trailing != null) trailing,
            ],
          ),
        ),
      );

  Widget _quickAccess(IconData icon, String label) => Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Material(
            color: const Color(0x0FFFFFFF),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Color(0x33FFFFFF)),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => showMock(context, '$label: pantalla de ejemplo, sin implementar'),
              child: SizedBox(
                height: 72,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: Colors.white, size: 22),
                    const SizedBox(height: 6),
                    Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.white)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.navy,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              Row(
                children: [
                  const Text('PMS',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: .4, color: Colors.white)),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Cerrar menú',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Perfil
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.glass, borderRadius: BorderRadius.circular(14)),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.avatarBg,
                      child: Text(currentUser.initials,
                          style: const TextStyle(color: AppColors.navy, fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(currentUser.name,
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
                          Text(currentUser.role, style: const TextStyle(fontSize: 12, color: AppColors.headerMuted)),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      tooltip: 'Idioma',
                      initialValue: _lang,
                      onSelected: (v) => setState(() => _lang = v),
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'ES', child: Text('Español')),
                        PopupMenuItem(value: 'EN', child: Text('English')),
                        PopupMenuItem(value: 'PT', child: Text('Português')),
                      ],
                      child: Container(
                        height: 36,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0x59FFFFFF)),
                        ),
                        child: Text('$_lang ▾',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Proyecto actual
              const Text('PROYECTO ACTUAL', style: _label),
              const SizedBox(height: 6),
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => Navigator.pop(context),
                  child: SizedBox(
                    height: 52,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 14, right: 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: ValueListenableBuilder<String>(
                              valueListenable: currentProject,
                              builder: (_, name, __) => Text(
                                name,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.navy),
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: _changeProject,
                            child: const Text('Cambiar', style: TextStyle(color: Color(0xFF123E85))),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Módulos
              for (final m in const ['Projects', 'Services', 'Engineering'])
                _navRow(m, onTap: () => showMock(context, '$m: módulo de ejemplo, sin implementar')),
              _navRow(
                'Departments',
                trailing: Icon(
                  _departmentsOpen ? Icons.expand_less_rounded : Icons.chevron_right_rounded,
                  color: AppColors.headerMuted,
                ),
                onTap: () => setState(() => _departmentsOpen = !_departmentsOpen),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                alignment: Alignment.topCenter,
                child: _departmentsOpen
                    ? Column(
                        children: [
                          for (final d in departments)
                            InkWell(
                              onTap: () => showMock(context, '$d: área de ejemplo, sin implementar'),
                              child: Container(
                                height: 46,
                                padding: const EdgeInsets.only(left: 16),
                                alignment: Alignment.centerLeft,
                                decoration: const BoxDecoration(
                                  border: Border(bottom: BorderSide(color: Color(0x14FFFFFF))),
                                ),
                                child: Text(d, style: const TextStyle(fontSize: 15, color: AppColors.headerMuted)),
                              ),
                            ),
                        ],
                      )
                    : const SizedBox(width: double.infinity),
              ),
              const SizedBox(height: 20),

              // Accesos rápidos
              const Text('ACCESOS RÁPIDOS', style: _label),
              const SizedBox(height: 8),
              Row(
                children: [
                  _quickAccess(Icons.insert_chart_outlined_rounded, 'Reportes'),
                  _quickAccess(Icons.analytics_outlined, 'Indicadores'),
                  _quickAccess(Icons.dashboard_customize_outlined, 'Configurar'),
                ],
              ),
              const SizedBox(height: 28),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: _logout,
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, foregroundColor: AppColors.headerMuted),
                  child: const Text('Cerrar sesión', style: TextStyle(fontSize: 14)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
