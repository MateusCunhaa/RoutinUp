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

        // Insere data no objeto
        recorrencia.setDataExecucao(execucao);
        // Cria objeto
        CalculadoraRecorrencia calculadora = new CalculadoraRecorrencia();

        // Verifica se o metodo retorna true (Quando a data consultada (hoje) é exatamente a data de início (acontece hoje))
        assertTrue(calculadora.aconteceEm(recorrencia, execucao));
        // Verifica se o metodo retorna false pro dia seguinte (Não contece no dia seguinte)
        assertFalse(calculadora.aconteceEm(recorrencia, execucao.plusDays(1)));

    }

    @Test
    void deveRetornarFalseQuandoNuncaPossuiDataInicio(){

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

}