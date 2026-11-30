import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/academic.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

const _academicJson = {
  'id': '3f0c1d52-8a41-4a8e-9b0e-0a7d4a6f2c11',
  'institution': 'Universitas Indonesia',
  'period': '2025 - Present',
  'description': 'Program Sarjana Ilmu Komputer',
  'image': null,
  'order': 0,
  'star_count': 0,
  'is_starred': false,
  'starred_by_names': '',
};

http.Response _json(Object body, int status) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

void main() {
  const baseUrl = 'http://test.local';

  group('getAcademics', () {
    test('GETs /api/v1/academic/ without an Authorization header', () async {
      late http.Request captured;
      final client = ApiClient(
        baseUrl: baseUrl,
        client: MockClient((request) async {
          captured = request;
          return _json([_academicJson], 200);
        }),
      );

      final academics = await client.getAcademics();

      expect(captured.method, 'GET');
      expect(captured.url.toString(), '$baseUrl/api/v1/academic/');
      expect(captured.headers.containsKey('Authorization'), isFalse);
      expect(academics, hasLength(1));
      expect(academics.single.institution, 'Universitas Indonesia');
    });

    test('throws ApiException on a non-2xx response', () async {
      final client = ApiClient(
        baseUrl: baseUrl,
        client: MockClient(
          (_) async => _json({'detail': 'Server exploded.'}, 500),
        ),
      );

      expect(
        client.getAcademics(),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 500)
              .having((e) => e.message, 'message', 'Server exploded.'),
        ),
      );
    });
  });

  group('createAcademic', () {
    test('POSTs the JSON body with the token header', () async {
      late http.Request captured;
      final client = ApiClient(
        baseUrl: baseUrl,
        client: MockClient((request) async {
          captured = request;
          return _json(_academicJson, 201);
        }),
      );

      final created = await client.createAcademic(
        const Academic(
          institution: 'Universitas Indonesia',
          period: '2025 - Present',
          description: 'Program Sarjana Ilmu Komputer',
        ),
        token: 'abc123',
      );

      expect(captured.method, 'POST');
      expect(captured.url.toString(), '$baseUrl/api/v1/academic/');
      expect(captured.headers['Authorization'], 'Token abc123');
      expect(jsonDecode(captured.body), {
        'institution': 'Universitas Indonesia',
        'period': '2025 - Present',
        'description': 'Program Sarjana Ilmu Komputer',
        'image': null,
        'order': 0,
      });
      expect(created.id, _academicJson['id']);
    });

    test('throws ApiException(401) when the token is rejected', () async {
      final client = ApiClient(
        baseUrl: baseUrl,
        client: MockClient(
          (_) async => _json({'detail': 'Invalid token.'}, 401),
        ),
      );

      expect(
        client.createAcademic(
          const Academic(institution: 'UI', period: '2025', description: 'x'),
          token: 'stale',
        ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 401)
              .having((e) => e.message, 'message', 'Invalid token.'),
        ),
      );
    });

    test('flattens DRF field errors into readable lines', () async {
      final client = ApiClient(
        baseUrl: baseUrl,
        client: MockClient(
          (_) async => _json({
            'institution': ['This field may not be blank.'],
            'order': ['Ensure this value is greater than or equal to 0.'],
          }, 400),
        ),
      );

      expect(
        client.createAcademic(
          const Academic(institution: '', period: '2025', description: 'x'),
          token: 'abc123',
        ),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            'institution: This field may not be blank.\n'
                'order: Ensure this value is greater than or equal to 0.',
          ),
        ),
      );
    });
  });
}
