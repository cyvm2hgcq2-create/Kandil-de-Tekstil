import 'package:flutter/material.dart';
import '../models/production_order.dart';
import '../models/kanban_stage.dart';
import '../models/checklist_item.dart';

enum UserRole { manager, staff }

enum DatePeriodFilter { daily, monthly, yearly, all }

class ProductionProvider extends ChangeNotifier {
  List<KanbanStage> _stages = [];
  List<ProductionOrder> _orders = [];

  String _searchQuery = '';
  OrderPriority? _selectedPriorityFilter;
  String? _selectedCategoryFilter;
  DatePeriodFilter _datePeriodFilter = DatePeriodFilter.daily;

  // Theme Mode
  ThemeMode _themeMode = ThemeMode.system;

  // Role & Authentication State
  UserRole? _userRole; // null = Giriş Yapılmadı (Login Ekranı)
  String? _staffDepartment; // Personel Bölümü

  ProductionProvider() {
    _initializeInitialData();
  }

  List<KanbanStage> get stages => List.unmodifiable(_stages..sort((a, b) => a.order.compareTo(b.order)));
  List<ProductionOrder> get allOrders => List.unmodifiable(_orders);

  UserRole? get userRole => _userRole;
  String? get staffDepartment => _staffDepartment;

  // Staff Departments List
  static const List<String> staffDepartments = [
    'Kesimhane',
    'Aksesuar',
    'Baskı / Nakış',
    'Sevkiyat / Fason',
    'Ütü / Paket',
    'Ürün / Depo',
  ];

  List<KanbanStage> getStagesForDepartment(String department) {
    final all = stages;
    if (department == 'Kesimhane - Ünaldı' || department == 'Kesimhane (Ünaldı)') {
      return all.where((s) => ['stage_1', 'stage_2', 'stage_4'].contains(s.id)).toList();
    }
    if (department == 'Kesimhane - Gazikent' || department == 'Kesimhane (Gazikent)') {
      return all.where((s) => ['stage_3', 'stage_4'].contains(s.id)).toList();
    }
    switch (department) {
      case 'Kesimhane':
        return all.where((s) => ['stage_1', 'stage_2', 'stage_3', 'stage_4'].contains(s.id)).toList();
      case 'Aksesuar':
        return all.where((s) => ['stage_5'].contains(s.id)).toList();
      case 'Baskı / Nakış':
        return all.where((s) => ['stage_6'].contains(s.id)).toList();
      case 'Sevkiyat / Fason':
      case 'Sevkiyat-Fason':
      case 'Fason':
        return all.where((s) => ['stage_7', 'stage_8', 'stage_9', 'stage_10', 'stage_11', 'stage_12'].contains(s.id)).toList();
      case 'Ütü / Paket':
        return all.where((s) => ['stage_13', 'stage_14'].contains(s.id)).toList();
      case 'Ürün / Depo':
        return all.where((s) => ['stage_15'].contains(s.id)).toList();
      default:
        return all;
    }
  }

  String? getNextDepartmentName(String department) {
    if (department.startsWith('Kesimhane')) {
      return 'Aksesuar';
    }
    switch (department) {
      case 'Aksesuar':
        return 'Baskı / Nakış';
      case 'Baskı / Nakış':
        return 'Sevkiyat / Fason';
      case 'Sevkiyat / Fason':
      case 'Sevkiyat-Fason':
      case 'Fason':
        return 'Ütü / Paket';
      case 'Ütü / Paket':
        return 'Ürün / Depo';
      case 'Ürün / Depo':
        return null;
      default:
        return null;
    }
  }

  // Authentication & Role Methods
  void loginAsManager() {
    _userRole = UserRole.manager;
    _staffDepartment = null;
    notifyListeners();
  }

  void loginAsStaff(String department) {
    _userRole = UserRole.staff;
    _staffDepartment = department;
    notifyListeners();
  }

  void logout() {
    _userRole = null;
    _staffDepartment = null;
    notifyListeners();
  }

  // Theme Mode Method
  ThemeMode get themeMode => _themeMode;
  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  // Search and Filter Getters
  String get searchQuery => _searchQuery;
  OrderPriority? get selectedPriorityFilter => _selectedPriorityFilter;
  String? get selectedCategoryFilter => _selectedCategoryFilter;
  DatePeriodFilter get datePeriodFilter => _datePeriodFilter;

