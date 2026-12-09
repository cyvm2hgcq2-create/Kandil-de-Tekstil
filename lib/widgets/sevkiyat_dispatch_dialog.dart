import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/production_order.dart';
import '../providers/production_provider.dart';
import '../theme/app_theme.dart';

class SevkiyatDispatchDialog extends StatefulWidget {
  final ProductionOrder order;

  const SevkiyatDispatchDialog({super.key, required this.order});

  @override
  State<SevkiyatDispatchDialog> createState() => _SevkiyatDispatchDialogState();
}

class _SevkiyatDispatchDialogState extends State<SevkiyatDispatchDialog> {
  String? _selectedFasonStageId;
  String? _selectedUtuStageId;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<ProductionProvider>(context, listen: false);
    final fasonStages = provider.stages.where((s) => ['stage_7', 'stage_8', 'stage_9', 'stage_10', 'stage_11', 'stage_12'].contains(s.id)).toList();
    final utuStages = provider.stages.where((s) => ['stage_13', 'stage_14'].contains(s.id)).toList();

    _selectedFasonStageId = widget.order.assignedFasonWorkshop ?? (fasonStages.isNotEmpty ? fasonStages.first.id : 'stage_7');
    _selectedUtuStageId = widget.order.assignedUtuPaket ?? (utuStages.isNotEmpty ? utuStages.first.id : 'stage_13');
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProductionProvider>(context);
    final fasonStages = provider.stages.where((s) => ['stage_7', 'stage_8', 'stage_9', 'stage_10', 'stage_11', 'stage_12'].contains(s.id)).toList();
    final utuStages = provider.stages.where((s) => ['stage_13', 'stage_14'].contains(s.id)).toList();

    return CupertinoAlertDialog(
      title: const Text('Sevkiyat & Fason Yönlendirme 🚚'),
      content: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sipariş No: ${widget.order.orderNo}',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textMain(context)),
            ),
            const SizedBox(height: 12),
            const Text('1. Gönderilecek Fason Atölyesi:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.separator(context)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedFasonStageId,
                  isExpanded: true,
                  items: fasonStages.map((stage) {
                    return DropdownMenuItem(
                      value: stage.id,
                      child: Text(stage.title, style: const TextStyle(fontSize: 13)),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedFasonStageId = val);
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text('2. Fasondan Sonra Döneceği Ütü-Paket:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.separator(context)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedUtuStageId,
                  isExpanded: true,
                  items: utuStages.map((stage) {
                    return DropdownMenuItem(
                      value: stage.id,
                      child: Text(stage.title, style: const TextStyle(fontSize: 13)),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedUtuStageId = val);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        CupertinoDialogAction(
          child: const Text('Vazgeç'),
          onPressed: () => Navigator.pop(context),
        ),
        CupertinoDialogAction(
          isDefaultAction: true,
          onPressed: () {
            if (_selectedFasonStageId != null && _selectedUtuStageId != null) {
              provider.dispatchOrderToFason(
                widget.order.id,
                _selectedFasonStageId!,
                _selectedUtuStageId!,
              );
            }
            Navigator.pop(context);
          },
          child: const Text('Fasona Gönder'),
        ),
      ],
    );
  }
}
