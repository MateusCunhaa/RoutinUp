
package util;

import com.google.gson.Gson;
import com.google.gson.reflect.TypeToken;

import java.lang.reflect.Type;
import java.util.ArrayList;
import java.time.LocalDate;

import model.Tarefa;
import model.Categoria;
import model.Etapa;
import model.Recorrencia;
import model.TipoRecorrencia;

public class TesteJsonConfig {

    public static void main(String[] args) {

        System.out.println("============ INICIO =============");
        testarRecorrencia();
        testarDesserializacao();
        testarRecorrenciaMensal();
        testarRecorrenciaPorSemana();
        testarRecorrenciaAnualMultipla();
        testarRecorrenciaNunca();
        testarTarefaCompleta();

    }

    // Testa serialização e desserialização de Recorrencia
    public static void testarRecorrencia() {

        Gson gson = JsonConfig.getGson();

        // Cria uma recorrência para teste
        Recorrencia recorrencia = new Recorrencia();

        recorrencia.setTipoRecorrencia(TipoRecorrencia.ANUAL);
        recorrencia.setIntervalo(2);
        recorrencia.setDataInicio(LocalDate.of(2026, 1, 1));

        // Adiciona uma data anual específica
        recorrencia.getDatasAnuais().add(
                new Recorrencia.DataAnual(2, 28, true)
        );

        // Converte objeto Java em JSON
        String json = gson.toJson(recorrencia);

        System.out.println("JSON GERADO:");
        System.out.println(json);

        // Converte JSON novamente em objeto Java
        Recorrencia recuperada =
                gson.fromJson(json, Recorrencia.class);

        System.out.println("\nOBJETO RECUPERADO:");
        System.out.println("Tipo: " + recuperada.getTipoRecorrencia());
        System.out.println("Intervalo: " + recuperada.getIntervalo());
        System.out.println("Data início: " + recuperada.getDataInicio());

        System.out.println(
                "Último dia: " +
                        recuperada.getDatasAnuais().get(0).isUltimoDia()
        );
    }

    // Testa desserialização de uma lista de Tarefa
    public static void testarDesserializacao() {

        String json = """
                [
                    {
                        "id": 1,
                        "nome": "Estudar Java",
                        "descricao": "Teste de desserialização",
                        "horario": "08:00",
                        "duracao": 60,
                        "prioridade": 2,
                        "concluida": false,
                        "etapas": [],
                        "categoria": {
                            "id": 1,
                            "nome": "Testes",
                            "cor": "#2196F3",
                            "icone": "book",
                            "usuarioId": 1
                        },
                        "recorrencia": {
                            "tipoRecorrencia": "SEMANAL",
                            "intervalo": 1,
                            "dataInicio": "2026-12-21",
                            "diasSemana": ["MONDAY", "WEDNESDAY"],
                            "regraCalendario": "DIA_DO_MES"
                        }
                    }
                ]
                """;

        // Define o tipo da lista que será reconstruída
        Type tipoLista = new TypeToken<ArrayList<Tarefa>>() {}.getType();

        // Converte JSON em lista de tarefas
        ArrayList<Tarefa> tarefas = JsonConfig.getGson()
                .fromJson(json, tipoLista);

        // Recupera a primeira tarefa
        Tarefa tarefa = tarefas.get(0);

        System.out.println("\nTESTE DE DESSERIALIZAÇÃO:");
        System.out.println("Tarefa: " + tarefa.getNome());
        System.out.println("Categoria: " + tarefa.getCategoria().getNome());
        System.out.println("Recorrência: " + tarefa.getRecorrencia().getTipoRecorrencia());
        System.out.println("Dias da semana: " + tarefa.getRecorrencia().getDiasSemana());
    }


    public static void testarRecorrenciaMensal() {

        Gson gson = JsonConfig.getGson();

        // Cria recorrência mensal
        Recorrencia recorrencia = new Recorrencia();

        recorrencia.setTipoRecorrencia(TipoRecorrencia.MENSAL);
        recorrencia.setIntervalo(2);
        recorrencia.setDataInicio(LocalDate.of(2026, 1, 1));

        recorrencia.setRegraCalendario(
                Recorrencia.RegraCalendario.DIA_DO_MES
        );

        // Adiciona dias específicos e último dia do mês
        recorrencia.getDiasDoMes().add(
                new Recorrencia.DiaMes(13, false)
        );

        recorrencia.getDiasDoMes().add(
                new Recorrencia.DiaMes(22, false)
        );

        recorrencia.getDiasDoMes().add(
                new Recorrencia.DiaMes(null, true)
        );

        // Serialização
        String json = gson.toJson(recorrencia);

        System.out.println("\nJSON MENSAL:");
        System.out.println(json);

        // Desserialização
        Recorrencia recuperada =
                gson.fromJson(json, Recorrencia.class);

        System.out.println("\nRECORRÊNCIA MENSAL RECUPERADA:");

        System.out.println("Tipo: " + recuperada.getTipoRecorrencia());
        System.out.println("Intervalo: " + recuperada.getIntervalo());

        for (Recorrencia.DiaMes dia : recuperada.getDiasDoMes()) {

            System.out.println(
                    "Dia: " + dia.getDia() +
                            " | Último dia: " + dia.isUltimoDia()
            );
        }
    }


