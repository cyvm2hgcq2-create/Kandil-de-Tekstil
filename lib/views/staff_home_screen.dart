import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/kanban_stage.dart';
import '../models/production_order.dart';
import '../providers/production_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/model_image_widget.dart';
import '../widgets/order_detail_dialog.dart';
import '../widgets/sevkiyat_dispatch_dialog.dart';

class StaffHomeScreen extends StatefulWidget {
  const StaffHomeScreen({super.key});

  @override
  State<StaffHomeScreen> createState() => _StaffHomeScreenState();
}

class _StaffHomeScreenState extends State<StaffHomeScreen> {
  int _selectedSegment = 0; // 0: Gelen Fişler, 1: Geçmiş Kayıtlar (Haftalık)

  void _showLogoutDialog(BuildContext context, ProductionProvider provider) {
    showCupertinoDialog(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Bölümden Çıkış Yap'),
        content: Text('${provider.staffDepartment} bölüm oturumunu kapatmak istiyor musunuz?'),
        actions: [
          CupertinoDialogAction(
            child: const Text('Vazgeç'),
            onPressed: () => Navigator.pop(ctx),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () {
              Navigator.pop(ctx);
              HapticFeedback.mediumImpact();
              provider.logout();
            },
            child: const Text('Çıkış Yap'),
          ),
        ],
      ),
    );
  }

  void _confirmCompleteOrder(
    BuildContext context,
    ProductionProvider provider,
    ProductionOrder order,
    String department,
  ) {
    final bool isSevkiyatDepartment = (department == 'Sevkiyat / Fason' || department == 'Sevkiyat-Fason' || department == 'Fason');
    final bool isAtFasonWorkshop = ['stage_7', 'stage_8', 'stage_9', 'stage_10', 'stage_11', 'stage_12'].contains(order.stageId);
    final bool needsDispatch = isSevkiyatDepartment && (order.assignedFasonWorkshop == null || order.assignedUtuPaket == null) && !isAtFasonWorkshop;

    if (needsDispatch) {
      showDialog(
        context: context,
        builder: (ctx) => SevkiyatDispatchDialog(order: order),
      );
      return;
    }

    final code = order.colorVariants.isNotEmpty && order.colorVariants.first.modelCode.isNotEmpty
        ? order.colorVariants.first.modelCode
        : order.orderNo;
    final nextDepartment = provider.getNextDepartmentName(department);

    showCupertinoDialog(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('İşlem Onayı'),
        content: Text(
          nextDepartment != null
              ? '$code numaralı siparişin $department işlemi bitti ve $nextDepartment bölümüne aktarılsın mı?'
              : '$code numaralı siparişin teslimatı tamamlandı olarak işaretlensin mi?',
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text('Vazgeç'),
            onPressed: () => Navigator.pop(ctx),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () {
              Navigator.pop(ctx);
              HapticFeedback.mediumImpact();
              provider.completeDepartmentOrder(order.id, department);
            },
            child: const Text('Bitti'),
          ),
        ],
      ),
    );
  }

  void _openOrder(BuildContext context, ProductionProvider provider, ProductionOrder order) {
    if (order.isImageOnly && order.imagePath != null && order.imagePath!.isNotEmpty) {
      showFullscreenImage(
        context,
        order.imagePath!,
        '${order.modelCode} - ${order.modelName}',
        heroTag: 'model_image_${order.id}',
        onDelete: () => provider.deleteOrder(order.id),
      );
    } else {
      final bool isSevkiyat = provider.staffDepartment == 'Sevkiyat / Fason' ||
          provider.staffDepartment == 'Sevkiyat-Fason' ||
          provider.staffDepartment == 'Fason';

      showDialog(
        context: context,
        builder: (ctx) => OrderDetailDialog(
          order: order,
          showSevkiyatPanel: isSevkiyat,
        ),
      );
    }
  }

  Widget _buildDepartmentBody(BuildContext context, ProductionProvider provider, String department) {
    final deptStages = provider.getStagesForDepartment(department);
    final deptStageIds = deptStages.map((s) => s.id).toSet();
    final now = DateTime.now();

    List<ProductionOrder> orders;

    if (_selectedSegment == 0) {
      orders = provider.allOrders
          .where((order) => deptStageIds.contains(order.stageId))
          .toList()
        ..sort((a, b) => b.orderDate.compareTo(a.orderDate));
    } else {
      orders = provider.allOrders.where((order) {
        final daysDiff = now.difference(order.updatedAt).inDays;
        if (daysDiff > 7) return false;

        if (department.startsWith('Kesimhane')) {
          return order.isCuttingCompleted;
        }
        switch (department) {
          case 'Aksesuar':
            return order.isAksesuarCompleted;
          case 'Baskı / Nakış':
            return order.isBaskiCompleted;
          case 'Sevkiyat / Fason':
          case 'Sevkiyat-Fason':
          case 'Fason':
            return order.assignedFasonWorkshop != null || order.isFasonReceived;
          case 'Ütü / Paket':
            return order.assignedUtuPaket != null;
          case 'Ürün / Depo':
            return order.isDepoCompleted;
          default:
            return false;
        }
      }).toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    }

    if (orders.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _selectedSegment == 0
                ? '$department için bekleyen sipariş bulunmuyor.'
                : '$department için son 7 güne ait geçmiş kayıt bulunmuyor.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.textMuted(context).withValues(alpha: 0.7),
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.only(
        left: 12,
        right: 12,
        top: 8,
        bottom: MediaQuery.of(context).padding.bottom + 20,
      ),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        final stage = deptStages.firstWhere(
          (s) => s.id == order.stageId,
          orElse: () => KanbanStage(
            id: order.stageId,
            title: department,
            order: 0,
            color: AppTheme.naturalBlue,
            icon: CupertinoIcons.cube_box,
          ),
        );

        final hasImage = order.imagePath != null && order.imagePath!.trim().isNotEmpty;

        final String displayCode = order.colorVariants.isNotEmpty && order.colorVariants.first.modelCode.isNotEmpty
            ? order.colorVariants.first.modelCode
            : (order.modelCode.isNotEmpty ? order.modelCode : order.orderNo);

        final String displayColor = order.colorVariants.isNotEmpty && order.colorVariants.first.colorName.isNotEmpty
            ? order.colorVariants.first.colorName
            : (order.colors.isNotEmpty ? order.colors.first : order.fabricInfo);

        String displayStageTitle = stage.title;
        if (department == 'Sevkiyat / Fason' || department == 'Sevkiyat-Fason' || department == 'Fason') {
          final fasonTitle = order.assignedFasonWorkshop != null
              ? provider.stages.firstWhere((s) => s.id == order.assignedFasonWorkshop, orElse: () => stage).title
              : null;
          final utuTitle = order.assignedUtuPaket != null
              ? provider.stages.firstWhere((s) => s.id == order.assignedUtuPaket, orElse: () => stage).title
              : null;

          if (fasonTitle != null && utuTitle != null) {
            displayStageTitle = '$fasonTitle ➔ $utuTitle';
          } else if (fasonTitle != null) {
            displayStageTitle = fasonTitle;
          } else {
            displayStageTitle = 'Sevkiyat';
          }
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: AppTheme.cardBg(context),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: order.depoNotes.isNotEmpty
                  ? CupertinoColors.systemRed
                  : AppTheme.separator(context),
              width: order.depoNotes.isNotEmpty ? 1.2 : 0.8,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(11),
            child: InkWell(
              onTap: () {
                HapticFeedback.lightImpact();
                _openOrder(context, provider, order);
              },
              borderRadius: BorderRadius.circular(11),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (hasImage) ...[
                      Hero(
                        tag: 'model_image_${order.id}',
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(7),
                          child: SizedBox(
                            width: 46,
                            height: 46,
                            child: ModelImageWidget(
                              imagePath: order.imagePath,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppTheme.fill(context),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Text(
                                  displayCode,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.textMain(context),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  displayColor.isNotEmpty ? displayColor : order.orderNo,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.naturalBlue,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                decoration: BoxDecoration(
                                  color: stage.color.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  displayStageTitle,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: stage.color,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 7),
                          Row(
                            children: [
                              Text(
                                '${order.totalQuantity} Adet',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.textMain(context),
                                ),
                              ),
                              if (order.fabricInfo.isNotEmpty) ...[
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '• ${order.fabricInfo}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppTheme.textMuted(context).withValues(alpha: 0.75),
                                    ),
                                  ),
                                ),
                              ] else
                                const Spacer(),
                              const SizedBox(width: 8),
                              if (_selectedSegment == 1)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: CupertinoColors.systemGreen.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'Tamamlandı',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: CupertinoColors.systemGreen,
                                    ),
                                  ),
                                )
                              else if (department == 'Sevkiyat / Fason' || department == 'Sevkiyat-Fason' || department == 'Fason')
                                const SizedBox()
                              else if (department == 'Ürün / Depo' && order.isDepoCompleted)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: CupertinoColors.systemGreen.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        CupertinoIcons.checkmark_circle_fill,
                                        size: 13,
                                        color: CupertinoColors.systemGreen,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'Bitti',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: CupertinoColors.systemGreen,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              else
                                CupertinoButton(
                                  padding: EdgeInsets.zero,
                                  minimumSize: Size.zero,
                                  onPressed: () => _confirmCompleteOrder(context, provider, order, department),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppTheme.naturalBlue,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text(
                                      'Bitti',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProductionProvider>(context);
    final department = provider.staffDepartment ?? 'Personel';

    return Scaffold(
      extendBody: true,
      backgroundColor: AppTheme.scaffoldBg(context),
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 16,
        backgroundColor: AppTheme.cardBg(context).withValues(alpha: 0.75),
        elevation: 0,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: Colors.transparent),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              department.toUpperCase(),
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
                fontFamily: '.SF Pro Rounded',
                color: AppTheme.textMain(context),
              ),
            ),
            Text(
              'Kandil Çocuk Giyim • İmalat Ekranı',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                fontFamily: '.SF Pro Text',
                color: AppTheme.textMuted(context),
              ),
            ),
          ],
        ),
        actions: [
          CupertinoButton(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            onPressed: () => _showLogoutDialog(context, provider),
            child: const Padding(
              padding: EdgeInsets.all(8),
              child: Icon(
                CupertinoIcons.square_arrow_right,
                size: 20,
                color: CupertinoColors.systemRed,
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: CupertinoSlidingSegmentedControl<int>(
                groupValue: _selectedSegment,
                backgroundColor: AppTheme.fill(context),
                thumbColor: AppTheme.cardBg(context),
                children: const {
                  0: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Text(
                      'Gelen Fişler',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                  1: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Text(
                      'Geçmiş Kayıtlar (Haftalık)',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                },
                onValueChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedSegment = val);
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _buildDepartmentBody(context, provider, department),
          ),
        ],
      ),
    );
  }
}
