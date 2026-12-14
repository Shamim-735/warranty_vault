import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import '../../core/constants/categories.dart';
import '../../core/utils/warranty_utils.dart';
import '../../data/models/models.dart';
import '../../logic/vault_controller.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/status_badge.dart';

class ProductDetailScreen extends StatelessWidget {
  final VaultController controller;
  final String productId;

  const ProductDetailScreen({
    super.key,
    required this.controller,
    required this.productId,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final accent = Theme.of(context).colorScheme.primary;
        final muted = Theme.of(context).colorScheme.onSurfaceVariant;
        final product = controller.findProduct(productId);

        if (product == null) {
          return Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: IosGlassCircleButton(
                        icon: CupertinoIcons.back,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ),
                  const Expanded(child: Center(child: Text('Product not found'))),
                ],
              ),
            ),
          );
        }

        final bangla = controller.preferences.banglaLabels;

        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: ListView(
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 42),
              children: [
                IosLargeTitleHeader(
                  eyebrow: product.category.label(bangla: bangla),
                  title: product.name,
                  leading: IosGlassCircleButton(
                    icon: CupertinoIcons.back,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  actions: [
                    IosGlassCircleButton(
                      icon: CupertinoIcons.trash,
                      iconColor: const Color(0xFFFF453A),
                      tooltip: 'Delete Product',
                      onTap: () async {
                        final confirm = await showCupertinoDialog<bool>(
                          context: context,
                          builder: (ctx) => CupertinoAlertDialog(
                            title: const Text('Delete Product?'),
                            content: const Padding(
                              padding: EdgeInsets.only(top: 6),
                              child: Text('This removes the product, its warranties, and repair logs.'),
                            ),
                            actions: [
                              CupertinoDialogAction(
                                onPressed: () => Navigator.of(ctx).pop(false),
                                child: const Text('Cancel'),
                              ),
                              CupertinoDialogAction(
                                isDestructiveAction: true,
                                onPressed: () => Navigator.of(ctx).pop(true),
                                child: const Text('Delete'),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          await controller.deleteProduct(product.id);
                          if (context.mounted) Navigator.of(context).pop();
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Overview Specs Card
                IosGroupedCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            WarrantyUtils.formatCurrency(
                              product.purchasePrice,
                              currency: product.currency,
                            ),
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w400,
                              letterSpacing: -0.5,
                            ),
                          ),
                          StatusBadge(status: product.overallWarrantyStatus),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 24,
                        runSpacing: 12,
                        children: [
                          _SpecItem('Brand', product.brand ?? '—'),
                          _SpecItem('Model', product.modelNumber ?? '—'),
                          _SpecItem('Serial / IMEI', product.serialNumber ?? '—'),
                          _SpecItem('Merchant', product.merchantName ?? '—'),
                          _SpecItem('Purchased', WarrantyUtils.formatDate(product.purchaseDate)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Warranties Section
                _SectionRow(
                  title: 'Warranties (${product.warranties.length})',
                  actionLabel: 'Add',
                  accent: accent,
                  onAction: () => _showAddWarrantySheet(context, product.id),
                ),
                const SizedBox(height: 8),
                IosGroupedCard(
                  child: product.warranties.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(18),
                          child: Text('No warranties added yet.', style: TextStyle(color: muted)),
                        )
                      : Column(
                          children: [
                            for (int i = 0; i < product.warranties.length; i++) ...[
                              Padding(
                                padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        IosIconBadge(
                                          icon: CupertinoIcons.shield_fill,
                                          color: warrantyStatusColor(product.warranties[i].computed.status, accent: accent).withValues(alpha: 0.14),
                                          iconColor: warrantyStatusColor(product.warranties[i].computed.status, accent: accent),
                                          size: 34,
                                          iconSize: 17,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '${product.warranties[i].warrantyType.label} • ${product.warranties[i].provider}',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w400,
                                                  fontSize: 14.5,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                WarrantyUtils.formatTimeRemaining(
                                                  startDate: product.warranties[i].startDate,
                                                  endDate: product.warranties[i].endDate,
                                                ),
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w400,
                                                  color: warrantyStatusColor(
                                                    product.warranties[i].computed.status,
                                                    accent: accent,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        StatusBadge(status: product.warranties[i].computed.status),
                                        IconButton(
                                          icon: const Icon(CupertinoIcons.trash, size: 17),
                                          onPressed: () => controller.deleteWarranty(
                                            product.id,
                                            product.warranties[i].id,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Padding(
                                      padding: const EdgeInsets.only(right: 6),
                                      child: WarrantyTimelineBar(
                                        startDate: product.warranties[i].startDate,
                                        endDate: product.warranties[i].endDate,
                                        status: product.warranties[i].computed.status,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (i < product.warranties.length - 1)
                                const Divider(indent: 62, endIndent: 16),
                            ],
                          ],
                        ),
                ),
                const SizedBox(height: 22),

                // Cash Memos, Warranty Cards & Payment Receipts
                _SectionRow(
                  title: 'Papers & Receipts (${product.documents.length})',
                  actionLabel: 'Add Photo / File',
                  accent: accent,
                  onAction: () => _showAddDocumentMenu(context, product.id),
                ),
                const SizedBox(height: 8),
                IosGroupedCard(
                  child: product.documents.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(18),
                          child: Text(
                            'Add photos of your cash memo, warranty card, or payment receipt.',
                            style: TextStyle(color: muted, fontSize: 13.5),
                          ),
                        )
                      : Column(
                          children: [
                            for (int i = 0; i < product.documents.length; i++) ...[
                              _DocumentRow(
                                doc: product.documents[i],
                                onOpen: () => _openDocument(context, product.documents[i]),
                                onDelete: () => controller.deleteDocument(
                                  product.id,
                                  product.documents[i].id,
                                ),
                              ),
                              if (i < product.documents.length - 1)
                                const Divider(indent: 70, endIndent: 16),
                            ],
                          ],
                        ),
                ),
                const SizedBox(height: 22),

                // Repair History
                _SectionRow(
                  title: 'Repair History (${product.repairs.length})',
                  actionLabel: 'Log Repair',
                  accent: accent,
                  onAction: () => _showAddRepairSheet(context, product.id),
                ),
                const SizedBox(height: 8),
                IosGroupedCard(
                  child: product.repairs.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(18),
                          child: Text('No service or repair history logged.', style: TextStyle(color: muted)),
                        )
                      : Column(
                          children: [
                            for (int i = 0; i < product.repairs.length; i++) ...[
                              ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                leading: IosIconBadge(
                                  icon: CupertinoIcons.wrench_fill,
                                  color: accent.withValues(alpha: 0.14),
                                  iconColor: accent,
                                  size: 34,
                                  iconSize: 16,
                                ),
                                title: Text(
                                  product.repairs[i].serviceCentre,
                                  style: const TextStyle(fontWeight: FontWeight.w400, fontSize: 14.5),
                                ),
                                subtitle: Text(
                                  '${product.repairs[i].problemDescription} • ${WarrantyUtils.formatDate(product.repairs[i].serviceDate)}',
                                  style: TextStyle(fontSize: 12.5, color: muted),
                                ),
                                trailing: Text(
                                  WarrantyUtils.formatCurrency(
                                    product.repairs[i].repairCost,
                                    currency: product.repairs[i].currency,
                                  ),
                                  style: const TextStyle(fontWeight: FontWeight.w400, fontSize: 13.5),
                                ),
                              ),
                              if (i < product.repairs.length - 1)
                                const Divider(indent: 62, endIndent: 16),
                            ],
                          ],
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showAddDocumentMenu(BuildContext context, String productId) async {
    final docType = await showCupertinoModalPopup<DocumentType>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: const Text('Select Paper Type'),
        message: const Text('Choose what kind of document you want to save.'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () => Navigator.of(ctx).pop(DocumentType.receipt),
            child: const Text('Cash Memo / Receipt'),
          ),
          CupertinoActionSheetAction(
            onPressed: () => Navigator.of(ctx).pop(DocumentType.warrantyCertificate),
            child: const Text('Warranty Card'),
          ),
          CupertinoActionSheetAction(
            onPressed: () => Navigator.of(ctx).pop(DocumentType.invoice),
            child: const Text('Payment Receipt / Invoice'),
          ),
          CupertinoActionSheetAction(
            onPressed: () => Navigator.of(ctx).pop(DocumentType.repairInvoice),
            child: const Text('Repair Invoice'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Cancel'),
        ),
      ),
    );
    if (docType == null || !context.mounted) return;

    final source = await showCupertinoModalPopup<String>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text('Add ${docType.label}'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () => Navigator.of(ctx).pop('camera'),
            child: const Text('Take Photo (Camera)'),
          ),
          CupertinoActionSheetAction(
            onPressed: () => Navigator.of(ctx).pop('gallery'),
            child: const Text('Choose Photo from Gallery'),
          ),
          CupertinoActionSheetAction(
            onPressed: () => Navigator.of(ctx).pop('file'),
            child: const Text('Choose PDF / File'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Cancel'),
        ),
      ),
    );
    if (source == null || !context.mounted) return;

    if (source == 'camera' || source == 'gallery') {
      await _pickImageDocument(
        productId,
        docType,
        source == 'camera' ? ImageSource.camera : ImageSource.gallery,
      );
    } else {
      await _pickFileDocument(productId, docType);
    }
  }

  Future<void> _pickImageDocument(
    String productId,
    DocumentType type,
    ImageSource source,
  ) async {
    final picked = await ImagePicker().pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1600,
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

    await controller.addDocument(
      productId: productId,
      type: type,
      fileName: picked.name,
      localPath: savedPath,
      imageBase64: bytes.length <= 450000 ? base64Encode(bytes) : null,
      fileSizeBytes: bytes.length,
    );
  }

  Future<void> _pickFileDocument(String productId, DocumentType type) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg', 'webp'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final picked = result.files.first;
    String? savedPath = picked.path;
    String? b64;

    final isImg = picked.name.toLowerCase().endsWith('.png') ||
        picked.name.toLowerCase().endsWith('.jpg') ||
        picked.name.toLowerCase().endsWith('.jpeg') ||
        picked.name.toLowerCase().endsWith('.webp');

    if (isImg && picked.bytes != null && picked.bytes!.length <= 450000) {
      b64 = base64Encode(picked.bytes!);
    }

    if (!kIsWeb && picked.path != null) {
      final appDir = await getApplicationDocumentsDirectory();
      final vaultDir = Directory('${appDir.path}/vault_documents');
      if (!await vaultDir.exists()) {
        await vaultDir.create(recursive: true);
      }
      final safeName = '${DateTime.now().millisecondsSinceEpoch}_${picked.name}';
      final dest = File('${vaultDir.path}/$safeName');
      await File(picked.path!).copy(dest.path);
      savedPath = dest.path;
    }

    await controller.addDocument(
      productId: productId,
      type: type,
      fileName: picked.name,
      localPath: savedPath,
      imageBase64: b64,
      fileSizeBytes: picked.size,
    );
  }

  void _openDocument(BuildContext context, VaultDocument doc) {
    if (doc.imageBase64 != null) {
      final bytes = base64Decode(doc.imageBase64!);
      Navigator.of(context).push(
        CupertinoPageRoute<void>(
          builder: (_) => _FullScreenPhotoViewer(
            title: doc.documentType.label,
            subtitle: doc.fileName,
            image: Image.memory(bytes, fit: BoxFit.contain),
          ),
        ),
      );
      return;
    }
    if (!kIsWeb && doc.localPath != null) {
      if (doc.isImage && File(doc.localPath!).existsSync()) {
        Navigator.of(context).push(
          CupertinoPageRoute<void>(
            builder: (_) => _FullScreenPhotoViewer(
              title: doc.documentType.label,
              subtitle: doc.fileName,
              image: Image.file(File(doc.localPath!), fit: BoxFit.contain),
            ),
          ),
        );
      } else {
        OpenFilex.open(doc.localPath!);
      }
    }
  }

  Future<void> _showAddWarrantySheet(BuildContext context, String productId) async {
    final providerCtrl = TextEditingController();
    final coverageCtrl = TextEditingController();
    WarrantyType type = WarrantyType.manufacturer;
    DateTime start = DateTime.now();
    DateTime end = DateTime(start.year + 1, start.month, start.day);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return StatefulBuilder(
          builder: (ctx, setModalState) => Container(
            margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 16,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF161618) : Colors.white,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Add Warranty', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w400)),
                const SizedBox(height: 14),
                DropdownButtonFormField<WarrantyType>(
                  initialValue: type,
                  decoration: const InputDecoration(hintText: 'Warranty Type'),
                  items: WarrantyType.values
                      .map((w) => DropdownMenuItem(value: w, child: Text(w.label)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => type = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: providerCtrl,
                  decoration: const InputDecoration(hintText: 'Provider *'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: coverageCtrl,
                  decoration: const InputDecoration(hintText: 'Coverage Details'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final p = await showDatePicker(
                            context: ctx,
                            initialDate: start,
                            firstDate: DateTime(2005),
                            lastDate: DateTime(2040),
                          );
                          if (p != null) setModalState(() => start = p);
                        },
                        child: Text('Start: ${WarrantyUtils.formatDate(start)}'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final p = await showDatePicker(
                            context: ctx,
                            initialDate: end,
                            firstDate: DateTime(2005),
                            lastDate: DateTime(2045),
                          );
                          if (p != null) setModalState(() => end = p);
                        },
                        child: Text('End: ${WarrantyUtils.formatDate(end)}'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () async {
                      if (providerCtrl.text.trim().isEmpty) return;
                      await controller.addWarranty(
                        productId: productId,
                        type: type,
                        provider: providerCtrl.text.trim(),
                        startDate: start,
                        endDate: end,
                        coverageDetails:
                            coverageCtrl.text.trim().isEmpty ? null : coverageCtrl.text.trim(),
                      );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    },
                    child: const Text('Save Warranty'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showAddRepairSheet(BuildContext context, String productId) async {
    final centreCtrl = TextEditingController();
    final problemCtrl = TextEditingController();
    final costCtrl = TextEditingController();
    DateTime serviceDate = DateTime.now();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return Container(
          margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF161618) : Colors.white,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Log Repair', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w400)),
              const SizedBox(height: 14),
              TextField(
                controller: centreCtrl,
                decoration: const InputDecoration(hintText: 'Service Centre *'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: problemCtrl,
                decoration: const InputDecoration(hintText: 'Issue / Service Performed *'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: costCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: 'Repair Cost (BDT)'),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    if (centreCtrl.text.trim().isEmpty || problemCtrl.text.trim().isEmpty) return;
                    await controller.addRepair(
                      productId: productId,
                      serviceCentre: centreCtrl.text.trim(),
                      serviceDate: serviceDate,
                      problemDescription: problemCtrl.text.trim(),
                      repairCost: double.tryParse(costCtrl.text.trim()) ?? 0,
                    );
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                  child: const Text('Save Repair Record'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DocumentRow extends StatelessWidget {
  final VaultDocument doc;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  const _DocumentRow({
    required this.doc,
    required this.onOpen,
    required this.onDelete,
  });

  Widget _buildLeading() {
    if (doc.imageBase64 != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 42,
          height: 42,
          child: Image.memory(base64Decode(doc.imageBase64!), fit: BoxFit.cover),
        ),
      );
    }
    if (!kIsWeb && doc.localPath != null && doc.isImage && File(doc.localPath!).existsSync()) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 42,
          height: 42,
          child: Image.file(File(doc.localPath!), fit: BoxFit.cover),
        ),
      );
    }
    return const IosIconBadge(
      icon: CupertinoIcons.doc_text_fill,
      color: Color(0xFF0A84FF),
      size: 40,
      iconSize: 19,
    );
  }

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: _buildLeading(),
      title: Text(
        doc.documentType.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w400),
      ),
      subtitle: Text(
        '${doc.fileName} • ${(doc.fileSizeBytes / 1024).toStringAsFixed(1)} KB',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 12, color: muted),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(CupertinoIcons.eye, size: 18),
            tooltip: 'View',
            onPressed: onOpen,
          ),
          IconButton(
            icon: const Icon(CupertinoIcons.trash, size: 17),
            tooltip: 'Delete',
            onPressed: onDelete,
          ),
        ],
      ),
      onTap: onOpen,
    );
  }
}

class _FullScreenPhotoViewer extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget image;

  const _FullScreenPhotoViewer({
    required this.title,
    required this.subtitle,
    required this.image,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 4.5,
                child: image,
              ),
            ),
            Positioned(
              top: 12,
              left: 16,
              right: 16,
              child: Row(
                children: [
                  IosGlassCircleButton(
                    icon: CupertinoIcons.back,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w400,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionRow extends StatelessWidget {
  final String title;
  final String actionLabel;
  final Color accent;
  final VoidCallback onAction;

  const _SectionRow({
    required this.title,
    required this.actionLabel,
    required this.accent,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w400, letterSpacing: -0.3),
          ),
          CupertinoButton(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            onPressed: onAction,
            child: Text(
              '+ $actionLabel',
              style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w400, color: accent),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpecItem extends StatelessWidget {
  final String label;
  final String value;

  const _SpecItem(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11.5, color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400)),
      ],
    );
  }
}