    public static void testarRecorrenciaPorSemana() {

        Gson gson = JsonConfig.getGson();

        Recorrencia recorrencia = new Recorrencia();

        recorrencia.setTipoRecorrencia(TipoRecorrencia.MENSAL);
        recorrencia.setIntervalo(1);
        recorrencia.setDataInicio(LocalDate.of(2026, 1, 1));

        recorrencia.setRegraCalendario(
                Recorrencia.RegraCalendario.DIA_DA_SEMANA
        );

        recorrencia.getSemanasMes().add(
                new Recorrencia.SemanaMes(
                        Recorrencia.PosicaoMes.PRIMEIRA,
                        java.time.DayOfWeek.MONDAY
                )
        );

        recorrencia.getSemanasMes().add(
                new Recorrencia.SemanaMes(
                        Recorrencia.PosicaoMes.TERCEIRA,
                        java.time.DayOfWeek.WEDNESDAY
                )
        );

        recorrencia.getSemanasMes().add(
                new Recorrencia.SemanaMes(
                        Recorrencia.PosicaoMes.ULTIMA,
                        java.time.DayOfWeek.FRIDAY
                )
        );

        String json = gson.toJson(recorrencia);

        System.out.println("\nJSON MENSAL POR SEMANA:");
        System.out.println(json);

        Recorrencia recuperada =
                gson.fromJson(json, Recorrencia.class);

        System.out.println("\nRECORRÊNCIA POR SEMANA RECUPERADA:");

        for (Recorrencia.SemanaMes semana : recuperada.getSemanasMes()) {

            System.out.println(
                    "Posição: " + semana.getPosicaoMes() +
                            " | Dia: " + semana.getDiaSemana()
            );
        }
    }


    public static void testarRecorrenciaAnualMultipla() {

        Gson gson = JsonConfig.getGson();

        Recorrencia recorrencia = new Recorrencia();

        recorrencia.setTipoRecorrencia(TipoRecorrencia.ANUAL);
        recorrencia.setIntervalo(2);
        recorrencia.setDataInicio(LocalDate.of(2026, 1, 1));

        // Adiciona datas anuais
        recorrencia.getDatasAnuais().add(
                new Recorrencia.DataAnual(2, 14, false)
        );

        recorrencia.getDatasAnuais().add(
                new Recorrencia.DataAnual(6, 20, false)
        );

        recorrencia.getDatasAnuais().add(
                new Recorrencia.DataAnual(12, 0, true)
        );

        // Serialização
        String json = gson.toJson(recorrencia);

        System.out.println("\nJSON ANUAL:");
        System.out.println(json);

        // Desserialização
        Recorrencia recuperada =
                gson.fromJson(json, Recorrencia.class);

        System.out.println("\nRECORRÊNCIA ANUAL RECUPERADA:");

        System.out.println("Tipo: " + recuperada.getTipoRecorrencia());
        System.out.println("Intervalo: " + recuperada.getIntervalo());

        for (Recorrencia.DataAnual data : recuperada.getDatasAnuais()) {

            System.out.println(
                    "Mês: " + data.getMes() +
                            " | Dia: " + data.getDia() +
                            " | Último dia: " + data.isUltimoDia()
            );
        }
    }


    public static void testarRecorrenciaNunca() {

        Gson gson = JsonConfig.getGson();

        Recorrencia recorrencia = new Recorrencia();

        recorrencia.setTipoRecorrencia(TipoRecorrencia.NUNCA);
        recorrencia.setIntervalo(1);
        recorrencia.setDataExecucao(
                LocalDate.of(2026, 12, 25)
        );

        String json = gson.toJson(recorrencia);

        System.out.println("\nJSON NUNCA:");
        System.out.println(json);

        Recorrencia recuperada =
                gson.fromJson(json, Recorrencia.class);

        System.out.println("\nRECORRÊNCIA NUNCA RECUPERADA:");

        System.out.println(
                "Tipo: " + recuperada.getTipoRecorrencia()
        );

        System.out.println(
                "Data de execução: " + recuperada.getDataExecucao()
        );

        System.out.println(
                "Data de início: " + recuperada.getDataInicio()
        );
    }


    public static void testarTarefaCompleta() {

        Gson gson = JsonConfig.getGson();

        // Criar categoria
        Categoria categoria = new Categoria("Estudos", "#2196F3", "book");

        categoria.setId(1);
        categoria.setUsuarioId(1);

        System.out.println("\n === Tarefa Completa ===");

        // Criar tarefa
        Tarefa tarefa = new Tarefa(
                "Estudar Java",
                "Estudar programação",
                "08:00",
                60,
                3,
                categoria
        );

        tarefa.setId(10);
        tarefa.setUsuarioId(1);

        // Adicionar etapa
        Etapa etapa = new Etapa("Estudar Gson", 100);
        etapa.setId(5);
        tarefa.getEtapas().add(etapa);

        // Criar recorrência
        Recorrencia recorrencia = new Recorrencia();

        recorrencia.setTipoRecorrencia(TipoRecorrencia.ANUAL);
        recorrencia.setIntervalo(2);
        recorrencia.setDataInicio(LocalDate.of(2026, 1, 1));

        recorrencia.getDatasAnuais().add(
                new Recorrencia.DataAnual(2, 28, true)
        );

        tarefa.setRecorrencia(recorrencia);

        // Serializar
        String json = gson.toJson(tarefa);

        System.out.println("JSON GERADO:");
        System.out.println(json);

        // Desserializar
        Tarefa recuperada = gson.fromJson(json, Tarefa.class);

        System.out.println("\nTAREFA RECUPERADA:");
        System.out.println("Nome: " + recuperada.getNome());
        System.out.println("Categoria: " + recuperada.getCategoria().getNome());
        System.out.println("Etapa: " + recuperada.getEtapas().get(0).getNome());
        System.out.println("Recorrência: " +
                recuperada.getRecorrencia().getTipoRecorrencia());
        System.out.println("Último dia: " +
                recuperada.getRecorrencia().getDatasAnuais().get(0).isUltimoDia());
    }



}
