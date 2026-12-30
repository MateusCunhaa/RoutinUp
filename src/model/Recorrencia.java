package model;

import database.Conexao;

import java.sql.*;
import java.time.LocalDate;
import java.time.DayOfWeek;
import java.util.HashSet;
import java.util.Set;
import java.util.ArrayList;
import java.util.List;

public class Recorrencia {

    // Metodos

    // enum = Definir quais opções estão disponíveis para uma determinada variável
    public enum RegraCalendario {
        // Constantes (Opções)
        DIA_DO_MES, // ex: dia 19
        DIA_DA_SEMANA // ex: segunda
    }

    // enum = Definir quais opções estão disponíveis para uma determinada variável
    public enum PosicaoMes {
        // Constantes (Opções) associada a um valor
        PRIMEIRA(1), // Primeira semana
        SEGUNDA(2), // Segunda semana
        TERCEIRA(3), // Terceira semana
        QUARTA(4), // Quarta semana
        ULTIMA(-1); // Ultima semana

        // Atributo associado as constantes
        private final int valor;

        // Construtor das constantes
        PosicaoMes(int valor) {
            // Atribui ao Valor da classe o valor do parametro
            this.valor = valor;
        }

        // Get
        public int getValor() {
            // Retorna valor
            return valor;
        }
    }

    // Cria classe
    public static class DiaMes {

        // Atributos
        private Integer dia;
        private boolean ultimoDia;

        // Contrutor
        public DiaMes(Integer dia, boolean ultimoDia) {

            this.dia = dia;
            this.ultimoDia = ultimoDia;
        }

        public Integer getDia() {

            return dia;
        }

        public void setDia(Integer dia){

            this.dia = dia;
        }

        public boolean isUltimoDia(){

            return ultimoDia;
        }

        public void setUltimoDia(boolean ultimoDia) {

            this.ultimoDia = ultimoDia;
        }
    }

    public static class SemanaMes {

        // Atributos
        private PosicaoMes posicaoMes;
        private DayOfWeek diaSemana;

        // Construtor
        public SemanaMes(PosicaoMes posicaoMes, DayOfWeek diaSemana) {

            this.posicaoMes = posicaoMes;
            this.diaSemana = diaSemana;
        }
        // Gets e Sets
        public PosicaoMes getPosicaoMes() {
            return posicaoMes;
        }

        public void setPosicaoMes(PosicaoMes posicaoMes) {

            this.posicaoMes = posicaoMes;
        }

        public DayOfWeek getDiaSemana() {

            return diaSemana;
        }

        public void setDiaSemana(DayOfWeek diaSemana) {

            this.diaSemana = diaSemana;
        }
    }

    public static class DataAnual {

        // Atributos
        private int mes;
        private int dia;
        private boolean ultimoDia;

        // Construtor
        public DataAnual(int mes, int dia, boolean ultimoDia) {

            this.mes = mes;
            this.dia = dia;
            this.ultimoDia = ultimoDia;
        }
        // Gets e Sets
        public int getMes() {

            return mes;
        }

        public void setMes(int mes) {

            this.mes = mes;
        }

        public int getDia() {

            return dia;
        }

        public void setDia(int dia) {

            this.dia = dia;
        }

        public boolean isUltimoDia() {

            return ultimoDia;
        }

        public void setUltimoDia(boolean ultimoDia) {

            this.ultimoDia = ultimoDia;
        }
    }

    // Atrinutos
    private TipoRecorrencia tipoRecorrencia; // Define enum de frequencia (NUNCA, DIARIA, etc)
    private int intervalo; // Define de quanto em quanto tempo ocorre
    private LocalDate dataInicio; // Data que inicia
    private Set<DayOfWeek> diasSemana; // Dias da semana (segunda, terça, etc)
    private RegraCalendario regraCalendario; // Define enum com critério que será utilizado (DIA_DO_MES (10, 21, etc) ou DIA_DA_SEMANA (segunda, sexta, etc))
    private List<DiaMes> diasDoMes; // Dia do mes (19, 23, etc)
    private List<SemanaMes> semanasMes; // Combinações de posição semana e dia da semana (segunda da terceira semana)
    private List<DataAnual> datasAnuais;
    private LocalDate dataExecucao;

    // Construtor
    public Recorrencia() {

        this.tipoRecorrencia = TipoRecorrencia.NUNCA;
        this.intervalo = 1;
        this.dataInicio = null;
        this.diasSemana = new HashSet<>();
        this.regraCalendario = RegraCalendario.DIA_DO_MES;
        this.diasDoMes = new ArrayList<>();
        this.semanasMes = new ArrayList<>();
        this.datasAnuais = new ArrayList<>();
        this.dataExecucao = null;
    }

