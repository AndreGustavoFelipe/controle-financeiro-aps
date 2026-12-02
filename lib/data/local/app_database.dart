import 'package:controle_financeiro/data/local/dao/alerta_dao.dart';
import 'package:controle_financeiro/data/local/dao/categoria_dao.dart';
import 'package:controle_financeiro/data/local/dao/lancamento_dao.dart';
import 'package:controle_financeiro/data/local/dao/limite_dao.dart';
import 'package:controle_financeiro/data/local/dao/meta_dao.dart';
import 'package:controle_financeiro/data/local/dao/ocorrencia_dao.dart';
import 'package:controle_financeiro/data/local/dao/recorrencia_dao.dart';
import 'package:controle_financeiro/data/local/dao/usuario_dao.dart';
import 'package:controle_financeiro/data/local/tables/alertas.dart';
import 'package:controle_financeiro/data/local/tables/aportes_meta.dart';
import 'package:controle_financeiro/data/local/tables/categorias.dart';
import 'package:controle_financeiro/data/local/tables/lancamentos.dart';
import 'package:controle_financeiro/data/local/tables/limites_orcamento.dart';
import 'package:controle_financeiro/data/local/tables/metas_financeiras.dart';
import 'package:controle_financeiro/data/local/tables/ocorrencias_recorrencia.dart';
import 'package:controle_financeiro/data/local/tables/recorrencias.dart';
import 'package:controle_financeiro/data/local/tables/usuarios.dart';
import 'package:controle_financeiro/domain/enums/faixa_alerta.dart';
import 'package:controle_financeiro/domain/enums/periodicidade.dart';
import 'package:controle_financeiro/domain/enums/status_ocorrencia.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/utils/conversores.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Usuarios,
    Categorias,
    Lancamentos,
    LimitesOrcamento,
    Alertas,
    Recorrencias,
    OcorrenciasRecorrencia,
    MetasFinanceiras,
    AportesMeta,
  ],
  daos: [
    UsuarioDao,
    CategoriaDao,
    LancamentoDao,
    LimiteDao,
    AlertaDao,
    RecorrenciaDao,
    OcorrenciaDao,
    MetaDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (final m) => m.createAll(),
    onUpgrade: (final m, final de, final para) async {
      // um passo por versão; nunca editar um passo antigo:
      if (de < 2) {
        await m.createTable(usuarios);
        await m.createTable(categorias);
      }
      if (de < 3) await m.createTable(lancamentos);
      if (de < 4) {
        await m.createTable(limitesOrcamento);
        await m.createTable(alertas);
      }
      if (de < 5) {
        await m.createTable(recorrencias);
        await m.createTable(ocorrenciasRecorrencia);
      }
      if (de < 6) {
        await m.createTable(metasFinanceiras);
        await m.createTable(aportesMeta);
      }
    },
    beforeOpen: (final detalhes) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
