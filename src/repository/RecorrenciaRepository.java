package repository;

import database.Conexao;

import model.Recorrencia;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.time.DayOfWeek;


public class RecorrenciaRepository {

    public void salvar(Connection conexao, Recorrencia recorrencia, int tarefaId) throws SQLException {

        // Valida se datas correspondem com suas regras
        recorrencia.validarDatas();

        // Define consulta SQL (Se trata de uma consulta pois possui Returning)
        String sql = """
                INSERT INTO recorrencia (
                    tarefa_id,
                    tipo_recorrencia,
                    intervalo,
                    data_inicio,
                    data_execucao,                     
                    dias_semana,
                    regra_calendario
                                         
                )
                 VALUES (?, ?, ?, ?, ?, ?, ?)
                RETURNING id
                """;

        int recorrenciaId;

        // Não conecta ao banco de dados ja foi conectado na declaração do metodo, Prepara (Cria estrutura de comando preparada para receber valores e ser executada pelo banco) SQL
        try (PreparedStatement comando = conexao.prepareStatement(sql))  { // Parametro = comando/coonsulta SQL

            // Define atributos/dados que preencherão os "?"
            comando.setInt(1, tarefaId);
            comando.setString(2, recorrencia.getTipoRecorrencia().name());
            comando.setInt(3, recorrencia.getIntervalo());

            // Se data inicio for diferente de NULL
            if (recorrencia.getDataInicio() != null) {
                comando.setDate(4, java.sql.Date.valueOf(recorrencia.getDataInicio()));
                // Se não
            } else {

                comando.setNull(4, Types.DATE);
            }

            // Se data de execucao for diferente de null
            if (recorrencia.getDataExecucao() != null) {
                comando.setDate(5, java.sql.Date.valueOf(recorrencia.getDataExecucao()));
            // Se não
            } else {

                comando.setNull(5, Types.DATE);
            }
            // Junta todos elementos em uma unica variavel, formata e separa dados por virgula
            String dias = recorrencia.getDiasSemana().stream().map(DayOfWeek::name).collect(java.util.stream.Collectors.joining(","));
            comando.setString(6, dias);

            // Pega regra calendario confere se é diferente de null e define qual dado vai entrar
            comando.setString(7, recorrencia.getRegraCalendario() != null ? recorrencia.getRegraCalendario().name() : null);



            // Executa consulta u guarda Returnin da consulta (id da recorrencia)
            try (ResultSet resultado = comando.executeQuery()) {

                // Se resultado (ResultSet) tem alguma linha
                if (resultado.next()) {
                    // Puxa id da consulta (Retorno da consulta)
                    recorrenciaId = resultado.getInt("id");
                    // Se não
                } else {
                    // Comunica excessao
                    throw new SQLException("Não foi possível recuperar o ID da recorrência.");
                }
            }
        }

        // Define consulta SQL
        String sqlDias = """
                    INSERT INTO recorrencia_dias_mes
                    (recorrencia_id, dia, ultimo_dia)
                    VALUES (?, ?, ?)
                """;
        // Prepara comando SQL
        try (PreparedStatement comando = conexao.prepareStatement(sqlDias)) {
            // Para cada elemento dia na lista DiasDoMes
            for (Recorrencia.DiaMes dia : recorrencia.getDiasDoMes()) {

                // Insere dados/atributos no comando SQL (define valor do parametro "?")
                comando.setInt(1, recorrenciaId);

                // Se for o ultimo dia
                if (dia.isUltimoDia()) {
                    // Insere null (último dia do mês não é representado por um número fixo)
                    comando.setNull(2, Types.INTEGER);
                // Se não
                } else {
                    // Insere dia
                    comando.setObject(2, dia.getDia());
                }

                comando.setBoolean(3, dia.isUltimoDia());

                // Guarda os valores atuais dos parâmetros SQL para execução em lote
                comando.addBatch();
            }
            // Executa o lote
            comando.executeBatch();
        }
        // Define comando SQL
        String sqlSemanas = """
                INSERT INTO recorrencia_semanas_mes
                (recorrencia_id, posicao_mes, dia_semana)
                VALUES (?, ?, ?)
                """;

        // Prepara comando SQL
        try (PreparedStatement comando = conexao.prepareStatement(sqlSemanas)) {
            // Para cada elemento semana na lista SemanasMes
            for (Recorrencia.SemanaMes semana : recorrencia.getSemanasMes()) {

                // Insere dados/atributos no comando SQL (define valor do parametro "?")
                comando.setInt(1, recorrenciaId);
                comando.setString(2, semana.getPosicaoMes().name());
                comando.setString(3, semana.getDiaSemana().name());

                // Guarda os valores atuais dos parâmetros SQL para execução em lote
                comando.addBatch();
            }
            // Executa o lote
            comando.executeBatch();
        }

        String sqlAnuais = """
                INSERT INTO recorrencia_datas_anuais
                (recorrencia_id, mes, dia)
                VALUES (?, ?, ?)
                """;

        // Prepara comando SQL
        try (PreparedStatement comando = conexao.prepareStatement(sqlAnuais)) {
            // Para cada elemento data na lista DatasAnuais
            for (Recorrencia.DataAnual data : recorrencia.getDatasAnuais()) {

                // Insere dados/atributos no comando SQL (define valor do parametro "?")
                comando.setInt(1, recorrenciaId);
                comando.setInt(2, data.getMes());
                comando.setInt(3, data.getDia());

                // Guarda os valores atuais dos parâmetros SQL para execução em lote
                comando.addBatch();
            }
            // Executa o lote
            comando.executeBatch();
        }
    }

