import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:ethinfin/core/theme/app_theme.dart';
import 'package:ethinfin/providers/auth_provider.dart';
import 'package:ethinfin/providers/task_provider.dart';
import 'package:ethinfin/screens/task_list_screen.dart';
import 'helpers/test_fakes.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap(TaskProvider provider) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider.value(value: provider),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const TaskListScreen(),
      ),
    );
  }

  testWidgets('task list shows empty state', (tester) async {
    final provider = TaskProvider(
      repository: buildRepository(online: false),
    );
    await provider.loadTasks();

    await tester.pumpWidget(wrap(provider));
    await tester.pump();

    expect(find.text('My Tasks'), findsOneWidget);
    expect(find.text('No tasks yet'), findsOneWidget);
    expect(find.text('Add task'), findsOneWidget);
  });

  testWidgets('task list shows saved tasks and can search', (tester) async {
    final local = FakeTaskLocalStorage();
    await local.save(buildTask(id: '1', title: 'Buy milk'));
    await local.save(buildTask(id: '2', title: 'Call mom'));

    final provider = TaskProvider(
      repository: buildRepository(local: local, online: false),
    );
    await provider.loadTasks();

    await tester.pumpWidget(wrap(provider));
    await tester.pump();

    expect(find.text('Buy milk'), findsOneWidget);
    expect(find.text('Call mom'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'milk');
    await tester.pump();

    expect(find.text('Buy milk'), findsOneWidget);
    expect(find.text('Call mom'), findsNothing);
  });
}
