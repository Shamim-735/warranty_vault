import '../constants/categories.dart';

class ParsedReceiptData {
  final String? productName;
  final String? brand;
  final ProductCategory? category;
  final String? modelNumber;
  final String? serialNumber;
  final double? purchasePrice;
  final String? merchantName;
  final DateTime? purchaseDate;
  final int? warrantyMonths;

  const ParsedReceiptData({
    this.productName,
    this.brand,
    this.category,
    this.modelNumber,
    this.serialNumber,
    this.purchasePrice,
    this.merchantName,
    this.purchaseDate,
    this.warrantyMonths,
  });

  int get filledCount {
    var count = 0;
    if (productName != null && productName!.isNotEmpty) count++;
    if (brand != null && brand!.isNotEmpty) count++;
    if (category != null) count++;
    if (modelNumber != null && modelNumber!.isNotEmpty) count++;
    if (serialNumber != null && serialNumber!.isNotEmpty) count++;
    if (purchasePrice != null) count++;
    if (merchantName != null && merchantName!.isNotEmpty) count++;
    if (purchaseDate != null) count++;
    if (warrantyMonths != null) count++;
    return count;
  }
}

/// Extracts product, pricing, merchant, serial, date, and warranty fields from
/// raw OCR text of a Cash Memo, Warranty Card, or Payment Receipt.
class ReceiptParser {
  static const List<String> _knownBrands = [
    'Samsung',
    'Apple',
    'Walton',
    'Sony',
    'LG',
    'Xiaomi',
    'Redmi',
    'Poco',
    'Realme',
    'Oppo',
    'Vivo',
    'OnePlus',
    'Google',
    'Asus',
    'Acer',
    'HP',
    'Dell',
    'Lenovo',
    'MSI',
    'Gigabyte',
    'Singer',
    'Vision',
    'Minister',
    'Sharp',
    'Whirlpool',
    'Gree',
    'Daikin',
    'Midea',
    'Canon',
    'Nikon',
    'TP-Link',
    'JBL',
    'Anker',
    'Philips',
    'Panasonic',
    'Miyako',
    'Nova',
    'RFL',
    'Logitech',
    'Baseus',
    'Ugreen',
    'A4Tech',
    'Havit',
    'Fantech',
    'Rapoo',
    'Razer',
    'Corsair',
    'AMD',
    'Intel',
    'Nvidia',
    'Kingston',
    'SanDisk',
    'Seagate',
    'Transcend',
    'Western Digital',
    'Hikvision',
    'MikroTik',
    'Tenda',
    'D-Link',
    'Epson',
    'Brother',
    'Infinix',
    'Tecno',
    'Itel',
    'Symphony',
    'Motorola',
    'Nothing',
    'Nokia',
    'Huawei',
    'Honor',
    'Haier',
    'Hitachi',
    'Carrier',
    'General',
    'Jamuna',
    'Marcel',
    'MyOne',
    'Rangs',
    'Bajaj',
    'Kiam',
    'Prestige',
    'Bosch',
  ];

  static const List<String> _knownMerchants = [
    'Star Tech',
    'Ryans',
    'Tech Land',
    'Pickaboo',
    'Gadget & Gear',
    'Walton Plaza',
    'Best Electronics',
    'Transcom Digital',
    'Singer Bangladesh',
    'Singer',
    'Butterfly',
    'Daraz',
    'Apple Gadgets',
    'Sumash Tech',
    'Rio International',
    'Chaldal',
    'Shwapno',
    'Startech',
    'Global Brand',
    'UCC',
    'Computer Source',
    'Smart Technologies',
    'Rangs Electronics',
  ];

  static ParsedReceiptData parse(String rawText) {
    final normalized = rawText.replaceAll('\r\n', '\n').trim();
    if (normalized.isEmpty) return const ParsedReceiptData();

    final lines = normalized
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    final brand = _extractBrand(normalized);
    final merchant = _extractMerchant(lines, normalized);
    final serial = _extractSerial(normalized);
    final model = _extractModel(normalized);
    final price = _extractPrice(lines, normalized);
    final date = _extractDate(normalized);
    final warrantyMonths = _extractWarrantyMonths(normalized);
    final productName = _extractProductName(lines, brand: brand, merchant: merchant);
    final category = _inferCategory('${productName ?? ''} $normalized');

    return ParsedReceiptData(
      productName: productName,
      brand: brand,
      category: category,
      modelNumber: model,
      serialNumber: serial,
      purchasePrice: price,
      merchantName: merchant,
      purchaseDate: date,
      warrantyMonths: warrantyMonths,
    );
  }

