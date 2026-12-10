class TableQrService {
  const TableQrService();

  Uri buildRootUrl(Uri currentUrl) {
    return Uri(
      scheme: currentUrl.scheme,
      host: currentUrl.host,
      port: currentUrl.hasPort ? currentUrl.port : null,
      path: '/',
    );
  }

  Uri buildTableUrl(Uri currentUrl, int tableNumber) {
    if (tableNumber < 1) {
      throw ArgumentError.value(
        tableNumber,
        'tableNumber',
        'El número de mesa debe ser mayor que cero.',
      );
    }
    return buildRootUrl(
      currentUrl,
    ).replace(queryParameters: {'mesa': '$tableNumber'});
  }
}
