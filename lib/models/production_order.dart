import 'package:flutter/material.dart';
import 'checklist_item.dart';

enum OrderPriority {
  low('Düşük', Colors.grey, Icons.arrow_downward),
  normal('Normal', Colors.blue, Icons.horizontal_rule),
  high('Yüksek', Colors.orange, Icons.arrow_upward),
  urgent('Acil 🔥', Colors.red, Icons.priority_high);

  final String label;
  final Color color;
  final IconData icon;

  const OrderPriority(this.label, this.color, this.icon);
}

class ColorVariant {
  String modelCode; // Tablodaki MODEL KODU alanı
  String colorName; // Tablodaki RENK alanı
  int quantity;     // Tablodaki ADET alanı
  String topCount;  // Tablodaki TOP alanı
  String asorti;    // Tablodaki ASORTİ alanı (örn: 80-86-92-98)

  ColorVariant({
    this.modelCode = '',
    required this.colorName,
    required this.quantity,
    required this.topCount,
    this.asorti = '80-86-92-98',
  });

  Map<String, dynamic> toJson() => {
        'modelCode': modelCode,
        'colorName': colorName,
        'quantity': quantity,
        'topCount': topCount,
        'asorti': asorti,
      };

  factory ColorVariant.fromJson(Map<String, dynamic> json) => ColorVariant(
        modelCode: json['modelCode'] ?? '',
        colorName: json['colorName'] ?? '',
        quantity: json['quantity'] ?? 0,
        topCount: json['topCount'] ?? '',
        asorti: json['asorti'] ?? '80-86-92-98',
      );
}

class ProductionOrder {
  final String id;
  String orderNo; // Sipariş No (örn: KND26001)
  DateTime orderDate; // Tarih (örn: 25.10.2026 15:39)

  String stageId;
  String fabricInfo; // Kumaş bilgisi
  String asortiInfo; // Asorti grubu bilgisi (örn: 80-86-92-98)

  List<ColorVariant> colorVariants; // Tablo verileri (Model, Adet, Renk, Top, Asorti)
  List<String> excludedStageIds;    // Yönetici tarafından iptal edilen/atlanacak aşama ID'leri

  bool isCuttingCompleted;  // Kesimhane onayı alındı mı?
  bool isAksesuarCompleted; // Aksesuar onayı alındı mı?
  bool isBaskiCompleted;    // Baskı/Nakış işlemi yapıldı mı?
  bool isDepoCompleted;     // Ürün Depo teslim onayı alındı mı?
  String depoNotes;         // Ürün Depo kontrol/eksik bildirimi notları
  String? assignedFasonWorkshop; // Atanan fason atölyesi
  String? assignedUtuPaket;    // Fasondan sonra döneceği ütü paket
  bool isFasonReceived;     // Fasondan teslim alındı mı?

  // Geriye dönük uyumluluk alanları
  String modelCode;
  String modelName;
  String category;
  int totalQuantity;
  Map<String, int> sizeBreakdown;
  List<String> colors;
  String atelier;
  OrderPriority priority;
  DateTime startDate;
  DateTime targetDeliveryDate;
  List<ChecklistItem> checklist;
  String notes;
  String? coverColorHex;
  String? imagePath;
  bool isImageOnly;
  DateTime createdAt;
  DateTime updatedAt;

  ProductionOrder({
    required this.id,
    required this.orderNo,
    required this.orderDate,
    required this.colorVariants,
    this.excludedStageIds = const [],

    this.isCuttingCompleted = false,
    this.isAksesuarCompleted = false,
    this.isBaskiCompleted = false,
    this.isDepoCompleted = false,
    this.depoNotes = '',
    this.assignedFasonWorkshop,
    this.assignedUtuPaket,
    this.isFasonReceived = false,

    // Geri Uyumluluk Defaultları
    this.modelCode = '',
    this.modelName = '',
    this.category = '',
    required this.stageId,
    this.totalQuantity = 0,
    this.sizeBreakdown = const {},
    this.colors = const [],
    required this.fabricInfo,
    this.asortiInfo = '80 - 86 - 92 - 98',
    this.atelier = '',
    this.priority = OrderPriority.normal,
    DateTime? startDate,
    DateTime? targetDeliveryDate,
    this.checklist = const [],
    this.notes = '',
    this.coverColorHex,
    this.imagePath,
    this.isImageOnly = false,
    required this.createdAt,
    required this.updatedAt,
  }) :
    startDate = startDate ?? DateTime.now(),
    targetDeliveryDate = targetDeliveryDate ?? DateTime.now().add(const Duration(days: 14));

