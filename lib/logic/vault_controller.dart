import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../core/constants/categories.dart';
import '../core/utils/warranty_utils.dart';
import '../data/models/models.dart';
import '../data/repository/vault_repository.dart';

class WarrantyAlert {
  final String productId;
  final String productName;
  final WarrantyRecord warranty;
  final int daysRemaining;

  const WarrantyAlert({
    required this.productId,
    required this.productName,
    required this.warranty,
    required this.daysRemaining,
  });
}

class VaultController extends ChangeNotifier {
  final VaultRepository _repo;
  final Uuid _uuid = const Uuid();

  List<ProductItem> _products = [];
  ReminderPreferences _preferences = const ReminderPreferences();
  bool _isLoading = true;

  VaultController({VaultRepository? repository}) : _repo = repository ?? VaultRepository();

  bool get isLoading => _isLoading;
  List<ProductItem> get products => List.unmodifiable(_products);
  List<ProductItem> get activeProducts =>
      _products.where((p) => !p.isArchived).toList(growable: false);
  ReminderPreferences get preferences => _preferences;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    _products = await _repo.loadProducts();
    _preferences = await _repo.loadPreferences();
    _isLoading = false;
    notifyListeners();
  }

  // ===========================================
  // LIVE DASHBOARD METRICS (ZERO HARDCODED STATS)
  // ===========================================

  int get totalProducts => activeProducts.length;

  int get activeWarrantiesCount => activeProducts
      .expand((p) => p.warranties)
      .where((w) => w.computed.status == WarrantyStatus.active)
      .length;

  int get expiringWarrantiesCount => activeProducts
      .expand((p) => p.warranties)
      .where((w) => w.computed.status == WarrantyStatus.expiringSoon)
      .length;

  int get expiredWarrantiesCount => activeProducts
      .expand((p) => p.warranties)
      .where((w) => w.computed.status == WarrantyStatus.expired)
      .length;

  double get totalAssetValue =>
      WarrantyUtils.sumAmounts(activeProducts.map((p) => p.purchasePrice));

  double get totalRepairExpenses => WarrantyUtils.sumAmounts(
        _products.expand((p) => p.repairs).map((r) => r.repairCost),
      );

  /// Every product's warranty timeline across the entire vault (not restricted to 30/15/7 days).
  /// Active & expiring warranties are ordered soonest-to-expire first, followed by expired warranties.
  List<({ProductItem product, WarrantyRecord warranty, int daysRemaining})> get allWarrantyTimelines {
    final entries = <({ProductItem product, WarrantyRecord warranty, int daysRemaining})>[];
    for (final p in activeProducts) {
      for (final w in p.warranties) {
        entries.add((
          product: p,
          warranty: w,
          daysRemaining: w.computed.daysRemaining,
        ));
      }
    }
    entries.sort((a, b) {
      final aExpired = a.daysRemaining < 0;
      final bExpired = b.daysRemaining < 0;
      if (aExpired != bExpired) return aExpired ? 1 : -1;
      if (!aExpired) return a.daysRemaining.compareTo(b.daysRemaining);
      return b.daysRemaining.compareTo(a.daysRemaining);
    });
    return entries;
  }

  List<WarrantyAlert> get upcomingAlerts {
    final alerts = <WarrantyAlert>[];
    for (final p in activeProducts) {
      for (final w in p.warranties) {
        final comp = w.computed;
        if (comp.status == WarrantyStatus.expiringSoon ||
            (comp.status == WarrantyStatus.expired && comp.daysRemaining >= -7)) {
          alerts.add(
            WarrantyAlert(
              productId: p.id,
              productName: p.name,
              warranty: w,
              daysRemaining: comp.daysRemaining,
            ),
          );
        }
      }
    }
    alerts.sort((a, b) => a.daysRemaining.compareTo(b.daysRemaining));
    return alerts;
  }

  Map<ProductCategory, int> get categoryDistribution {
    final map = <ProductCategory, int>{};
    for (final p in activeProducts) {
      map[p.category] = (map[p.category] ?? 0) + 1;
    }
    return map;
  }

  ProductItem? findProduct(String id) {
    for (final p in _products) {
      if (p.id == id) return p;
    }
    return null;
  }

  // ===========================================
  // CRUD OPERATIONS
  // ===========================================

  Future<void> addProduct({
    required String name,
    required ProductCategory category,
    String? brand,
    String? modelNumber,
    String? serialNumber,
    required DateTime purchaseDate,
    double? purchasePrice,
    String? currency,
    String? merchantName,
    String? description,
    String? initialWarrantyProvider,
    DateTime? initialWarrantyEndDate,
    List<({DocumentType type, String fileName, String? localPath, String? imageBase64, int fileSizeBytes})> initialDocuments = const [],
  }) async {
    final productId = _uuid.v4();
    final docs = initialDocuments
        .map(
          (d) => VaultDocument(
            id: _uuid.v4(),
            productId: productId,
            documentType: d.type,
            fileName: d.fileName,
            localPath: d.localPath,
            imageBase64: d.imageBase64,
            fileSizeBytes: d.fileSizeBytes,
            createdAt: DateTime.now(),
          ),
        )
        .toList();
    final warranties = <WarrantyRecord>[
      if (initialWarrantyEndDate != null)
        WarrantyRecord(
          id: _uuid.v4(),
          productId: productId,
          warrantyType: WarrantyType.manufacturer,
          provider: (initialWarrantyProvider?.trim().isNotEmpty == true)
              ? initialWarrantyProvider!.trim()
              : 'Manufacturer',
          startDate: purchaseDate,
          endDate: initialWarrantyEndDate,
        ),
    ];
    final item = ProductItem(
      id: productId,
      name: name.trim(),
      category: category,
      brand: brand?.trim().isEmpty == true ? null : brand?.trim(),
      modelNumber: modelNumber?.trim().isEmpty == true ? null : modelNumber?.trim(),
      serialNumber: serialNumber?.trim().isEmpty == true ? null : serialNumber?.trim(),
      purchaseDate: purchaseDate,
      purchasePrice: purchasePrice,
      currency: currency ?? _preferences.defaultCurrency,
      merchantName: merchantName?.trim().isEmpty == true ? null : merchantName?.trim(),
      description: description?.trim().isEmpty == true ? null : description?.trim(),
      createdAt: DateTime.now(),
      warranties: warranties,
      documents: docs,
    );
    _products = [item, ..._products];
    await _repo.saveProducts(_products);
    notifyListeners();
  }

  Future<void> toggleArchiveProduct(String productId) async {
    _products = _products
        .map((p) => p.id == productId ? p.copyWith(isArchived: !p.isArchived) : p)
        .toList();
    await _repo.saveProducts(_products);
    notifyListeners();
  }

  Future<void> deleteProduct(String productId) async {
    _products = _products.where((p) => p.id != productId).toList();
    await _repo.saveProducts(_products);
    notifyListeners();
  }

  Future<void> addWarranty({
    required String productId,
    required WarrantyType type,
    required String provider,
    required DateTime startDate,
    required DateTime endDate,
    String? coverageDetails,
  }) async {
    final record = WarrantyRecord(
      id: _uuid.v4(),
      productId: productId,
      warrantyType: type,
      provider: provider.trim(),
      startDate: startDate,
      endDate: endDate,
      coverageDetails: coverageDetails?.trim().isEmpty == true ? null : coverageDetails?.trim(),
    );
    _products = _products
        .map((p) => p.id == productId ? p.copyWith(warranties: [...p.warranties, record]) : p)
        .toList();
    await _repo.saveProducts(_products);
    notifyListeners();
  }

  Future<void> deleteWarranty(String productId, String warrantyId) async {
    _products = _products
        .map(
          (p) => p.id == productId
              ? p.copyWith(warranties: p.warranties.where((w) => w.id != warrantyId).toList())
              : p,
        )
        .toList();
    await _repo.saveProducts(_products);
    notifyListeners();
  }

  Future<void> addDocument({
    required String productId,
    required DocumentType type,
    required String fileName,
    String? localPath,
    String? imageBase64,
    required int fileSizeBytes,
  }) async {
    final doc = VaultDocument(
      id: _uuid.v4(),
      productId: productId,
      documentType: type,
      fileName: fileName,
      localPath: localPath,
      imageBase64: imageBase64,
      fileSizeBytes: fileSizeBytes,
      createdAt: DateTime.now(),
    );
    _products = _products
        .map((p) => p.id == productId ? p.copyWith(documents: [doc, ...p.documents]) : p)
        .toList();
    await _repo.saveProducts(_products);
    notifyListeners();
  }

  Future<void> deleteDocument(String productId, String docId) async {
    _products = _products
        .map(
          (p) => p.id == productId
              ? p.copyWith(documents: p.documents.where((d) => d.id != docId).toList())
              : p,
        )
        .toList();
    await _repo.saveProducts(_products);
    notifyListeners();
  }

  Future<void> addRepair({
    required String productId,
    required String serviceCentre,
    required DateTime serviceDate,
    required String problemDescription,
    String? repairDescription,
    double repairCost = 0,
    String? currency,
  }) async {
    final repair = RepairRecord(
      id: _uuid.v4(),
      productId: productId,
      serviceCentre: serviceCentre.trim(),
      serviceDate: serviceDate,
      problemDescription: problemDescription.trim(),
      repairDescription:
          repairDescription?.trim().isEmpty == true ? null : repairDescription?.trim(),
      repairCost: repairCost,
      currency: currency ?? _preferences.defaultCurrency,
    );
    _products = _products
        .map((p) => p.id == productId ? p.copyWith(repairs: [repair, ...p.repairs]) : p)
        .toList();
    await _repo.saveProducts(_products);
    notifyListeners();
  }

  Future<void> updatePreferences(ReminderPreferences next) async {
    _preferences = next;
    await _repo.savePreferences(next);
    notifyListeners();
  }

  Future<void> loadDemoData() async {
    _products = _repo.buildDemoProducts();
    await _repo.saveProducts(_products);
    notifyListeners();
  }

  Future<void> clearAllData() async {
    _products = [];
    await _repo.saveProducts(_products);
    notifyListeners();
  }

  String exportVaultJson() {
    return const JsonEncoder.withIndent('  ').convert({
      'exportedAt': DateTime.now().toIso8601String(),
      'preferences': _preferences.toJson(),
      'products': _products.map((p) => p.toJson()).toList(),
    });
  }
}
