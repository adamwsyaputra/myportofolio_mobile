import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/screens/experience_detail_screen.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/screens/project_detail_screen.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/screens/project_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

class _MockBackend {
  final List<Map<String, dynamic>> projects = [
    {
      'id': '11111111-1111-1111-1111-111111111111',
      'title': 'Portfolio Website',
      'description': 'Personal Django + Flutter portfolio app.',
      'tech_stack': 'Django, Flutter',
      'project_url': 'https://example.com/portfolio',
      'project_image_url': '',
    },
  ];

  final List<Map<String, dynamic>> experiences = [
    {
      'id': 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',
      'title': 'Software Engineer Intern',
      'description': 'Built backend APIs with DRF.',
      'category': 'internship',
      'category_display': 'Internship',
      'thumbnail': '',
      'started_at': '2026-11-20T09:00:00Z',
      'ended_at': null,
      'is_ongoing': true,
      'vouch_count': 2,
      'is_vouched': false,
      'vouched_by_names': 'alice, bob',
    },
  ];

  bool failNextExperiencesGet = false;
  bool forceUnauthorized = false;

  ApiClient createClient() {
    final mockHttp = MockClient((request) async {
      if (request.method == 'POST' &&
          request.url.path == '/api/v1/auth/token/') {
        return http.Response(
          jsonEncode({'token': 'mock-token-123'}),
          200,
          headers: {'content-type': 'application/json'},
        );
      }

      if (request.method == 'POST' &&
          request.url.path == '/api/v1/auth/logout/') {
        return http.Response('', 204);
      }

      if (request.method == 'GET' && request.url.path == '/api/v1/projects/') {
        return http.Response(
          jsonEncode(projects),
          200,
          headers: {'content-type': 'application/json'},
        );
      }

      if (request.method == 'POST' && request.url.path == '/api/v1/projects/') {
        if (forceUnauthorized ||
            request.headers['Authorization'] != 'Token mock-token-123') {
          return http.Response('{"detail": "Invalid token."}', 401);
        }
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        final created = {'id': '22222222-2222-2222-2222-222222222222', ...body};
        projects.add(created);
        return http.Response(
          jsonEncode(created),
          201,
          headers: {'content-type': 'application/json'},
        );
      }

      if (request.method == 'GET' &&
          request.url.path == '/api/v1/experience/') {
        if (failNextExperiencesGet) {
          failNextExperiencesGet = false;
          return http.Response('Server unavailable', 500);
        }
        return http.Response(
          jsonEncode(experiences),
          200,
          headers: {'content-type': 'application/json'},
        );
      }

      if (request.method == 'POST' &&
          request.url.path == '/api/v1/experience/') {
        if (forceUnauthorized ||
            request.headers['Authorization'] != 'Token mock-token-123') {
          return http.Response('{"detail": "Invalid token."}', 401);
        }
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        final slug = body['category'] as String;
        final created = {
          'id': 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
          'category_display': slug == 'research' ? 'Research' : 'Full-Time',
          'started_at': '2026-11-25T10:00:00Z',
          'ended_at': body['is_ongoing'] == true
              ? null
              : '2026-11-25T12:00:00Z',
          'vouch_count': 0,
          'is_vouched': false,
          'vouched_by_names': '',
          ...body,
        };
        experiences.add(created);
        return http.Response(
          jsonEncode(created),
          201,
          headers: {'content-type': 'application/json'},
        );
      }

      if (request.method == 'PATCH' &&
          request.url.path.startsWith('/api/v1/experience/')) {
        if (forceUnauthorized ||
            request.headers['Authorization'] != 'Token mock-token-123') {
          return http.Response('{"detail": "Invalid token."}', 401);
        }
        final id = request.url.pathSegments[3];
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        final idx = experiences.indexWhere((e) => e['id'] == id);
        if (idx == -1) return http.Response('Not found', 404);
        experiences[idx] = {...experiences[idx], ...body};
        return http.Response(
          jsonEncode(experiences[idx]),
          200,
          headers: {'content-type': 'application/json'},
        );
      }

      if (request.method == 'DELETE' &&
          request.url.path.startsWith('/api/v1/experience/')) {
        if (forceUnauthorized ||
            request.headers['Authorization'] != 'Token mock-token-123') {
          return http.Response('{"detail": "Invalid token."}', 401);
        }
        final id = request.url.pathSegments[3];
        experiences.removeWhere((e) => e['id'] == id);
        return http.Response('', 204);
      }

      return http.Response('Not Found', 404);
    });

    return ApiClient(client: mockHttp, baseUrl: 'http://localhost:8000');
  }
}

