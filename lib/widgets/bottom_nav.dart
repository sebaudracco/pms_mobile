import 'package:flutter/material.dart';

import '../theme.dart';
import 'common.dart';

/// Barra inferior del proyecto: Tablero, Documentos, Tareas, Reportes y Más.
class ProjectBottomNav extends StatelessWidget {
  const ProjectBottomNav({super.key, required this.onMore});

  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    Widget item(IconData icon, String label, VoidCallback onTap, {bool active = false}) {
      final color = active ? AppColors.navy : AppColors.inactive;
      return Expanded(
        child: Semantics(
          selected: active,
          button: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onTap,
            child: SizedBox(
              height: 52,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 22, color: color),
                  const SizedBox(height: 3),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: color,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 4, 6),
          child: Row(
            children: [
              item(Icons.grid_view_rounded, 'Tablero', () {}, active: true),
              item(Icons.folder_outlined, 'Documentos',
                  () => showMock(context, 'Documentos: pantalla de ejemplo, sin implementar')),
              item(Icons.checklist_rounded, 'Tareas',
                  () => showMock(context, 'Tareas: pantalla de ejemplo, sin implementar')),
              item(Icons.bar_chart_rounded, 'Reportes',
                  () => showMock(context, 'Reportes: pantalla de ejemplo, sin implementar')),
              item(Icons.menu_rounded, 'Más', onMore),
            ],
          ),
        ),
      ),
    );
  }
}
