import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:provider/provider.dart';

/// Shows an academic logo, falling back to a school icon when the image is
/// empty or cannot be loaded.
///
/// Django accepts either an absolute URL or a local path such as
/// `/static/img/foto.jpg`; local paths are resolved against the API base URL.
class AcademicLogo extends StatelessWidget {
  const AcademicLogo({required this.image, this.size = 48, super.key});

  final String? image;
  final double size;

  @override
  Widget build(BuildContext context) {
    final value = image?.trim() ?? '';
    final baseUrl = context.read<ApiClient>().baseUrl;
    final url = value.startsWith('/') ? '$baseUrl$value' : value;
    final fallback = Icon(Icons.school, size: size * 0.6);
    return SizedBox.square(
      dimension: size,
      child: value.isEmpty
          ? fallback
          : Image.network(
              url,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => fallback,
            ),
    );
  }
}
