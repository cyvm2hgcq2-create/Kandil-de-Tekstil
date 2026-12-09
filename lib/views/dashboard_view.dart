import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/production_provider.dart';
import '../models/production_order.dart';
import '../widgets/model_image_widget.dart';
import '../theme/app_theme.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  static void openLandscapeFullscreenTable(BuildContext context) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) {
          return const FullscreenLandscapeTableScreen();
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    ).then((_) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProductionProvider>(context);
    final orders = provider.allOrders;

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: SizedBox.expand(
        child: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).padding.bottom + 85,
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: GeneralProductionTableView(
              orders: orders,
              onRowTap: (order) {},
            ),
          ),
        ),
      ),
    );
  }
}

class FullscreenLandscapeTableScreen extends StatelessWidget {
  const FullscreenLandscapeTableScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProductionProvider>(context);
    final orders = provider.allOrders;

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBg(context),
      appBar: AppBar(
        centerTitle: false,
        backgroundColor: const Color(0xFF0E5E58),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(CupertinoIcons.chevron_left, color: Colors.white, size: 24),
          tooltip: 'Çıkış',
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(CupertinoIcons.xmark_circle_fill, color: Colors.white70, size: 22),
            tooltip: 'Kapat',
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          color: Colors.white,
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: GeneralProductionTableView(
                orders: orders,
                onRowTap: (order) {},
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GeneralProductionTableView extends StatelessWidget {
  final List<ProductionOrder> orders;
  final Function(ProductionOrder) onRowTap;

  const GeneralProductionTableView({
    super.key,
    required this.orders,
    required this.onRowTap,
  });

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProductionProvider>(context, listen: false);
    final stages = provider.stages;
    final dateFormat = DateFormat('dd.MM.yyyy');

    final minRowCount = 15;
    final emptyRowsNeeded = (minRowCount - orders.length).clamp(0, minRowCount);

    return DataTable(
      columnSpacing: 12,
      horizontalMargin: 12,
      headingRowHeight: 44,
      dataRowMinHeight: 48,
      dataRowMaxHeight: double.infinity,
      headingRowColor: WidgetStateProperty.all(const Color(0xFF0E5E58)),
      dataRowColor: WidgetStateProperty.all(Colors.white),
      border: TableBorder(
        horizontalInside: BorderSide(color: AppTheme.separator(context), width: 0.5),
        verticalInside: BorderSide(color: AppTheme.separator(context), width: 0.5),
      ),
      columns: const [
        DataColumn(label: Text('Sipariş / Model Kodu', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11))),
        DataColumn(label: Text('Model / Renkler', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11))),
        DataColumn(label: Text('Yaş Grubu / Asorti', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11))),
        DataColumn(label: Text('Toplam Adet', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11))),
        DataColumn(label: Text('Kesim\nAşama / Durum', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10))),
        DataColumn(label: Text('Aksesuar\nAşama / Durum', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10))),
        DataColumn(label: Text('Baskı / Nakış\nAşama / Durum', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10))),
        DataColumn(label: Text('Sevkiyat\nAşama / Durum', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10))),
        DataColumn(label: Text('Fason\nAşama / Durum', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10))),
        DataColumn(label: Text('Ütü / Paket\nAşama / Durum', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10))),
        DataColumn(label: Text('Ürün / Depo\nAşama / Durum', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10))),
        DataColumn(label: Text('Tarih', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11))),
        DataColumn(label: Text('Genel Durum', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11))),
      ],
      rows: [
        ...orders.map((order) {
          final stageIdx = stages.indexWhere((s) => s.id == order.stageId);
          final stageTitle = stageIdx != -1 ? stages[stageIdx].title : '';

          final bool isKesimFinished = order.isCuttingCompleted || stageIdx >= 3;
          final bool isAksesuarFinished = order.isAksesuarCompleted || stageIdx > 4;
          final bool isAksesuarActive = stageIdx == 4;

          final bool isBaskiActive = stageIdx == 5;
          final bool isBaskiDone = order.isBaskiCompleted;
          final bool isBaskiSkipped = !order.isBaskiCompleted && stageIdx > 5;

          final bool isSevkiyatFinished = stageIdx > 11;
          final bool isSevkiyatActive = stageIdx >= 4 && stageIdx <= 11;

          final bool isFasonFinished = stageIdx > 11;
          final bool isFasonActive = stageIdx >= 6 && stageIdx <= 11;

          final bool isUtuFinished = stageIdx == 14;
          final bool isUtuActive = stageIdx == 12 || stageIdx == 13;

          final bool isDepoFinished = stageIdx == 14;

          String baskiStatusText;
          Color baskiStatusBg;
          Color baskiStatusTextColor;

          if (isBaskiActive) {
            baskiStatusText = '🔄 Baskı/Nakışta';
            baskiStatusBg = const Color(0xFFFEF3C7);
            baskiStatusTextColor = const Color(0xFF92400E);
          } else if (isBaskiDone) {
            baskiStatusText = '✔️ Tamamlandı';
            baskiStatusBg = const Color(0xFFD1FAE5);
            baskiStatusTextColor = const Color(0xFF065F46);
          } else if (isBaskiSkipped) {
            baskiStatusText = '⚪ İşlem Yapılmadı';
            baskiStatusBg = const Color(0xFFE5E7EB);
            baskiStatusTextColor = const Color(0xFF374151);
          } else {
            baskiStatusText = '⚪ Bekliyor';
            baskiStatusBg = const Color(0xFFE5E7EB);
            baskiStatusTextColor = const Color(0xFF374151);
          }

          String genelDurumText;
          Color genelDurumBg;
          Color genelDurumTextColor;

          if (isDepoFinished) {
            if (isBaskiSkipped) {
              genelDurumText = '⚠️ Bitti ❗';
              genelDurumBg = const Color(0xFFFEE2E2);
              genelDurumTextColor = const Color(0xFF991B1B);
            } else {
              genelDurumText = '✔️ Bitti';
              genelDurumBg = const Color(0xFFD1FAE5);
              genelDurumTextColor = const Color(0xFF065F46);
            }
          } else {
            if (order.priority == OrderPriority.urgent) {
              genelDurumText = '🔥🔥 Acil';
              genelDurumBg = const Color(0xFFFEF3C7);
              genelDurumTextColor = const Color(0xFF92400E);
            } else {
              genelDurumText = '🔄 Üretimde';
              genelDurumBg = const Color(0xFFE0F2FE);
              genelDurumTextColor = const Color(0xFF0369A1);
            }
          }

          return DataRow(
            onSelectChanged: null,
            cells: [
              DataCell(
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(order.orderNo, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: Colors.black)),
                      if (order.colorVariants.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        ...order.colorVariants.map((v) => Text(
                          v.modelCode.isNotEmpty ? '• ${v.modelCode}' : '• -',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 10, color: Color(0xFF1E3A8A)),
                        )),
                      ],
                    ],
                  ),
                ),
              ),
              DataCell(
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (order.imagePath != null && order.imagePath!.isNotEmpty) ...[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: SizedBox(
                                width: 26,
                                height: 26,
                                child: ModelImageWidget(imagePath: order.imagePath, fit: BoxFit.cover),
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            order.modelName.isNotEmpty ? order.modelName : 'Sevimli Ayıcık Tulum',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black),
                          ),
                        ],
                      ),
                      if (order.colorVariants.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        ...order.colorVariants.map((v) => Text(
                          '🎨 ${v.colorName}',
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.black87),
                        )),
                      ],
                    ],
                  ),
                ),
              ),
              DataCell(
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: order.colorVariants.isNotEmpty
                        ? order.colorVariants.map((v) => Text(v.asorti, style: const TextStyle(fontSize: 10, color: Colors.black87))).toList()
                        : [Text(order.asortiInfo, style: const TextStyle(fontSize: 11, color: Colors.black))],
                  ),
                ),
              ),
              DataCell(
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('${order.totalQuantity} ad Toplam', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: Colors.black)),
                      if (order.colorVariants.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        ...order.colorVariants.map((v) => Text(
                          '📦 ${v.quantity} ad (${v.topCount} top)',
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.black87),
                        )),
                      ],
                    ],
                  ),
                ),
              ),
              DataCell(_buildStatusPill(
                isKesimFinished ? '✔️ Tamamlandı' : '🔄 Devam Ediyor',
                color: isKesimFinished ? const Color(0xFFD1FAE5) : const Color(0xFFFEF3C7),
                textColor: isKesimFinished ? const Color(0xFF065F46) : const Color(0xFF92400E),
              )),
              DataCell(_buildStatusPill(
                isAksesuarFinished ? '✔️ Tamamlandı' : (isAksesuarActive ? '🔄 Aksesuarda' : '⚪ Bekliyor'),
                color: isAksesuarFinished
                    ? const Color(0xFFD1FAE5)
                    : (isAksesuarActive ? const Color(0xFFFEF3C7) : const Color(0xFFE5E7EB)),
                textColor: isAksesuarFinished
                    ? const Color(0xFF065F46)
                    : (isAksesuarActive ? const Color(0xFF92400E) : const Color(0xFF374151)),
              )),
              DataCell(_buildStatusPill(
                baskiStatusText,
                color: baskiStatusBg,
                textColor: baskiStatusTextColor,
              )),
              DataCell(_buildStatusPill(
                isSevkiyatFinished ? '✔️ Tamamlandı' : (isSevkiyatActive ? '🔄 Sevkiyatta' : '⚪ Bekliyor'),
                color: isSevkiyatFinished
                    ? const Color(0xFFD1FAE5)
                    : (isSevkiyatActive ? const Color(0xFFFEF3C7) : const Color(0xFFE5E7EB)),
                textColor: isSevkiyatFinished
                    ? const Color(0xFF065F46)
                    : (isSevkiyatActive ? const Color(0xFF92400E) : const Color(0xFF374151)),
              )),
              DataCell(_buildStatusPill(
                isFasonFinished ? '✔️ Tamamlandı' : (isFasonActive ? '🔄 $stageTitle' : '⚪ Bekliyor'),
                color: isFasonFinished
                    ? const Color(0xFFD1FAE5)
                    : (isFasonActive ? const Color(0xFFFEF3C7) : const Color(0xFFE5E7EB)),
                textColor: isFasonFinished
                    ? const Color(0xFF065F46)
                    : (isFasonActive ? const Color(0xFF92400E) : const Color(0xFF374151)),
              )),
              DataCell(_buildStatusPill(
                isUtuFinished ? '✔️ Tamamlandı' : (isUtuActive ? '🔄 $stageTitle' : '⚪ Bekliyor'),
                color: isUtuFinished
                    ? const Color(0xFFD1FAE5)
                    : (isUtuActive ? const Color(0xFFFEF3C7) : const Color(0xFFE5E7EB)),
                textColor: isUtuFinished
                    ? const Color(0xFF065F46)
                    : (isUtuActive ? const Color(0xFF92400E) : const Color(0xFF374151)),
              )),
              DataCell(_buildStatusPill(
                isDepoFinished ? '✔️ Depoda / Bitti' : '⚪ Bekliyor',
                color: isDepoFinished ? const Color(0xFFD1FAE5) : const Color(0xFFE5E7EB),
                textColor: isDepoFinished ? const Color(0xFF065F46) : const Color(0xFF374151),
              )),
              DataCell(Text(dateFormat.format(order.orderDate), style: const TextStyle(color: Colors.black, fontSize: 11))),
              DataCell(_buildStatusPill(
                genelDurumText,
                color: genelDurumBg,
                textColor: genelDurumTextColor,
              )),
            ],
          );
        }),
        ...List.generate(
          emptyRowsNeeded,
          (index) => DataRow(
            cells: [
              DataCell(Text('-', style: TextStyle(color: Colors.black54, fontSize: 11))),
              DataCell(Text('-', style: TextStyle(color: Colors.black54, fontSize: 11))),
              DataCell(Text('-', style: TextStyle(color: Colors.black54, fontSize: 11))),
              DataCell(Text('-', style: TextStyle(color: Colors.black54, fontSize: 11))),
              DataCell(Text('-', style: TextStyle(color: Colors.black54, fontSize: 11))),
              DataCell(Text('-', style: TextStyle(color: Colors.black54, fontSize: 11))),
              DataCell(Text('-', style: TextStyle(color: Colors.black54, fontSize: 11))),
              DataCell(Text('-', style: TextStyle(color: Colors.black54, fontSize: 11))),
              DataCell(Text('-', style: TextStyle(color: Colors.black54, fontSize: 11))),
              DataCell(Text('-', style: TextStyle(color: Colors.black54, fontSize: 11))),
              DataCell(Text('-', style: TextStyle(color: Colors.black54, fontSize: 11))),
              DataCell(Text('-', style: TextStyle(color: Colors.black54, fontSize: 11))),
              DataCell(Text('-', style: TextStyle(color: Colors.black54, fontSize: 11))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusPill(String label, {required Color color, required Color textColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}
