import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/production_order.dart';
import '../models/kanban_stage.dart';
import '../providers/production_provider.dart';
import '../theme/app_theme.dart';
import 'model_image_widget.dart';
import 'apple_pressable.dart';

class KanbanCardWidget extends StatelessWidget {
  final ProductionOrder order;
  final VoidCallback onTap;

  const KanbanCardWidget({
    super.key,
    required this.order,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProductionProvider>(context, listen: false);
    final stages = provider.stages;

    final hasImage = order.imagePath != null && order.imagePath!.trim().isNotEmpty;
    final heroTag = 'model_image_${order.id}';

    // Extract table row values if available
    final String displayCode = order.colorVariants.isNotEmpty && order.colorVariants.first.modelCode.isNotEmpty
        ? order.colorVariants.first.modelCode
        : order.modelCode;

    final String displayColor = order.colorVariants.isNotEmpty && order.colorVariants.first.colorName.isNotEmpty
        ? order.colorVariants.first.colorName
        : (order.colors.isNotEmpty ? order.colors.first : '');

    // CAMERA QUICK PHOTO CARD (isImageOnly: true)
    if (order.isImageOnly && hasImage) {
      return ApplePressable(
        scalePressed: 0.97,
        onTap: () {
          HapticFeedback.lightImpact();
          showFullscreenImage(
            context,
            order.imagePath!,
            '${order.modelCode} - ${order.modelName}',
            heroTag: heroTag,
            onDelete: () => provider.deleteOrder(order.id),
          );
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 4),
          decoration: BoxDecoration(
            color: AppTheme.cardBg(context),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: order.depoNotes.isNotEmpty ? CupertinoColors.systemRed : AppTheme.separator(context),
              width: order.depoNotes.isNotEmpty ? 1.2 : 0.6,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Row(
                children: [
                  Hero(
                    tag: heroTag,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: ModelImageWidget(
                          imagePath: order.imagePath,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      order.modelCode,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textMain(context),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (order.depoNotes.isNotEmpty) ...[
                    const Icon(CupertinoIcons.exclamationmark_circle_fill, size: 12, color: CupertinoColors.systemRed),
                    const SizedBox(width: 4),
                  ],
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: PopupMenuButton<String>(
                      padding: EdgeInsets.zero,
                      icon: Icon(
                        CupertinoIcons.ellipsis,
                        size: 13,
                        color: AppTheme.textMuted(context),
                      ),
                      onSelected: (String stageId) {
                        HapticFeedback.selectionClick();
                        provider.moveOrderToStage(order.id, stageId);
                      },
                      itemBuilder: (BuildContext context) {
                        return stages.map((KanbanStage stage) {
                          final isCurrent = stage.id == order.stageId;
                          return PopupMenuItem<String>(
                            value: stage.id,
                            child: Row(
                              children: [
                                Icon(stage.icon, size: 16, color: stage.color),
                                const SizedBox(width: 8),
                                Text(
                                  stage.title,
                                  style: TextStyle(
                                    fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w400,
                                    color: isCurrent ? AppTheme.naturalBlue : AppTheme.textMain(context),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
    }

    // ULTRA-COMPACT QUARTER-SIZE NANO CARD
    return ApplePressable(
      scalePressed: 0.97,
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 4),
        decoration: BoxDecoration(
          color: AppTheme.cardBg(context),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: order.depoNotes.isNotEmpty
                ? CupertinoColors.systemRed
                : (order.priority == OrderPriority.urgent
                    ? CupertinoColors.systemRed.withValues(alpha: 0.6)
                    : AppTheme.separator(context)),
            width: order.depoNotes.isNotEmpty ? 1.2 : 0.6,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
                // Micro Thumbnail (if photo exists)
                if (hasImage) ...[
                  Hero(
                    tag: heroTag,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: ModelImageWidget(
                          imagePath: order.imagePath,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                ],

                // Model Kodu Pill
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(
                    color: AppTheme.fill(context),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Text(
                    displayCode.isNotEmpty ? displayCode : order.orderNo,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textMain(context),
                    ),
                  ),
                ),
                const SizedBox(width: 4),

                // Renk
                if (displayColor.isNotEmpty) ...[
                  Expanded(
                    child: Text(
                      displayColor,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.naturalBlue, // MAVİ RENK
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                ] else
                  const Spacer(),

                // Depo Kontrol Eksik Uyarısı İkonu
                if (order.depoNotes.isNotEmpty) ...[
                  const Icon(CupertinoIcons.exclamationmark_circle_fill, size: 12, color: CupertinoColors.systemRed),
                  const SizedBox(width: 2),
                ],

                // Adet
                Text(
                  '${order.totalQuantity} ad',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textMuted(context),
                  ),
                ),

                const SizedBox(width: 2),

                // Quick Move Popup Menu
                SizedBox(
                  width: 16,
                  height: 16,
                  child: PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      CupertinoIcons.ellipsis,
                      size: 13,
                      color: AppTheme.textMuted(context),
                    ),
                    tooltip: 'Aşamayı Değiştir',
                    onSelected: (String stageId) {
                      HapticFeedback.selectionClick();
                      provider.moveOrderToStage(order.id, stageId);
                    },
                    itemBuilder: (BuildContext context) {
                      return stages.map((KanbanStage stage) {
                        final isCurrent = stage.id == order.stageId;
                        return PopupMenuItem<String>(
                          value: stage.id,
                          child: Row(
                            children: [
                              Icon(stage.icon, size: 16, color: stage.color),
                              const SizedBox(width: 8),
                              Text(
                                stage.title,
                                style: TextStyle(
                                  fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w400,
                                  color: isCurrent ? AppTheme.naturalBlue : AppTheme.textMain(context),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );
  }
}
