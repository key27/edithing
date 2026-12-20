import 'package:flutter_test/flutter_test.dart';
import 'package:notepad_rs/main.dart';
import 'package:notepad_rs/src/rust/frb_generated.dart';

void main() {
  setUpAll(() async => await RustLib.init());
  testWidgets('Can call rust function', (WidgetTester tester) async {
    await tester.pumpWidget(const NotepadRsApp());
    expect(find.textContaining('Notepad++ RS'), findsWidgets);
  });
}
