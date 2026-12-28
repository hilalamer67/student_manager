import 'package:flutter_test/flutter_test.dart';
import 'package:localstorage/localstorage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_manager/main.dart';
import 'package:student_manager/student_model.dart';
import 'package:student_manager/student_provider.dart';

/// Local storage that lives in a Map, so the tests don't need a browser.
class FakeStorage implements LocalStorage {
  final Map<String, String> data = {};

  @override
  int get length => data.length;
  @override
  String? key(int index) => data.keys.elementAt(index);
  @override
  String? getItem(String key) => data[key];
  @override
  void setItem(String key, String value) => data[key] = value;
  @override
  void removeItem(String key) => data.remove(key);
  @override
  void clear() => data.clear();
}

Student student(int id, String firstName, int age) => Student(
    id: id, firstName: firstName, lastName: 'Test', age: age, major: 'CS');

List<String> names(StudentProvider provider) =>
    provider.students.map((s) => s.firstName).toList();

/// Starts the app from scratch, like a page refresh.
Future<void> startApp(WidgetTester tester, LocalStorage storage) async {
  await tester.pumpWidget(MyApp(key: UniqueKey(), localStorage: storage));
  await tester.pumpAndSettle();
}

Future<void> fillAndSave(WidgetTester tester, String name, String age) async {
  final fields = find.byType(TextField);
  await tester.enterText(fields.at(0), name);
  await tester.enterText(fields.at(1), 'Test');
  await tester.enterText(fields.at(2), age);
  await tester.enterText(fields.at(3), 'CS');
  await tester.tap(find.text('Save Student'));
  await tester.pumpAndSettle();
}

void main() {
  late FakeStorage storage;
  setUp(() => storage = FakeStorage());

  group('StudentProvider', () {
    test('add, edit and delete are saved and survive a reload', () {
      final provider = StudentProvider(storage: storage);
      provider.addStudent(student(1, 'Lina', 20));
      provider.addStudent(student(2, 'Omar', 22));
      provider.updateStudent(student(1, 'Lina', 25));
      provider.deleteStudent(2);

      final reloaded = StudentProvider(storage: storage);
      expect(names(reloaded), ['Lina']);
      expect(reloaded.students.single.age, 25);
      expect(reloaded.students.single.major, 'CS');
    });

    test('sorts by name or age, and the choice survives a reload', () {
      final provider = StudentProvider(storage: storage);
      provider.addStudent(student(1, 'Omar', 20));
      provider.addStudent(student(2, 'Lina', 22));
      expect(names(provider), ['Lina', 'Omar']);

      provider.setSortBy('age');
      expect(names(provider), ['Omar', 'Lina']);
      expect(storage.data['sortBy'], 'age');
      expect(names(StudentProvider(storage: storage)), ['Omar', 'Lina']);
    });
  });

  group('App', () {
    testWidgets('add and edit a student, then reload', (tester) async {
      await startApp(tester, storage);
      await tester.tap(find.byTooltip('Add Student'));
      await tester.pumpAndSettle();
      await fillAndSave(tester, 'Maya', '21');
      expect(find.text('Age: 21 - Major: CS'), findsOneWidget);

      await tester.tap(find.text('Maya Test'));
      await tester.pumpAndSettle();
      expect(find.text('Edit Student'), findsOneWidget);
      await fillAndSave(tester, 'Maya', '30');

      await startApp(tester, storage);
      expect(find.text('Maya Test'), findsOneWidget);
      expect(find.text('Age: 30 - Major: CS'), findsOneWidget);
    });

    testWidgets('swipe deletes a student', (tester) async {
      StudentProvider(storage: storage).addStudent(student(1, 'Lina', 20));
      await startApp(tester, storage);
      await tester.drag(find.text('Lina Test'), const Offset(-600, 0));
      await tester.pumpAndSettle();
      expect(find.text('Lina Test'), findsNothing);
      expect(storage.data['students'], '[]');
    });

    testWidgets('a bad age shows a message and saves nothing', (tester) async {
      await startApp(tester, storage);
      await tester.tap(find.byTooltip('Add Student'));
      await tester.pumpAndSettle();
      await fillAndSave(tester, 'Omar', 'twenty');
      expect(find.text('Age must be a number'), findsOneWidget);
      expect(find.text('Add Student'), findsOneWidget);
      expect(storage.data.containsKey('students'), isFalse);
    });

    testWidgets('sort chosen in the menu is restored', (tester) async {
      final provider = StudentProvider(storage: storage);
      provider.addStudent(student(1, 'Omar', 20));
      provider.addStudent(student(2, 'Lina', 22));
      double y(String name) => tester.getTopLeft(find.text(name)).dy;

      await startApp(tester, storage);
      expect(y('Lina Test'), lessThan(y('Omar Test')));
      await tester.tap(find.byTooltip('Sort students'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sort by age'));
      await tester.pumpAndSettle();
      expect(y('Omar Test'), lessThan(y('Lina Test')));

      await startApp(tester, storage);
      expect(y('Omar Test'), lessThan(y('Lina Test')));
    });
  });
}
