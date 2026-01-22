import 'package:graphy/graphy.dart';
import 'package:graphy/src/detector/detector.dart';
import 'package:graphy/src/quark/translator/translators.dart';

@ScenarioControllerReflectable()
@DetectorReflectable()
class OffsetTo extends TypedSign {
  OffsetTo({
    required super.actionID,
    required super.detector,
  });

  @playerExport
  OffsetToDouble get toDouble => OffsetToDouble(
        RawSign(
          detector: detector,
          actionID: actionID,
        ),
        actionID: actionID,
      );
}

@ScenarioControllerReflectable()
@DetectorReflectable()
class OffsetToDouble extends WithTranslator<double> {
  OffsetToDouble(super.sign, {required super.actionID});

  @PlayerExport(returnType: double)
  RawSign<Detector, double> get getX =>
      sign..translator = OffsetXToDoubleTranslator(actionID: actionID);

  @PlayerExport(returnType: double)
  RawSign<Detector, double> get right =>
      sign..translator = OffsetRightToDoubleTranslator(actionID: actionID);

  @PlayerExport(returnType: double)
  RawSign<Detector, double> get left =>
      sign..translator = OffsetLeftToDoubleTranslator(actionID: actionID);

  @PlayerExport(returnType: double)
  RawSign<Detector, double> get getY =>
      sign..translator = OffsetYToDoubleTranslator(actionID: actionID);
}