    public Recorrencia buscarPorTarefa(Connection conexao, int tarefaId) throws SQLException {

        // Define consulta SQL
        String sql = """
                SELECT *
                FROM recorrencia
                WHERE tarefa_id = ?
                """;

        // Prepara (Cria estrutura de comando preparada para receber valores e ser executada pelo banco) SQL
        try (PreparedStatement comando = conexao.prepareStatement(sql)) {

            // Define atributos/dados que preencherão os "?"
            comando.setInt(1, tarefaId);

            // Executa consulta SQL e guarda sua saida (elemento do id informado da tabela recorrencia)
            try (ResultSet resultado = comando.executeQuery()) {
                // Se resultado (ResultSet) tem alguma linha
                if (resultado.next()) {

                    // Cria objeto
                    Recorrencia recorrencia = new Recorrencia();

                    // Insere dados no objeto

                    // Pega tipo de recorrencia no resultado (ResultSet), converte para Enum e insere no objeto
                    recorrencia.setTipoRecorrencia(model.TipoRecorrencia.valueOf(resultado.getString("tipo_recorrencia")));

                    recorrencia.setIntervalo(resultado.getInt("intervalo"));
                    java.sql.Date dataInicio = resultado.getDate("data_inicio");

                    // Se data inicio diferente de null
                    if (dataInicio != null) {
                        // Converte valor (Date -> toLocalDate)
                        recorrencia.setDataInicio(dataInicio.toLocalDate());
                    }

                    java.sql.Date dataExecucao = resultado.getDate("data_execucao");

                    // Se data execucao diferente de NULL
                    if (dataExecucao != null) {
                        // Converte valor (Date -> toLocalDate)
                        recorrencia.setDataExecucao(dataExecucao.toLocalDate());
                    }

                    String dias = resultado.getString("dias_semana");

                    // Se dias não for null nem vazio
                    if (dias != null && !dias.isEmpty()) {
                        // Enquanto houver elementos dia na tabelas dias separa eles com ","
                        for (String dia : dias.split(",")) {

                            // Converte em dia da semana, e adiciona a lista elemento dia a lista DiasSemana
                            recorrencia.getDiasSemana().add(DayOfWeek.valueOf(dia));
                        }
                    }

                    // Pega regra do resultado (ResultSet)
                    String regra = resultado.getString("regra_calendario");

                    // Se regra for diferente de NULL
                    if (regra != null) {

                        // Converte a String em um valor Enum
                        recorrencia.setRegraCalendario(Recorrencia.RegraCalendario.valueOf(regra));
                    }
                    // Pega id da recorrencia
                    int recorrenciaId = resultado.getInt("id");
                    // Busca os vários dias específicos do mês
                    buscarDiasMes(conexao, recorrencia, recorrenciaId);
                    // Busca as várias combinações de posição e dia da semana
                    buscarSemanasMes(conexao, recorrencia, recorrenciaId);
                    // Busca as várias datas específicas do ano
                    buscarDatasAnuais(conexao, recorrencia, recorrenciaId);

                    // Retorna objeto
                    return recorrencia;
                }

                // Retorna NULL
                return null;
            }
        }
    }

