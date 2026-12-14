import '../../core/constants/categories.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/warranty_utils.dart';

class WarrantyRecord {
  final String id;
  final String productId;
  final WarrantyType warrantyType;
  final String provider;
  final DateTime startDate;
  final DateTime endDate;
  final int expiringSoonDays;
  final String? coverageDetails;
  final bool isSuspended;
  final bool isDisputed;
  final String? claimReference;
  final ClaimStatus claimStatus;

  const WarrantyRecord({
    required this.id,
    required this.productId,
    required this.warrantyType,
    required this.provider,
    required this.startDate,
    required this.endDate,
    this.expiringSoonDays = 30,
    this.coverageDetails,
    this.isSuspended = false,
    this.isDisputed = false,
    this.claimReference,
    this.claimStatus = ClaimStatus.none,
  });

  WarrantyStatusComputation get computed => WarrantyUtils.calculateStatus(
        startDate: startDate,
        endDate: endDate,
        expiringSoonDays: expiringSoonDays,
        isSuspended: isSuspended,
        isDisputed: isDisputed,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'productId': productId,
        'warrantyType': warrantyType.name,
        'provider': provider,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'expiringSoonDays': expiringSoonDays,
        'coverageDetails': coverageDetails,
        'isSuspended': isSuspended,
        'isDisputed': isDisputed,
        'claimReference': claimReference,
        'claimStatus': claimStatus.name,
      };

  factory WarrantyRecord.fromJson(Map<String, dynamic> json) => WarrantyRecord(
        id: json['id'] as String,
        productId: json['productId'] as String,
        warrantyType: WarrantyType.values.firstWhere(
          (e) => e.name == json['warrantyType'],
          orElse: () => WarrantyType.manufacturer,
        ),
        provider: json['provider'] as String,
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: DateTime.parse(json['endDate'] as String),
        expiringSoonDays: (json['expiringSoonDays'] as num?)?.toInt() ?? 30,
        coverageDetails: json['coverageDetails'] as String?,
        isSuspended: json['isSuspended'] as bool? ?? false,
        isDisputed: json['isDisputed'] as bool? ?? false,
        claimReference: json['claimReference'] as String?,
        claimStatus: ClaimStatus.values.firstWhere(
          (e) => e.name == json['claimStatus'],
          orElse: () => ClaimStatus.none,
        ),
      );
}

class VaultDocument {
  final String id;
  final String productId;
  final DocumentType documentType;
  final String fileName;
  final String? localPath;
  final String? imageBase64;
  final int fileSizeBytes;
  final DateTime createdAt;

  const VaultDocument({
    required this.id,
    required this.productId,
    required this.documentType,
    required this.fileName,
    this.localPath,
    this.imageBase64,
    required this.fileSizeBytes,
    required this.createdAt,
  });

  bool get isImage {
    final lower = fileName.toLowerCase();
    return imageBase64 != null ||
        lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.webp');
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'productId': productId,
        'documentType': documentType.name,
        'fileName': fileName,
        'localPath': localPath,
        'imageBase64': imageBase64,
        'fileSizeBytes': fileSizeBytes,
        'createdAt': createdAt.toIso8601String(),
      };

