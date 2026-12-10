import 'package:chuplundun_web/services/table_qr_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = TableQrService();

  test('builds a public root URL with the requested table number', () {
    final current = Uri.parse(
      'https://chuplundun.example/admin/qr-mesas?old=1#top',
    );
    final result = service.buildTableUrl(current, 12);

    expect(result.toString(), 'https://chuplundun.example/?mesa=12');
    expect(
      service.buildRootUrl(current).toString(),
      'https://chuplundun.example/',
    );
  });

  test('rejects invalid table numbers', () {
    expect(
      () => service.buildTableUrl(Uri.parse('https://chuplundun.example/'), 0),
      throwsArgumentError,
    );
  });
}
