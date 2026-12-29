package service;

import model.Recorrencia;
import model.TipoRecorrencia;

import java.time.LocalDate;
import java.time.YearMonth;
import java.time.DayOfWeek;
import java.time.temporal.ChronoUnit;
import java.time.temporal.TemporalAdjusters;

public class CalculadoraRecorrencia {

    public boolean aconteceEm(Recorrencia recorrencia, LocalDate data) { // data = data atual
        // Se algum atributo for NULL
        if (recorrencia == null || data == null || recorrencia.getTipoRecorrencia() == null) {
            // Retorna false
            return false;
        }
        // Se tipo recorrencia for nunca
        if (recorrencia.getTipoRecorrencia() == TipoRecorrencia.NUNCA) {
            // Pega data de execução do objeto
            LocalDate dataExecucao = recorrencia.getDataExecucao();
            // retorna data execucao se for diferente de NULL, data inicio for NULL e data de execucao ser igual data analisada (hoje/ data atual)
            return dataExecucao != null && recorrencia.getDataInicio() == null && data.equals(dataExecucao);
        }

        // Pega data de inicio
        LocalDate inicio = recorrencia.getDataInicio();

        // Se data inicio for NULL ou data de execução diferente de NULL ou dps de data (hoje/data atual)
        if (inicio == null || recorrencia.getDataExecucao() != null || data.isBefore(inicio)) {

            // Retorna false
            return false;
        }
        // Verifica se a data informada corresponde ao padrão de recorrência definido
        return correspondeAoPadrao(recorrencia, data);

    }

    private boolean correspondeAoPadrao(Recorrencia recorrencia, LocalDate data) { // data = data atual
        // Pega data de inicio
        LocalDate inicio = recorrencia.getDataInicio();
        // Pega intervalo (Quanto em quanto tempo)
        int intervalo = recorrencia.getIntervalo();

        // Se tipo de recorrencia for null
        if (recorrencia.getTipoRecorrencia() == null) {
            // Retorna falso
            return false;
        }

        // Se intervalo menor ou igual a 0
        if (intervalo <= 0) {
            // Retorna False
            return false;
        }

        // Selecionar tipo recorrencia
        switch (recorrencia.getTipoRecorrencia()) {

            // Caso 1: Todos dia ,a cada 2 dias, a cada 15 dias, etc
            case DIARIA:
                // Calcula quantidade de dias entre inicio e data atual (qaunto tempo falta pra proxima execucao), Guarda na variavel dias
                long dias = ChronoUnit.DAYS.between(inicio, data);
                // Confere se divisao tem resto 0 (dias proxima execucao x intervalo)
                return dias % intervalo == 0;

            // Caso 2: Toda sexta, Segunda, quarta e sexta, A cada 2 semanas na sexta-feira
            case SEMANAL:
                // Busca o inicio,domingo anterior ou a propia data caso seja domingo
                LocalDate inicioSemana = inicio.with(TemporalAdjusters.previousOrSame(DayOfWeek.SUNDAY));
                // Busca a data atual,domingo anterior ou a propia data caso seja domingo
                LocalDate semanaAtual = data.with(TemporalAdjusters.previousOrSame(DayOfWeek.SUNDAY));

                // Quantidade de semanas entre inicio e semana atual
                long semanas = ChronoUnit.WEEKS.between(inicioSemana, semanaAtual);

                // Se numero de semanas desde o inicio dividido por intervalo não tiver resto 0
                if (semanas % intervalo != 0) {
                    // Retorna falso
                    return false;
                }

                // Se dias da semana vazio ou NULL
                if (recorrencia.getDiasSemana() == null || recorrencia.getDiasSemana().isEmpty()) {
                    // Retorna falso
                    return false;
                }

                // Pega dias escolhidos e checa o dia atual (Ver se é o dia escolhido)
                return recorrencia.getDiasSemana().contains(data.getDayOfWeek());

            // Caso 3: nos dias 30 (tem mes que não tem), A cada 2 meses no dia 10,último dia de cada mês.
            case MENSAL:

                // Quantidade de meses entre inicio e mes atual
                long meses = ChronoUnit.MONTHS.between(YearMonth.from(inicio), YearMonth.from(data));

                // Se numero de meses desde o inicio dividido por intervalo não tiver resto 0
                if (meses % intervalo != 0) {
                    // Retorna falso
                    return false;
                }
                // Verifica se a data informada corresponde ao dia do mês definido na recorrência
                return correspondeAoDiaDoMes(recorrencia, data);

            // Caso 4: a cada 2 anos no mes 5 dia 3
            case ANUAL:

                // Quantidade de anos entre inicio e ano atual
                long anos = data.getYear() - inicio.getYear();

                // Se numero de anos desde o inicio dividido por intervalo não tiver resto 0
                if (anos % intervalo != 0) {
                    // Retorna falso
                    return false;
                }

                // Se Datas anuais estiver NULL ou vazia
                if (recorrencia.getDatasAnuais() == null || recorrencia.getDatasAnuais().isEmpty()) {
                    // Retorna falso
                    return false;
                }

                // Pega lista de datas do objeto, verifica se é diferente de NULL e se pelo menos um elemento possui o mesmo mês e dia da data consultada (hoje)
                return recorrencia.getDatasAnuais().stream().anyMatch(dataAnual -> dataAnual != null
                        && dataAnual.getMes() == data.getMonthValue() && (dataAnual.isUltimoDia() ? data.getDayOfMonth() == data.lengthOfMonth() : dataAnual.getDia() == data.getDayOfMonth()));

            // Caso padrão
            default:
                // Retorna falso
                return false;
        }
    }


