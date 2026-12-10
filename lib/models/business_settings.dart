class BusinessSettings {
  static const defaultWhatsAppNumber = '+57 312 778 5487';
  static const defaultHours = <String, String>{
    'Lunes a domingo': '5:00 p. m. - 10:00 p. m.',
  };

  const BusinessSettings({
    this.businessName = 'Chuplundun',
    this.logoUrl,
    this.whatsappNumber = defaultWhatsAppNumber,
    this.address = '',
    this.hours = defaultHours,
    this.socialLinks = const {},
    this.description = '',
    this.primaryColor = '#FF5A00',
    this.accentColor = '#FF6A00',
    this.paymentMethods = const ['Efectivo', 'Transferencia', 'Tarjeta'],
  });

  final String businessName;
  final String? logoUrl;
  final String whatsappNumber;
  final String address;
  final Map<String, String> hours;
  final Map<String, String> socialLinks;
  final String description;
  final String primaryColor;
  final String accentColor;
  final List<String> paymentMethods;

  factory BusinessSettings.fromMap(Map<String, dynamic> data) {
    final whatsappNumber = (data['whatsappNumber'] as String?)?.trim();
    final hours = Map<String, String>.from(
      data['hours'] as Map? ?? const <String, String>{},
    );
    return BusinessSettings(
      businessName: data['businessName'] as String? ?? 'Chuplundun',
      logoUrl: data['logoUrl'] as String?,
      whatsappNumber: whatsappNumber == null || whatsappNumber.isEmpty
          ? defaultWhatsAppNumber
          : whatsappNumber,
      address: data['address'] as String? ?? '',
      hours: hours.isEmpty ? defaultHours : hours,
      socialLinks: Map<String, String>.from(
        data['socialLinks'] as Map? ?? const {},
      ),
      description: data['description'] as String? ?? '',
      primaryColor: data['primaryColor'] as String? ?? '#FF5A00',
      accentColor: data['accentColor'] as String? ?? '#FF6A00',
      paymentMethods: List<String>.from(
        data['paymentMethods'] as List? ??
            const ['Efectivo', 'Transferencia', 'Tarjeta'],
      ),
    );
  }
}
