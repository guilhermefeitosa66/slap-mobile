import 'package:mobile_scanner/mobile_scanner.dart';

/// Formatos que exigem a mesma leitura duas vezes antes de valer.
///
/// O ITF (intercalado 2 de 5) é comum em plaqueta de patrimônio, mas quase não
/// tem proteção contra erro: com a câmera de lado, o leitor pode decodificar
/// só um trecho das barras e devolver um número menor, que é outro número
/// válido. Os outros formatos aceitos pela câmera têm dígito verificador ou
/// estrutura que tornam isso raro.
const formatosConfirmados = {
  BarcodeFormat.itf14,
  BarcodeFormat.itf2of5,
  BarcodeFormat.itf2of5WithChecksum,
};

/// Só deixa passar um código de formato frágil quando ele foi visto duas
/// vezes dentro de [janela].
///
/// Não exige que as duas leituras sejam *consecutivas*: entre elas pode vir
/// uma leitura parcial diferente, e a etiqueta certa ainda se confirma. Uma
/// leitura parcial, por outro lado, raramente se repete igual em tão pouco
/// tempo.
class ConfirmacaoLeitura {
  final Duration janela;

  ConfirmacaoLeitura({this.janela = const Duration(seconds: 2)});

  /// Quando cada chave foi vista pela primeira vez, ainda sem confirmação.
  final _vistas = <String, DateTime>{};

  /// Verdadeiro quando [chave] pode ser processada agora.
  bool confirma(String chave, BarcodeFormat formato, DateTime agora) {
    if (!formatosConfirmados.contains(formato)) return true;

    _vistas.removeWhere((_, quando) => agora.difference(quando) > janela);

    if (_vistas.remove(chave) != null) return true;
    _vistas[chave] = agora;
    return false;
  }
}
