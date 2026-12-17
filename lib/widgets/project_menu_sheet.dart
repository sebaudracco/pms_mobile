import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../theme.dart';
import 'common.dart';

/// Menú del proyecto ("Más"): panel que sube desde abajo.
Future<void> showProjectMenu(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _ProjectMenu(),
  );
}

class _ProjectMenu extends StatelessWidget {
  const _ProjectMenu();

  static const _shortcuts = [
    (Icons.home_outlined, 'Inicio'),
    (Icons.grid_view_rounded, 'Tablero'),
    (Icons.folder_outlined, 'Documentos'),
    (Icons.checklist_rounded, 'Tareas'),
    (Icons.settings_outlined, 'Config.'),
    (Icons.link_rounded, 'Vínculos'),
    (Icons.map_outlined, 'Mapa'),
    (Icons.bar_chart_rounded, 'Reportes'),
  ];

  /// Cierra el panel y avisa que la acción es de ejemplo.
  void _closeWithMessage(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 2)));
  }

  @override
  Widget build(BuildContext context) {
    Widget shortcut((IconData, String) s) => Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Material(
              color: AppColors.bg,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => s.$2 == 'Tablero'
                    ? Navigator.pop(context)
                    : _closeWithMessage(context, '${s.$2}: pantalla de ejemplo, sin implementar'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
                  child: Column(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Icon(s.$1, size: 20, color: AppColors.navy),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        s.$2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: ValueListenableBuilder<String>(
                  valueListenable: currentProject,
                  builder: (_, name, __) => Text(
                    name,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cerrar', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(children: [for (final s in _shortcuts.take(4)) shortcut(s)]),
          const SizedBox(height: 8),
          Row(children: [for (final s in _shortcuts.skip(4)) shortcut(s)]),
          const SizedBox(height: 18),
          const Text(
            'VISTAS DEL PROYECTO',
            style: TextStyle(fontSize: 11, letterSpacing: .9, color: AppColors.muted),
          ),
          const SizedBox(height: 4),
          for (final view in projectViews)
            InkWell(
              onTap: () => _closeWithMessage(context, 'Vista "$view": datos de ejemplo'),
              child: Container(
                height: 46,
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppColors.divider)),
                ),
                child: Row(
                  children: [
                    Expanded(child: Text(view, style: const TextStyle(fontSize: 15))),
                    const Icon(Icons.north_east_rounded, size: 16, color: AppColors.muted),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          const Note('Tableros BI y Personalizar están disponibles en la versión web.'),
        ],
      ),
    );
  }
}
