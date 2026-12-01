import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class CofreSeguro {
  CofreSeguro(this._cofre);

  static const _chaveSessao = 'usuario_da_sessao';

  final FlutterSecureStorage _cofre;

  Future<int?> lerUsuarioDaSessao() async =>
      int.tryParse(await _cofre.read(key: _chaveSessao) ?? '');

  Future<void> gravarUsuarioDaSessao(final int id) =>
      _cofre.write(key: _chaveSessao, value: '$id');

  Future<void> apagarSessao() => _cofre.delete(key: _chaveSessao);
}
