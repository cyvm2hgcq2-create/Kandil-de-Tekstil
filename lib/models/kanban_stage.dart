import 'package:flutter/cupertino.dart';

class KanbanStage {
  final String id;
  String title;
  int order;
  Color color;
  IconData icon;

  KanbanStage({
    required this.id,
    required this.title,
    required this.order,
    required this.color,
    required this.icon,
  });

  KanbanStage copyWith({
    String? id,
    String? title,
    int? order,
    Color? color,
    IconData? icon,
  }) {
    return KanbanStage(
      id: id ?? this.id,
      title: title ?? this.title,
      order: order ?? this.order,
      color: color ?? this.color,
      icon: icon ?? this.icon,
    );
  }

  static List<KanbanStage> getDefaultStages() {
    return [
      KanbanStage(
        id: 'stage_1',
        title: 'Ünaldı Büyük Masa',
        order: 0,
        color: const Color(0xFF6366F1), // Indigo
        icon: CupertinoIcons.rectangle_grid_2x2_fill,
      ),
      KanbanStage(
        id: 'stage_2',
        title: 'Ünaldı Küçük Masa',
        order: 1,
        color: const Color(0xFFF59E0B), // Amber
        icon: CupertinoIcons.rectangle_grid_1x2_fill,
      ),
      KanbanStage(
        id: 'stage_3',
        title: 'Gazikent Masa',
        order: 2,
        color: const Color(0xFF10B981), // Emerald Green
        icon: CupertinoIcons.square_grid_2x2_fill,
      ),
      KanbanStage(
        id: 'stage_4',
        title: 'Kesilenler',
        order: 3,
        color: const Color(0xFF4F46E5), // Indigo
        icon: CupertinoIcons.scissors,
      ),
      KanbanStage(
        id: 'stage_5',
        title: 'Aksesuar',
        order: 4,
        color: const Color(0xFF0D9488), // Teal
        icon: CupertinoIcons.tag,
      ),
      KanbanStage(
        id: 'stage_6',
        title: 'Baskı - Nakış',
        order: 5,
        color: const Color(0xFF9333EA), // Purple
        icon: CupertinoIcons.paintbrush,
      ),
      KanbanStage(
        id: 'stage_7',
        title: 'Fason Saffet',
        order: 6,
        color: const Color(0xFFEA580C), // Orange
        icon: CupertinoIcons.square_grid_2x2,
      ),
      KanbanStage(
        id: 'stage_8',
        title: 'Fason Nizamettin',
        order: 7,
        color: const Color(0xFFD97706), // Amber
        icon: CupertinoIcons.square_grid_2x2,
      ),
      KanbanStage(
        id: 'stage_9',
        title: 'Fason Cuma',
        order: 8,
        color: const Color(0xFFE11D48), // Rose
        icon: CupertinoIcons.square_grid_2x2,
      ),
      KanbanStage(
        id: 'stage_10',
        title: 'Fason Ergün',
        order: 9,
        color: const Color(0xFF2563EB), // Blue
        icon: CupertinoIcons.square_grid_2x2,
      ),
      KanbanStage(
        id: 'stage_11',
        title: 'Fason Coşkun',
        order: 10,
        color: const Color(0xFF0284C7), // Sky Blue
        icon: CupertinoIcons.square_grid_2x2,
      ),
      KanbanStage(
        id: 'stage_12',
        title: 'Fason Ömer',
        order: 11,
        color: const Color(0xFF0891B2), // Cyan
        icon: CupertinoIcons.square_grid_2x2,
      ),
      KanbanStage(
        id: 'stage_13',
        title: 'Ütü - Paket Kandil',
        order: 12,
        color: const Color(0xFFDB2777), // Pink
        icon: CupertinoIcons.archivebox,
      ),
      KanbanStage(
        id: 'stage_14',
        title: 'Ütü - Paket Ömer',
        order: 13,
        color: const Color(0xFFC026D3), // Fuchsia
        icon: CupertinoIcons.archivebox,
      ),
      KanbanStage(
        id: 'stage_15',
        title: 'Ürün - Depo',
        order: 14,
        color: const Color(0xFF16A34A), // Green
        icon: CupertinoIcons.cube_box,
      ),
    ];
  }
}