    private boolean correspondeAoDiaDoMes(Recorrencia recorrencia, LocalDate data) {

        // Se regra calendario busca dia do mes (ex: 15)
        if (recorrencia.getRegraCalendario() == Recorrencia.RegraCalendario.DIA_DO_MES) {

            // Se lista dias do mes estiver Null ou vazia
            if (recorrencia.getDiasDoMes() == null || recorrencia.getDiasDoMes().isEmpty()) {
                // Retorna falso
                return false;
            }

            // Retorna a verificação se pelo menos um elemento da lista diasDoMes atende a uma determinada condição.
            return recorrencia.getDiasDoMes().stream().anyMatch(dia -> {

                // Se dia for NULL
                if (dia == null){

                    return false;
                }

                // Se for ultimo dia do mes
                if (dia.isUltimoDia()) {

                    // Retorna boolean, se dia atual é igual tamanho do mes atual
                    return data.getDayOfMonth() == data.lengthOfMonth();
                }

                // Retorna De data ecolhida não é NULL comparar com o dia do mês da data atual
                return dia.getDia() != null && data.getDayOfMonth() == dia.getDia();
            });
        }

        // Se o dia do mes estiver NULL
        if (recorrencia.getRegraCalendario() == Recorrencia.RegraCalendario.DIA_DA_SEMANA) {

            // Se lista semnas do mes for null ou vazia
            if (recorrencia.getSemanasMes() == null || recorrencia.getSemanasMes().isEmpty()) {
                // Retorna falso
                return false;
            }

            // Retorna a verificação se pelo menos um elemento da lista SemanaMes atende a uma determinada condição.
            return recorrencia.getSemanasMes().stream().anyMatch(semana -> {

                // Se samana igual a NULL
                if (semana == null){
                    // Retorna falso
                    return false;
                }

                // Se dias ou posicao da semana for NULL
                if (semana.getDiaSemana() == null || semana.getPosicaoMes() == null){
                    // Retorna falso
                    return false;
                }

                // Se dia da semana for diferente de dia atual
                if (data.getDayOfWeek() != semana.getDiaSemana()) {
                    // Retorna falso
                    return false;
                }
                // Se a semana escolhida for a ultima do mes
                if (semana.getPosicaoMes() == Recorrencia.PosicaoMes.ULTIMA) {

                    // Adiciona 7 dias e verifica se permanece no mesmo mês
                    return data.plusWeeks(1).getMonthValue() != data.getMonthValue();
                }

                // Calcula qual semana do mes uma data esta
                int semanaAtual = ((data.getDayOfMonth() - 1) / 7) + 1;

                // Retorna se semana atual corresponde à posição escolhida
                return semanaAtual == semana.getPosicaoMes().getValor();

            });
        }
        // Retorna falso
        return false;
    }



}