  String get datePeriodFilterLabel {
    switch (_datePeriodFilter) {
      case DatePeriodFilter.daily:
        return 'Günlük';
      case DatePeriodFilter.monthly:
        return 'Aylık';
      case DatePeriodFilter.yearly:
        return 'Yıllık';
      case DatePeriodFilter.all:
        return 'Tümü';
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setPriorityFilter(OrderPriority? priority) {
    _selectedPriorityFilter = priority;
    notifyListeners();
  }

  void setCategoryFilter(String? category) {
    _selectedCategoryFilter = category;
    notifyListeners();
  }

  void setDatePeriodFilter(DatePeriodFilter filter) {
    _datePeriodFilter = filter;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedPriorityFilter = null;
    _selectedCategoryFilter = null;
    _datePeriodFilter = DatePeriodFilter.daily;
    notifyListeners();
  }

  // Filtered orders list
  List<ProductionOrder> get filteredOrders {
    return _orders.where((order) {
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchesCode = order.modelCode.toLowerCase().contains(query);
        final matchesName = order.modelName.toLowerCase().contains(query);
        final matchesNo = order.orderNo.toLowerCase().contains(query);
        if (!matchesCode && !matchesName && !matchesNo) return false;
      }
      if (_selectedPriorityFilter != null && order.priority != _selectedPriorityFilter) {
        return false;
      }
      if (_selectedCategoryFilter != null && _selectedCategoryFilter!.isNotEmpty && order.category != _selectedCategoryFilter) {
        return false;
      }
      return true;
    }).toList();
  }

  List<ProductionOrder> get filteredOrdersByDatePeriod {
    final baseOrders = filteredOrders;
    final now = DateTime.now();

    return baseOrders.where((order) {
      switch (_datePeriodFilter) {
        case DatePeriodFilter.daily:
          return order.orderDate.year == now.year &&
              order.orderDate.month == now.month &&
              order.orderDate.day == now.day;
        case DatePeriodFilter.monthly:
          return order.orderDate.year == now.year &&
              order.orderDate.month == now.month;
        case DatePeriodFilter.yearly:
          return order.orderDate.year == now.year;
        case DatePeriodFilter.all:
          return true;
      }
    }).toList();
  }

  List<ProductionOrder> getOrdersByStage(String stageId) {
    return _orders.where((order) => order.stageId == stageId).toList();
  }

  String getNextActiveStageId(ProductionOrder order, String currentStageId) {
    final currentIndex = _stages.indexWhere((s) => s.id == currentStageId);
    if (currentIndex == -1 || currentIndex >= _stages.length - 1) return currentStageId;

    for (int i = currentIndex + 1; i < _stages.length; i++) {
      final stageId = _stages[i].id;
      if (!order.excludedStageIds.contains(stageId)) {
        return stageId;
      }
    }
    return _stages.last.id;
  }

  void completeDepartmentOrder(String orderId, String department) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index == -1) return;