    // GETs e SETs
    public TipoRecorrencia getTipoRecorrencia() {
        return tipoRecorrencia;
    }

    public void setTipoRecorrencia(TipoRecorrencia tipoRecorrencia) {
        this.tipoRecorrencia = tipoRecorrencia;
    }

    public int getIntervalo() {
        return intervalo;
    }

    public void setIntervalo(int intervalo) {
        this.intervalo = intervalo;
    }

    public LocalDate getDataInicio() {
        return dataInicio;
    }

    public void setDataInicio(LocalDate dataInicio) {
        this.dataInicio = dataInicio;
    }

    public Set<DayOfWeek> getDiasSemana() {
        return diasSemana;
    }

    public void setDiasSemana(Set<DayOfWeek> diasSemana) {
        this.diasSemana = diasSemana;
    }

    public RegraCalendario getRegraCalendario() {
        return regraCalendario;
    }

    public void setRegraCalendario(RegraCalendario regraCalendario) {
        this.regraCalendario = regraCalendario;
    }

    public List<DiaMes> getDiasDoMes() {
        return diasDoMes;
    }

    public void setDiasDoMes(List<DiaMes> diasDoMes) {
        this.diasDoMes = diasDoMes;
    }

    public List<SemanaMes> getSemanasMes() {
        return semanasMes;
    }

    public void setSemanasMes(List<SemanaMes> semanasMes) {
        this.semanasMes = semanasMes;
    }

    public List<DataAnual> getDatasAnuais() {
        return datasAnuais;
    }

    public void setDatasAnuais(List<DataAnual> datasAnuais) {
        this.datasAnuais = datasAnuais;
    }

    public LocalDate getDataExecucao() {

        return dataExecucao;
    }

    public void setDataExecucao (LocalDate dataExecucao) {

        this.dataExecucao = dataExecucao;
    }

    // Metodos

    public void validarDatas() {

        // Valida o intervalo
        if (tipoRecorrencia != TipoRecorrencia.NUNCA && intervalo < 1) {
            throw new IllegalArgumentException(
                    "O intervalo deve ser maior ou igual a 1."
            );
        }

// Valida recorrência mensal
        if (tipoRecorrencia == TipoRecorrencia.MENSAL) {

            if (regraCalendario == null) {
                throw new IllegalArgumentException(
                        "Selecione a frequência mensal."
                );
            }

            if (regraCalendario == RegraCalendario.DIA_DO_MES
                    && (diasDoMes == null || diasDoMes.isEmpty())) {

                throw new IllegalArgumentException(
                        "Selecione pelo menos um dia do mês."
                );
            }

            if (regraCalendario == RegraCalendario.DIA_DA_SEMANA
                    && (semanasMes == null || semanasMes.isEmpty())) {

                throw new IllegalArgumentException(
                        "Selecione pelo menos uma semana e um dia."
                );
            }
        }

// Valida recorrência anual
        if (tipoRecorrencia == TipoRecorrencia.ANUAL
                && (datasAnuais == null || datasAnuais.isEmpty())) {

            throw new IllegalArgumentException(
                    "Selecione pelo menos uma data anual."
            );
        }
        // Se tipo recorrencia igual a NULL
        if (tipoRecorrencia == null){
            // Comunica excessao
            throw new IllegalArgumentException("O tipo de recorrência não foi informado.");
        }
        // Se tipo recorrencia igual a nunca
        if (tipoRecorrencia == TipoRecorrencia.NUNCA) {
            // Se data de execucao for NULL
            if (dataExecucao == null) {
                // Comunica excessao
                throw new IllegalArgumentException("Tarefas NUNCA precisam de uma data de execução.");
            }
        // Se não
        } else {
            // Se tipo recorrencia for semanal
            if (tipoRecorrencia == TipoRecorrencia.SEMANAL) {
                // Se lista dias semana for NULL ou estiver vazia
                if (diasSemana == null || diasSemana.isEmpty()) {

                    throw new IllegalArgumentException("Selecione pelo menos um dia da semana.");
                }
            }

            // Se data inicio igual a NULL
            if (dataInicio == null) {
                // Comunica excessao
                throw new IllegalArgumentException("Recorrências precisam de uma data de início.");
            }
            // Se data execucao for diferente de NULL
            if (dataExecucao != null) {

                throw new IllegalArgumentException("Recorrências não devem possuir data de execução.");
            }
        }
    }


}


