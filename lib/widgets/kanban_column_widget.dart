import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/kanban_stage.dart';
import '../models/production_order.dart';
import '../providers/production_provider.dart';
import '../theme/app_theme.dart';
import 'kanban_card_widget.dart';

class KanbanColumnWidget extends StatelessWidget {
  final KanbanStage stage;
  final Function(ProductionOrder) onCardTap;
  final Function(String) onAddCardTap;
  final bool showAddButton; // Sadece Yönetici Modunda Buton Görünür
  final double? width;

  const KanbanColumnWidget({
    super.key,
    required this.stage,
    required this.onCardTap,
    required this.onAddCardTap,
    this.showAddButton = true,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProductionProvider>(context);
    final orders = provider.getOrdersByStage(stage.id);

    return Container(
      width: width ?? 180,
      margin: width == null ? const EdgeInsets.only(right: 10) : EdgeInsets.zero,
      decoration: BoxDecoration(
        color: AppTheme.waterBlue, // SİPARİŞ KARTININ OLDUĞU YER SU MAVİSİ
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.separator(context),
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Column Header (Laci Rengi, Yazılar ve Rakamlar Beyaz)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.naturalBlue, // LACI RENGİ (#1E3A8A)
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(11),
                topRight: Radius.circular(11),
              ),
            ),
            child: Row(
              children: [
                // Sol tarafta daire içerisinde beyaz renkli sayı
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${orders.length}',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: Colors.white, // BEYAZ
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    stage.title,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white, // BEYAZ
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          // Orders List (Hareketsiz / Sürüklenmez)
          Padding(
            padding: const EdgeInsets.all(6),
            child: Column(
              children: orders.map((order) {
                return TweenAnimationBuilder<double>(
                  key: ValueKey(order.id),
                  tween: Tween<double>(begin: 0.7, end: 1.0),
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutBack,
                  builder: (context, scale, child) {
                    return Transform.scale(
                      scale: scale,
                      child: Opacity(
                        opacity: scale.clamp(0.0, 1.0),
                        child: child,
                      ),
                    );
                  },
                  child: KanbanCardWidget(
                    order: order,
                    onTap: () => onCardTap(order),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