    private void buscarDiasMes(Connection conexao, Recorrencia recorrencia, int recorrenciaId) throws SQLException {

        // Define consulta SQL
        String sql = """
                SELECT dia, ultimo_dia
                FROM recorrencia_dias_mes
                WHERE recorrencia_id = ?
                ORDER BY id
                """;

        // Prepara comando SQL
        try (PreparedStatement comando = conexao.prepareStatement(sql)) {
            // Define atributos/dados que preencherão os "?"
            comando.setInt(1, recorrenciaId);

            // Executa consulta SQL
            try (ResultSet resultado = comando.executeQuery()) {

                // Enquanto resultado (ResultSet) tiver elementos na lista
                while (resultado.next()) {

                    // Pega dados de resultado (ResultSet)
                    int dia = resultado.getInt("dia");
                    boolean diaNulo = resultado.wasNull();

                    boolean ultimoDia = resultado.getBoolean("ultimo_dia");

                    // Se dia Nulo for NULL insere NULL se não insere o dia
                    Integer diaValor = diaNulo ? null : dia;

                    // Cria objeto e insere a lista de dias do mês da recorrência
                    recorrencia.getDiasDoMes().add(new Recorrencia.DiaMes(diaValor, ultimoDia));

                }
            }
        }
    }

    private void buscarSemanasMes(Connection conexao, Recorrencia recorrencia, int recorrenciaId) throws SQLException {

        // Define consulta SQL
        String sql = """
                SELECT  posicao_mes, dia_semana
                FROM recorrencia_semanas_mes
                WHERE recorrencia_id = ?
                ORDER BY id
                """;

        // Prepara comando SQL
        try (PreparedStatement comando = conexao.prepareStatement(sql)) {
            // Define atributos/dados que preencherão os "?"
            comando.setInt(1, recorrenciaId);

            // Executa consulta SQL
            try (ResultSet resultado = comando.executeQuery()) {
                // Enquanto resultado (ResultSet) tiver elementos na lista
                while (resultado.next()) {

                    // Pega dados de resultado (ResultSet), Converte para Enum
                    Recorrencia.PosicaoMes posicao = Recorrencia.PosicaoMes.valueOf(resultado.getString("posicao_mes"));
                    DayOfWeek diaSemana = DayOfWeek.valueOf(resultado.getString("dia_semana"));

                    // criando objeto SemanaMes e adiciona ele a recorrencia
                    recorrencia.getSemanasMes().add(new Recorrencia.SemanaMes(posicao, diaSemana));


                }
            }
        }
    }

    private void buscarDatasAnuais(Connection conexao, Recorrencia recorrencia, int recorrenciaId) throws SQLException {

        // Define consulta SQL
        String sql = """
                SELECT mes, dia
                FROM recorrencia_datas_anuais
                WHERE recorrencia_id = ?
                ORDER BY mes, dia
                """;

        // Prepara comando SQL
        try (PreparedStatement comando = conexao.prepareStatement(sql)) {
            // Define atributos/dados que preencherão os "?"
            comando.setInt(1, recorrenciaId);

            // Executa consulta SQL
            try (ResultSet resultado = comando.executeQuery()) {
                // Enquanto resultado (ResultSet) tiver elementos na lista
                while (resultado.next()) {

                    // Pega elementos do resultado (ResultSet)
                    int mes = resultado.getInt("mes");
                    int dia = resultado.getInt("dia");

                    // cria objeto e adiciona ele a recorrencia
                    recorrencia.getDatasAnuais().add(new Recorrencia.DataAnual(mes, dia));
                }
            }
        }
    }

