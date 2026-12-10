import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../providers/catalog_provider.dart';

class BusinessFooter extends StatelessWidget {
  const BusinessFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<CatalogProvider>().settings;
    return Container(
      color: AppConstants.ink,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 42),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppConstants.pageMaxWidth,
          ),
          child: Wrap(
            runSpacing: 24,
            spacing: 40,
            alignment: WrapAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 340,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      settings.businessName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      settings.description.isEmpty
                          ? 'Pequeños antojos, grandes momentos.'
                          : settings.description,
                      style: const TextStyle(
                        color: Colors.white70,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              _FooterDetail(
                title: 'Encuéntranos',
                content: settings.address.isEmpty
                    ? 'Dirección por configurar'
                    : settings.address,
              ),
              _FooterDetail(
                title: 'Horario',
                content: settings.hours.isEmpty
                    ? 'Consulta nuestros horarios por WhatsApp'
                    : settings.hours.entries
                          .map((entry) => '${entry.key}: ${entry.value}')
                          .join('\n'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FooterDetail extends StatelessWidget {
  const _FooterDetail({required this.title, required this.content});

  final String title;
  final String content;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 270,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 11,
              letterSpacing: 1.4,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            content,
            style: const TextStyle(color: Colors.white, height: 1.6),
          ),
        ],
      ),
    );
  }
}