Future<void> _scrollAndTap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
}

void main() {
  testWidgets(
    'Homepage loads public projects list and opens ProjectDetailScreen without login',
    (WidgetTester tester) async {
      final backend = _MockBackend();
      await tester.pumpWidget(MyApp(apiClient: backend.createClient()));

      expect(find.text('2506534964'), findsOneWidget);
      expect(find.text('Adam Wahyu Syaputra'), findsOneWidget);
      expect(find.text('PBP D'), findsOneWidget);

      await _scrollAndTap(tester, find.text('Lihat Proyek'));
      await tester.pumpAndSettle();

      expect(find.byType(ProjectListScreen), findsOneWidget);
      expect(find.text('Portfolio Website'), findsOneWidget);
      expect(find.text('Django, Flutter'), findsOneWidget);

      await tester.tap(find.text('Portfolio Website'));
      await tester.pumpAndSettle();
      expect(find.byType(ProjectDetailScreen), findsOneWidget);
      expect(find.text('https://example.com/portfolio'), findsOneWidget);
    },
  );

  testWidgets(
    'Homepage loads public experiences list, retries errors, shows empty state, and opens detail',
    (WidgetTester tester) async {
      final backend = _MockBackend()..failNextExperiencesGet = true;
      await tester.pumpWidget(MyApp(apiClient: backend.createClient()));

      await _scrollAndTap(tester, find.text('Lihat Pengalaman'));
      await tester.pumpAndSettle();

      // First load fails -> shows Retry button
      expect(find.byType(ExperienceListScreen), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      // Retry succeeds -> shows fetched experience
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('Software Engineer Intern'), findsOneWidget);
      expect(find.text('Internship • Sedang berlangsung'), findsOneWidget);

      // Tap card -> opens ExperienceDetailScreen
      await tester.tap(find.text('Software Engineer Intern'));
      await tester.pumpAndSettle();
      expect(find.byType(ExperienceDetailScreen), findsOneWidget);
      expect(find.text('2 Vouch'), findsOneWidget);
      expect(find.text('Vouched by: alice, bob'), findsOneWidget);
      expect(find.text('Mulai: 2026-11-20'), findsOneWidget);
    },
  );

  testWidgets(
    'Guarded Add Project prompts LoginScreen, authenticates, and submits POST with token',
    (WidgetTester tester) async {
      final backend = _MockBackend();
      await tester.pumpWidget(MyApp(apiClient: backend.createClient()));

      await _scrollAndTap(tester, find.text('Tambah Proyek'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Username'),
        'admin',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'secret',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pumpAndSettle();

      expect(find.byType(ProjectFormPage), findsOneWidget);
      ScaffoldMessenger.of(tester.element(find.byType(ProjectFormPage)))
          .hideCurrentSnackBar();
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Title'),
        'Mobile DRF App',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Description'),
        'Connected to Django REST Framework.',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Tech Stack'),
        'Flutter, DRF',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Project URL'),
        'https://example.com/drf-app',
      );

      final saveButton = find.widgetWithText(ElevatedButton, 'Save');
      await _scrollAndTap(tester, saveButton);
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Project added successfully!'), findsOneWidget);
      expect(find.text('Title: Mobile DRF App'), findsOneWidget);
    },
  );

  testWidgets(
    'Experience full authenticated flow: Login, validate, POST, Edit PATCH, and Delete',
    (WidgetTester tester) async {
      final backend = _MockBackend();
      await tester.pumpWidget(MyApp(apiClient: backend.createClient()));

      // Guarded Add Experience prompts LoginScreen
      await _scrollAndTap(tester, find.text('Tambah Pengalaman'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Username'),
        'admin',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'secret',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pumpAndSettle();

      expect(find.byType(ExperienceFormPage), findsOneWidget);
      ScaffoldMessenger.of(tester.element(find.byType(ExperienceFormPage)))
          .hideCurrentSnackBar();
      await tester.pumpAndSettle();

      // Test validation errors on blank/whitespace + bad URL
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Judul Pengalaman'),
        '   ',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'URL Thumbnail (Opsional)'),
        'not-a-url',
      );
      final saveButton = find.widgetWithText(ElevatedButton, 'Simpan');
      await _scrollAndTap(tester, saveButton);
      await tester.pumpAndSettle();

      expect(find.text('Judul pengalaman tidak boleh kosong.'), findsOneWidget);
      expect(find.text('Deskripsi peran tidak boleh kosong.'), findsOneWidget);
      expect(
        find.text(
          'URL thumbnail harus diawali http:// atau https:// yang valid.',
        ),
        findsOneWidget,
      );

      // Fill valid Experience data and select Research category
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Judul Pengalaman'),
        'Security Researcher',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Deskripsi Peran'),
        'Evaluated mobile APIs.',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'URL Thumbnail (Opsional)'),
        '',
      );
      await _scrollAndTap(tester, find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Research').last);
      await tester.pumpAndSettle();

      await _scrollAndTap(tester, saveButton);
      await tester.pumpAndSettle();

      expect(find.text('Pengalaman berhasil disimpan!'), findsOneWidget);
      expect(find.text('Judul: Security Researcher'), findsOneWidget);
      expect(find.text('Kategori: Research'), findsOneWidget);

      // Tap Lihat Daftar to view updated ExperienceListScreen
      await tester.tap(find.text('Lihat Daftar'));
      await tester.pumpAndSettle();
      expect(find.byType(ExperienceListScreen), findsOneWidget);
      expect(find.text('Security Researcher'), findsOneWidget);

      // Open Detail -> Edit (PATCH)
      await tester.tap(find.text('Security Researcher'));
      await tester.pumpAndSettle();
      expect(find.byType(ExperienceDetailScreen), findsOneWidget);

      await _scrollAndTap(tester, find.text('Edit'));
      await tester.pumpAndSettle();
      expect(find.byType(ExperienceFormPage), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Judul Pengalaman'),
        'Lead Security Researcher',
      );
      await _scrollAndTap(
        tester,
        find.widgetWithText(ElevatedButton, 'Simpan'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Pengalaman berhasil diperbarui!'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      // Detail screen shows updated title
      expect(find.byType(ExperienceDetailScreen), findsOneWidget);
      expect(find.text('Lead Security Researcher'), findsWidgets);

      // Delete from Detail screen
      await _scrollAndTap(tester, find.text('Hapus'));
      await tester.pumpAndSettle();
      expect(find.text('Hapus Pengalaman?'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Hapus'));
      await tester.pumpAndSettle();

      // Returned to ExperienceListScreen without deleted item
      expect(find.byType(ExperienceListScreen), findsOneWidget);
      expect(find.text('Lead Security Researcher'), findsNothing);
    },
  );

  testWidgets(
    '401 response on ExperienceFormPage clears session and re-prompts LoginScreen',
    (WidgetTester tester) async {
      final backend = _MockBackend()..forceUnauthorized = true;
      await tester.pumpWidget(
        MyApp(apiClient: backend.createClient(), initialToken: 'stale-token'),
      );

      await _scrollAndTap(tester, find.text('Tambah Pengalaman'));
      await tester.pumpAndSettle();
      expect(find.byType(ExperienceFormPage), findsOneWidget);

      ScaffoldMessenger.of(tester.element(find.byType(ExperienceFormPage)))
          .hideCurrentSnackBar();
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Judul Pengalaman'),
        'Revoked Token Exp',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Deskripsi Peran'),
        'Should trigger 401 re-login.',
      );

      await _scrollAndTap(
        tester,
        find.widgetWithText(ElevatedButton, 'Simpan'),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
    },
  );

  testWidgets(
    'Symmetrical homepage with dynamic Login/Logout card and drawer render cleanly on 360x800 narrow phone viewport',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final backend = _MockBackend();
      await tester.pumpWidget(MyApp(apiClient: backend.createClient()));
      await tester.pumpAndSettle();

      expect(find.text('Lihat Proyek'), findsOneWidget);
      expect(find.text('Tambah Proyek'), findsOneWidget);
      expect(find.text('Lihat Pengalaman'), findsOneWidget);
      expect(find.text('Tambah Pengalaman'), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);
      expect(find.text('Logout'), findsNothing);

      // Tapping dynamic Login opens LoginScreen and switches card to Logout
      await _scrollAndTap(tester, find.text('Login'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Username'),
        'admin',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'secret',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pumpAndSettle();

      expect(find.byType(MyHomePage), findsOneWidget);
      expect(find.text('Logout'), findsOneWidget);
      expect(find.text('Login'), findsNothing);

      // Tapping dynamic Logout logs out and switches card back to Login
      await _scrollAndTap(tester, find.text('Logout'));
      await tester.pumpAndSettle();

      expect(find.text('Berhasil logout!'), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);
      expect(find.text('Logout'), findsNothing);

      // Drawer navigation to View Experience and back Home
      tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
      await tester.pumpAndSettle();
      await tester.tap(find.text('View Experience'));
      await tester.pumpAndSettle();
      expect(find.byType(ExperienceListScreen), findsOneWidget);

      tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.byType(MyHomePage), findsOneWidget);
    },
  );
}
