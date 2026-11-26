import 'package:flutter/material.dart';

import '../config/api_config.dart';
import '../services/token_storage_service.dart';

/// Dialogo para configurar la URL base de la API (emulador, red local o Render).
Future<void> showApiUrlDialog(
  BuildContext context,
  TokenStorageService tokenStorage,
) async {
  final controller = TextEditingController(text: ApiConfig.baseUrl);
  final formKey = GlobalKey<FormState>();

  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Servidor API'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Selecciona o ingresa la URL de AlmuerzoService:',
                  style: TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: controller,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'URL base',
                    hintText: 'http://10.0.2.2:8080',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.link),
                  ),
                  validator: (value) {
                    final text = value?.trim() ?? '';
                    if (text.isEmpty) {
                      return 'Ingresa una URL';
                    }
                    final uri = Uri.tryParse(text);
                    if (uri == null ||
                        !uri.hasScheme ||
                        (uri.scheme != 'http' && uri.scheme != 'https')) {
                      return 'Debe iniciar con http:// o https://';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ActionChip(
                      label: const Text('Emulador'),
                      onPressed: () =>
                          controller.text = ApiConfig.emulatorUrl,
                    ),
                    ActionChip(
                      label: const Text('Red local'),
                      onPressed: () =>
                          controller.text = ApiConfig.localNetworkExampleUrl,
                    ),
                    ActionChip(
                      label: const Text('Render HTTPS'),
                      onPressed: () =>
                          controller.text = ApiConfig.renderExampleUrl,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final url = controller.text.trim();
              ApiConfig.setBaseUrl(url);
              await tokenStorage.saveBaseUrl(ApiConfig.baseUrl);
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('API configurada: ${ApiConfig.baseUrl}'),
                  ),
                );
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      );
    },
  );
  controller.dispose();
}
