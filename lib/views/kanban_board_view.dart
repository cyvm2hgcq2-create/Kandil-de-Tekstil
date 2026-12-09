import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/production_order.dart';
import '../providers/production_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/kanban_column_widget.dart';
import '../widgets/order_detail_dialog.dart';
import '../widgets/add_order_dialog.dart';
import '../widgets/model_image_widget.dart';

class KanbanBoardView extends StatelessWidget {
  const KanbanBoardView({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProductionProvider>(context);
    final activeStages = provider.stages;

    if (activeStages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(CupertinoIcons.rectangle_grid_1x2, size: 48, color: AppTheme.textMuted(context)),
              const SizedBox(height: 12),
              const Text(
                'Henüz aktif imalat aşaması bulunmuyor.',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              CupertinoButton.filled(
                onPressed: () {
                  // Open stage manager
                },
                child: const Text('Aşama Ekle'),
              ),
            ],
          ),
        ),
      );
    }

    // HER SIRADA 2 PANO OLACAK ŞEKİLDE DİKEY 2'Lİ GRID DÜZENİ (2x4)
    return GridView.builder(
      padding: EdgeInsets.only(
        left: 8,
        right: 8,
        top: 8,
        bottom: MediaQuery.of(context).padding.bottom + 90,
      ),
      physics: const BouncingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,       // Her sırada 2 Pano!
        childAspectRatio: 0.62,  // Panoların dikey oranı
        crossAxisSpacing: 8,
        mainAxisSpacing: 10,
      ),
      itemCount: activeStages.length,
      itemBuilder: (context, index) {
        final stage = activeStages[index];
        return KanbanColumnWidget(
          key: ValueKey(stage.id),
          stage: stage,
          width: double.infinity,
          onCardTap: (ProductionOrder order) {
            if (order.isImageOnly &&
                order.imagePath != null &&
                order.imagePath!.isNotEmpty) {
              showFullscreenImage(
                context,
                order.imagePath!,
                '${order.modelCode} - ${order.modelName}',
                heroTag: 'model_image_${order.id}',
                onDelete: () => provider.deleteOrder(order.id),
              );
            } else {
              showDialog(
                context: context,
                builder: (ctx) => OrderDetailDialog(order: order),
              );
            }
          },
          onAddCardTap: (String stageId) {
            showDialog(
              context: context,
              builder: (ctx) => AddOrderDialog(initialStageId: stageId),
            );
          },
        );
      },
    );
  }
}
