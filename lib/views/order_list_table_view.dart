import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/production_order.dart';
import '../providers/production_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/order_detail_dialog.dart';
import '../widgets/model_image_widget.dart';

class OrderListTableView extends StatefulWidget {
  const OrderListTableView({super.key});

  @override
  State<OrderListTableView> createState() => OrderListTableViewState();
}

class OrderListTableViewState extends State<OrderListTableView> {
  bool isSelectionMode = false;
  Set<String> selectedOrderIds = {};

  void toggleSelectionMode() {
    setState(() {
      isSelectionMode = !isSelectionMode;
      selectedOrderIds.clear();
    });
  }

  void _handleCardTap(BuildContext context, ProductionProvider provider, ProductionOrder order) {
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
      Navigator.of(context).push(
        CupertinoPageRoute(
          builder: (context) => OrderDetailPage(order: order),
        ),
      );
    }
  }

  void _confirmDeleteSelected(BuildContext context, ProductionProvider provider, List<ProductionOrder> orders) {
    final count = selectedOrderIds.length;
    showCupertinoDialog(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text('Seçili Kayıtları Sil ($count Adet) ⚠️'),
        content: Text('Seçilen $count adet imalat fiş kartı tamamen silinecektir. Emin misiniz?'),
        actions: [
          CupertinoDialogAction(
            child: const Text('Vazgeç'),
            onPressed: () => Navigator.pop(ctx),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () {
              provider.deleteMultipleOrders(selectedOrderIds);
              setState(() {
                selectedOrderIds.clear();
                isSelectionMode = false;
              });
              Navigator.pop(ctx);
            },
            child: const Text('Sil'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProductionProvider>(context);
    final orders = provider.filteredOrdersByDatePeriod;

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: 12,
        right: 12,
        top: 10,
        bottom: MediaQuery.of(context).padding.bottom + 90,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ÜST ÇUBUK: BAŞLIK VEYA SEÇİM KONTROLLERİ
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (!isSelectionMode) ...[
                Text(
                  'İmalat Kayıtları (${orders.length})',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textMain(context),
                  ),
                ),
              ] else ...[
                // SEÇİM MODU ÜST ÇUBUĞU
                Row(
                  children: [
                    TextButton(
                      onPressed: () {
                        setState(() {
                          isSelectionMode = false;
                          selectedOrderIds.clear();
                        });
                      },
                      child: const Text('Kapat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    ),
                    const SizedBox(width: 4),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          if (selectedOrderIds.length == orders.length) {
                            selectedOrderIds.clear();
                          } else {
                            selectedOrderIds = orders.map((o) => o.id).toSet();
                          }
                        });
                      },
                      child: Text(
                        selectedOrderIds.length == orders.length ? 'Seçimi Kaldır' : 'Hepsini Seç',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.naturalBlue),
                      ),
                    ),
                  ],
                ),
                if (selectedOrderIds.isNotEmpty)
                  CupertinoButton(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    color: CupertinoColors.systemRed,
                    borderRadius: BorderRadius.circular(8),
                    onPressed: () => _confirmDeleteSelected(context, provider, orders),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(CupertinoIcons.trash, size: 14, color: Colors.white),
                        const SizedBox(width: 4),
                        Text(
                          '${selectedOrderIds.length}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),

          const SizedBox(height: 12),

          if (orders.isEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppTheme.cardBg(context),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.separator(context)),
              ),
              child: Column(
                children: [
                  Icon(CupertinoIcons.calendar, size: 42, color: AppTheme.textMuted(context)),
                  const SizedBox(height: 12),
                  Text(
                    'Seçili dönemde kayıtlı imalat bulunmuyor.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textMain(context),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            // KART LİSTESİ VE SEÇİM DESTEĞİ
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                final isSelected = selectedOrderIds.contains(order.id);

                return Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  decoration: BoxDecoration(
                    color: isSelected ? AppTheme.naturalBlue.withValues(alpha: 0.08) : AppTheme.cardBg(context),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.naturalBlue
                          : (order.depoNotes.isNotEmpty ? CupertinoColors.systemRed : AppTheme.separator(context)),
                      width: isSelected ? 1.5 : 0.8,
                    ),
                  ),
                  child: InkWell(
                    onTap: () {
                      if (isSelectionMode) {
                        setState(() {
                          if (isSelected) {
                            selectedOrderIds.remove(order.id);
                          } else {
                            selectedOrderIds.add(order.id);
                          }
                        });
                      } else {
                        _handleCardTap(context, provider, order);
                      }
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      child: Row(
                        children: [
                          if (isSelectionMode) ...[
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: Checkbox(
                                value: isSelected,
                                activeColor: AppTheme.naturalBlue,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                onChanged: (val) {
                                  setState(() {
                                    if (val == true) {
                                      selectedOrderIds.add(order.id);
                                    } else {
                                      selectedOrderIds.remove(order.id);
                                    }
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          // SADECE KND KODU
                          Text(
                            order.orderNo,
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                              color: AppTheme.textMain(context),
                            ),
                          ),
                          const Spacer(),
                          if (order.depoNotes.isNotEmpty)
                            const Icon(CupertinoIcons.exclamationmark_circle_fill, size: 16, color: CupertinoColors.systemRed),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
