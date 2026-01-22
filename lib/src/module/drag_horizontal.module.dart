import 'package:graphy/src/quark/module/module.dart';
import 'package:graphy/src/quark/translator/translators.dart';

class DragHorizontalModule extends DoubleModule {
  final String actionID;

  DragHorizontalModule({super.min, super.max, required this.actionID}) {
    addTranslator(
      OffsetXToDoubleTranslator(
        actionID: actionID,
      ),
    );
  }
}
