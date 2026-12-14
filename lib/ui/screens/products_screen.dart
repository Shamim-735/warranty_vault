import 'dart:convert';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../../core/constants/categories.dart';
import '../../core/services/receipt_ocr_service.dart';
import '../../core/services/receipt_parser.dart';
import '../../core/utils/warranty_utils.dart';
import '../../logic/vault_controller.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/status_badge.dart';
import 'product_detail_screen.dart';

class ProductsScreen extends StatefulWidget {
  final VaultController controller;
  final VoidCallback onAddProduct;

  const ProductsScreen({
    super.key,
    required this.controller,
    required this.onAddProduct,
  });

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  String _search = '';
  String _statusSegment = 'all';

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final bangla = widget.controller.preferences.banglaLabels;

    final all = widget.controller.activeProducts;
    final filtered = all.where((p) {
      if (_statusSegment == 'active' &&
          p.overallWarrantyStatus != WarrantyStatus.active) {
        return false;
      }
      if (_statusSegment == 'expiring' &&
          p.overallWarrantyStatus != WarrantyStatus.expiringSoon) {
        return false;
      }
      if (_statusSegment == 'expired' &&
          p.overallWarrantyStatus != WarrantyStatus.expired) {
        return false;
      }
      if (_search.trim().isNotEmpty) {
        final q = _search.toLowerCase();
        final hay =
            '${p.name} ${p.brand ?? ''} ${p.modelNumber ?? ''} ${p.serialNumber ?? ''} ${p.merchantName ?? ''}'
                .toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();

    return SafeArea(
      bottom: false,
      child: ListView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 175),
        children: [
          const IosLargeTitleHeader(
            title: 'Products',
          ),
          const SizedBox(height: 14),

          TextField(
            decoration: const InputDecoration(
              hintText: 'Search products, brands, serials',
              prefixIcon: Icon(CupertinoIcons.search, size: 19),
            ),
            onChanged: (v) => setState(() => _search = v),
          ),
          const SizedBox(height: 12),

          IosSegmentedControl<String>(
            selected: _statusSegment,
            items: const [
              ('all', 'All'),
              ('active', 'Active'),
              ('expiring', 'Expiring'),
              ('expired', 'Expired'),
            ],
            onChanged: (v) => setState(() => _statusSegment = v),
          ),
          const SizedBox(height: 18),

          if (filtered.isEmpty)
            IosEmptyState(
              icon: CupertinoIcons.cube_box,
              title: all.isEmpty ? 'No Products Yet' : 'No Matching Items',
              subtitle: all.isEmpty
                  ? 'Scan a cash memo or warranty card, or add a product manually.'
                  : 'Try clearing your search or switching the filter above.',
              actionLabel: 'Scan / Add Product',
              onAction: widget.onAddProduct,
            )
          else
            IosGroupedCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              borderRadius: 22,
              child: Column(
                children: [
                  for (int i = 0; i < filtered.length; i++) ...[
                    IosBouncyTap(
                      pressedScale: 0.985,
                      onTap: () => Navigator.of(context).push(
                        CupertinoPageRoute<void>(
                          builder: (_) => ProductDetailScreen(
                            controller: widget.controller,
                            productId: filtered[i].id,
                          ),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                ProductCategoryBadge(
                                  category: filtered[i].category,
                                  size: 40,
                                  iconSize: 20,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        filtered[i].name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w400,
                                          fontSize: 15.5,
                                          letterSpacing: -0.2,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${filtered[i].brand ?? filtered[i].category.label(bangla: bangla)}'
                                        '${filtered[i].documents.isNotEmpty ? ' · ${filtered[i].documents.length} paper${filtered[i].documents.length == 1 ? '' : 's'}' : ''}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(fontSize: 12.5, color: muted),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                StatusBadge(
                                  status: filtered[i].overallWarrantyStatus,
                                  customLabel: filtered[i].primaryWarranty != null
                                      ? WarrantyUtils.formatTimeRemaining(
                                          startDate: filtered[i].primaryWarranty!.startDate,
                                          endDate: filtered[i].primaryWarranty!.endDate,
                                          compact: true,
                                        )
                                      : null,
                                ),
                              ],
                            ),
                            if (filtered[i].primaryWarranty != null) ...[
                              const SizedBox(height: 11),
                              WarrantyTimelineBar(
                                startDate: filtered[i].primaryWarranty!.startDate,
                                endDate: filtered[i].primaryWarranty!.endDate,
                                status: filtered[i].overallWarrantyStatus,
                                showDates: true,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    if (i < filtered.length - 1) const Divider(height: 1),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PendingPaperPhoto {
  final DocumentType type;
  final String fileName;
  final String? localPath;
  final Uint8List bytes;

  const _PendingPaperPhoto({
    required this.type,
    required this.fileName,
    this.localPath,
    required this.bytes,
  });
}

/// iOS Sheet for adding a new product with Cash Memo / Warranty Card / Payment Receipt
/// photo capture + automatic on-device OCR auto-fill.
Future<void> showAddProductSheet(
  BuildContext context,
  VaultController controller,
) async {
  final nameCtrl = TextEditingController();
  final brandCtrl = TextEditingController();
  final modelCtrl = TextEditingController();
  final serialCtrl = TextEditingController();
  final priceCtrl = TextEditingController();
  final merchantCtrl = TextEditingController();
  final ocrTextCtrl = TextEditingController();

  ProductCategory category = ProductCategory.smartphones;
  DateTime purchaseDate = DateTime.now();
  bool includeWarranty = true;
  int warrantyMonths = 12;

  DocumentType selectedPaperType = DocumentType.receipt;
  final List<_PendingPaperPhoto> attachedPapers = [];
  bool isScanning = false;
  bool showOcrDrawer = false;
  bool showMoreDetails = false;
  String? scanStatus;
  final picker = ImagePicker();

  void applyParsedData(
    ParsedReceiptData parsed,
    void Function(void Function()) setModalState,
  ) {
    setModalState(() {
      if (parsed.productName != null && parsed.productName!.isNotEmpty) {
        nameCtrl.text = parsed.productName!;
      }
      if (parsed.brand != null && parsed.brand!.isNotEmpty) {
        brandCtrl.text = parsed.brand!;
        showMoreDetails = true;
      }
      if (parsed.category != null) {
        category = parsed.category!;
      }
      if (parsed.modelNumber != null && parsed.modelNumber!.isNotEmpty) {
        modelCtrl.text = parsed.modelNumber!;
      }
      if (parsed.serialNumber != null && parsed.serialNumber!.isNotEmpty) {
        serialCtrl.text = parsed.serialNumber!;
        showMoreDetails = true;
      }
      if (parsed.purchasePrice != null) {
        priceCtrl.text = parsed.purchasePrice!.toStringAsFixed(0);
      }
      if (parsed.merchantName != null && parsed.merchantName!.isNotEmpty) {
        merchantCtrl.text = parsed.merchantName!;
        showMoreDetails = true;
      }
      if (parsed.purchaseDate != null) {
        purchaseDate = parsed.purchaseDate!;
      }
      if (parsed.warrantyMonths != null) {
        includeWarranty = true;
        final m = parsed.warrantyMonths!;
        if (m <= 6) {
          warrantyMonths = 6;
        } else if (m <= 12) {
          warrantyMonths = 12;
        } else if (m <= 24) {
          warrantyMonths = 24;
        } else {
          warrantyMonths = 36;
        }
      }
      scanStatus = parsed.filledCount > 0
          ? 'Auto-filled ${parsed.filledCount} field(s) from paper'
          : 'No structured fields matched — review or edit text below';
    });
  }

  Future<void> capturePaper(
    ImageSource source,
    void Function(void Function()) setModalState,
  ) async {
    try {
      final picked = await picker.pickImage(
        source: source,
        imageQuality: 95,
        maxWidth: 2400,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      String? savedPath;

      if (!kIsWeb) {
        final appDir = await getApplicationDocumentsDirectory();
        final vaultDir = Directory('${appDir.path}/vault_documents');
        if (!await vaultDir.exists()) {
          await vaultDir.create(recursive: true);
        }
        final safeName = '${DateTime.now().millisecondsSinceEpoch}_${picked.name}';
        final dest = File('${vaultDir.path}/$safeName');
        await dest.writeAsBytes(bytes);
        savedPath = dest.path;
      }

      setModalState(() {
        attachedPapers.add(
          _PendingPaperPhoto(
            type: selectedPaperType,
            fileName: picked.name,
            localPath: savedPath,
            bytes: bytes,
          ),
        );
        isScanning = true;
        scanStatus = 'Scanning ${selectedPaperType.label}...';
      });

      if (ReceiptOcrService.isNativeOcrSupported) {
        var result = await ReceiptOcrService.extractTextFromImagePath(picked.path);
        if (!result.hasText && savedPath != null) {
          result = await ReceiptOcrService.extractTextFromImagePath(savedPath);
        }
        setModalState(() => isScanning = false);
        if (result.hasText) {
          ocrTextCtrl.text = result.text!;
          showOcrDrawer = true;
          final parsed = ReceiptParser.parse(result.text!);
          applyParsedData(parsed, setModalState);
        } else {
          setModalState(() {
            showOcrDrawer = true;
            scanStatus = result.error ??
                'Photo saved. No readable text detected — try a closer, well-lit photo or paste text below.';
          });
        }
      } else {
        setModalState(() {
          isScanning = false;
          showOcrDrawer = true;
          scanStatus =
              'Photo attached! On Android/iOS it auto-scans via ML Kit. On Web, paste text below to auto-fill.';
        });
      }
    } catch (_) {
      setModalState(() {
        isScanning = false;
        scanStatus = 'Could not open camera/gallery on this device.';
      });
    }
  }

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final isDark = Theme.of(ctx).brightness == Brightness.dark;
      final accent = Theme.of(ctx).colorScheme.primary;
      final onAccent = Theme.of(ctx).colorScheme.onPrimary;
      final muted = Theme.of(ctx).colorScheme.onSurfaceVariant;

      return StatefulBuilder(
        builder: (ctx, setModalState) {
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.92,
            ),
            margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 12,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF161618) : Colors.white,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.1)
                    : Colors.black.withValues(alpha: 0.06),
              ),
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'New Product',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w400,
                          letterSpacing: -0.5,
                        ),
                      ),
                      IosGlassCircleButton(
                        icon: CupertinoIcons.xmark,
                        size: 34,
                        iconSize: 16,
                        onTap: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // SMART PAPER SCANNER CARD (Cash Memo / Warranty Card / Payment Receipt)
                  IosGroupedCard(
                    borderRadius: 18,
                    color: isDark ? const Color(0xFF1C1C1E) : const Color(0xFFF2F2F7),
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            IosIconBadge(
                              icon: CupertinoIcons.doc_text_viewfinder,
                              color: accent.withValues(alpha: 0.16),
                              iconColor: accent,
                              size: 32,
                              iconSize: 16,
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Scan Paper & Auto-Fill',
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  Text(
                                    'Cash memo, warranty card, or payment receipt',
                                    style: TextStyle(fontSize: 11.5, color: Color(0xFF8E8E93)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        IosSegmentedControl<DocumentType>(
                          selected: selectedPaperType,
                          items: const [
                            (DocumentType.receipt, 'Cash Memo'),
                            (DocumentType.warrantyCertificate, 'Warranty Card'),
                            (DocumentType.invoice, 'Payment'),
                          ],
                          onChanged: (t) => setModalState(() => selectedPaperType = t),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: IosBouncyTap(
                                onTap: isScanning
                                    ? null
                                    : () => capturePaper(ImageSource.camera, setModalState),
                                child: Container(
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: accent,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(CupertinoIcons.camera_fill, size: 17, color: onAccent),
                                      const SizedBox(width: 7),
                                      Text(
                                        'Camera',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w400,
                                          fontSize: 13.5,
                                          color: onAccent,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: IosBouncyTap(
                                onTap: isScanning
                                    ? null
                                    : () => capturePaper(ImageSource.gallery, setModalState),
                                child: Container(
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? Colors.white.withValues(alpha: 0.1)
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: isDark
                                          ? Colors.white.withValues(alpha: 0.12)
                                          : Colors.black.withValues(alpha: 0.08),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(CupertinoIcons.photo_on_rectangle, size: 17),
                                      SizedBox(width: 7),
                                      Text(
                                        'Gallery',
                                        style: TextStyle(fontWeight: FontWeight.w400, fontSize: 13.5),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        if (isScanning) ...[
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const CupertinoActivityIndicator(radius: 9),
                              const SizedBox(width: 10),
                              Text(
                                scanStatus ?? 'Reading paper text...',
                                style: TextStyle(fontSize: 12.5, color: accent),
                              ),
                            ],
                          ),
                        ] else if (scanStatus != null) ...[
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Icon(CupertinoIcons.sparkles, size: 15, color: accent),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  scanStatus!,
                                  style: TextStyle(fontSize: 12, color: muted),
                                ),
                              ),
                            ],
                          ),
                        ],

                        // Attached paper thumbnails
                        if (attachedPapers.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 78,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: attachedPapers.length,
                              separatorBuilder: (_, __) => const SizedBox(width: 10),
                              itemBuilder: (_, idx) {
                                final paper = attachedPapers[idx];
                                return Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: SizedBox(
                                        width: 74,
                                        height: 74,
                                        child: Image.memory(
                                          paper.bytes,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      left: 4,
                                      right: 4,
                                      bottom: 4,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(alpha: 0.72),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          paper.type == DocumentType.warrantyCertificate
                                              ? 'Warranty'
                                              : paper.type == DocumentType.invoice
                                                  ? 'Payment'
                                                  : 'Memo',
                                          textAlign: TextAlign.center,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 9.5,
                                            color: Colors.white,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: -5,
                                      right: -5,
                                      child: GestureDetector(
                                        onTap: () => setModalState(
                                          () => attachedPapers.removeAt(idx),
                                        ),
                                        child: Container(
                                          width: 20,
                                          height: 20,
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Color(0xFFFF453A),
                                          ),
                                          child: const Icon(
                                            CupertinoIcons.xmark,
                                            size: 11,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ],

                        // Expandable OCR text / manual paste parser
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () => setModalState(() => showOcrDrawer = !showOcrDrawer),
                          child: Row(
                            children: [
                              Text(
                                showOcrDrawer
                                    ? 'Hide scanned text'
                                    : 'View or paste receipt text to auto-fill',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: accent,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                showOcrDrawer
                                    ? CupertinoIcons.chevron_up
                                    : CupertinoIcons.chevron_down,
                                size: 13,
                                color: accent,
                              ),
                            ],
                          ),
                        ),
                        if (showOcrDrawer) ...[
                          const SizedBox(height: 8),
                          TextField(
                            controller: ocrTextCtrl,
                            maxLines: 4,
                            style: const TextStyle(fontSize: 12.5),
                            decoration: const InputDecoration(
                              hintText:
                                  'Paste or edit scanned cash memo / warranty card text here...',
                            ),
                          ),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: FilledButton.tonalIcon(
                              onPressed: () {
                                if (ocrTextCtrl.text.trim().isEmpty) {
                                  setModalState(() {
                                    scanStatus = 'No text to parse — capture a clearer photo or paste receipt text first.';
                                  });
                                  return;
                                }
                                final parsed = ReceiptParser.parse(ocrTextCtrl.text);
                                applyParsedData(parsed, setModalState);
                              },
                              icon: const Icon(CupertinoIcons.sparkles, size: 15),
                              label: const Text('Auto-Fill Fields'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(hintText: 'Product Name *'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<ProductCategory>(
                    initialValue: category,
                    decoration: const InputDecoration(hintText: 'Category'),
                    items: ProductCategory.values
                        .map((c) => DropdownMenuItem(value: c, child: Text(c.label())))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setModalState(() => category = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(hintText: 'Purchase Price (BDT)'),
                  ),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () => setModalState(() => showMoreDetails = !showMoreDetails),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Text(
                            showMoreDetails
                                ? 'Hide extra details'
                                : 'Add brand, model, serial or store (optional)',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                              color: accent,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            showMoreDetails
                                ? CupertinoIcons.chevron_up
                                : CupertinoIcons.chevron_down,
                            size: 13,
                            color: accent,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (showMoreDetails) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: brandCtrl,
                            decoration: const InputDecoration(hintText: 'Brand'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: modelCtrl,
                            decoration: const InputDecoration(hintText: 'Model'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: serialCtrl,
                      decoration: const InputDecoration(hintText: 'Serial / IMEI Number'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: merchantCtrl,
                      decoration: const InputDecoration(hintText: 'Shop / Merchant'),
                    ),
                  ],
                  const SizedBox(height: 10),
                  IosGroupedCard(
                    borderRadius: 16,
                    color: isDark ? const Color(0xFF1C1C1E) : const Color(0xFFF2F2F7),
                    child: Column(
                      children: [
                        ListTile(
                          dense: true,
                          title: const Text('Purchase Date', style: TextStyle(fontSize: 14.5)),
                          trailing: Text(
                            WarrantyUtils.formatDate(purchaseDate),
                            style: TextStyle(color: accent, fontWeight: FontWeight.w400),
                          ),
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: purchaseDate,
                              firstDate: DateTime(2005),
                              lastDate: DateTime(2040),
                            );
                            if (picked != null) setModalState(() => purchaseDate = picked);
                          },
                        ),
                        const Divider(indent: 16, endIndent: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Add Manufacturer Warranty', style: TextStyle(fontSize: 14.5)),
                              CupertinoSwitch(
                                value: includeWarranty,
                                activeTrackColor: const Color(0xFF30D158),
                                onChanged: (v) => setModalState(() => includeWarranty = v),
                              ),
                            ],
                          ),
                        ),
                        if (includeWarranty) ...[
                          const Divider(indent: 16, endIndent: 16),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                            child: IosSegmentedControl<int>(
                              selected: warrantyMonths,
                              items: const [
                                (6, '6 mo'),
                                (12, '1 yr'),
                                (24, '2 yrs'),
                                (36, '3 yrs'),
                              ],
                              onChanged: (m) => setModalState(() => warrantyMonths = m),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () async {
                        if (nameCtrl.text.trim().isEmpty) return;
                        final parsedPrice = double.tryParse(priceCtrl.text.trim());
                        final endDate = includeWarranty
                            ? DateTime(
                                purchaseDate.year,
                                purchaseDate.month + warrantyMonths,
                                purchaseDate.day,
                              )
                            : null;
                        final initialDocs = attachedPapers
                            .map(
                              (p) => (
                                type: p.type,
                                fileName: p.fileName,
                                localPath: p.localPath,
                                imageBase64: p.bytes.length <= 450000
                                    ? base64Encode(p.bytes)
                                    : null,
                                fileSizeBytes: p.bytes.length,
                              ),
                            )
                            .toList();

                        await controller.addProduct(
                          name: nameCtrl.text.trim(),
                          category: category,
                          brand: brandCtrl.text.trim().isEmpty ? null : brandCtrl.text.trim(),
                          modelNumber: modelCtrl.text.trim().isEmpty ? null : modelCtrl.text.trim(),
                          serialNumber: serialCtrl.text.trim().isEmpty ? null : serialCtrl.text.trim(),
                          purchaseDate: purchaseDate,
                          purchasePrice: parsedPrice,
                          merchantName: merchantCtrl.text.trim().isEmpty ? null : merchantCtrl.text.trim(),
                          initialWarrantyProvider: brandCtrl.text.trim().isEmpty
                              ? (merchantCtrl.text.trim().isEmpty ? 'Manufacturer' : merchantCtrl.text.trim())
                              : brandCtrl.text.trim(),
                          initialWarrantyEndDate: endDate,
                          initialDocuments: initialDocs,
                        );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                      },
                      child: Text(
                        attachedPapers.isEmpty
                            ? 'Save to Vault'
                            : 'Save Product & ${attachedPapers.length} Paper(s)',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