  factory VaultDocument.fromJson(Map<String, dynamic> json) => VaultDocument(
        id: json['id'] as String,
        productId: json['productId'] as String,
        documentType: DocumentType.values.firstWhere(
          (e) => e.name == json['documentType'],
          orElse: () => DocumentType.receipt,
        ),
        fileName: json['fileName'] as String,
        localPath: json['localPath'] as String?,
        imageBase64: json['imageBase64'] as String?,
        fileSizeBytes: (json['fileSizeBytes'] as num?)?.toInt() ?? 0,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

class RepairRecord {
  final String id;
  final String productId;
  final String serviceCentre;
  final DateTime serviceDate;
  final String problemDescription;
  final String? repairDescription;
  final String? replacedComponents;
  final double repairCost;
  final String currency;
  final RepairStatus status;

  const RepairRecord({
    required this.id,
    required this.productId,
    required this.serviceCentre,
    required this.serviceDate,
    required this.problemDescription,
    this.repairDescription,
    this.replacedComponents,
    this.repairCost = 0,
    this.currency = 'BDT',
    this.status = RepairStatus.completed,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'productId': productId,
        'serviceCentre': serviceCentre,
        'serviceDate': serviceDate.toIso8601String(),
        'problemDescription': problemDescription,
        'repairDescription': repairDescription,
        'replacedComponents': replacedComponents,
        'repairCost': repairCost,
        'currency': currency,
        'status': status.name,
      };

  factory RepairRecord.fromJson(Map<String, dynamic> json) => RepairRecord(
        id: json['id'] as String,
        productId: json['productId'] as String,
        serviceCentre: json['serviceCentre'] as String,
        serviceDate: DateTime.parse(json['serviceDate'] as String),
        problemDescription: json['problemDescription'] as String,
        repairDescription: json['repairDescription'] as String?,
        replacedComponents: json['replacedComponents'] as String?,
        repairCost: (json['repairCost'] as num?)?.toDouble() ?? 0,
        currency: json['currency'] as String? ?? 'BDT',
        status: RepairStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => RepairStatus.completed,
        ),
      );
}

class ProductItem {
  final String id;
  final String name;
  final ProductCategory category;
  final String? brand;
  final String? modelNumber;
  final String? serialNumber;
  final DateTime purchaseDate;
  final double? purchasePrice;
  final String currency;
  final String? merchantName;
  final String? description;
  final bool isArchived;
  final DateTime createdAt;
  final List<WarrantyRecord> warranties;
  final List<VaultDocument> documents;
  final List<RepairRecord> repairs;

  const ProductItem({
    required this.id,
    required this.name,
    required this.category,
    this.brand,
    this.modelNumber,
    this.serialNumber,
    required this.purchaseDate,
    this.purchasePrice,
    this.currency = 'BDT',
    this.merchantName,
    this.description,
    this.isArchived = false,
    required this.createdAt,
    this.warranties = const [],
    this.documents = const [],
    this.repairs = const [],
  });

  /// Returns the most relevant warranty for timeline display (soonest active/expiring, or latest expired).
  WarrantyRecord? get primaryWarranty {
    if (warranties.isEmpty) return null;
    final nonExpired = warranties
        .where((w) => w.computed.daysRemaining >= 0)
        .toList()
      ..sort((a, b) => a.endDate.compareTo(b.endDate));
    if (nonExpired.isNotEmpty) return nonExpired.first;
    final expired = [...warranties]..sort((a, b) => b.endDate.compareTo(a.endDate));
    return expired.first;
  }

  WarrantyStatus get overallWarrantyStatus {
    if (warranties.isEmpty) return WarrantyStatus.none;
    final statuses = warranties.map((w) => w.computed.status).toSet();
    if (statuses.contains(WarrantyStatus.expiringSoon)) return WarrantyStatus.expiringSoon;
    if (statuses.contains(WarrantyStatus.active)) return WarrantyStatus.active;
    if (statuses.contains(WarrantyStatus.upcoming)) return WarrantyStatus.upcoming;
    if (statuses.contains(WarrantyStatus.disputed)) return WarrantyStatus.disputed;
    if (statuses.contains(WarrantyStatus.suspended)) return WarrantyStatus.suspended;
    return WarrantyStatus.expired;
  }

  ProductItem copyWith({
    String? name,
    ProductCategory? category,
    String? brand,
    String? modelNumber,
    String? serialNumber,
    DateTime? purchaseDate,
    double? purchasePrice,
    String? currency,
    String? merchantName,
    String? description,
    bool? isArchived,
    List<WarrantyRecord>? warranties,
    List<VaultDocument>? documents,
    List<RepairRecord>? repairs,
  }) =>
      ProductItem(
        id: id,
        name: name ?? this.name,
        category: category ?? this.category,
        brand: brand ?? this.brand,
        modelNumber: modelNumber ?? this.modelNumber,
        serialNumber: serialNumber ?? this.serialNumber,
        purchaseDate: purchaseDate ?? this.purchaseDate,
        purchasePrice: purchasePrice ?? this.purchasePrice,
        currency: currency ?? this.currency,
        merchantName: merchantName ?? this.merchantName,
        description: description ?? this.description,
        isArchived: isArchived ?? this.isArchived,
        createdAt: createdAt,
        warranties: warranties ?? this.warranties,
        documents: documents ?? this.documents,
        repairs: repairs ?? this.repairs,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category.name,
        'brand': brand,
        'modelNumber': modelNumber,
        'serialNumber': serialNumber,
        'purchaseDate': purchaseDate.toIso8601String(),
        'purchasePrice': purchasePrice,
        'currency': currency,
        'merchantName': merchantName,
        'description': description,
        'isArchived': isArchived,
        'createdAt': createdAt.toIso8601String(),
        'warranties': warranties.map((w) => w.toJson()).toList(),
        'documents': documents.map((d) => d.toJson()).toList(),
        'repairs': repairs.map((r) => r.toJson()).toList(),
      };

  factory ProductItem.fromJson(Map<String, dynamic> json) => ProductItem(
        id: json['id'] as String,
        name: json['name'] as String,
        category: ProductCategory.values.firstWhere(
          (e) => e.name == json['category'],
          orElse: () => ProductCategory.other,
        ),
        brand: json['brand'] as String?,
        modelNumber: json['modelNumber'] as String?,
        serialNumber: json['serialNumber'] as String?,
        purchaseDate: DateTime.parse(json['purchaseDate'] as String),
        purchasePrice: (json['purchasePrice'] as num?)?.toDouble(),
        currency: json['currency'] as String? ?? 'BDT',
        merchantName: json['merchantName'] as String?,
        description: json['description'] as String?,
        isArchived: json['isArchived'] as bool? ?? false,
        createdAt: DateTime.parse(json['createdAt'] as String),
        warranties: (json['warranties'] as List<dynamic>? ?? [])
            .map((e) => WarrantyRecord.fromJson(e as Map<String, dynamic>))
            .toList(),
        documents: (json['documents'] as List<dynamic>? ?? [])
            .map((e) => VaultDocument.fromJson(e as Map<String, dynamic>))
            .toList(),
        repairs: (json['repairs'] as List<dynamic>? ?? [])
            .map((e) => RepairRecord.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class ReminderPreferences {
  final bool remind30Days;
  final bool remind7Days;
  final bool remind1Day;
  final bool remindOnExpiry;
  final AppThemeMode themeMode;
  final bool banglaLabels;
  final String defaultCurrency;
  final String ownerName;
  final AppAccentTheme accentTheme;
  final bool biometricLockEnabled;

  const ReminderPreferences({
    this.remind30Days = true,
    this.remind7Days = true,
    this.remind1Day = true,
    this.remindOnExpiry = true,
    this.themeMode = AppThemeMode.dark,
    this.banglaLabels = false,
    this.defaultCurrency = 'BDT',
    this.ownerName = 'Personal Vault',
    this.accentTheme = AppAccentTheme.voltLime,
    this.biometricLockEnabled = false,
  });

  bool get darkMode => themeMode == AppThemeMode.dark;

  ReminderPreferences copyWith({
    bool? remind30Days,
    bool? remind7Days,
    bool? remind1Day,
    bool? remindOnExpiry,
    AppThemeMode? themeMode,
    bool? darkMode,
    bool? banglaLabels,
    String? defaultCurrency,
    String? ownerName,
    AppAccentTheme? accentTheme,
    bool? biometricLockEnabled,
  }) =>
      ReminderPreferences(
        remind30Days: remind30Days ?? this.remind30Days,
        remind7Days: remind7Days ?? this.remind7Days,
        remind1Day: remind1Day ?? this.remind1Day,
        remindOnExpiry: remindOnExpiry ?? this.remindOnExpiry,
        themeMode: themeMode ??
            (darkMode != null
                ? (darkMode ? AppThemeMode.dark : AppThemeMode.light)
                : this.themeMode),
        banglaLabels: banglaLabels ?? this.banglaLabels,
        defaultCurrency: defaultCurrency ?? this.defaultCurrency,
        ownerName: ownerName ?? this.ownerName,
        accentTheme: accentTheme ?? this.accentTheme,
        biometricLockEnabled: biometricLockEnabled ?? this.biometricLockEnabled,
      );

  Map<String, dynamic> toJson() => {
        'remind30Days': remind30Days,
        'remind7Days': remind7Days,
        'remind1Day': remind1Day,
        'remindOnExpiry': remindOnExpiry,
        'themeMode': themeMode.name,
        'darkMode': darkMode,
        'banglaLabels': banglaLabels,
        'defaultCurrency': defaultCurrency,
        'ownerName': ownerName,
        'accentTheme': accentTheme.name,
        'biometricLockEnabled': biometricLockEnabled,
      };

  factory ReminderPreferences.fromJson(Map<String, dynamic> json) => ReminderPreferences(
        remind30Days: json['remind30Days'] as bool? ?? true,
        remind7Days: json['remind7Days'] as bool? ?? true,
        remind1Day: json['remind1Day'] as bool? ?? true,
        remindOnExpiry: json['remindOnExpiry'] as bool? ?? true,
        themeMode: AppThemeMode.fromName(
          json['themeMode'] as String?,
          legacyDarkMode: json['darkMode'] as bool?,
        ),
        banglaLabels: json['banglaLabels'] as bool? ?? false,
        defaultCurrency: json['defaultCurrency'] as String? ?? 'BDT',
        ownerName: json['ownerName'] as String? ?? 'Personal Vault',
        accentTheme: AppAccentTheme.fromName(json['accentTheme'] as String?),
        biometricLockEnabled: json['biometricLockEnabled'] as bool? ?? false,
      );
}
