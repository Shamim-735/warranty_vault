enum ProductCategory {
  smartphones,
  laptopsComputers,
  tablets,
  televisions,
  refrigerators,
  washingMachines,
  airConditioners,
  cameras,
  homeAppliances,
  networkingDevices,
  audioDevices,
  furniture,
  other;

  String label({bool bangla = false}) {
    if (bangla) {
      switch (this) {
        case ProductCategory.smartphones:
          return 'স্মার্টফোন';
        case ProductCategory.laptopsComputers:
          return 'ল্যাপটপ ও কম্পিউটার';
        case ProductCategory.tablets:
          return 'ট্যাবলেট';
        case ProductCategory.televisions:
          return 'টেলিভিশন';
        case ProductCategory.refrigerators:
          return 'রেফ্রিজারেটর';
        case ProductCategory.washingMachines:
          return 'ওয়াশিং মেশিন';
        case ProductCategory.airConditioners:
          return 'এয়ার কন্ডিশনার';
        case ProductCategory.cameras:
          return 'ক্যামেরা';
        case ProductCategory.homeAppliances:
          return 'গৃহস্থালী যন্ত্রপাতি';
        case ProductCategory.networkingDevices:
          return 'নেটওয়ার্কিং ডিভাইস';
        case ProductCategory.audioDevices:
          return 'অডিও ডিভাইস';
        case ProductCategory.furniture:
          return 'আসবাবপত্র';
        case ProductCategory.other:
          return 'অন্যান্য';
      }
    }
    switch (this) {
      case ProductCategory.smartphones:
        return 'Smartphones';
      case ProductCategory.laptopsComputers:
        return 'Laptops & Computers';
      case ProductCategory.tablets:
        return 'Tablets';
      case ProductCategory.televisions:
        return 'Televisions';
      case ProductCategory.refrigerators:
        return 'Refrigerators';
      case ProductCategory.washingMachines:
        return 'Washing Machines';
      case ProductCategory.airConditioners:
        return 'Air Conditioners';
      case ProductCategory.cameras:
        return 'Cameras';
      case ProductCategory.homeAppliances:
        return 'Home Appliances';
      case ProductCategory.networkingDevices:
        return 'Networking Devices';
      case ProductCategory.audioDevices:
        return 'Audio Devices';
      case ProductCategory.furniture:
        return 'Furniture';
      case ProductCategory.other:
        return 'Other';
    }
  }
}

enum WarrantyType {
  manufacturer,
  battery,
  display,
  extended,
  service,
  other;

  String get label {
    switch (this) {
      case WarrantyType.manufacturer:
        return 'Manufacturer';
      case WarrantyType.battery:
        return 'Battery';
      case WarrantyType.display:
        return 'Display';
      case WarrantyType.extended:
        return 'Extended';
      case WarrantyType.service:
        return 'Service';
      case WarrantyType.other:
        return 'Other';
    }
  }
}

enum WarrantyStatus {
  upcoming,
  active,
  expiringSoon,
  expired,
  suspended,
  disputed,
  none;

  String get label {
    switch (this) {
      case WarrantyStatus.upcoming:
        return 'Upcoming';
      case WarrantyStatus.active:
        return 'Active';
      case WarrantyStatus.expiringSoon:
        return 'Expiring Soon';
      case WarrantyStatus.expired:
        return 'Expired';
      case WarrantyStatus.suspended:
        return 'Suspended';
      case WarrantyStatus.disputed:
        return 'Disputed';
      case WarrantyStatus.none:
        return 'No Warranty';
    }
  }
}

enum ClaimStatus {
  none,
  draft,
  submitted,
  inReview,
  approved,
  rejected,
  completed;

  String get label {
    switch (this) {
      case ClaimStatus.none:
        return 'None';
      case ClaimStatus.draft:
        return 'Draft';
      case ClaimStatus.submitted:
        return 'Submitted';
      case ClaimStatus.inReview:
        return 'In Review';
      case ClaimStatus.approved:
        return 'Approved';
      case ClaimStatus.rejected:
        return 'Rejected';
      case ClaimStatus.completed:
        return 'Completed';
    }
  }
}

enum DocumentType {
  receipt,
  invoice,
  warrantyCertificate,
  repairInvoice,
  serviceDocument,
  manual,
  other;

  String get label {
    switch (this) {
      case DocumentType.receipt:
        return 'Cash Memo / Receipt';
      case DocumentType.invoice:
        return 'Payment Receipt / Invoice';
      case DocumentType.warrantyCertificate:
        return 'Warranty Card';
      case DocumentType.repairInvoice:
        return 'Repair Invoice';
      case DocumentType.serviceDocument:
        return 'Service Document';
      case DocumentType.manual:
        return 'Manual';
      case DocumentType.other:
        return 'Other';
    }
  }
}

enum RepairStatus {
  scheduled,
  inProgress,
  completed,
  cancelled;

  String get label {
    switch (this) {
      case RepairStatus.scheduled:
        return 'Scheduled';
      case RepairStatus.inProgress:
        return 'In Progress';
      case RepairStatus.completed:
        return 'Completed';
      case RepairStatus.cancelled:
        return 'Cancelled';
    }
  }
}
