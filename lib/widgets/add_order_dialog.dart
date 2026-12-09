import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import '../models/production_order.dart';
import '../models/checklist_item.dart';
import '../providers/production_provider.dart';
import '../theme/app_theme.dart';
import 'model_image_widget.dart';

class VariantRowHolder {
  final String id;
  final TextEditingController modelCodeController;
  final TextEditingController quantityController;
  final TextEditingController topCountController;
  final FocusNode modelCodeFocus;
  final FocusNode quantityFocus;
  final FocusNode topCountFocus;
  String colorName;
  String asorti;

  VariantRowHolder({
    required this.id,
    String modelCode = '',
    this.colorName = 'SİYAH',
    int quantity = 0,
    String topCount = '',
    this.asorti = '80-86-92-98',
  })  : modelCodeController = TextEditingController(text: modelCode),
        quantityController = TextEditingController(text: quantity > 0 ? quantity.toString() : ''),
        topCountController = TextEditingController(text: topCount),
        modelCodeFocus = FocusNode(),
        quantityFocus = FocusNode(),
        topCountFocus = FocusNode();

  void dispose() {
    modelCodeController.dispose();
    quantityController.dispose();
    topCountController.dispose();
    modelCodeFocus.dispose();
    quantityFocus.dispose();
    topCountFocus.dispose();
  }

  ColorVariant toColorVariant() {
    return ColorVariant(
      modelCode: modelCodeController.text.trim(),
      colorName: colorName,
      quantity: int.tryParse(quantityController.text.trim()) ?? 0,
      topCount: topCountController.text.trim(),
      asorti: asorti,
    );
  }
}

class AddOrderDialog extends StatefulWidget {
  final ProductionOrder? orderToEdit;
  final String? initialStageId;
  final String? initialImagePath;

  const AddOrderDialog({
    super.key,
    this.orderToEdit,
    this.initialStageId,
    this.initialImagePath,
  });

  @override
  State<AddOrderDialog> createState() => _AddOrderDialogState();
}

