import 'package:flutter_test/flutter_test.dart';
import 'package:myportofolio_mobile/models/academic.dart';

void main() {
  group('Academic', () {
    test('fromJson maps the Django AcademicSerializer payload', () {
      final academic = Academic.fromJson({
        'id': '3f0c1d52-8a41-4a8e-9b0e-0a7d4a6f2c11',
        'institution': 'Universitas Indonesia',
        'period': '2025 - Present',
        'description': 'Program Sarjana Ilmu Komputer',
        'image': 'https://example.com/ui.png',
        'order': 2,
        'star_count': 3,
        'is_starred': true,
        'starred_by_names': 'rama, budi',
      });

      expect(academic.id, '3f0c1d52-8a41-4a8e-9b0e-0a7d4a6f2c11');
      expect(academic.institution, 'Universitas Indonesia');
      expect(academic.period, '2025 - Present');
      expect(academic.description, 'Program Sarjana Ilmu Komputer');
      expect(academic.image, 'https://example.com/ui.png');
      expect(academic.order, 2);
      expect(academic.starCount, 3);
      expect(academic.isStarred, isTrue);
      expect(academic.starredByNames, 'rama, budi');
    });

    test('fromJson applies defaults for null or missing optional fields', () {
      final academic = Academic.fromJson({
        'institution': 'SMA Negeri 1',
        'period': '2019 - 2022',
        'description': 'Jurusan IPA',
        'image': null,
      });

      expect(academic.id, isNull);
      expect(academic.image, isNull);
      expect(academic.order, 0);
      expect(academic.starCount, 0);
      expect(academic.isStarred, isFalse);
      expect(academic.starredByNames, '');
    });

    test('toJson excludes server-assigned and read-only fields', () {
      const academic = Academic(
        id: 'server-id',
        institution: 'Universitas Indonesia',
        period: '2025 - Present',
        description: 'Program Sarjana Ilmu Komputer',
        order: 1,
        starCount: 5,
        isStarred: true,
        starredByNames: 'rama',
      );

      expect(academic.toJson(), {
        'institution': 'Universitas Indonesia',
        'period': '2025 - Present',
        'description': 'Program Sarjana Ilmu Komputer',
        'image': null,
        'order': 1,
      });
    });
  });
}
