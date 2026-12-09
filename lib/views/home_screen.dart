import 'dart:convert';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/production_provider.dart';
import '../models/production_order.dart';
import '../models/checklist_item.dart';
import '../theme/app_theme.dart';
import 'kanban_board_view.dart';
import 'dashboard_view.dart';
import 'order_list_table_view.dart';
import 'settings_view.dart';
import '../widgets/add_order_dialog.dart';
import '../widgets/stage_manage_dialog.dart';
import '../widgets/apple_pressable.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final GlobalKey<OrderListTableViewState> _orderListKey = GlobalKey();

  late final List<Widget> _pages = [
    const KanbanBoardView(),
    const DashboardView(),
    OrderListTableView(key: _orderListKey),
    const SettingsView(),
  ];

  Future<void> _quickPhotoCapture() async {
    HapticFeedback.lightImpact();
    try {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
        maxWidth: 1000,
      );

      if (image != null) {
        String formattedPath = '';
        if (kIsWeb) {
          final bytes = await image.readAsBytes();
          final base64Str = base64Encode(bytes);
          final mimeType = image.mimeType ?? 'image/jpeg';
          formattedPath = 'data:$mimeType;base64,$base64Str';
        } else {
          final bytes = await image.readAsBytes();
          final base64Str = base64Encode(bytes);
          formattedPath = 'data:image/jpeg;base64,$base64Str';
        }

        if (!mounted) return;
        _askStageAndCreateImageOrder(context, formattedPath);
      }
    } catch (e) {
      debugPrint('Kamera hatası: $e');
    }
  }

  void _askStageAndCreateImageOrder(BuildContext context, String imagePath) {
    final provider = Provider.of<ProductionProvider>(context, listen: false);
    final stages = provider.stages;

    showCupertinoModalPopup(
      context: context,
      builder: (BuildContext ctx) {
        return CupertinoActionSheet(
          title: const Text('Fotoğraf Hangi Aşamaya Eklensin?'),
          message: const Text('Seçeceğiniz aşamada doğrudan tam boyut görsel kartı oluşturulacaktır.'),
          actions: stages.map((stage) {
            return CupertinoActionSheetAction(
              onPressed: () {
                Navigator.of(ctx).pop();
                _createImageOnlyOrder(provider, stage.id, imagePath);
              },
              child: Text(stage.title),
            );
          }).toList(),
          cancelButton: CupertinoActionSheetAction(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Vazgeç', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        );
      },
    );
  }

  void _createImageOnlyOrder(ProductionProvider provider, String stageId, String imagePath) {
    final now = DateTime.now();
    final autoCodeNumber = provider.allOrders.length + 1001;

    final newOrder = ProductionOrder(
      id: 'img_${now.millisecondsSinceEpoch}',
      orderNo: 'KND26$autoCodeNumber',
      orderDate: now,
      colorVariants: [],
      stageId: stageId,
      modelCode: 'FOTOĞRAF',
      modelName: 'Görsel Fiş',
      category: 'Hızlı Foto',
      totalQuantity: 0,
      colors: [],
      fabricInfo: 'Görsel Belge',
      asortiInfo: '-',
      priority: OrderPriority.normal,
      startDate: now,
      targetDeliveryDate: now.add(const Duration(days: 7)),
      checklist: [
        ChecklistItem(
          id: 'c_${now.millisecondsSinceEpoch}',
          title: 'Anlık fotoğraf çekildi',
          isCompleted: true,
        ),
      ],
      notes: 'Kamera çekimi ile eklendi.',
      imagePath: imagePath,
      isImageOnly: true, // Sadece Görsel Modeli Etiketi
      coverColorHex: 'FF4F46E5',
      createdAt: now,
      updatedAt: now,
    );

    provider.addOrder(newOrder);
  }

  void _showSignOutDialog(BuildContext context, ProductionProvider provider) {
    showCupertinoDialog(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Yönetici Oturumunu Kapat'),
        content: const Text('Yönetici oturumunu kapatmak istediğinize emin misiniz?'),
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

  Widget _buildNavItem(int index, String label, IconData inactiveIcon, IconData activeIcon) {
    final isSelected = _selectedIndex == index;

    return ApplePressable(
      scalePressed: 0.92,
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _selectedIndex = index);
      },
      child: AnimatedScale(
        scale: isSelected ? 1.18 : 1.0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSelected ? activeIcon : inactiveIcon,
                size: 22,
                color: isSelected
                    ? AppTheme.naturalBlue
                    : AppTheme.naturalBlue.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
                  letterSpacing: 0.2, // Optical tracking for small UI label
                  color: isSelected
                      ? AppTheme.naturalBlue
                      : AppTheme.naturalBlue.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // Glassmorphism oval barın arkasına akıcı içerik geçişi
      backgroundColor: AppTheme.scaffoldBg(context),
      appBar: AppBar(
        centerTitle: _selectedIndex != 0, // Panolar dışındaki sekmelerde başlık ORTALANIR
        titleSpacing: 16,
        leadingWidth: _selectedIndex == 2 ? 70 : null,
        leading: _selectedIndex == 2
            ? UnconstrainedBox(
                child: Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: InkWell(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      _orderListKey.currentState?.toggleSelectionMode();
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.naturalBlue, // DOĞAL MAVİ (#1E3A8A)
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Seç',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              )
            : null,
        backgroundColor: Colors.transparent, // Transparan - Üst bar olduğu belli olmaz!
        elevation: 0,
        title: _selectedIndex == 0
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'KANDİL ÇOCUK GİYİM',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.3,
                      fontFamily: '.SF Pro Rounded',
                      color: AppTheme.textMain(context),
                    ),
                  ),
                  Text(
                    'Tekstil İmalat & Üretim Takip',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.1,
                      fontFamily: '.SF Pro Text',
                      color: AppTheme.textMuted(context),
                    ),
                  ),
                ],
              )
            : Text(
                _selectedIndex == 1
                    ? 'Üretim Tablosu'
                    : _selectedIndex == 2
                        ? 'Kayıt Listesi'
                        : 'Ayarlar',
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.3,
                  fontFamily: '.SF Pro Rounded',
                  color: AppTheme.textMain(context),
                ),
              ),
        actions: _selectedIndex == 1
            ? [
                // Yan Döndür (Yatay Tam Ekran Tablo) Butonu
                CupertinoButton(
                  padding: const EdgeInsets.all(6),
                  minimumSize: Size.zero,
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    DashboardView.openLandscapeFullscreenTable(context);
                  },
                  child: _PhoneRotateIcon(
                    size: 26,
                    color: AppTheme.textMain(context),
                  ),
                ),
                const SizedBox(width: 10),
              ]
            : _selectedIndex == 2
                ? [
                    // Dönem Filtresi (3 Çizgi Menü)
                    _buildPeriodFilterMenu(context),
                    const SizedBox(width: 12),
                  ]
                : _selectedIndex == 3
                    ? [
                        // Çıkış Yap Butonu (Sağ Üstte Yazısız İkon)
                        ApplePressable(
                          scalePressed: 0.9,
                          onTap: () {
                            HapticFeedback.mediumImpact();
                            _showSignOutDialog(context, Provider.of<ProductionProvider>(context, listen: false));
                          },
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
                      ]
                    : [
                    // Quick Camera Capture Button (📸)
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      onPressed: _quickPhotoCapture,
                      child: Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: AppTheme.naturalBlue, // DOĞAL MAVİ (#1E3A8A)
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          CupertinoIcons.camera_fill,
                          size: 18,
                          color: Colors.white, // İÇİ BEYAZ
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),

                    // Add New Order Button (➕)
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        showDialog(
                          context: context,
                          builder: (ctx) => const AddOrderDialog(),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: AppTheme.naturalBlue, // DOĞAL MAVİ (#1E3A8A)
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          CupertinoIcons.add,
                          size: 18,
                          color: Colors.white, // İÇİ BEYAZ
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),

                    // Manage Stages Action (🗂️)
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        showDialog(
                          context: context,
                          builder: (ctx) => const StageManageDialog(),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: AppTheme.naturalBlue, // DOĞAL MAVİ (#1E3A8A)
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          CupertinoIcons.rectangle_stack_fill,
                          size: 18,
                          color: Colors.white, // İÇİ BEYAZ
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
      ),

      // Main View Content with Smooth Animated Transition Effect
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (Widget child, Animation<double> animation) {
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.98, end: 1.0).animate(animation),
              child: child,
            ),
          );
        },
        child: KeyedSubtree(
          key: ValueKey<int>(_selectedIndex),
          child: _pages[_selectedIndex],
        ),
      ),

      // YÜZEN OVAL İŞLEVSEL iOS SAYDAM (FROSTED GLASS) ALT BAR
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(left: 20, right: 20, bottom: 12),
          child: Container(
            height: 62,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32), // TAM OVAL ŞEKİL
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 18,
                  spreadRadius: 1,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20), // SAYDAM BEYAZ GLASS BLUR
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.45), // SAYDAM CAM
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.6), // SAYDAM ÇERÇEVE
                      width: 1.2,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildNavItem(0, 'Panolar', CupertinoIcons.rectangle_grid_1x2, CupertinoIcons.rectangle_grid_1x2_fill),
                      _buildNavItem(1, 'Tablo', CupertinoIcons.table, CupertinoIcons.table_fill),
                      _buildNavItem(2, 'Liste', CupertinoIcons.list_bullet, CupertinoIcons.list_dash),
                      _buildNavItem(3, 'Ayarlar', CupertinoIcons.gear_alt, CupertinoIcons.gear_alt_fill),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodFilterMenu(BuildContext context) {
    final provider = Provider.of<ProductionProvider>(context);

    return Theme(
      data: Theme.of(context).copyWith(
        cardColor: AppTheme.cardBg(context),
      ),
      child: PopupMenuButton<DatePeriodFilter>(
        icon: Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: AppTheme.naturalBlue, // DOĞAL MAVİ (#1E3A8A)
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.menu, // 3 çizgi menü ikonu
            size: 18,
            color: Colors.white,
          ),
        ),
        tooltip: 'Dönem Filtresi',
        offset: const Offset(0, 42),
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: AppTheme.separator(context),
            width: 0.8,
          ),
        ),
        onSelected: (DatePeriodFilter filter) {
          HapticFeedback.mediumImpact();
          provider.setDatePeriodFilter(filter);
        },
        itemBuilder: (BuildContext ctx) => [
          _buildPeriodMenuItem(ctx, 'Günlük', DatePeriodFilter.daily, provider.datePeriodFilter),
          _buildPeriodMenuItem(ctx, 'Aylık', DatePeriodFilter.monthly, provider.datePeriodFilter),
          _buildPeriodMenuItem(ctx, 'Yıllık', DatePeriodFilter.yearly, provider.datePeriodFilter),
        ],
      ),
    );
  }

  PopupMenuItem<DatePeriodFilter> _buildPeriodMenuItem(
    BuildContext context,
    String title,
    DatePeriodFilter filter,
    DatePeriodFilter currentFilter,
  ) {
    final isSelected = filter == currentFilter;

    return PopupMenuItem<DatePeriodFilter>(
      value: filter,
      child: Row(
        children: [
          Icon(
            isSelected ? CupertinoIcons.checkmark_circle_fill : CupertinoIcons.circle,
            size: 16,
            color: isSelected ? AppTheme.naturalBlue : AppTheme.textMuted(context),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? AppTheme.naturalBlue : AppTheme.textMain(context),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _PhoneRotateIcon extends StatelessWidget {
  final double size;
  final Color color;

  const _PhoneRotateIcon({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Icon(CupertinoIcons.rotate_right_fill, size: size, color: color);
  }
}
