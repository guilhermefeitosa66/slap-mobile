import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:slap_mobile/features/survey/confirmacao_leitura.dart';

void main() {
  final t0 = DateTime(2026, 12, 2, 10);
  DateTime depois(int ms) => t0.add(Duration(milliseconds: ms));

  test('formato com verificação passa na primeira leitura', () {
    final c = ConfirmacaoLeitura();
    expect(c.confirma('37965', BarcodeFormat.code128, t0), isTrue);
    expect(c.confirma('37965', BarcodeFormat.qrCode, t0), isTrue);
  });

  test('ITF só passa na segunda leitura igual', () {
    for (final formato in formatosConfirmados) {
      final c = ConfirmacaoLeitura();
      expect(c.confirma('37965', formato, t0), isFalse);
      expect(c.confirma('37965', formato, depois(250)), isTrue);
    }
  });

  test('uma leitura parcial no meio não impede a confirmação', () {
    final c = ConfirmacaoLeitura();
    expect(c.confirma('37965', BarcodeFormat.itf2of5, t0), isFalse);
    expect(c.confirma('79', BarcodeFormat.itf2of5, depois(250)), isFalse);
    expect(c.confirma('37965', BarcodeFormat.itf2of5, depois(500)), isTrue);
  });

  test('leituras iguais muito espaçadas não se confirmam', () {
    final c = ConfirmacaoLeitura();
    expect(c.confirma('79', BarcodeFormat.itf2of5, t0), isFalse);
    expect(c.confirma('79', BarcodeFormat.itf2of5, depois(2500)), isFalse);
    expect(c.confirma('79', BarcodeFormat.itf2of5, depois(2700)), isTrue);
  });

  test('depois de confirmada, a chave volta a exigir duas leituras', () {
    final c = ConfirmacaoLeitura();
    c.confirma('37965', BarcodeFormat.itf14, t0);
    expect(c.confirma('37965', BarcodeFormat.itf14, depois(100)), isTrue);
    expect(c.confirma('37965', BarcodeFormat.itf14, depois(200)), isFalse);
  });
}