  static String? _extractBrand(String text) {
    final lower = text.toLowerCase();
    for (final b in _knownBrands) {
      final escaped = RegExp.escape(b.toLowerCase());
      if (RegExp(r'\b' + escaped + r'\b').hasMatch(lower)) {
        return b;
      }
    }
    final labeled = RegExp(
      r'(?:brand|make|manufacturer)\s*[:\-]\s*([A-Za-z0-9 &\-]{2,30})',
      caseSensitive: false,
    ).firstMatch(text);
    return labeled?.group(1)?.trim();
  }

  static String? _extractMerchant(List<String> lines, String text) {
    final lower = text.toLowerCase();
    for (final m in _knownMerchants) {
      if (lower.contains(m.toLowerCase())) return m;
    }
    final labeled = RegExp(
      r'(?:shop|store|dealer|merchant|seller|showroom|company|vendor)\s*(?:name)?\s*[:\-]\s*([^\n]{2,45})',
      caseSensitive: false,
    ).firstMatch(text);
    if (labeled != null) return labeled.group(1)?.trim();

    // Fallback: top header line of cash memo if it looks like a store/company name
    for (final line in lines.take(4)) {
      if (line.length >= 4 &&
          line.length <= 48 &&
          !RegExp(
            r'^(cash\s*memo|invoice|sales\s*invoice|receipt|warranty|tax|vat|bin|bill|date|sl|no\b|customer|phone|mobile|tel|email|www\.|http)',
            caseSensitive: false,
          ).hasMatch(line) &&
          !RegExp(r'^[\d\s\-\/\.\+:]+$').hasMatch(line)) {
        return line;
      }
    }
    return null;
  }

  static String? _extractSerial(String text) {
    final match = RegExp(
      r'(?:serial\s*(?:no|number|#)?|s\/n|sn|imei(?:\s*1)?|sl\s*no)\s*[:\-#.]*\s*([A-Za-z0-9\-]{5,24})',
      caseSensitive: false,
    ).firstMatch(text);
    return match?.group(1)?.trim();
  }

  static String? _extractModel(String text) {
    final match = RegExp(
      r'(?:model\s*(?:no|number|#)?|part\s*no|sku)\s*[:\-#.]*\s*([A-Za-z0-9\-\/]{2,24})',
      caseSensitive: false,
    ).firstMatch(text);
    return match?.group(1)?.trim();
  }

  static double? _extractPrice(List<String> lines, String text) {
    // 1. Prefer lines with Total / Grand Total / Net Payable / Paid / Price / Amount
    final priorityRegex = RegExp(
      r'(?:grand\s*total|net\s*payable|net\s*amount|total\s*payable|total\s*amount|sub\s*total|total|paid|amount|price|mrp|tk\.?|bdt|৳)\s*[:\-=]?\s*(?:bdt|tk\.?|৳|\$)?\s*([0-9][0-9,]*(?:\.[0-9]{1,2})?)',
      caseSensitive: false,
    );
    final candidates = <double>[];
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (RegExp(
        r'(?:grand\s*total|net\s*payable|net\s*amount|total|paid|price|amount|bdt|tk\.?|৳)',
        caseSensitive: false,
      ).hasMatch(line)) {
        var foundOnLine = false;
        for (final m in priorityRegex.allMatches(line)) {
          final raw = m.group(1)?.replaceAll(',', '');
          final val = double.tryParse(raw ?? '');
          if (val != null && val >= 50 && val <= 10000000) {
            candidates.add(val);
            foundOnLine = true;
          }
        }
        // Handle tabular invoices where "Grand Total" is on line i and the number is on line i+1
        if (!foundOnLine && i + 1 < lines.length) {
          final nextNum = RegExp(r'^(?:bdt|tk\.?|৳|\$)?\s*([0-9][0-9,]*(?:\.[0-9]{1,2})?)\s*(?:\/-)?$',
                  caseSensitive: false)
              .firstMatch(lines[i + 1]);
          if (nextNum != null) {
            final val = double.tryParse((nextNum.group(1) ?? '').replaceAll(',', ''));
            if (val != null && val >= 50 && val <= 10000000) {
              candidates.add(val);
            }
          }
        }
      }
    }
    if (candidates.isNotEmpty) {
      candidates.sort();
      return candidates.last;
    }