    public void atualizar(Connection conexao, Recorrencia recorrencia, int tarefaId) throws SQLException {

        // Valida se datas correspondem com suas regras
        recorrencia.validarDatas();

        // Define comando SQL
        String sql = """
                UPDATE recorrencia SET
                    tipo_recorrencia = ?,
                    intervalo = ?,
                    data_inicio = ?,
                    data_execucao = ?,
                    dias_semana = ?,
                    regra_calendario = ?
                    WHERE tarefa_id = ?
                """;

        // Prepara comando
        try (PreparedStatement comando = conexao.prepareStatement(sql)) {

            // Define atributos/dados que preencherão os "?"
            comando.setString(1, recorrencia.getTipoRecorrencia().name());
            comando.setInt(2, recorrencia.getIntervalo());

            // Se data inicio for diferente de NULL
            if (recorrencia.getDataInicio() != null) {
                // Converte pra Date
                comando.setDate(3, java.sql.Date.valueOf(recorrencia.getDataInicio()));
                // Se não
            } else {
                // Insere NULL
                comando.setNull(3, Types.DATE);
            }

            // Se data execucao diferente de NULL
            if (recorrencia.getDataExecucao() != null) {
                // Converte pra Date
                comando.setDate(4, java.sql.Date.valueOf(recorrencia.getDataExecucao()));
            // Se não
            } else {
                // Insere NULL
                comando.setNull(4, Types.DATE);
            }

            // Converte os Enums em String e reúne todos em uma única String separados por vírgulas
            String dias = recorrencia.getDiasSemana().stream().map(DayOfWeek::name).collect(java.util.stream.Collectors.joining(","));

            comando.setString(5, dias);

            // Se regra calendario for diferente de NULL insere ragra calendario formatado, se não retorna NULL
            comando.setString(6, recorrencia.getRegraCalendario() != null ? recorrencia.getRegraCalendario().name() : null);
            comando.setInt(7, tarefaId);

            // Executa comando SQL e retorna quantia de linhas afetadas
            int linhasAfetadas = comando.executeUpdate();

            // Se linhas afetadas for 0
            if (linhasAfetadas == 0) {

                // Comunica excessao
                throw new SQLException("Recorrência não encontrada para atualizar.");
            }
        }
        // Metodo que remove os dias antigos antes de salvar as novas
        excluirEscolhas(conexao, tarefaId);
        // Metodo recupera ID da recorrencia
        int recorrenciaId = buscarIdRecorrencia(conexao, tarefaId);

        // Salva novamente as escolhas atualizadas
        salvarDiasMes(conexao, recorrencia, recorrenciaId);
        salvarSemanasMes(conexao, recorrencia, recorrenciaId);
        salvarDatasAnuais(conexao, recorrencia, recorrenciaId);

    }

    private void excluirEscolhas(Connection conexao, int tarefaId) throws SQLException {

        // Define comando SQL
        String sql = """
                DELETE FROM recorrencia_dias_mes
                WHERE recorrencia_id = (
                    SELECT id FROM recorrencia WHERE tarefa_id = ?
                );
                
                DELETE FROM recorrencia_semanas_mes
                WHERE recorrencia_id = (
                    SELECT id FROM recorrencia WHERE tarefa_id = ?
                );
                
                DELETE FROM recorrencia_datas_anuais
                WHERE recorrencia_id = (
                    SELECT id FROM recorrencia WHERE  tarefa_id = ?
                )            
                """;

        String[] comandos = {
                """
            DELETE FROM recorrencia_dias_mes
            WHERE recorrencia_id = (SELECT id FROM recorrencia WHERE tarefa_id = ?)
            """,
                """
            DELETE FROM recorrencia_semanas_mes
            WHERE recorrencia_id = (SELECT id FROM recorrencia WHERE tarefa_id = ?)
            """,
                """
            DELETE FROM recorrencia_datas_anuais
            WHERE recorrencia_id = (SELECT id FROM recorrencia WHERE tarefa_id = ?)
            """
        };
        // Enquanto houver elementos comandoSQL na lista comandos
        for (String comandoSQL : comandos) {
            // Prepara comando SQL
            try (PreparedStatement comando = conexao.prepareStatement(comandoSQL)) {
                // Define atributos/dados que preencherão os "?"
                comando.setInt(1, tarefaId);

                // Executa comando SQL
                comando.executeUpdate();
            }
        }
    }

