import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/models/project.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';

void main() {
  group('ApiClient & AuthState', () {
    test(
      'getProjects and createProject serialize snake_case fields properly',
      () async {
        late http.Request capturedPost;
        final client = MockClient((request) async {
          if (request.method == 'GET' &&
              request.url.path == '/api/v1/projects/') {
            return http.Response(
              jsonEncode([
                {
                  'id': 'p1',
                  'title': 'Demo',
                  'description': 'Desc',
                  'tech_stack': 'Dart',
                  'project_url': 'https://example.com',
                  'project_image_url': null,
                },
              ]),
              200,
            );
          }
          if (request.method == 'POST' &&
              request.url.path == '/api/v1/projects/') {
            capturedPost = request;
            return http.Response(
              jsonEncode({
                'id': 'p2',
                'title': 'New',
                'description': 'Created',
                'tech_stack': 'Flutter',
                'project_url': 'https://example.com/new',
                'project_image_url': '',
              }),
              201,
            );
          }
          return http.Response('Not found', 404);
        });

        final api = ApiClient(client: client, baseUrl: 'http://localhost:8000');
        final projects = await api.getProjects();
        expect(projects, hasLength(1));
        expect(projects.first.id, 'p1');
        expect(projects.first.projectImageUrl, '');

        final created = await api.createProject(
          const Project(
            id: 'ignored-client-id',
            title: 'New',
            description: 'Created',
            techStack: 'Flutter',
            projectUrl: 'https://example.com/new',
          ),
          token: 'abc-token',
        );
        expect(created.id, 'p2');
        expect(capturedPost.headers['Authorization'], 'Token abc-token');
        final sentJson = jsonDecode(capturedPost.body) as Map<String, dynamic>;
        expect(sentJson.containsKey('id'), isFalse);
        expect(sentJson['tech_stack'], 'Flutter');
      },
    );

    test('getExperiences, createExperience, updateExperience, and deleteExperience work cleanly', () async {
      final recordedRequests = <http.Request>[];
      final client = MockClient((request) async {
        recordedRequests.add(request);
        if (request.method == 'GET' &&
            request.url.path == '/api/v1/experience/') {
          return http.Response(
            jsonEncode([
              {
                'id': 'exp-1',
                'title': 'Backend Intern',
                'description': 'Built REST APIs',
                'category': 'internship',
                'category_display': 'Internship',
                'thumbnail': null,
                'started_at': '2026-11-01T10:00:00Z',
                'ended_at': null,
                'is_ongoing': true,
                'vouch_count': 3,
                'is_vouched': false,
                'vouched_by_names': 'alice, bob',
              },
            ]),
            200,
          );
        }
        if (request.method == 'POST' &&
            request.url.path == '/api/v1/experience/') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(
            jsonEncode({
              'id': 'exp-2',
              'category_display': 'Research',
              'started_at': '2026-11-24T00:00:00Z',
              'ended_at': null,
              'vouch_count': 0,
              'is_vouched': false,
              'vouched_by_names': '',
              ...body,
            }),
            201,
          );
        }
        if (request.method == 'PATCH' &&
            request.url.path == '/api/v1/experience/exp-1/') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(
            jsonEncode({
              'id': 'exp-1',
              'category_display': 'Full-Time',
              'started_at': '2026-11-01T10:00:00Z',
              'ended_at': '2026-11-25T00:00:00Z',
              'vouch_count': 3,
              'is_vouched': true,
              'vouched_by_names': 'alice, bob',
              ...body,
            }),
            200,
          );
        }
        if (request.method == 'DELETE' &&
            request.url.path == '/api/v1/experience/exp-1/') {
          return http.Response('', 204);
        }
        return http.Response('Not found', 404);
      });

      final api = ApiClient(client: client, baseUrl: 'http://localhost:8000');

      final list = await api.getExperiences();
      expect(list, hasLength(1));
      expect(list.first.displayCategory, 'Internship');
      expect(list.first.thumbnail, '');
      expect(list.first.vouchCount, 3);
      expect(list.first.vouchedByNames, 'alice, bob');

      final created = await api.createExperience(
        const Experience(
          id: 'client-id-should-not-be-sent',
          title: 'ML Researcher',
          description: 'Researched transformers',
          category: 'research',
          isOngoing: true,
        ),
        token: 'secret-token',
      );
      expect(created.id, 'exp-2');
      final postBody =
          jsonDecode(recordedRequests[1].body) as Map<String, dynamic>;
      expect(postBody.containsKey('id'), isFalse);
      expect(postBody.containsKey('started_at'), isFalse);
      expect(postBody.containsKey('vouch_count'), isFalse);
      expect(postBody['is_ongoing'], isTrue);
      expect(
        recordedRequests[1].headers['Authorization'],
        'Token secret-token',
      );

      final updated = await api.updateExperience(
        'exp-1',
        const Experience(
          title: 'Senior Engineer',
          description: 'Led architecture',
          category: 'full-time',
          isOngoing: false,
        ),
        token: 'secret-token',
      );
      expect(updated.title, 'Senior Engineer');
      expect(updated.isOngoing, isFalse);
      expect(
        recordedRequests[2].headers['Authorization'],
        'Token secret-token',
      );

      await api.deleteExperience('exp-1', token: 'secret-token');
      expect(recordedRequests[3].method, 'DELETE');
      expect(
        recordedRequests[3].headers['Authorization'],
        'Token secret-token',
      );
    });

    test(
      'ApiException isAuthFailure distinguishes 401 and invalid token 403',
      () async {
        expect(const ApiException(401, 'Unauthorized').isAuthFailure, isTrue);
        expect(
          const ApiException(403, '{"detail":"Invalid token."}').isAuthFailure,
          isTrue,
        );
        expect(
          const ApiException(
            403,
            '{"detail":"Permission denied."}',
          ).isAuthFailure,
          isFalse,
        );
        expect(
          const ApiException(400, '{"title":["Required"]}').isAuthFailure,
          isFalse,
        );
        expect(const ApiException(500, 'Server Error').isAuthFailure, isFalse);
      },
    );

    test(
      'AuthState login and logout clear local state even if logout HTTP fails',
      () async {
        final client = MockClient((request) async {
          if (request.url.path == '/api/v1/auth/token/') {
            return http.Response(jsonEncode({'token': 'tok-999'}), 200);
          }
          if (request.url.path == '/api/v1/auth/logout/') {
            return http.Response('{"detail":"Invalid token."}', 401);
          }
          return http.Response('Not found', 404);
        });

        final api = ApiClient(client: client, baseUrl: 'http://localhost:8000');
        final authState = AuthState(api);

        expect(authState.isLoggedIn, isFalse);
        await authState.login('adam', 'pass');
        expect(authState.isLoggedIn, isTrue);
        expect(authState.token, 'tok-999');

        // Even though /auth/logout/ returns 401, finally clears local state.
        await authState.logout();
        expect(authState.isLoggedIn, isFalse);
        expect(authState.token, isNull);
      },
    );
  });
}
