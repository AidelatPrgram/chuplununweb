import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/constants/app_constants.dart';
import '../../services/table_qr_service.dart';
import '../widgets/admin_scaffold.dart';

class AdminTableQrPage extends StatefulWidget {
  const AdminTableQrPage({super.key});

  @override
  State<AdminTableQrPage> createState() => _AdminTableQrPageState();
}

class _AdminTableQrPageState extends State<AdminTableQrPage> {
  final _formKey = GlobalKey<FormState>();
  final _startController = TextEditingController(text: '1');
  final _endController = TextEditingController(text: '10');
  final _qrService = const TableQrService();
  List<int> _tableNumbers = List<int>.generate(10, (index) => index + 1);
  bool _isPrinting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _startController.dispose();
    _endController.dispose();
    super.dispose();
  }

  Uri _tableUrl(int number) => _qrService.buildTableUrl(Uri.base, number);

  void _generate() {
    if (!_formKey.currentState!.validate()) return;
    final start = int.parse(_startController.text);
    final end = int.parse(_endController.text);
    setState(() {
      _errorMessage = null;
      _tableNumbers = List<int>.generate(end - start + 1, (i) => start + i);
    });
  }

  Future<void> _copyUrl(Uri url) async {
    await Clipboard.setData(ClipboardData(text: url.toString()));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Enlace del QR copiado.')));
  }

  Future<Uint8List> _qrPng(String data) async {
    final painter = QrPainter(
      data: data,
      version: QrVersions.auto,
      gapless: false,
    );
    final imageData = await painter.toImageData(
      480,
      format: ui.ImageByteFormat.png,
    );
    if (imageData == null) {
      throw StateError('No se pudo generar la imagen del código QR.');
    }
    return imageData.buffer.asUint8List();
  }

  Future<void> _printQrCodes() async {
    setState(() {
      _isPrinting = true;
      _errorMessage = null;
    });
    try {
      final cards = <pw.Widget>[];
      for (final tableNumber in _tableNumbers) {
        final url = _tableUrl(tableNumber).toString();
        final qrImage = pw.MemoryImage(await _qrPng(url));
        cards.add(
          pw.Container(
            width: 165,
            height: 205,
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey400),
              borderRadius: pw.BorderRadius.circular(10),
            ),
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'CHUPLUNDUN',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.deepOrange,
                  ),
                ),
                pw.Image(qrImage, width: 132, height: 132),
                pw.Text(
                  'MESA $tableNumber',
                  style: pw.TextStyle(
                    fontSize: 15,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  'Escanea y pide aqui',
                  style: const pw.TextStyle(fontSize: 8),
                ),
              ],
            ),
          ),
        );
      }

      final document = pw.Document();
      document.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(24),
          build: (context) => [
            pw.Header(
              level: 0,
              child: pw.Text(
                'Codigos QR por mesa - Chuplundun',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.Wrap(spacing: 14, runSpacing: 14, children: cards),
          ],
        ),
      );
      final bytes = await document.save();
      await Printing.layoutPdf(
        name: 'Chuplundun-codigos-QR',
        onLayout: (_) async => bytes,
      );
    } on Object catch (error) {
      if (mounted) {
        setState(
          () => _errorMessage = 'No se pudo preparar la impresión: $error',
        );
      }
    } finally {
      if (mounted) setState(() => _isPrinting = false);
    }
  }

  String? _validateNumber(String? value, String label) {
    final number = int.tryParse((value ?? '').trim());
    if (number == null || number < 1 || number > 999) {
      return '$label debe ser un número entre 1 y 999.';
    }
    if (label == 'Final') {
      final start = int.tryParse(_startController.text.trim());
      if (start == null) return null;
      if (number < start) {
        return 'La última mesa debe ser mayor o igual a la primera.';
      }
      if (number - start > 99) {
        return 'Genera máximo 100 códigos por impresión.';
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final baseUrl = _qrService.buildRootUrl(Uri.base);
    return AdminScaffold(
      title: 'QR por mesa',
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Códigos QR para las mesas',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Cada código abre el menú y agrega el número de mesa al pedido. No se guardan códigos ni datos en Firebase.',
                ),
                const SizedBox(height: 8),
                SelectableText(
                  'Dominio que se usará: ${baseUrl.toString()}',
                  style: const TextStyle(color: AppConstants.mutedInk),
                ),
                const SizedBox(height: 18),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _formKey,
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          SizedBox(
                            width: 150,
                            child: TextFormField(
                              controller: _startController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Primera mesa',
                              ),
                              validator: (value) =>
                                  _validateNumber(value, 'Inicio'),
                            ),
                          ),
                          SizedBox(
                            width: 150,
                            child: TextFormField(
                              controller: _endController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Última mesa',
                              ),
                              validator: (value) =>
                                  _validateNumber(value, 'Final'),
                            ),
                          ),
                          FilledButton.icon(
                            onPressed: _generate,
                            icon: const Icon(Icons.qr_code_2),
                            label: const Text('Generar códigos'),
                          ),
                          OutlinedButton.icon(
                            onPressed: _isPrinting ? null : _printQrCodes,
                            icon: _isPrinting
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.print_outlined),
                            label: const Text('Imprimir / guardar PDF'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _errorMessage!,
                    style: const TextStyle(color: AppConstants.accent),
                  ),
                ],
                const SizedBox(height: 14),
              ],
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.only(bottom: 16),
            sliver: SliverGrid.builder(
              itemCount: _tableNumbers.length,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 235,
                mainAxisExtent: 285,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
              ),
              itemBuilder: (context, index) {
                final number = _tableNumbers[index];
                final url = _tableUrl(number);
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Text(
                          'MESA $number',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: QrImageView(
                            data: url.toString(),
                            version: QrVersions.auto,
                            backgroundColor: Colors.white,
                            errorCorrectionLevel: QrErrorCorrectLevel.H,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          url.toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppConstants.mutedInk,
                            fontSize: 10,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => _copyUrl(url),
                          icon: const Icon(Icons.copy, size: 16),
                          label: const Text('Copiar enlace'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