class _AddOrderDialogState extends State<AddOrderDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _orderNoController;
  late TextEditingController _fabricController;
  late TextEditingController _notesController;

  String? _imagePath;
  Set<String> _includedDepartments = {};
  DateTime _orderDate = DateTime.now();
  bool _hasAttemptedSave = false;

  static const List<String> _departmentNames = [
    'Ünaldı Masa',
    'Gazikent Masa',
    'Aksesuar',
    'Baskı / Nakış',
    'Sevkiyat / Fason',
    'Ütü / Paket',
    'Ürün / Depo',
  ];

  List<String> _getStageIdsForDepartment(String department) {
    switch (department) {
      case 'Ünaldı Masa':
        return ['stage_1', 'stage_2'];
      case 'Gazikent Masa':
        return ['stage_3'];
      case 'Aksesuar':
        return ['stage_5'];
      case 'Baskı / Nakış':
        return ['stage_6'];
      case 'Sevkiyat / Fason':
        return ['stage_7', 'stage_8', 'stage_9', 'stage_10', 'stage_11', 'stage_12'];
      case 'Ütü / Paket':
        return ['stage_13', 'stage_14'];
      case 'Ürün / Depo':
        return ['stage_15'];
      default:
        return [];
    }
  }

  List<VariantRowHolder> _variantHolders = [];

  final List<String> _colorOptions = [
    'SİYAH',
    'BEYAZ',
    'LACİVERT',
    'GRİ',
    'KIRMIZI',
    'BEJ',
    'HÂKİ',
    'PUDRA',
    'MİNT',
    'KEMİK',
  ];

  final List<String> _asortiPresets = [
    '80-86-92-98',
    '1-2-3-4 Yaş',
    '3-4-5-6 Yaş',
    '7-8-9-10 Yaş',
    '11-12-13-14 Yaş',
  ];

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<ProductionProvider>(context, listen: false);

    if (widget.orderToEdit != null) {
      final order = widget.orderToEdit!;
      _orderNoController = TextEditingController(text: order.orderNo);
      _fabricController = TextEditingController(text: order.fabricInfo);
      _notesController = TextEditingController(text: order.notes);
      _imagePath = order.imagePath ?? widget.initialImagePath;
      _orderDate = order.orderDate;

      _includedDepartments = _departmentNames.where((dept) {
        final deptStageIds = _getStageIdsForDepartment(dept);
        final isExcluded = deptStageIds.isNotEmpty && deptStageIds.every((id) => order.excludedStageIds.contains(id));
        return !isExcluded;
      }).toSet();

      if (_includedDepartments.isEmpty) {
        _includedDepartments = _departmentNames.toSet();
      }

      if (order.colorVariants.isNotEmpty) {
        _variantHolders = order.colorVariants.asMap().entries.map((e) {
          final idx = e.key;
          final v = e.value;
          return VariantRowHolder(
            id: '${DateTime.now().millisecondsSinceEpoch}_$idx',
            modelCode: v.modelCode,
            colorName: v.colorName,
            quantity: v.quantity,
            topCount: v.topCount,
            asorti: v.asorti,
          );
        }).toList();
      } else {
        _variantHolders = [
          VariantRowHolder(
            id: '${DateTime.now().millisecondsSinceEpoch}_0',
            modelCode: order.modelCode,
            colorName: order.colors.isNotEmpty ? order.colors.first : 'SİYAH',
            quantity: order.totalQuantity,
            topCount: '',
            asorti: order.asortiInfo.isNotEmpty ? order.asortiInfo : '80-86-92-98',
          )
        ];
      }
    } else {
      _imagePath = widget.initialImagePath;

      final autoCodeNumber = provider.allOrders.length + 1001;
      _orderNoController = TextEditingController(text: 'KND26$autoCodeNumber');
      _fabricController = TextEditingController();
      _notesController = TextEditingController();

      _includedDepartments = _departmentNames.toSet();

      _variantHolders = [
        VariantRowHolder(
          id: '${DateTime.now().millisecondsSinceEpoch}_0',
          modelCode: '',
          colorName: 'SİYAH',
          quantity: 0,
          topCount: '',
          asorti: '80-86-92-98',
        )
      ];
    }
  }

  @override
  void dispose() {
    _orderNoController.dispose();
    _fabricController.dispose();
    _notesController.dispose();
    for (final holder in _variantHolders) {
      holder.dispose();
    }
    super.dispose();
  }

  int get _calculatedTotalQuantity {
    return _variantHolders.fold(0, (sum, item) {
      final qty = int.tryParse(item.quantityController.text.trim()) ?? 0;
      return sum + qty;
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1000,
      );

      if (image != null) {
        final bytes = await image.readAsBytes();
        final base64Str = base64Encode(bytes);
        setState(() {
          _imagePath = 'data:image/jpeg;base64,$base64Str';
        });
      }
    } catch (e) {
      debugPrint('Resim seçme hatası: $e');
    }
  }

  void _showImageSourcePicker(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (BuildContext ctx) {
        return CupertinoActionSheet(
          title: const Text('Model Fotoğrafı Ekle'),
          actions: [
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.of(ctx).pop();
                _pickImage(ImageSource.camera);
              },
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(CupertinoIcons.camera, size: 20),
                  SizedBox(width: 8),
                  Text('Kamera ile Çek (Anlık)'),
                ],
              ),
            ),
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.of(ctx).pop();
                _pickImage(ImageSource.gallery);
              },
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(CupertinoIcons.photo, size: 20),
                  SizedBox(width: 8),
                  Text('Galeri / Cihazdan Seç'),
                ],
              ),
            ),
            if (_imagePath != null)
              CupertinoActionSheetAction(
                isDestructiveAction: true,
                onPressed: () {
                  Navigator.of(ctx).pop();
                  setState(() => _imagePath = null);
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(CupertinoIcons.trash, size: 20, color: CupertinoColors.systemRed),
                    SizedBox(width: 8),
                    Text('Fotoğrafı Kaldır'),
                  ],
                ),
              ),
          ],
          cancelButton: CupertinoActionSheetAction(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Vazgeç'),
          ),
        );
      },
    );
  }

  void _addVariantRow() {
    setState(() {
      _variantHolders.add(VariantRowHolder(
        id: '${DateTime.now().millisecondsSinceEpoch}_${_variantHolders.length}',
        modelCode: '',
        colorName: _colorOptions.first,
        quantity: 0,
        topCount: '',
        asorti: _asortiPresets.first,
      ));
    });
  }

  void _removeVariantRow(int index) {
    setState(() {
      final removed = _variantHolders.removeAt(index);
      removed.dispose();
    });
  }

  void _showCustomAsortiDialog(VariantRowHolder holder) {
    final controller = TextEditingController(text: holder.asorti);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardBg(context),
        title: Text('Özel Asorti Yazın', style: TextStyle(color: AppTheme.textMain(context))),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Örn: 74-80-86'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () {
              final val = controller.text.trim();
              if (val.isNotEmpty) {
                setState(() {
                  holder.asorti = val;
                });
              }
              Navigator.of(ctx).pop();
            },
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 24),
      backgroundColor: AppTheme.cardBg(context),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 720, maxHeight: 720),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Modal Header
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
                      'Yeni İmalat Fişi',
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

            // Modal Body
            Flexible(
              child: _buildFormContent(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormContent(BuildContext context) {
    final dateFormat = DateFormat('dd.MM.yyyy HH:mm');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Excel-like Form UI
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.separator(context), width: 1.5),
                borderRadius: BorderRadius.circular(8),
                color: AppTheme.cardBg(context),
              ),
              child: Column(
                children: [
                  // 1st Row: SİPARİŞ NO | TARİH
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
                              TextFormField(
                                controller: _orderNoController,
                                validator: (val) => val == null || val.trim().isEmpty ? 'Sipariş No gerekli' : null,
                                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppTheme.textMain(context)),
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.zero,
                                ),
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
                              InkWell(
                                onTap: () async {
                                  final picked = await showDatePicker(
                                    context: context,
                                    initialDate: _orderDate,
                                    firstDate: DateTime(2020),
                                    lastDate: DateTime(2030),
                                  );
                                  if (picked != null) {
                                    setState(() {
                                      _orderDate = DateTime(
                                        picked.year,
                                        picked.month,
                                        picked.day,
                                        _orderDate.hour,
                                        _orderDate.minute,
                                      );
                                    });
                                  }
                                },
                                child: Text(
                                  dateFormat.format(_orderDate),
                                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppTheme.naturalBlue),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Divider(height: 1, thickness: 1.5, color: AppTheme.separator(context)),

                  // 2nd Row: Table Headers (MODEL KODU: 5, ADET: 3, RENK: 5, TOP: 3, ASORTİ: 7, SİL: 3)
                  Container(
                    color: AppTheme.fill(context),
                    child: Row(
                      children: [
                        _buildHeaderCell('MODEL KODU', flex: 5),
                        _buildHeaderCell('ADET', flex: 3),
                        _buildHeaderCell('RENK', flex: 5),
                        _buildHeaderCell('TOP', flex: 3),
                        _buildHeaderCell('ASORTİ', flex: 7),
                        _buildHeaderCell('SİL', flex: 3, isLast: true),
                      ],
                    ),
                  ),
                  Divider(height: 1, thickness: 1.5, color: AppTheme.separator(context)),

                  // 3rd Row: Table Rows (Dynamic Controlled Rows)
                  ..._variantHolders.asMap().entries.map((entry) {
                    final index = entry.key;
                    final holder = entry.value;

                    return Column(
                      key: ValueKey('row_column_${holder.id}'),
                      children: [
                        Row(
                          children: [
                            // Model Kodu
                            _buildControlledInputCell(
                              key: ValueKey('code_${holder.id}'),
                              controller: holder.modelCodeController,
                              focusNode: holder.modelCodeFocus,
                              onChanged: (_) {},
                              flex: 5,
                              keyboardType: TextInputType.number,
                            ),
                            // Adet
                            _buildControlledInputCell(
                              key: ValueKey('qty_${holder.id}'),
                              controller: holder.quantityController,
                              focusNode: holder.quantityFocus,
                              onChanged: (_) {
                                setState(() {}); // Re-calculate total
                              },
                              flex: 3,
                              keyboardType: TextInputType.number,
                            ),
                            // Renk Seçici
                            _buildColorDropdownCell(
                              initialValue: holder.colorName,
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() {
                                    holder.colorName = val;
                                  });
                                }
                              },
                              flex: 5,
                            ),
                            // Top Sayısı
                            _buildControlledInputCell(
                              key: ValueKey('top_${holder.id}'),
                              controller: holder.topCountController,
                              focusNode: holder.topCountFocus,
                              onChanged: (_) {},
                              flex: 3,
                              keyboardType: TextInputType.number,
                            ),
                            // Asorti Seçici
                            _buildAsortiCell(
                              holder: holder,
                              flex: 7,
                            ),
                            Expanded(
                              flex: 3,
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                icon: const Icon(CupertinoIcons.minus_circle_fill, color: Colors.red, size: 20),
                                onPressed: () => _removeVariantRow(index),
                              ),
                            ),
                          ],
                        ),
                        Divider(height: 1, thickness: 1, color: AppTheme.separator(context)),
                      ],
                    );
                  }),

                  // Add Row Button
                  InkWell(
                    onTap: _addVariantRow,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      color: AppTheme.fill(context),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(CupertinoIcons.add_circled, size: 16, color: AppTheme.textMain(context)),
                          const SizedBox(width: 8),
                          Text('Yeni Satır Ekle', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textMain(context))),
                        ],
                      ),
                    ),
                  ),

                  // Kumaş Alanı
                  Divider(height: 1, thickness: 1.5, color: AppTheme.separator(context)),
                  Container(
                    padding: const EdgeInsets.all(10),
                    width: double.infinity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('KUMAŞ', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textMuted(context))),
                        const SizedBox(height: 2),
                        TextFormField(
                          controller: _fabricController,
                          style: TextStyle(fontSize: 13, color: AppTheme.textMain(context)),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                            hintText: 'Kumaş türü girin (örn: Ribana Kaşkorse)',
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Açıklama / Notlar
                  Divider(height: 1, thickness: 1.5, color: AppTheme.separator(context)),
                  Container(
                    padding: const EdgeInsets.all(10),
                    width: double.infinity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('AÇIKLAMA / NOTLAR', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textMuted(context))),
                        const SizedBox(height: 4),
                        TextFormField(
                          controller: _notesController,
                          maxLines: 2,
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.textMain(context)),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                            hintText: 'Ek açıklamalar yazın...',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Bölüm Seçimleri (GridView)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.separator(context), width: 1.5),
                borderRadius: BorderRadius.circular(8),
                color: AppTheme.cardBg(context),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'İlgili Üretim Bölümleri ve Fotoğraf',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.textMain(context)),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          setState(() {
                            if (_includedDepartments.length == _departmentNames.length) {
                              _includedDepartments.clear();
                            } else {
                              _includedDepartments = _departmentNames.toSet();
                            }
                          });
                        },
                        icon: Icon(
                          _includedDepartments.length == _departmentNames.length
                              ? CupertinoIcons.checkmark_square_fill
                              : CupertinoIcons.square,
                          size: 15,
                          color: AppTheme.naturalBlue,
                        ),
                        label: Text(
                          _includedDepartments.length == _departmentNames.length ? 'Tümünü Kaldır' : 'Tümünü Seç',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.naturalBlue),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 4.2,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 4,
                    ),
                    itemCount: _departmentNames.length + 1,
                    itemBuilder: (context, index) {
                      if (index == _departmentNames.length) {
                        final hasPic = _imagePath != null && _imagePath!.isNotEmpty;
                        return OutlinedButton.icon(
                          onPressed: () => _showImageSourcePicker(context),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.naturalBlue,
                            side: BorderSide(
                              color: hasPic ? Colors.green : AppTheme.naturalBlue.withValues(alpha: 0.5),
                              width: 1,
                            ),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
                          ),
                          icon: Icon(
                            hasPic ? CupertinoIcons.photo_fill : CupertinoIcons.camera_fill,
                            size: 14,
                            color: hasPic ? Colors.green : AppTheme.naturalBlue,
                          ),
                          label: Text(
                            hasPic ? 'Fotoğraf Eklendi' : 'Fotoğraf Ekle',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                              color: hasPic ? Colors.green : AppTheme.naturalBlue,
                            ),
                          ),
                        );
                      }

                      final deptName = _departmentNames[index];
                      final isChecked = _includedDepartments.contains(deptName);
                      return InkWell(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            if (isChecked) {
                              if (_includedDepartments.length > 1) {
                                _includedDepartments.remove(deptName);
                              }
                            } else {
                              _includedDepartments.add(deptName);
                            }
                          });
                        },
                        borderRadius: BorderRadius.circular(6),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 22,
                              height: 22,
                              child: Checkbox(
                                value: isChecked,
                                activeColor: AppTheme.naturalBlue,
                                checkColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                onChanged: (bool? val) {
                                  HapticFeedback.selectionClick();
                                  setState(() {
                                    if (val == true) {
                                      _includedDepartments.add(deptName);
                                    } else {
                                      if (_includedDepartments.length > 1) {
                                        _includedDepartments.remove(deptName);
                                      }
                                    }
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                deptName,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isChecked ? FontWeight.w700 : FontWeight.w500,
                                  color: isChecked ? AppTheme.textMain(context) : AppTheme.textMuted(context),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  if (_imagePath != null && _imagePath!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: SizedBox(
                            width: 36,
                            height: 36,
                            child: ModelImageWidget(
                              imagePath: _imagePath,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () => setState(() => _imagePath = null),
                          style: TextButton.styleFrom(foregroundColor: CupertinoColors.systemRed),
                          child: const Text('Fotoğrafı Kaldır', style: TextStyle(fontSize: 11)),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Oval Kaydet Butonu
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.naturalBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: const StadiumBorder(),
                ),
                onPressed: _saveOrder,
                icon: const Icon(Icons.save, size: 18),
                label: const Text('Kaydet', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCell(String text, {required int flex, bool isLast = false}) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        decoration: BoxDecoration(
          border: isLast ? null : Border(right: BorderSide(color: AppTheme.separator(context))),
        ),
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            maxLines: 1,
            softWrap: false,
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textMuted(context)),
          ),
        ),
      ),
    );
  }

  Widget _buildControlledInputCell({
    required Key key,
    required TextEditingController controller,
    required FocusNode focusNode,
    required Function(String) onChanged,
    required int flex,
    TextInputType? keyboardType,
    String? hint,
  }) {
    final bool isEmpty = controller.text.trim().isEmpty;
    final bool showError = _hasAttemptedSave && isEmpty;

    return Expanded(
      flex: flex,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.transparent,
          border: Border(
            right: BorderSide(color: AppTheme.separator(context)),
            bottom: BorderSide.none,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            TextFormField(
              key: key,
              controller: controller,
              focusNode: focusNode,
              onChanged: (val) {
                onChanged(val);
                if (_hasAttemptedSave) {
                  setState(() {});
                }
              },
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Zorunlu';
                }
                return null;
              },
              keyboardType: keyboardType,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textMain(context)),
              decoration: InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                isDense: true,
                filled: false,
                contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                hintText: hint,
                hintStyle: TextStyle(
                  color: AppTheme.textMuted(context),
                  fontSize: 11,
                ),
                errorStyle: const TextStyle(fontSize: 0, height: 0),
              ),
            ),
            if (showError)
              const IgnorePointer(
                child: Center(
                  child: Text(
                    '!',
                    style: TextStyle(
                      color: CupertinoColors.systemRed,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorDropdownCell({
    required String initialValue,
    required Function(String?) onChanged,
    required int flex,
  }) {
    final value = _colorOptions.contains(initialValue) ? initialValue : _colorOptions.first;

    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
        decoration: BoxDecoration(
          border: Border(right: BorderSide(color: AppTheme.separator(context))),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            iconSize: 16,
            dropdownColor: AppTheme.cardBg(context),
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.textMain(context)),
            items: _colorOptions.map((c) {
              return DropdownMenuItem(
                value: c,
                child: Text(c, overflow: TextOverflow.ellipsis),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }

  Widget _buildAsortiCell({
    required VariantRowHolder holder,
    required int flex,
  }) {
    final isPreset = _asortiPresets.contains(holder.asorti);

    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
        decoration: BoxDecoration(
          border: Border(right: BorderSide(color: AppTheme.separator(context))),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: isPreset ? holder.asorti : 'Manuel',
            isExpanded: true,
            iconSize: 16,
            dropdownColor: AppTheme.cardBg(context),
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.textMain(context)),
            items: [
              ..._asortiPresets.map((a) {
                return DropdownMenuItem(
                  value: a,
                  child: Text(a, overflow: TextOverflow.ellipsis),
                );
              }),
              DropdownMenuItem(
                value: 'Manuel',
                child: Text(
                  isPreset ? '✍️ Manuel...' : '✍️ ${holder.asorti}',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppTheme.naturalBlue),
                ),
              ),
            ],
            onChanged: (val) {
              if (val != null) {
                if (val == 'Manuel') {
                  _showCustomAsortiDialog(holder);
                } else {
                  setState(() {
                    holder.asorti = val;
                  });
                }
              }
            },
          ),
        ),
      ),
    );
  }

  void _saveOrder() {
    setState(() {
      _hasAttemptedSave = true;
    });

    if (_formKey.currentState!.validate()) {
      if (_includedDepartments.contains('Ünaldı Masa') && _includedDepartments.contains('Gazikent Masa')) {
        showCupertinoDialog(
          context: context,
          builder: (ctx) => CupertinoAlertDialog(
            title: const Text('Uyarı ⚠️'),
            content: const Text('Ünaldı Masa ile Gazikent Masa aynı anda işaretlenemez.'),
            actions: [
              CupertinoDialogAction(
                isDefaultAction: true,
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Tamam'),
              ),
            ],
          ),
        );
        return;
      }

      final provider = Provider.of<ProductionProvider>(context, listen: false);

      final totalQty = _calculatedTotalQuantity;
      final now = DateTime.now();

      final cleanVariants = _variantHolders.map((h) => h.toColorVariant()).where((v) => v.colorName.trim().isNotEmpty || v.quantity > 0).toList();

      final List<String> excludedStageIds = [];
      for (final dept in _departmentNames) {
        if (!_includedDepartments.contains(dept)) {
          excludedStageIds.addAll(_getStageIdsForDepartment(dept));
        }
      }

      String initialStageId = 'stage_1';
      for (final dept in _departmentNames) {
        if (_includedDepartments.contains(dept)) {
          final deptStageIds = _getStageIdsForDepartment(dept);
          if (deptStageIds.isNotEmpty) {
            initialStageId = deptStageIds.first;
            break;
          }
        }
      }

      if (widget.orderToEdit != null) {
        final currentStageId = widget.orderToEdit!.stageId;
        final finalStageId = excludedStageIds.contains(currentStageId) ? initialStageId : currentStageId;

        final updated = widget.orderToEdit!.copyWith(
          orderNo: _orderNoController.text.trim(),
          orderDate: _orderDate,
          colorVariants: cleanVariants,
          excludedStageIds: excludedStageIds,
          modelCode: cleanVariants.isNotEmpty ? cleanVariants.first.modelCode : _orderNoController.text.trim(),
          modelName: cleanVariants.isNotEmpty ? cleanVariants.first.colorName : 'Yeni Model',
          stageId: finalStageId,
          totalQuantity: totalQty,
          colors: cleanVariants.map((e) => e.colorName).where((e) => e.isNotEmpty).toList(),
          fabricInfo: _fabricController.text.trim(),
          asortiInfo: cleanVariants.isNotEmpty ? cleanVariants.first.asorti : '',
          notes: _notesController.text.trim(),
          imagePath: _imagePath,
          updatedAt: now,
        );
        provider.updateOrder(updated);
      } else {
        final newOrder = ProductionOrder(
          id: 'ord_${now.millisecondsSinceEpoch}',
          orderNo: _orderNoController.text.trim(),
          orderDate: _orderDate,
          colorVariants: cleanVariants,
          excludedStageIds: excludedStageIds,

          modelCode: cleanVariants.isNotEmpty ? cleanVariants.first.modelCode : _orderNoController.text.trim(),
          modelName: cleanVariants.isNotEmpty ? cleanVariants.first.colorName : 'Yeni Model',
          category: 'Üretim Tablosu',
          stageId: initialStageId,
          totalQuantity: totalQty,
          colors: cleanVariants.map((e) => e.colorName).where((e) => e.isNotEmpty).toList(),
          fabricInfo: _fabricController.text.trim(),
          asortiInfo: cleanVariants.isNotEmpty ? cleanVariants.first.asorti : '',
          atelier: '-',
          notes: _notesController.text.trim(),

          createdAt: now,
          updatedAt: now,
          imagePath: _imagePath,
          coverColorHex: 'FF4F46E5',
        );

        provider.addOrder(newOrder);
      }
      Navigator.of(context).pop();
    }
  }
}
