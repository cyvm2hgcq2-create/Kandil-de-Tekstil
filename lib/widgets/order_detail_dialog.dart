import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/production_order.dart';
import '../models/kanban_stage.dart';
import '../providers/production_provider.dart';
import '../theme/app_theme.dart';
import 'model_image_widget.dart';

class OrderDetailDialog extends StatelessWidget {
  final ProductionOrder order;
  final bool showSevkiyatPanel;

  const OrderDetailDialog({
    super.key,
    required this.order,
    this.showSevkiyatPanel = false,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 24),
      backgroundColor: AppTheme.cardBg(context),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 720, maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF2C2C2E) : const Color(0xFF1C1C1E),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(14),
                  topRight: Radius.circular(14),
                ),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'İmalat Fişi Detayları',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(CupertinoIcons.xmark_circle_fill, color: Colors.white70, size: 24),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: OrderDetailContent(order: order, showSevkiyatPanel: showSevkiyatPanel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OrderDetailPage extends StatelessWidget {
  final ProductionOrder order;
  final bool showSevkiyatPanel;

  const OrderDetailPage({
    super.key,
    required this.order,
    this.showSevkiyatPanel = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cardBg(context),
      appBar: AppBar(
        backgroundColor: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF2C2C2E) : const Color(0xFF1C1C1E),
        elevation: 0,
        title: const Text(
          'İmalat Fişi',
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(CupertinoIcons.back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: OrderDetailContent(order: order, showSevkiyatPanel: showSevkiyatPanel),
        ),
      ),
    );
  }
}

class OrderDetailContent extends StatelessWidget {
  final ProductionOrder order;
  final bool showSevkiyatPanel;

  const OrderDetailContent({
    super.key,
    required this.order,
    this.showSevkiyatPanel = false,
  });

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProductionProvider>(context);
    final currentOrder = provider.allOrders.firstWhere(
      (o) => o.id == order.id,
      orElse: () => order,
    );

    final dateFormat = DateFormat('dd.MM.yyyy HH:mm');
    final hasImage = currentOrder.imagePath != null && currentOrder.imagePath!.trim().isNotEmpty;
    final heroTag = 'model_image_${currentOrder.id}';

    final List<ColorVariant> variantsToDisplay = currentOrder.colorVariants.isNotEmpty
        ? currentOrder.colorVariants
        : [
            ColorVariant(
              modelCode: currentOrder.modelCode,
              colorName: currentOrder.colors.isNotEmpty ? currentOrder.colors.first : 'Standart',
              quantity: currentOrder.totalQuantity,
              topCount: '1',
              asorti: currentOrder.asortiInfo.isNotEmpty ? currentOrder.asortiInfo : '80-86-92-98',
            )
          ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Excel-like Form UI
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: AppTheme.separator(context), width: 1.5),
            borderRadius: BorderRadius.circular(8),
            color: AppTheme.cardBg(context),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        border: Border(right: BorderSide(color: AppTheme.separator(context))),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('SİPARİŞ NO', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textMuted(context))),
                          const SizedBox(height: 2),
                          Text(
                            currentOrder.orderNo,
                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppTheme.textMain(context)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('TARİH', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textMuted(context))),
                          const SizedBox(height: 2),
                          Text(
                            dateFormat.format(currentOrder.orderDate),
                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppTheme.textMain(context)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Divider(height: 1, thickness: 1.5, color: AppTheme.separator(context)),
              Container(
                color: AppTheme.fill(context),
                child: Row(
                  children: [
                    _buildHeaderCell('MODEL KODU', flex: 6, context: context),
                    _buildHeaderCell('ADET', flex: 3, context: context),
                    _buildHeaderCell('RENK', flex: 5, context: context),
                    _buildHeaderCell('TOP', flex: 2, context: context),
                    _buildHeaderCell('ASORTİ', flex: 8, isLast: true, context: context),
                  ],
                ),
              ),
              Divider(height: 1, thickness: 1.5, color: AppTheme.separator(context)),
              ...variantsToDisplay.map((variant) {
                return Column(
                  children: [
                    Row(
                      children: [
                        _buildTextCell(variant.modelCode.isNotEmpty ? variant.modelCode : currentOrder.modelCode, flex: 6, context: context),
                        _buildTextCell(variant.quantity.toString(), flex: 3, context: context),
                        _buildTextCell(variant.colorName.isNotEmpty ? variant.colorName : '-', flex: 5, context: context),
                        _buildTextCell(variant.topCount.isNotEmpty ? variant.topCount : '1', flex: 2, context: context),
                        _buildTextCell(variant.asorti.isNotEmpty ? variant.asorti : '-', flex: 8, isLast: true, context: context),
                      ],
                    ),
                    Divider(height: 1, thickness: 1, color: AppTheme.separator(context)),
                  ],
                );
              }),
              Container(
                padding: const EdgeInsets.all(10),
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('KUMAŞ', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textMuted(context))),
                    const SizedBox(height: 2),
                    Text(
                      currentOrder.fabricInfo.isEmpty ? '-' : currentOrder.fabricInfo,
                      style: TextStyle(fontSize: 14, color: AppTheme.textMain(context)),
                    ),
                  ],
                ),
              ),
              if (currentOrder.notes.isNotEmpty) ...[
                Divider(height: 1, thickness: 1.5, color: AppTheme.separator(context)),
                Container(
                  padding: const EdgeInsets.all(10),
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('AÇIKLAMA / NOTLAR', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textMuted(context))),
                      const SizedBox(height: 4),
                      Text(
                        currentOrder.notes,
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppTheme.textMain(context)),
                      ),
                    ],
                  ),
                ),
              ],

              // ROTA & SÜREÇ BİLGİ KUTUSU (Sadece Yönetici / Sevkiyat dışı görünümde)
              if (!showSevkiyatPanel) ...[
                Divider(height: 1, thickness: 1.5, color: AppTheme.separator(context)),
                Container(
                  padding: const EdgeInsets.all(10),
                  width: double.infinity,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('FASON ATÖLYESİ', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textMuted(context))),
                            const SizedBox(height: 2),
                            Text(
                              currentOrder.assignedFasonWorkshop != null
                                  ? _getStageTitle(provider, currentOrder.assignedFasonWorkshop!)
                                  : 'Atanmadı',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textMain(context)),
                            ),
                          ],
                        ),
                      ),
                      Container(width: 1, height: 26, color: AppTheme.separator(context)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('ÜTÜ - PAKET BÖLÜMÜ', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textMuted(context))),
                            const SizedBox(height: 2),
                            Text(
                              currentOrder.assignedUtuPaket != null
                                  ? _getStageTitle(provider, currentOrder.assignedUtuPaket!)
                                  : 'Atanmadı',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textMain(context)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),

        // 2. MODEL FOTOĞRAFI
        if (hasImage) ...[
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () {
              showFullscreenImage(
                context,
                currentOrder.imagePath!,
                currentOrder.orderNo,
                heroTag: heroTag,
              );
            },
            child: Hero(
              tag: heroTag,
              child: Container(
                width: double.infinity,
                height: 180,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.separator(context)),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    )
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ModelImageWidget(
                        imagePath: currentOrder.imagePath,
                        fit: BoxFit.cover,
                      ),
                      Positioned(
                        right: 8,
                        bottom: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(CupertinoIcons.viewfinder, color: Colors.white, size: 12),
                              SizedBox(width: 4),
                              Text('Tam Boyut Gör', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],

        // SEVKİYAT & FASON YÖNLENDİRME DÜZENİ (SADECE SEVKİYAT PERSONELİNDE GÖRÜNÜR)
        if (showSevkiyatPanel && provider.userRole == UserRole.staff) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.fill(context),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.separator(context)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sevkiyat & Fason Rota Seçimi',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textMain(context),
                  ),
                ),
                const SizedBox(height: 10),

                // 1. Fason Seç
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: currentOrder.assignedFasonWorkshop != null ? Colors.green.shade800 : AppTheme.naturalBlue,
                          side: BorderSide(
                            color: currentOrder.assignedFasonWorkshop != null ? Colors.green : AppTheme.naturalBlue,
                            width: 1,
                          ),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                        ),
                        onPressed: () => _showFasonPicker(context, provider, currentOrder),
                        icon: Icon(
                          currentOrder.assignedFasonWorkshop != null ? CupertinoIcons.checkmark_seal_fill : CupertinoIcons.tag_fill,
                          size: 16,
                        ),
                        label: Text(
                          currentOrder.assignedFasonWorkshop != null
                              ? _getStageTitle(provider, currentOrder.assignedFasonWorkshop!)
                              : '1. Fason Seç ▾',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                ),

                // 2. Fasondan Teslim Alma Onayı (Fason seçilince açılır)
                if (currentOrder.assignedFasonWorkshop != null) ...[
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () {
                      HapticFeedback.mediumImpact();
                      provider.updateOrder(currentOrder.copyWith(isFasonReceived: !currentOrder.isFasonReceived));
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: currentOrder.isFasonReceived ? Colors.green.withValues(alpha: 0.12) : AppTheme.cardBg(context),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: currentOrder.isFasonReceived ? Colors.green : AppTheme.separator(context),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            currentOrder.isFasonReceived ? CupertinoIcons.checkmark_circle_fill : CupertinoIcons.circle,
                            size: 16,
                            color: currentOrder.isFasonReceived ? Colors.green : AppTheme.textMuted(context),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Teslim Alındı',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: currentOrder.isFasonReceived ? Colors.green.shade800 : AppTheme.textMain(context),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 8),

                // 3. Ütü-Paket Seç (Fasondan teslim alındıysa aktif)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: currentOrder.assignedUtuPaket != null ? Colors.green.shade800 : AppTheme.naturalBlue,
                          side: BorderSide(
                            color: currentOrder.assignedUtuPaket != null ? Colors.green : (currentOrder.isFasonReceived ? AppTheme.naturalBlue : AppTheme.separator(context)),
                            width: 1,
                          ),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                        ),
                        onPressed: currentOrder.isFasonReceived ? () => _showUtuPicker(context, provider, currentOrder) : null,
                        icon: Icon(
                          currentOrder.assignedUtuPaket != null ? CupertinoIcons.checkmark_seal_fill : CupertinoIcons.archivebox_fill,
                          size: 16,
                        ),
                        label: Text(
                          currentOrder.assignedUtuPaket != null
                              ? _getStageTitle(provider, currentOrder.assignedUtuPaket!)
                              : '2. Ütü-Paket Seç ▾',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // 4. Bitti Butonu
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: (currentOrder.assignedUtuPaket != null && currentOrder.isFasonReceived)
                          ? AppTheme.naturalBlue
                          : CupertinoColors.systemGrey4,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: (currentOrder.assignedUtuPaket != null && currentOrder.isFasonReceived)
                        ? () {
                            HapticFeedback.mediumImpact();
                            provider.completeDepartmentOrder(currentOrder.id, 'Sevkiyat / Fason');
                            Navigator.of(context).pop();
                          }
                        : null,
                    icon: const Icon(CupertinoIcons.arrow_right_circle_fill, size: 18),
                    label: const Text(
                      'Bitti',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  String _getStageTitle(ProductionProvider provider, String stageId) {
    final stage = provider.stages.firstWhere(
      (s) => s.id == stageId,
      orElse: () => KanbanStage(id: stageId, title: stageId, order: 0, color: Colors.blue, icon: Icons.list),
    );
    return stage.title;
  }

  void _showFasonPicker(BuildContext context, ProductionProvider provider, ProductionOrder order) {
    final fasonStages = provider.stages.where((s) => ['stage_7', 'stage_8', 'stage_9', 'stage_10', 'stage_11', 'stage_12'].contains(s.id)).toList();
    showCupertinoModalPopup(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: const Text('Fason Atölyesi Seç'),
        actions: fasonStages.map((stage) {
          return CupertinoActionSheetAction(
            onPressed: () {
              Navigator.of(ctx).pop();
              provider.updateOrder(order.copyWith(
                assignedFasonWorkshop: stage.id,
              ));
            },
            child: Text(stage.title),
          );
        }).toList(),
        cancelButton: CupertinoActionSheetAction(
          isDestructiveAction: true,
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Vazgeç'),
        ),
      ),
    );
  }

  void _showUtuPicker(BuildContext context, ProductionProvider provider, ProductionOrder order) {
    final utuStages = provider.stages.where((s) => ['stage_13', 'stage_14'].contains(s.id)).toList();
    showCupertinoModalPopup(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: const Text('Ütü - Paket Bölümü Seç'),
        actions: utuStages.map((stage) {
          return CupertinoActionSheetAction(
            onPressed: () {
              Navigator.of(ctx).pop();
              provider.updateOrder(order.copyWith(
                assignedUtuPaket: stage.id,
              ));
            },
            child: Text(stage.title),
          );
        }).toList(),
        cancelButton: CupertinoActionSheetAction(
          isDestructiveAction: true,
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Vazgeç'),
        ),
      ),
    );
  }

  Widget _buildHeaderCell(String text, {required int flex, bool isLast = false, required BuildContext context}) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
        decoration: BoxDecoration(
          border: isLast ? null : Border(right: BorderSide(color: AppTheme.separator(context))),
        ),
        child: Text(
          text,
          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textMuted(context)),
        ),
      ),
    );
  }

  Widget _buildTextCell(String text, {required int flex, bool isLast = false, required BuildContext context}) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          border: isLast ? null : Border(right: BorderSide(color: AppTheme.separator(context))),
        ),
        child: Text(
          text,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textMain(context)),
        ),
      ),
    );
  }
}
