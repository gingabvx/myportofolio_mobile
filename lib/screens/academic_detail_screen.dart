import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/academic.dart';
import 'package:myportofolio_mobile/widgets/academic_logo.dart';

class AcademicDetailScreen extends StatelessWidget {
  const AcademicDetailScreen({required this.academic, super.key});
  final Academic academic;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(academic.institution)),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(child: AcademicLogo(image: academic.image, size: 96)),
        const SizedBox(height: 16),
        Text(
          academic.institution,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        _DetailRow(label: 'Period', value: academic.period),
        _DetailRow(label: 'Description', value: academic.description),
        _DetailRow(label: 'Order', value: '${academic.order}'),
        _DetailRow(label: 'Logo URL', value: academic.image ?? '-'),
        _DetailRow(label: 'Stars', value: '${academic.starCount}'),
        _DetailRow(
          label: 'Starred by',
          value: academic.starredByNames.isEmpty
              ? '-'
              : academic.starredByNames,
        ),
        _DetailRow(
          label: 'Starred by you',
          value: academic.isStarred ? 'Yes' : 'No',
        ),
        _DetailRow(label: 'ID', value: academic.id ?? '-'),
      ],
    ),
  );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: Theme.of(context).colorScheme.primary),
        ),
        const SizedBox(height: 4),
        Text(value),
      ],
    ),
  );
}
