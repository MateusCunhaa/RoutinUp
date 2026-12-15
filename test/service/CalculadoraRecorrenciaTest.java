package service;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

import java.time.DayOfWeek;
import java.time.LocalDate;

import model.Recorrencia;
import model.TipoRecorrencia;

public class CalculadoraRecorrenciaTest {

    // Anotação (Indicar como método deve ser interpretados ou tratados pelo compilador, ferramentas ou frameworks.)
    @Test
    void deveExecutarApenasNaDataDeExecucaoQuandoNunca() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo de ocorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.NUNCA);
        // Define data inicio
        LocalDate execucao = LocalDate.of(2026, 12, 10);
        // Insere data de execucao no objeto
        recorrencia.setDataExecucao(execucao);
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se retorn Null para data de inicio
        assertNull(recorrencia.getDataInicio());

        // Verifica se o metodo retorna true (Quando a data consultada (hoje) é exatamente a data de execucao (acontece hoje))
        assertTrue(calculadora.aconteceEm(recorrencia, execucao));
        // Verifica se o metodo retorna false pro dia seguinte (Não contece no dia seguinte)
        assertFalse(calculadora.aconteceEm(recorrencia, execucao.plusDays(1)));
        // Verifica se roda 1 dias antes da data de execucao
        assertFalse(calculadora.aconteceEm(recorrencia, execucao.minusDays(1)));

    }

    @Test
    void deveRetornarFalseQuandoNuncaPossuiDataInicioPreenchida(){

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo de recorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.NUNCA);

        // Insere datas na variavel
        LocalDate dataExecucao = LocalDate.of(2026, 12, 10);
        LocalDate dataInicio = LocalDate.of(2026, 12, 1);

        // Insere datas no objeto
        recorrencia.setDataExecucao(dataExecucao);
        recorrencia.setDataInicio(dataInicio);

        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se o metodo retorna false pro metodo (Não se pode ter data inicio)
        assertFalse(calculadora.aconteceEm(recorrencia, dataExecucao));
    }

    @Test
    void deveExecutarTodosOsDiasQuandoIntervaloEhUm() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo de recorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.DIARIA);
        // Insere intervalo
        recorrencia.setIntervalo(1);
        // Insere data de inicio na variavel
        LocalDate dataInicio = LocalDate.of(2026, 12, 10);
        // Insere data inicio no objeto
        recorrencia.setDataInicio(dataInicio);
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se o metodo retorna true (Verifica se acontece na data de inicio)
        assertTrue(calculadora.aconteceEm(recorrencia, dataInicio));
        // Verifica se o metodo retorna true (Verifica se acontece no dia seguinte a data de inicio)
        assertTrue(calculadora.aconteceEm(recorrencia, dataInicio.plusDays(1)));
        // Verifica se o metodo retorna true (Verifica se acontece 5 dias apos a data de inicio)
        assertTrue(calculadora.aconteceEm(recorrencia, dataInicio.plusDays(5)));
        // Verifica se o metodo retorna false (Verifica se acontece antes da data de inicio)
        assertFalse(calculadora.aconteceEm(recorrencia, dataInicio.minusDays(1)));
    }

    @Test
    void deveExecutarDiaSimDiaNaoQuandoIntervaloEhDois() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo de recorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.DIARIA);
        // Insere intervalo de 2 dias
        recorrencia.setIntervalo(2);
        // Insere data inicio na variavel
        LocalDate dataInicio = LocalDate.of(2026, 12,10);
        // Insere data inicio no objeto
        recorrencia.setDataInicio(dataInicio);
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se o metodo retorna true (Verifica se acontece na data de inicio)
        assertTrue(calculadora.aconteceEm(recorrencia, dataInicio));
        // Verifica se o metodo retorna false (Verifica se acontece no dia seguinte da data de inicio)
        assertFalse(calculadora.aconteceEm(recorrencia, dataInicio.plusDays(1)));
        // Verifica se o metodo retorna true (Verifica se acontece 2 dias apos a data de inicio)
        assertTrue(calculadora.aconteceEm(recorrencia, dataInicio.plusDays(2)));
        // Verifica se o metodo retorna false (Verifica se acontece 3 dias apos a data de inicio)
        assertFalse(calculadora.aconteceEm(recorrencia, dataInicio.plusDays(3)));
        // Verifica se o metodo retorna true (Verifica se acontece 4 dias apos a data de inicio)
        assertTrue(calculadora.aconteceEm(recorrencia, dataInicio.plusDays(4)));
    }

    @Test
    void deveExecutarApenasNosDiasDaSemanaSelecionados() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo da recoreencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.SEMANAL);
        // Insere intervalo
        recorrencia.setIntervalo(1);
        // Insere data de inicio na variavel
        LocalDate dataInicio = LocalDate.of(2026, 12, 7);
        // Insere data inicio no objeto
        recorrencia.setDataInicio(dataInicio);
        // Insere dias da semana que deve acontecer a tarefa
        recorrencia.getDiasSemana().add(DayOfWeek.MONDAY);
        recorrencia.getDiasSemana().add(DayOfWeek.FRIDAY);
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se acontece na data de inicio (segunda = monday)
        assertTrue(calculadora.aconteceEm(recorrencia, dataInicio));
        // Verifica se acontece 1 dia apos a data de inicio (terça = tuesday)
        assertFalse(calculadora.aconteceEm(recorrencia, dataInicio.plusDays(1)));
        // Verifica se acontece 4 dia apos a data de inicio (sexta = friday)
        assertTrue(calculadora.aconteceEm(recorrencia, dataInicio.plusDays(4)));
        // Verifica se acontece na proxima semana (7 dias) spo data de inicio (segunda = monday)
        assertTrue(calculadora.aconteceEm(recorrencia, dataInicio.plusWeeks(1)));
        // Verifica se acontece 5 dia apos a data de inicio (sabado = saturday)
        assertFalse(calculadora.aconteceEm(recorrencia, dataInicio.plusDays(5)));
    }

    @Test
    void deveExecutarApenasNosDiasSelecionadosACadaDuasSemanas() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo de recorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.SEMANAL);
        // Insere intervalo de recorrencia
        recorrencia.setIntervalo(2);
        // Insere data de inicio no atributo
        LocalDate dataInicio = LocalDate.of(2026, 12, 7);
        // Insere data inicio no objeto
        recorrencia.setDataInicio(dataInicio);
        // Insere dias de recorrencia
        recorrencia.getDiasSemana().add(DayOfWeek.MONDAY);
        recorrencia.getDiasSemana().add(DayOfWeek.FRIDAY);
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se acontece na data de inicio (segunda = monday), primeira semana
        assertTrue(calculadora.aconteceEm(recorrencia, dataInicio));
        // Verifica se acontece 4 dias apos data de inicio (sexta = friday), primeira semana
        assertTrue(calculadora.aconteceEm(recorrencia, dataInicio.plusDays(4)));
        // Verifica se acontece 1 semana (7 dias) apos data de inicio (segunda = monday)
        assertFalse(calculadora.aconteceEm(recorrencia, dataInicio.plusWeeks(1)));
        // Verifica se contece 1 semana (7 dias) e 4 dias apos data inicio (sexta = friday)
        assertFalse(calculadora.aconteceEm(recorrencia, dataInicio.plusWeeks(1).plusDays(4)));
        // Verifica se acontece 2 semanas (14 dias) apos data de inicio (segunda = monday)
        assertTrue(calculadora.aconteceEm(recorrencia, dataInicio.plusWeeks(2)));
        // Verifica se acontece 2 semanas (14 dias) e 4 dias apos data de inicio (sexta = friday)
        assertTrue(calculadora.aconteceEm(recorrencia, dataInicio.plusWeeks(2).plusDays(4)));
    }

    @Test
    void deveExecutarTodosMesNoDiaSelecionado() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo de recorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.MENSAL);
        // Insere intervalo da recorrencia
        recorrencia.setIntervalo(1);
        // Insere data de inicio no atributo
        LocalDate dataInicio = LocalDate.of(2026, 12, 15);
        // Insere data de inicio no objeto
        recorrencia.setDataInicio(dataInicio);
        // Insere regra do calendario
        recorrencia.setRegraCalendario(Recorrencia.RegraCalendario.DIA_DO_MES);
        // Insere dia da recorrencia (1, 10, ultimo dia do mes)
        recorrencia.getDiasDoMes().add(new Recorrencia.DiaMes(15, false));
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se acontece na data de inicio (dia 15)
        assertTrue(calculadora.aconteceEm(recorrencia, dataInicio));
        // Verifica se acontece 5 dias apos data de inicio (dia 20)
        assertFalse(calculadora.aconteceEm(recorrencia, dataInicio.plusDays(5)));
        // Verifica se acontece no dia 15
        assertTrue(calculadora.aconteceEm(recorrencia, LocalDate.of(2027, 1, 15)));
        // Verifica se acontece no dia 14
        assertFalse(calculadora.aconteceEm(recorrencia, LocalDate.of(2027, 1, 14)));
    }

    @Test
    void deveExecutarNoDiaSelecionadoACadaDoisMeses() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo de recorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.MENSAL);
        // Insere intervalo da recorrencia
        recorrencia.setIntervalo(2);
        // Insere data de inicio no atributo
        LocalDate dataInicio = LocalDate.of(2026, 12, 15);
        // Insere data inicio no objeto
        recorrencia.setDataInicio(dataInicio);
        // Insere regra calendario na recorrencia
        recorrencia.setRegraCalendario(Recorrencia.RegraCalendario.DIA_DO_MES);
        // Insere dia da recorrencia (1, 10, ultimo dia do mes)
        recorrencia.getDiasDoMes().add(new Recorrencia.DiaMes(15, false));
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se acontece na data de inicio
        assertTrue(calculadora.aconteceEm(recorrencia, dataInicio));
        // Verifica se acontece no dia 15, 1 mes apos data de inicio
        assertFalse(calculadora.aconteceEm(recorrencia, LocalDate.of(2027, 1 ,15)));
        // Verifica se acontece no dia 15, 2 meses apos data de inicio
        assertTrue(calculadora.aconteceEm(recorrencia, LocalDate.of(2027, 2, 15)));
        // Verifica se acontece no dia 15, 3 meses apos data de inicio
        assertFalse(calculadora.aconteceEm(recorrencia, LocalDate.of(2027, 3, 15)));
    }

    @Test
    void deveExecutarNoUltimoDiaDeCadaMes() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo de recorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.MENSAL);
        // Insere intervalo da recorrencia
        recorrencia.setIntervalo(1);
        // Insere data de inicio no atributo
        LocalDate dataInicio = LocalDate.of(2026, 12, 31);
        // Insere data de inico no objeto
        recorrencia.setDataInicio(dataInicio);
        // Insere regra calendario da recorrencia
        recorrencia.setRegraCalendario(Recorrencia.RegraCalendario.DIA_DO_MES);
        // Insere dia da recorrencia (1, 10, ultimo dia do mes)
        recorrencia.getDiasDoMes().add(new Recorrencia.DiaMes(null, true));
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se acontece no dia 31 (ultimo dia do mes)
        assertTrue(calculadora.aconteceEm(recorrencia, LocalDate.of(2026, 12, 31)));
        // Verifica se acontece no dia 31 (ultimo dia do mes)
        assertTrue(calculadora.aconteceEm(recorrencia, LocalDate.of(2027, 1, 31)));
        // Verifica se acontece no dia 28 (ultimo dia do mes)
        assertTrue(calculadora.aconteceEm(recorrencia, LocalDate.of(2027, 2, 28)));
        // Verifica se acontece no dia 27
        assertFalse(calculadora.aconteceEm(recorrencia, LocalDate.of(2027, 2, 27)));
        // Verifica se acontece no dia 30 (ultimo dia)
        assertTrue(calculadora.aconteceEm(recorrencia, LocalDate.of(2027, 4, 30)));
    }

    @Test
    void deveExecutarNaPosicaoEDiaDaSemanaSelecionados() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo de recorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.MENSAL);
        // Insere intervalo da recorrencia
        recorrencia.setIntervalo(1);
        // Insere data de inicio no atributo
        LocalDate dataInicio = LocalDate.of(2026, 12, 1);
        // Insere data inicio no objeto
        recorrencia.setDataInicio(dataInicio);
        // Insere ragra calendario da recorrencia
        recorrencia.setRegraCalendario(Recorrencia.RegraCalendario.DIA_DA_SEMANA);
        // Insere semana (Pimeira, Terceira, Ultima) e dia da semana (segunda, sabado) a recorrencia
        recorrencia.getSemanasMes().add(new Recorrencia.SemanaMes(Recorrencia.PosicaoMes.TERCEIRA,DayOfWeek.MONDAY));
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se dia 21 (21/7 = 3 semana) (segunda = monday)
        assertTrue(calculadora.aconteceEm(recorrencia, LocalDate.of(2026, 12, 21)));
        // Verifica se dia 14 (14/7 = 2 semana) (segunda = monday)
        assertFalse(calculadora.aconteceEm(recorrencia, LocalDate.of(2026, 12, 14)));
        // Verifica se dia 18 (18/7 = 3 semanas) (segunda = monday)
        assertTrue(calculadora.aconteceEm(recorrencia, LocalDate.of(2027, 1 ,18)));
        // Verifica se dia 25 (25/7 = 4 semanas) (segunda = monday)
        assertFalse(calculadora.aconteceEm(recorrencia, LocalDate.of(2027, 1 , 25)));
        // Verifica se dia 19 (19/7 = 3 semanas) (terça = tuesday)
        assertFalse(calculadora.aconteceEm(recorrencia, LocalDate.of(2027, 1, 19)));
    }

    @Test
    void deveExecutarNaUltimaOcorrenciaDoDiaDaSemanaNoMes() {

        // Cria oobjeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo de recorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.MENSAL);
        // Insere intervalo na recorrenci
        recorrencia.setIntervalo(1);
        // Insere data inicio no atributo
        LocalDate dataInicio = LocalDate.of(2026, 12, 1);
        // Insere data inicio no objeto
        recorrencia.setDataInicio(dataInicio);
        // Insere regra calenadario na recorrencia
        recorrencia.setRegraCalendario(Recorrencia.RegraCalendario.DIA_DA_SEMANA);
        // Insere semana (Primeira, Terceira, Ultima) e dia da semana (Segunda, Sexta) na recorrencia
        recorrencia.getSemanasMes().add(new Recorrencia.SemanaMes(Recorrencia.PosicaoMes.ULTIMA,DayOfWeek.MONDAY));
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se dia 28 (28/7 = 4 semanas) (segunda = monday (ultima segunda do mes))
        assertTrue(calculadora.aconteceEm(recorrencia, LocalDate.of(2026,12, 28)));
        // Verifica se dia 21 (21/7 = 3 semanas) (segunda = monday)
        assertFalse(calculadora.aconteceEm(recorrencia, LocalDate.of(2026, 12, 21)));
        // Verifica se dia 25 (25/7 = 4 semanas) (segunda = monday (ultima segunda do mes))
        assertTrue(calculadora.aconteceEm(recorrencia, LocalDate.of(2027, 1, 25)));
        // Verifica se dia 26 (26/7 = 4 semanas) (terça = tuesday)
        assertFalse(calculadora.aconteceEm(recorrencia, LocalDate.of(2027, 1,26)));
    }

    @Test
    void deveExecutarTodosIsAnosNaDataSelecionada() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo de recorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.ANUAL);
        // Insere intervalo da recorrrencia
        recorrencia.setIntervalo(1);
        // Insere data inicio no atributo
        LocalDate dataInicio = LocalDate.of(2026, 1, 1);
        // Insere data inicio no objeto
        recorrencia.setDataInicio(dataInicio);
        // Insere o mes (11, 5, 1) e o dia (31, 21, 10) na recorrencia
        recorrencia.getDatasAnuais().add(new Recorrencia.DataAnual(5, 3, false));
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se no mes 5 e dia 3
        assertTrue(calculadora.aconteceEm(recorrencia, LocalDate.of(2026, 5, 3)));
        // Verifica se no mes 5 e dia 4
        assertFalse(calculadora.aconteceEm(recorrencia, LocalDate.of(2026, 5, 4)));
        // Verifica se no mes 5 dia 3
        assertTrue(calculadora.aconteceEm(recorrencia, LocalDate.of(2027, 5, 3)));
        // Verifica se no mes 6 dia 3
        assertFalse(calculadora.aconteceEm(recorrencia, LocalDate.of(2027, 6, 3)));
    }

    @Test
    void deveExecutarNaDataSelecionadaACadaDoisAnos() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo de recorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.ANUAL);
        // Insere intervalo da recorrencia
        recorrencia.setIntervalo(2);
        // Insere data inicio ao atributo
        LocalDate dataInicio = LocalDate.of(2026, 1, 1);
        // Insere data inicio no objeto
        recorrencia.setDataInicio(dataInicio);
        // Insere mes (10, 2, 5) e dia (31, 10) na recorrencia
        recorrencia.getDatasAnuais().add(new Recorrencia.DataAnual(5,3, false));
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se acontece no mes 5 no dia 3 no ano de inicio
        assertTrue(calculadora.aconteceEm(recorrencia, LocalDate.of(2026, 5 , 3)));
        // Verifica se acontece no mes 5 no dia 3 e 1 anos apos ano de inicio
        assertFalse(calculadora.aconteceEm(recorrencia, LocalDate.of(2027, 5, 3)));
        // Verifica se acontece no mes 5 dia 3 e 2 anos apos ano de inicio
        assertTrue(calculadora.aconteceEm(recorrencia, LocalDate.of(2028, 5, 3)));
        // Verifica se acontece no mes 5 dia 3 e 3 anos apos ano de inicio
        assertFalse(calculadora.aconteceEm(recorrencia, LocalDate.of(2029, 5, 3)));
        // Verifica se acontece no mes 5 dia 4 e 2 anos apos ano de inicio
        assertFalse(calculadora.aconteceEm(recorrencia, LocalDate.of(2028, 5, 4)));
    }

    @Test
    void deveExecutarNoDia29DeFevereiroEmAnosBissextos() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo de recorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.ANUAL);
        // Insere intervalo na recorrencia
        recorrencia.setIntervalo(1);
        // Insere data de inicio na variavel
        LocalDate dataInicio = LocalDate.of(2024, 1, 1);
        // Insere data de inicio no objeto
        recorrencia.setDataInicio(dataInicio);
        // Insere mes (1, 10, 5) e dia (31, 10) na recorrencia
        recorrencia.getDatasAnuais().add(new Recorrencia.DataAnual(2, 29, false));
        // Cria objeto
        CalculadoraRecorrencia calculadore = new CalculadoraRecorrencia();

        // Verifica se acontece no mes 2 dia 29
        assertTrue(calculadore.aconteceEm(recorrencia, LocalDate.of(2024, 2, 29)));
        // Verifica se acontece no mes 2 dia 28
        assertFalse(calculadore.aconteceEm(recorrencia, LocalDate.of(2025, 2, 28)));
        // Verifica se acontece no mes 2 dia 29
        assertTrue(calculadore.aconteceEm(recorrencia, LocalDate.of(2028, 2, 29)));

    }

    @Test
    void deveRetornarFalseQuandoRecorrenciaEhNula() {

        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();
        // Define data da variavel
        LocalDate data = LocalDate.of(2026,12, 10);

        // Verifica recorrencia NULL
        assertFalse(calculadora.aconteceEm(null, data));
    }

    @Test
    void deveRetornarFalseQuandoDataConsultaEhNula() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo de recorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.DIARIA);
        // Insere intervalo da recorrencia
        recorrencia.setIntervalo(1);
        // Insere data de inicio na variavel
        LocalDate dataInicio = LocalDate.of(2026, 12,10);
        // Insere data de inicio no objeto
        recorrencia.setDataInicio(dataInicio);
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica data NULL
        assertFalse(calculadora.aconteceEm(recorrencia, null));
    }

    @Test
    void deveRetornarFalseQuandoDataInicioEhNUla() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo de recorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.DIARIA);
        // Insere intervalo na recorrencia
        recorrencia.setIntervalo(1);
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Varifica se roda sem data de inicio
        assertFalse(calculadora.aconteceEm(recorrencia, LocalDate.of(2026, 12, 10)));
    }

    @Test
    void deveRetornarFalseQuandoTipoRecorrenciaEhNulo() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo de recorrencia
        recorrencia.setTipoRecorrencia(null);
        // Insere da data de inicio na variavel
        LocalDate dataInicio = LocalDate.of(2026, 12, 10);
        // Inser data de incio na variavel
        recorrencia.setDataInicio(dataInicio);
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se roda sem tipo de recorrencia
        assertFalse(calculadora.aconteceEm(recorrencia, dataInicio));
    }

    @Test
    void deveRetornarFalseQuandoIntervaloEhZero() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo de recorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.DIARIA);
        // Insere intervalo na recorrencia
        recorrencia.setIntervalo(0);
        // Insere data de inicio na variavel
        LocalDate dataInicio = LocalDate.of(2026, 12, 10);
        // Insere data de incio no objeto
        recorrencia.setDataInicio(dataInicio);
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se roda com intervalo em 0
        assertFalse(calculadora.aconteceEm(recorrencia, dataInicio));
    }

    @Test
    void deveRetornarFalseQuandoIntervaloEhNegativo() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo de recorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.DIARIA);
        // Insere intervalo
        recorrencia.setIntervalo(-2);
        // Insere data de inicio a variavel
        LocalDate dataInicio = LocalDate.of(2026, 12, 10);
        // Insera data de inicio no objeto
        recorrencia.setDataInicio(dataInicio);
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se roda com intervalo negativo
        assertFalse(calculadora.aconteceEm(recorrencia, dataInicio));
    }

    @Test
    void deveRetornarFalseQuandoRecorrenciaAnualNaoPossuiDatas() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo recorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.ANUAL);
        // Insere intervalo da recorrencia
        recorrencia.setIntervalo(1);
        // Insere data inicio na variavel
        LocalDate dataInicio = LocalDate.of(2026, 1, 1);
        // Insere data inicio no objeto
        recorrencia.setDataInicio(dataInicio);
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se roda com datas vazias
        assertFalse(calculadora.aconteceEm(recorrencia, LocalDate.of(2026, 5, 3)));
    }

    @Test
    void deveRetornarFalseQuandoRecorrenciaMensalNaoPossuiDias() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo de recorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.MENSAL);
        // Insere intervalo da recorrencia
        recorrencia.setIntervalo(1);
        // Insere data de inicio na variavel
        LocalDate dataInicio = LocalDate.of(2026, 1, 1);
        // Insere data de inicio no objeto
        recorrencia.setDataInicio(dataInicio);
        // Insere regra calendario na recorrencia
        recorrencia.setRegraCalendario(Recorrencia.RegraCalendario.DIA_DO_MES);
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se roda mesmo quando não existem dias selecionados
        assertFalse(calculadora.aconteceEm(recorrencia, LocalDate.of(2026, 5, 3)));
    }

    @Test
    void deveRetornarFalseQuandoRecorrenciaMensalNaoPossuiSemanas() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo de recorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.MENSAL);
        // Insere intervalo na recorrencia
        recorrencia.setIntervalo(1);
        // Insere data de inicio na variavel
        LocalDate dataInicio = LocalDate.of(2026, 1, 1);
        // Insere data de inicio no objeto
        recorrencia.setDataInicio(dataInicio);
        // Insere regra calendario na recorrencia
        recorrencia.setRegraCalendario(Recorrencia.RegraCalendario.DIA_DA_SEMANA);
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se roda mesmo quando não existem semanas selecionadas
        assertFalse(calculadora.aconteceEm(recorrencia, LocalDate.of(2026, 1, 19)));
    }

    @Test
    void deveRetornaFalseQuandoListaDatasAnuaisEhNula() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo de recorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.ANUAL);
        // Insere intervalo da recorrencia
        recorrencia.setIntervalo(1);
        // Insere data de inicio na variavel
        LocalDate dataInicio = LocalDate.of(2026, 1, 1);
        // Insere data de inicio no objeto
        recorrencia.setDataInicio(dataInicio);
        // Insere datas a recorrencia
        recorrencia.setDatasAnuais(null);
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se roda quando datas de recorrencia é null
        assertFalse(calculadora.aconteceEm(recorrencia, LocalDate.of(2026, 5, 3)));
    }

    @Test
    void deveRetornarFalseQuandoListaDiasDoMesEhNula() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo de recorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.MENSAL);
        // Insere intervalo da recorrencia
        recorrencia.setIntervalo(1);
        // Insere data de inicio na variavel
        LocalDate dataInicio = LocalDate.of(2026, 1, 1);
        // Insere data de inicio no objeto
        recorrencia.setDataInicio(dataInicio);
        // Insere regra calendario na recorrencia
        recorrencia.setRegraCalendario(Recorrencia.RegraCalendario.DIA_DO_MES);
        // Insere dia do mes na recorrencia
        recorrencia.setDiasDoMes(null);
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se roda mesmo com dias do mes sendo NULL
        assertFalse(calculadora.aconteceEm(recorrencia, LocalDate.of(2026, 5, 15)));
    }

    @Test
    void deveRetornarFalseQuandoListasSemanasMesEhNula() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo de recorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.MENSAL);
        // Insere intervalo da recorrencia
        recorrencia.setIntervalo(1);
        // Insere data inicio na variavel
        LocalDate dataInicio = LocalDate.of(2026, 1, 1);
        // Insere data inicio no objeto
        recorrencia.setDataInicio(dataInicio);
        // insere regra calendario na recorrencia
        recorrencia.setRegraCalendario(Recorrencia.RegraCalendario.DIA_DA_SEMANA);
        // Insere dia e posicao da semana na recorrencia
        recorrencia.setSemanasMes(null);
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se roda mesmo dia e posicao da semana sendo NULL
        assertFalse(calculadora.aconteceEm(recorrencia, LocalDate.of(2026, 1, 19)));
    }

    @Test
    void deveRetornarFalseQuandoRegraCalendarioEhNula() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo de recorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.MENSAL);
        // Insere intervalo da recorrencia
        recorrencia.setIntervalo(1);
        // Insere data de inicio na variavel
        LocalDate dataInicio = LocalDate.of(2026, 1, 1);
        // Insere data inicio no objeto
        recorrencia.setDataInicio(dataInicio);
        // Insere regra calendario na recorrencia
        recorrencia.setRegraCalendario(null);
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se roda mesmo com regra calendario igual a NULL
        assertFalse(calculadora.aconteceEm(recorrencia, LocalDate.of(2026, 5, 15)));
    }

    @Test
    void deveIgnorarElementoNuloNaListaDeDatasAnuais() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo recorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.ANUAL);
        // Insere intervalo na recorrencia
        recorrencia.setIntervalo(1);
        // Insere data inicio na variavel
        LocalDate dataInicio = LocalDate.of(2026, 1, 1);
        // Insere data inicio no objetp
        recorrencia.setDataInicio(dataInicio);
        // Insere mes e dia na recorrencia
        recorrencia.getDatasAnuais().add(null);
        recorrencia.getDatasAnuais().add(new Recorrencia.DataAnual(5, 3, false));
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se roda mesmo inserindo NULL a mes e dia antes de inserir valor correto
        assertTrue(calculadora.aconteceEm(recorrencia, LocalDate.of(2026, 5, 3)));
    }

    @Test
    void deveIgnorarElementoNuloNaListaDeDiasDoMes(){

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo de recorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.MENSAL);
        // Insere intervalo da recorrencia
        recorrencia.setIntervalo(1);
        // Insere data de inicio na variavel
        LocalDate dataInicio = LocalDate.of(2026, 1, 1);
        // Insere data de inicio no objeto
        recorrencia.setDataInicio(dataInicio);
        // Insere regra calendario na recorrencia
        recorrencia.setRegraCalendario(Recorrencia.RegraCalendario.DIA_DO_MES);
        // Insere
        recorrencia.getDiasDoMes().add(null);
        recorrencia.getDiasDoMes().add(new Recorrencia.DiaMes(15, false));
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se roda mesmo inserindo NULL a dia antes de inserir valor correto
        assertTrue(calculadora.aconteceEm(recorrencia, LocalDate.of(2026, 5, 15)));
    }

    @Test
    void deveIgnorarElementoNuloNaListaDeSemanasMes() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo de recorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.MENSAL);
        // Insere intervalo a recorrencia
        recorrencia.setIntervalo(1);
        // Insere data inicio na variavel
        LocalDate dataInicio = LocalDate.of(2026, 1, 1);
        // Insere data inicio no objeto
        recorrencia.setDataInicio(dataInicio);
        // Insere regra calendario na recorrencia
        recorrencia.setRegraCalendario(Recorrencia.RegraCalendario.DIA_DA_SEMANA);
        // Insere posicao (Primeira, Teceira, Ultima) e dia (Segunda, Sexta) da semana a recorrencia
        recorrencia.getSemanasMes().add(null);
        recorrencia.getSemanasMes().add(new Recorrencia.SemanaMes(Recorrencia.PosicaoMes.TERCEIRA, DayOfWeek.MONDAY));
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se roda mesmo inserindo NULL em posicao e dia da semana, antes de colocar os valores corretamente
        assertTrue(calculadora.aconteceEm(recorrencia, LocalDate.of(2027, 1, 18)));
    }

    @Test
    void deveRetornarFalseQuandoDiaSemanaEhNulo() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo de recorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.MENSAL);
        // Insere intervalo da recorrencia
        recorrencia.setIntervalo(1);
        // Insere data inicio na variavel
        LocalDate dataInicio = LocalDate.of(2026, 1, 1);
        // Insere data inicio no objeto
        recorrencia.setDataInicio(dataInicio);
        // Insere regra calendario na recorrencia
        recorrencia.setRegraCalendario(Recorrencia.RegraCalendario.DIA_DA_SEMANA);
        // Insere posicao e dias da semana na recorrencia
        recorrencia.getSemanasMes().add(new Recorrencia.SemanaMes(Recorrencia.PosicaoMes.TERCEIRA,null));
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se roda mesmo com dia semana sendo NULL
        assertFalse(calculadora.aconteceEm(recorrencia, LocalDate.of(2027, 1, 18)));
    }

    @Test
    void deveRetornarFalseQuandoDiasSemanaEstiverVazio() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Inserre tipo de rocrrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.SEMANAL);
        // Insere o intervalo
        recorrencia.setIntervalo(1);
        // Insere data inicio na variavel
        LocalDate dataInicio = LocalDate.of(2026, 12, 7);
        // Insere data inicio no objeto
        recorrencia.setDataInicio(dataInicio);
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se roda na data de inicio mesmo dias da semana vazio
        assertFalse(calculadora.aconteceEm(recorrencia, dataInicio));
        // Verifica se roda um mes apos data de inicio mesmo dias da semana vazio
        assertFalse(calculadora.aconteceEm(recorrencia, dataInicio.plusWeeks(1)));
    }

    @Test
    void deveRetornarFalseQuandoDiasSemanaEhNulo() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo da recorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.SEMANAL);
        // Insere intervalo da recorrencia
        recorrencia.setIntervalo(1);
        // Insere data inicio no atributo
        LocalDate dataInicio = LocalDate.of(2026, 12, 7);
        // Insere data inicio no objeto
        recorrencia.setDataInicio(dataInicio);
        // Insere dias semana na recorrencia
        recorrencia.setDiasSemana(null);
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se roda mesmo dias da semana sendo NULL
        assertFalse(calculadora.aconteceEm(recorrencia, dataInicio));
    }

    @Test
    void deveRetornarFalseQuandoDataExecucaoEhNula() {

        // Cria objeto
        Recorrencia recorrencia = new Recorrencia();
        // Insere tipo recorrencia
        recorrencia.setTipoRecorrencia(TipoRecorrencia.NUNCA);
        // Insere data de execucao na recorrencia
        recorrencia.setDataExecucao(null);
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se data de execucao permanece NULL
        assertNull(recorrencia.getDataExecucao());
        // Verifica se roda mesmo com data de execucao igual a NULL
        assertFalse(calculadora.aconteceEm(recorrencia, LocalDate.of(2026, 12, 10)));
    }


}