    final order = _orders[index];
    if (department.startsWith('Kesimhane')) {
      _orders[index] = order.copyWith(
        stageId: getNextActiveStageId(order, 'stage_4'),
        isCuttingCompleted: true,
        updatedAt: DateTime.now(),
      );
      notifyListeners();
      return;
    }
    switch (department) {
      case 'Aksesuar':
        _orders[index] = order.copyWith(
          stageId: getNextActiveStageId(order, 'stage_5'),
          isAksesuarCompleted: true,
          updatedAt: DateTime.now(),
        );
        break;
      case 'Baskı / Nakış':
        _orders[index] = order.copyWith(
          stageId: getNextActiveStageId(order, 'stage_6'),
          isBaskiCompleted: true,
          updatedAt: DateTime.now(),
        );
        break;
      case 'Sevkiyat / Fason':
      case 'Sevkiyat-Fason':
      case 'Fason':
        final targetUtu = order.assignedUtuPaket ?? 'stage_13';
        _orders[index] = order.copyWith(
          stageId: targetUtu,
          updatedAt: DateTime.now(),
        );
        break;
      case 'Ütü / Paket':
        _orders[index] = order.copyWith(
          stageId: getNextActiveStageId(order, 'stage_14'),
          updatedAt: DateTime.now(),
        );
        break;
      case 'Ürün / Depo':
        _orders[index] = order.copyWith(
          stageId: _stages.isNotEmpty ? _stages.last.id : 'stage_15',
          isDepoCompleted: true,
          updatedAt: DateTime.now(),
        );
        break;
      default:
        return;
    }
    notifyListeners();
  }

  void updateDepoNotes(String orderId, String notes) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      _orders[index] = _orders[index].copyWith(
        depoNotes: notes,
        updatedAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  void dispatchOrderToFason(String orderId, String fasonStageId, String utuStageId) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      _orders[index] = _orders[index].copyWith(
        stageId: fasonStageId,
        assignedFasonWorkshop: fasonStageId,
        assignedUtuPaket: utuStageId,
        updatedAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  void addOrder(ProductionOrder order) {
    _orders.add(order);
    notifyListeners();
  }

  void updateOrder(ProductionOrder updatedOrder) {
    final index = _orders.indexWhere((o) => o.id == updatedOrder.id);
    if (index != -1) {
      _orders[index] = updatedOrder.copyWith(updatedAt: DateTime.now());
      notifyListeners();
    }
  }

  void deleteOrder(String orderId) {
    _orders.removeWhere((o) => o.id == orderId);
    notifyListeners();
  }

  void deleteMultipleOrders(Iterable<String> orderIds) {
    _orders.removeWhere((o) => orderIds.contains(o.id));
    notifyListeners();
  }

  void toggleChecklistItem(String orderId, String checklistItemId) {
    final orderIndex = _orders.indexWhere((o) => o.id == orderId);
    if (orderIndex != -1) {
      final order = _orders[orderIndex];
      final checklist = order.checklist.map((item) {
        if (item.id == checklistItemId) {
          return item.copyWith(isCompleted: !item.isCompleted);
        }
        return item;
      }).toList();

      _orders[orderIndex] = order.copyWith(
        checklist: checklist,
        updatedAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  void addChecklistItem(String orderId, String title) {
    final orderIndex = _orders.indexWhere((o) => o.id == orderId);
    if (orderIndex != -1 && title.trim().isNotEmpty) {
      final order = _orders[orderIndex];
      final newItem = ChecklistItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title.trim(),
      );
      _orders[orderIndex] = order.copyWith(
        checklist: [...order.checklist, newItem],
        updatedAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  void addStage(String title, Color color) {
    final newStage = KanbanStage(
      id: 'stage_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      order: _stages.length,
      color: color,
      icon: Icons.list_alt,
    );
    _stages.add(newStage);
    notifyListeners();
  }

  void deleteStage(String stageId) {
    _stages.removeWhere((s) => s.id == stageId);
    if (_stages.isNotEmpty) {
      final firstStageId = _stages.first.id;
      for (int i = 0; i < _orders.length; i++) {
        if (_orders[i].stageId == stageId) {
          _orders[i] = _orders[i].copyWith(stageId: firstStageId);
        }
      }
    }
    notifyListeners();
  }

  void reorderStages(int oldIndex, int newIndex) {
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    final stage = _stages.removeAt(oldIndex);
    _stages.insert(newIndex, stage);
    for (int i = 0; i < _stages.length; i++) {
      _stages[i].order = i;
    }
    notifyListeners();
  }

  void moveOrderToStage(String orderId, String newStageId) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      _orders[index] = _orders[index].copyWith(
        stageId: newStageId,
        updatedAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  void confirmCuttingAndMoveOrder(String orderId, String newStageId) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      _orders[index] = _orders[index].copyWith(
        stageId: newStageId,
        isCuttingCompleted: true,
        updatedAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  void confirmAksesuarAndMoveOrder(String orderId, String newStageId) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      _orders[index] = _orders[index].copyWith(
        stageId: newStageId,
        isAksesuarCompleted: true,
        updatedAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  void confirmDepoAndMoveOrder(String orderId, String newStageId) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      _orders[index] = _orders[index].copyWith(
        stageId: newStageId,
        isDepoCompleted: true,
        updatedAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  void _initializeInitialData() {
    _stages = KanbanStage.getDefaultStages();
    _orders = [];
    _datePeriodFilter = DatePeriodFilter.daily;
  }
}