    // 2. Fallback: currency-prefixed numbers anywhere
    final currencyRegex = RegExp(
      r'(?:৳|BDT|Tk\.?|Rs\.?)\s*([0-9][0-9,]*(?:\.[0-9]{1,2})?)',
      caseSensitive: false,
    );
    for (final m in currencyRegex.allMatches(text)) {
      final val = double.tryParse((m.group(1) ?? '').replaceAll(',', ''));
      if (val != null && val >= 50 && val <= 10000000) {
        candidates.add(val);
      }
    }
    if (candidates.isNotEmpty) {
      candidates.sort();
      return candidates.last;
    }

    // 3. Fallback: formatted money numbers like 12,500 or 45000.00
    final formattedMoney = RegExp(r'\b(\d{1,3}(?:,\d{2,3})+(?:\.\d{2})?|\d{3,7}\.\d{2})\b');
    for (final m in formattedMoney.allMatches(text)) {
      final val = double.tryParse((m.group(1) ?? '').replaceAll(',', ''));
      if (val != null && val >= 100 && val <= 10000000) {
        candidates.add(val);
      }
    }
    if (candidates.isNotEmpty) {
      candidates.sort();
      return candidates.last;
    }
    return null;
  }

  static DateTime? _extractDate(String text) {
    // YYYY-MM-DD or YYYY/MM/DD
    final iso = RegExp(r'\b(20\d{2})[\-\/\.](\d{1,2})[\-\/\.](\d{1,2})\b').firstMatch(text);
    if (iso != null) {
      final y = int.tryParse(iso.group(1)!);
      final m = int.tryParse(iso.group(2)!);
      final d = int.tryParse(iso.group(3)!);
      if (y != null && m != null && d != null && m >= 1 && m <= 12 && d >= 1 && d <= 31) {
        return DateTime(y, m, d);
      }
    }

    // DD/MM/YYYY or DD-MM-YYYY (standard Bangladesh cash memo format)
    final dmy = RegExp(r'\b(\d{1,2})[\-\/\.](\d{1,2})[\-\/\.](20\d{2}|\d{2})\b').firstMatch(text);
    if (dmy != null) {
      final d = int.tryParse(dmy.group(1)!);
      final m = int.tryParse(dmy.group(2)!);
      var y = int.tryParse(dmy.group(3)!);
      if (y != null && y < 100) y += 2000;
      if (y != null && m != null && d != null && m >= 1 && m <= 12 && d >= 1 && d <= 31) {
        return DateTime(y, m, d);
      }
    }

    const months = {
      'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'may': 5, 'jun': 6,
      'jul': 7, 'aug': 8, 'sep': 9, 'oct': 10, 'nov': 11, 'dec': 12,
    };

    // "13 Dec 2026" or "13-Dec-2026" or "13 Dec, 2026"
    final dMonY = RegExp(
      r'\b(\d{1,2})[\s\-]+(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*[\s,\-]+(20\d{2}|\d{2})\b',
      caseSensitive: false,
    ).firstMatch(text);
    if (dMonY != null) {
      final d = int.tryParse(dMonY.group(1)!);
      final m = months[dMonY.group(2)!.toLowerCase().substring(0, 3)];
      var y = int.tryParse(dMonY.group(3)!);
      if (y != null && y < 100) y += 2000;
      if (y != null && m != null && d != null) return DateTime(y, m, d);
    }

    // "Dec 13, 2026"
    final monDY = RegExp(
      r'\b(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*[\s\-]+(\d{1,2})[\s,\-]+(20\d{2})\b',
      caseSensitive: false,
    ).firstMatch(text);
    if (monDY != null) {
      final m = months[monDY.group(1)!.toLowerCase().substring(0, 3)];
      final d = int.tryParse(monDY.group(2)!);
      final y = int.tryParse(monDY.group(3)!);
      if (y != null && m != null && d != null) return DateTime(y, m, d);
    }

    return null;
  }

  static int? _extractWarrantyMonths(String text) {
    final years = RegExp(
      r'(\d{1,2})\s*(?:year|yr|yrs|years)\s*(?:official\s*|brand\s*|service\s*)?(?:warranty|guarantee)?',
      caseSensitive: false,
    ).firstMatch(text);
    if (years != null) {
      final y = int.tryParse(years.group(1)!);
      if (y != null && y >= 1 && y <= 10) return y * 12;
    }

    final months = RegExp(
      r'(\d{1,2})\s*(?:month|mo|mos|months)\s*(?:warranty|guarantee)?',
      caseSensitive: false,
    ).firstMatch(text);
    if (months != null) {
      final m = int.tryParse(months.group(1)!);
      if (m != null && m >= 1 && m <= 60) return m;
    }
    return null;
  }

  static String? _extractProductName(
    List<String> lines, {
    String? brand,
    String? merchant,
  }) {
    // 1. Explicit label like "Product:", "Item:", "Description:"
    for (final line in lines) {
      final labeled = RegExp(
        r'^(?:product|item|description|particulars|model\s*name|device)\s*(?:name|details)?\s*[:\-]\s*(.+)$',
        caseSensitive: false,
      ).firstMatch(line);
      if (labeled != null) {
        final val = labeled.group(1)!.trim();
        if (val.length >= 3) return val;
      }
    }

    // 2. Line containing the detected brand (excluding merchant header)
    if (brand != null) {
      for (final line in lines) {
        if (merchant != null && line.toLowerCase() == merchant.toLowerCase()) continue;
        if (line.toLowerCase().contains(brand.toLowerCase()) && line.length >= brand.length + 2) {
          final cleaned = _cleanItemLine(line);
          if (cleaned.length >= 3 && cleaned.length <= 75) return cleaned;
        }
      }
    }

    // 3. Tabular invoice fallback: first item line right after a table header row
    for (var i = 0; i < lines.length - 1; i++) {
      if (RegExp(
        r'\b(description|particulars|item\s*name|product\s*name|product\s*details)\b',
        caseSensitive: false,
      ).hasMatch(lines[i])) {
        for (var j = i + 1; j < lines.length && j <= i + 3; j++) {
          final candidate = _cleanItemLine(lines[j]);
          if (candidate.length >= 4 &&
              candidate.length <= 75 &&
              RegExp(r'[A-Za-z]{3,}').hasMatch(candidate) &&
              !RegExp(
                r'^(sl|qty|quantity|unit|rate|price|amount|total|sub\s*total|vat|tax|discount|grand|in\s*words)',
                caseSensitive: false,
              ).hasMatch(candidate)) {
            return candidate;
          }
        }
      }
    }

    return null;
  }

  static String _cleanItemLine(String line) {
    return line
        .replaceFirst(RegExp(r'^\d{1,2}[\.\)\s]+'), '')
        .replaceAll(RegExp(r'(?:৳|BDT|Tk\.?)\s*[0-9,]+(?:\.\d+)?', caseSensitive: false), '')
        .replaceAll(RegExp(r'\s+\d+(?:\s+\d[\d,]*(?:\.\d{2})?){1,3}\s*$'), '')
        .replaceAll(RegExp(r'\s{2,}'), ' ')
        .trim();
  }

  static ProductCategory? _inferCategory(String text) {
    final l = text.toLowerCase();
    if (RegExp(r'\b(iphone|galaxy|phone|smartphone|pixel|redmi|realme|oneplus|infinix|tecno|imei)\b')
        .hasMatch(l)) {
      return ProductCategory.smartphones;
    }
    if (RegExp(r'\b(laptop|macbook|thinkpad|ideapad|vivobook|zenbook|desktop|pc|monitor|ssd|ram|cpu|keyboard|mouse|gpu|motherboard|printer)\b')
        .hasMatch(l)) {
      return ProductCategory.laptopsComputers;
    }
    if (RegExp(r'\b(ipad|tablet|tab\s*s\d)\b').hasMatch(l)) {
      return ProductCategory.tablets;
    }
    if (RegExp(r'\b(tv|television|oled|qled|bravia|smart\s*tv)\b').hasMatch(l)) {
      return ProductCategory.televisions;
    }
    if (RegExp(r'\b(fridge|refrigerator|freezer)\b').hasMatch(l)) {
      return ProductCategory.refrigerators;
    }
    if (RegExp(r'\b(washing\s*machine|washer|dryer)\b').hasMatch(l)) {
      return ProductCategory.washingMachines;
    }
    if (RegExp(r'\b(air\s*conditioner|\bac\b|inverter\s*ac|split\s*ac|ton)\b').hasMatch(l)) {
      return ProductCategory.airConditioners;
    }
    if (RegExp(r'\b(camera|dslr|mirrorless|lens|canon|nikon|gopro|cctv)\b').hasMatch(l)) {
      return ProductCategory.cameras;
    }
    if (RegExp(r'\b(router|mesh|modem|wifi|wi-fi|tp-link|mikrotik|switch|onu)\b').hasMatch(l)) {
      return ProductCategory.networkingDevices;
    }
    if (RegExp(r'\b(airpods|earbuds|headphone|headset|speaker|soundbar|jbl|anc|mic)\b').hasMatch(l)) {
      return ProductCategory.audioDevices;
    }
    if (RegExp(r'\b(microwave|oven|blender|iron|kettle|geyser|ips|ups|fan|rice\s*cooker|induction)\b')
        .hasMatch(l)) {
      return ProductCategory.homeAppliances;
    }
    return null;
  }
}