  int get completedChecklistCount =>
      checklist.where((item) => item.isCompleted).length;

  double get checklistProgress =>
      checklist.isEmpty ? 0.0 : completedChecklistCount / checklist.length;

  bool get isDelayed =>
      DateTime.now().isAfter(targetDeliveryDate) && stageId != 'stage_7';

  int get remainingDays =>
      targetDeliveryDate.difference(DateTime.now()).inDays;

  ProductionOrder copyWith({
    String? id,
    String? orderNo,
    DateTime? orderDate,
    List<ColorVariant>? colorVariants,
    List<String>? excludedStageIds,
    bool? isCuttingCompleted,
    bool? isAksesuarCompleted,
    bool? isBaskiCompleted,
    bool? isDepoCompleted,
    String? depoNotes,
    String? assignedFasonWorkshop,
    String? assignedUtuPaket,
    bool? isFasonReceived,

    String? modelCode,
    String? modelName,
    String? category,
    String? stageId,
    int? totalQuantity,
    Map<String, int>? sizeBreakdown,
    List<String>? colors,
    String? fabricInfo,
    String? asortiInfo,
    String? atelier,
    OrderPriority? priority,
    DateTime? startDate,
    DateTime? targetDeliveryDate,
    List<ChecklistItem>? checklist,
    String? notes,
    String? coverColorHex,
    String? imagePath,
    bool? isImageOnly,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProductionOrder(
      id: id ?? this.id,
      orderNo: orderNo ?? this.orderNo,
      orderDate: orderDate ?? this.orderDate,
      colorVariants: colorVariants ?? List.from(this.colorVariants),
      excludedStageIds: excludedStageIds ?? List.from(this.excludedStageIds),
      isCuttingCompleted: isCuttingCompleted ?? this.isCuttingCompleted,
      isAksesuarCompleted: isAksesuarCompleted ?? this.isAksesuarCompleted,
      isBaskiCompleted: isBaskiCompleted ?? this.isBaskiCompleted,
      isDepoCompleted: isDepoCompleted ?? this.isDepoCompleted,
      depoNotes: depoNotes ?? this.depoNotes,
      assignedFasonWorkshop: assignedFasonWorkshop ?? this.assignedFasonWorkshop,
      assignedUtuPaket: assignedUtuPaket ?? this.assignedUtuPaket,
      isFasonReceived: isFasonReceived ?? this.isFasonReceived,

      modelCode: modelCode ?? this.modelCode,
      modelName: modelName ?? this.modelName,
      category: category ?? this.category,
      stageId: stageId ?? this.stageId,
      totalQuantity: totalQuantity ?? this.totalQuantity,
      sizeBreakdown: sizeBreakdown ?? Map.from(this.sizeBreakdown),
      colors: colors ?? List.from(this.colors),
      fabricInfo: fabricInfo ?? this.fabricInfo,
      asortiInfo: asortiInfo ?? this.asortiInfo,
      atelier: atelier ?? this.atelier,
      priority: priority ?? this.priority,
      startDate: startDate ?? this.startDate,
      targetDeliveryDate: targetDeliveryDate ?? this.targetDeliveryDate,
      checklist: checklist ?? List.from(this.checklist),
      notes: notes ?? this.notes,
      coverColorHex: coverColorHex ?? this.coverColorHex,
      imagePath: imagePath ?? this.imagePath,
      isImageOnly: isImageOnly ?? this.isImageOnly,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