    private int buscarIdRecorrencia(Connection conexao, int tarefaId) throws SQLException {

        // Define consulta SQL
        String sql = """
                SELECT id
                FROM recorrencia
                WHERE tarefa_id = ?
                """;

        // Prepara consulta SQL
        try (PreparedStatement comando = conexao.prepareStatement(sql)) {
            // Define atributos/dados que preencherão os "?"
            comando.setInt(1, tarefaId);

            // Executa consulta SQL
            try (ResultSet resultado = comando.executeQuery()) {
                // Se resultado (ResultSet) possuir alguma linha
                if (resultado.next()) {

                    return resultado.getInt("id");
                }
                throw new SQLException("Recorrência não encontrada.");
            }
        }
    }

    private void salvarDiasMes(Connection conexao, Recorrencia recorrencia, int recorrenciaId) throws SQLException {

        // Define comando SQL
        String sql = """
                INSERT INTO recorrencia_dias_mes
                (recorrencia_id, dia, ultimo_dia)
                VALUES (?, ?, ?)
                """;

        // Prepara comando SQL
        try (PreparedStatement comando = conexao.prepareStatement(sql)) {

            // Enquanto houver elementos dia na lista Dia do mes
            for (Recorrencia.DiaMes dia : recorrencia.getDiasDoMes()) {

                // Define atributos/dados que preencherão os "?"
                comando.setInt(1, recorrenciaId);
                // Se for o ultimo dia
                if (dia.isUltimoDia()) {
                    // Insere NULL
                    comando.setNull(2, Types.INTEGER);
                    // Se não
                } else {
                    // Insera dia do comando (Conexao)
                    comando.setObject(2, dia.getDia());
                }

                comando.setBoolean(3, dia.isUltimoDia());

                // Guarda os valores atuais dos parâmetros SQL para execução em lote
                comando.addBatch();
            }
            // Executa o lote
            comando.executeBatch();

        }
    }

    private void salvarSemanasMes(Connection conexao, Recorrencia recorrencia, int recorrenciaId) throws SQLException {

        // Define comando SQL
        String sql = """
                INSERT INTO recorrencia_semanas_mes
                (recorrencia_id, posicao_mes, dia_semana)
                VALUES (?, ?, ?)
                """;

        // Prepara comando SQL
        try (PreparedStatement comando = conexao.prepareStatement(sql)) {

            // Enquanto tiver elementos semana na lista SemanasMes
            for (Recorrencia.SemanaMes semana : recorrencia.getSemanasMes()) {
                // Define atributos/dados que preencherão os "?"
                comando.setInt(1, recorrenciaId);
                comando.setString(2, semana.getPosicaoMes().name());
                comando.setString(3, semana.getDiaSemana().name());

                // Guarda os valores atuais dos parâmetros SQL para execução em lote
                comando.addBatch();
            }
            // Executa o lote
            comando.executeBatch();
        }
    }

    private void salvarDatasAnuais(Connection conexao, Recorrencia recorrencia, int recorrenciaId) throws SQLException {

        String sql = """
                INSERT INTO recorrencia_datas_anuais
                (recorrencia_id, mes, dia)
                VALUES (?, ?, ?)
                """;

        // Prepara comando SQL
        try (PreparedStatement comando = conexao.prepareStatement(sql)) {
            // Enquanto houver elementos data na lista DatasAnuais
            for (Recorrencia.DataAnual data : recorrencia.getDatasAnuais()) {
                // Define atributos/dados que preencherão os "?"
                comando.setInt(1, recorrenciaId);
                comando.setInt(2, data.getMes());
                comando.setInt(3, data.getDia());

                // Guarda os valores atuais dos parâmetros SQL para execução em lote
                comando.addBatch();
            }
            // Executa lote
            comando.executeBatch();
        }
    }

}
