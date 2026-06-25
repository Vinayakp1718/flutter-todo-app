import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:my_todo_app/app.dart';

void main() {
  testWidgets('MyToDo app builds', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MyTodoApp()),
    );
    expect(find.text('Dashboard'), findsOneWidget);
  });
}
