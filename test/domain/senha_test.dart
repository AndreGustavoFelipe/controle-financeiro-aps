import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/domain/model/categorias_padrao.dart';
import 'package:controle_financeiro/domain/model/email.dart';
import 'package:controle_financeiro/domain/model/senha.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('senha', () {
    test('mesma senha e sal dão o mesmo hash, guardado como sal\$hash', () {
      final guardado = gerarHashDeSenha('segredo', 'ab12');
      expect(gerarHashDeSenha('segredo', 'ab12'), guardado);
      expect(guardado, matches(RegExp(r'^ab12\$[0-9a-f]{64}$')));
    });

    test('sal diferente dá hash diferente', () {
      final um = gerarHashDeSenha('segredo', 'ab12');
      final outro = gerarHashDeSenha('segredo', 'cd34');
      expect(um.split(r'$').last, isNot(outro.split(r'$').last));
    });

    test('a conferência aceita a senha certa e recusa a errada', () {
      final guardado = gerarHashDeSenha('segredo', gerarSalAleatorio());
      expect(senhaConfere('segredo', guardado), isTrue);
      expect(senhaConfere('Segredo', guardado), isFalse);
      expect(senhaConfere('segredo', 'sem separador'), isFalse);
    });

    test('o sal aleatório muda a cada chamada', () {
      expect(gerarSalAleatorio(), matches(RegExp(r'^[0-9a-f]{32}$')));
      expect(gerarSalAleatorio(), isNot(gerarSalAleatorio()));
    });
  });

  test('e-mail normalizado: minúsculas e sem espaços', () {
    expect(
      normalizarEmail('  Ana.Souza @Exemplo.COM '),
      'ana.souza@exemplo.com',
    );
    expect(emailTemFormato('ana@exemplo.com'), isTrue);
    expect(emailTemFormato('ana@exemplo'), isFalse);
    expect(emailTemFormato('ana.exemplo.com'), isFalse);
  });

  test('categorias padrão: 4 de receita e 9 de despesa, sem repetir', () {
    final receitas = categoriasPadrao.where(
      (final c) => c.tipo == TipoLancamento.receita,
    );
    expect(receitas, hasLength(4));
    expect(categoriasPadrao, hasLength(13));
    expect(categoriasPadrao.map((final c) => c.nome).toSet(), hasLength(13));
  });
}
