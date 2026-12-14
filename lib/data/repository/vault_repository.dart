import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/categories.dart';
import '../models/models.dart';

class VaultRepository {
  static const String _productsKey = 'wv_products_v1';
  static const String _prefsKey = 'wv_preferences_v1';
  final Uuid _uuid = const Uuid();

  Future<List<ProductItem>> loadProducts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_productsKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.map((e) => ProductItem.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveProducts(List<ProductItem> products) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(products.map((p) => p.toJson()).toList());
    await prefs.setString(_productsKey, encoded);
  }

  Future<ReminderPreferences> loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw == null || raw.isEmpty) return const ReminderPreferences();
    return ReminderPreferences.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> savePreferences(ReminderPreferences preferences) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, jsonEncode(preferences.toJson()));
  }

  /// Creates the 4 sample products matching the showcase preview:
  /// 4 items under warranty (3 Protected, 1 Ending soon, 1 Expired).
  List<ProductItem> buildDemoProducts() {
    final today = DateTime.now();
    final base = DateTime(today.year, today.month, today.day);
    final macbookId = _uuid.v4();
    final acId = _uuid.v4();
    final sonyId = _uuid.v4();
    final iphoneId = _uuid.v4();

    return [
      ProductItem(
        id: macbookId,
        name: 'MacBook Air M3',
        category: ProductCategory.laptopsComputers,
        brand: 'Apple',
        modelNumber: 'MRXN3LL/A',
        serialNumber: 'DEMO-MBA-M301',
        purchaseDate: base.subtract(const Duration(days: 230)),
        purchasePrice: 168000,
        currency: 'BDT',
        merchantName: 'Star Tech — Agrabad, Chattogram',
        description: '13-inch Liquid Retina, 16GB/512GB with AppleCare+ coverage.',
        createdAt: today.subtract(const Duration(days: 4)),
        warranties: [
          WarrantyRecord(
            id: _uuid.v4(),
            productId: macbookId,
            warrantyType: WarrantyType.manufacturer,
            provider: 'Apple Authorized Service BD',
            startDate: base.subtract(const Duration(days: 230)),
            endDate: DateTime(base.year + 1, base.month + 4, base.day + 12),
            coverageDetails: 'Official hardware, display, and logic board warranty.',
          ),
        ],
      ),
      ProductItem(
        id: acId,
        name: 'Walton Inverter AC',
        category: ProductCategory.airConditioners,
        brand: 'Walton',
        modelNumber: 'WSI-INVERNA-18A',
        serialNumber: 'DEMO-WLT-9921',
        purchaseDate: base.subtract(const Duration(days: 410)),
        purchasePrice: 72900,
        currency: 'BDT',
        merchantName: 'Walton Plaza — GEC Circle, Chattogram',
        description: '1.5 Ton Intelligent Inverter AC with extended compressor warranty.',
        createdAt: today.subtract(const Duration(days: 3)),
        warranties: [
          WarrantyRecord(
            id: _uuid.v4(),
            productId: acId,
            warrantyType: WarrantyType.extended,
            provider: 'Walton Compressor Guarantee',
            startDate: base.subtract(const Duration(days: 410)),
            endDate: DateTime(base.year + 3, base.month + 2, base.day + 5),
            coverageDetails: 'Extended inverter compressor guarantee.',
          ),
          WarrantyRecord(
            id: _uuid.v4(),
            productId: acId,
            warrantyType: WarrantyType.manufacturer,
            provider: 'Walton Service Management System',
            startDate: base.subtract(const Duration(days: 410)),
            endDate: base.subtract(const Duration(days: 45)),
            coverageDetails: '1-year spare parts & free home service.',
          ),
        ],
        repairs: [
          RepairRecord(
            id: _uuid.v4(),
            productId: acId,
            serviceCentre: 'Walton Service Point — Chattogram',
            serviceDate: base.subtract(const Duration(days: 90)),
            problemDescription: 'Annual coil jet-wash cleaning and gas pressure check.',
            repairDescription: 'Cleaned indoor/outdoor coils; gas pressure verified normal.',
            repairCost: 1800,
            currency: 'BDT',
            status: RepairStatus.completed,
          ),
        ],
      ),
      ProductItem(
        id: sonyId,
        name: 'Sony WH-1000XM5',
        category: ProductCategory.audioDevices,
        brand: 'Sony',
        modelNumber: 'WH1000XM5/B',
        serialNumber: 'DEMO-SNY-5508',
        purchaseDate: base.subtract(const Duration(days: 347)),
        purchasePrice: 38500,
        currency: 'BDT',
        merchantName: 'Gadget & Gear — Chattogram',
        description: 'Wireless noise-canceling headphones with 1-year official warranty.',
        createdAt: today.subtract(const Duration(days: 2)),
        warranties: [
          WarrantyRecord(
            id: _uuid.v4(),
            productId: sonyId,
            warrantyType: WarrantyType.manufacturer,
            provider: 'Sony Rangs Service BD',
            startDate: base.subtract(const Duration(days: 347)),
            endDate: base.add(const Duration(days: 18)),
            coverageDetails: '12-month official audio driver & ANC electronics warranty.',
          ),
        ],
      ),
      ProductItem(
        id: iphoneId,
        name: 'iPhone 15 Pro',
        category: ProductCategory.smartphones,
        brand: 'Apple',
        modelNumber: 'MTU73LL/A',
        serialNumber: 'DEMO-IPH-1509',
        purchaseDate: base.subtract(const Duration(days: 80)),
        purchasePrice: 145000,
        currency: 'BDT',
        merchantName: 'Apple Gadgets — Chattogram',
        description: '256GB Natural Titanium with 1-year international warranty.',
        createdAt: today.subtract(const Duration(days: 1)),
        warranties: [
          WarrantyRecord(
            id: _uuid.v4(),
            productId: iphoneId,
            warrantyType: WarrantyType.manufacturer,
            provider: 'Apple International Care',
            startDate: base.subtract(const Duration(days: 80)),
            endDate: base.add(const Duration(days: 285)),
            coverageDetails: '12-month official Apple hardware limited warranty.',
          ),
        ],
      ),
    ];
  }
}
