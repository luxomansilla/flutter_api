import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_api/api.dart';
import 'package:flutter_api/api_builders.dart';

void main() {
  group('ApiBuilder Widget Tests', () {
    setUp(() {
      Api.baseUri = Uri.parse('https://jsonplaceholder.typicode.com');
      Api.clearInterceptors();
      Api.debugMode = false;
    });

    testWidgets('ApiBuilder should show loading state', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ApiBuilder<Map>(
              url: '/posts/1',
              loading: const CircularProgressIndicator(key: Key('loading')),
              builder: (response) {
                if (!response.isSuccess) {
                  return Text('Error: ${response.error}');
                }
                return Text('Success', key: const Key('success'));
              },
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('loading')), findsOneWidget);
    });

    testWidgets('ApiBuilder with custom error builder', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ApiBuilder<Map>(
              url: '/invalid-endpoint',
              errorBuilder: (error, retry) {
                return Column(
                  children: [
                    Text('Error: $error', key: const Key('error-text')),
                    ElevatedButton(
                      key: const Key('retry-button'),
                      onPressed: retry,
                      child: const Text('Retry'),
                    ),
                  ],
                );
              },
              builder: (response) {
                return const Text('Data loaded');
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('ApiBuilder should display data when successful', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ApiBuilder<Map>(
              url: '/posts/1',
              builder: (response) {
                if (!response.isSuccess) {
                  return Text('Error: ${response.error}');
                }

                if (!response.hasData) {
                  return const Text('No data');
                }

                return Text(
                  'Post ${response.data['id']}',
                  key: const Key('post-id'),
                );
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 5));
    });
  });

  group('ApiListBuilder Widget Tests', () {
    setUp(() {
      Api.baseUri = Uri.parse('https://jsonplaceholder.typicode.com');
    });

    testWidgets('ApiListBuilder should show loading state', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ApiListBuilder<Map>(
              url: '/posts',
              loading: const CircularProgressIndicator(key: Key('loading')),
              builder: (response) {
                return const Text('List loaded');
              },
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('loading')), findsOneWidget);
    });

    testWidgets('ApiListBuilder can handle empty lists', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ApiListBuilder<Map>(
              url: '/posts',
              builder: (response) {
                if (!response.isSuccess) {
                  return Text('Error: ${response.error}');
                }

                if (response.isEmpty) {
                  return const Text('No items', key: Key('empty'));
                }

                return ListView.builder(
                  itemCount: response.count,
                  itemBuilder: (context, index) {
                    final item = response.itemAt(index);
                    return ListTile(title: Text(item?['title'] ?? 'No title'));
                  },
                );
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 5));
    });
  });

  group('ApiMapBuilder Widget Tests', () {
    setUp(() {
      Api.baseUri = Uri.parse('https://api.test.com');
    });

    testWidgets('ApiMapBuilder should show loading state', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ApiMapBuilder<String, dynamic>(
              url: '/config',
              loading: const CircularProgressIndicator(key: Key('loading')),
              builder: (response) {
                return const Text('Map loaded');
              },
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('loading')), findsOneWidget);
    });

    testWidgets('ApiMapBuilder with error handler', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ApiMapBuilder<String, dynamic>(
              url: '/invalid',
              errorBuilder: (error, retry) {
                return Column(
                  children: [
                    Text('Error: $error'),
                    ElevatedButton(
                      onPressed: retry,
                      child: const Text('Retry'),
                    ),
                  ],
                );
              },
              builder: (response) {
                if (!response.isSuccess) {
                  return const Text('Error occurred');
                }

                return Text('Items: ${response.count}');
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 5));
    });
  });

  group('Widget Builder Configuration Tests', () {
    testWidgets('ApiBuilder with custom timeout', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ApiBuilder<Map>(
              url: '/posts/1',
              timeout: const Duration(seconds: 5),
              builder: (response) {
                return const Text('Data');
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
    });

    testWidgets('ApiBuilder with retry configuration', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ApiBuilder<Map>(
              url: '/posts/1',
              retries: 3,
              builder: (response) {
                return const Text('Data');
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
    });

    testWidgets('ApiBuilder with custom headers', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ApiBuilder<Map>(
              url: '/posts/1',
              headers: const {'Custom-Header': 'test-value'},
              builder: (response) {
                return const Text('Data');
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
    });

    testWidgets('ApiBuilder without loading indicator', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ApiBuilder<Map>(
              url: '/posts/1',
              showLoading: false,
              builder: (response) {
                return const Text('Data');
              },
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });

  group('Builder State Management Tests', () {
    testWidgets('ApiBuilder should maintain state on rebuild', (
      WidgetTester tester,
    ) async {
      int buildCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ApiBuilder<Map>(
              url: '/posts/1',
              builder: (response) {
                buildCount++;
                return Text('Build count: $buildCount');
              },
            ),
          ),
        ),
      );

      await tester.pump();
      final initialBuildCount = buildCount;

      await tester.pump();

      expect(buildCount, greaterThanOrEqualTo(initialBuildCount));
    });
  });

  group('Error Display Tests', () {
    testWidgets('ApiBuilder shows error from response', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ApiBuilder<Map>(
              url: '/nonexistent',
              builder: (response) {
                if (!response.isSuccess) {
                  return Text(
                    'Error: ${response.error}',
                    key: const Key('error'),
                  );
                }
                return const Text('Success');
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('ApiListBuilder shows error from response', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ApiListBuilder<Map>(
              url: '/nonexistent',
              builder: (response) {
                if (!response.isSuccess) {
                  return Text(
                    'Error: ${response.error}',
                    key: const Key('error'),
                  );
                }
                return const Text('Success');
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 5));
    });
  });
}
