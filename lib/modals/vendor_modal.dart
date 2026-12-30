class Vendor {
  final String vendorName;

  Vendor({required this.vendorName});

  factory Vendor.fromJson(Map<String, dynamic> json) {
    return Vendor(
      vendorName: json['vendor_name'] ?? '',
    );
  }
}
