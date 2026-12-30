
import 'package:flutter_test/flutter_test.dart';
import 'package:routinup_app/models/recorrencia.dart';
import 'dart:convert';

void main() {

  testarRecorrenciaMensal();
  testarRecorrenciaAnual();
  testarRecorrenciaSemanal();
  testarRecorrenciaMensalPorSemana();
  testarRecorrenciaNunca();
  testarConversaoJson();
  testarConversaoCompletaJson();
}


// Testa recuperação de recorrência mensal
void testarRecorrenciaMensal() {

  test('Deve recuperar recorrência mensal com vários dias', () {

    // JSON simulado do Java
    final json = {
      'tipoRecorrencia': 'MENSAL',
      'intervalo': 2,
      'dataInicio': '2026-01-01',
      'dataExecucao': null,
      'diasSemana': [],
      'regraCalendario': 'DIA_DO_MES',

      'diasDoMes': [
        {'dia': 13, 'ultimoDia': false},
        {'dia': 22, 'ultimoDia': false},
        {'dia': 30, 'ultimoDia': false},
      ],

      'semanasMes': [],
      'datasAnuais': [],
    };

    // Recupera objeto
    final recorrencia = Recorrencia.fromJson(json);

    // Verificações
    expect(recorrencia.tipoRecorrencia, 'MENSAL');
    expect(recorrencia.intervalo, 2);
    expect(recorrencia.dataInicio, DateTime(2026, 1, 1));
    expect(recorrencia.dataExecucao, isNull);

    expect(recorrencia.diasDoMes.length, 3);

    expect(recorrencia.diasDoMes[0].dia, 13);
    expect(recorrencia.diasDoMes[1].dia, 22);
    expect(recorrencia.diasDoMes[2].dia, 30);

  });

}


void testarRecorrenciaAnual() {

  test('Deve recuperar recorrência anual com várias datas', () {

    // JSON simulado do Java
    final json = {
      'tipoRecorrencia': 'ANUAL',
      'intervalo': 2,
      'dataInicio': '2026-01-01',
      'dataExecucao': null,
      'diasSemana': [],
      'regraCalendario': 'DIA_DO_MES',

      'diasDoMes': [],
      'semanasMes': [],

      'datasAnuais': [
        {'mes': 2, 'dia': 14, 'ultimoDia': false},
        {'mes': 6, 'dia': 20, 'ultimoDia': false},
        {'mes': 12, 'dia': 1, 'ultimoDia': true},
      ],
    };

    // Recupera objeto
    final recorrencia = Recorrencia.fromJson(json);

    // Verificações
    expect(recorrencia.tipoRecorrencia, 'ANUAL');
    expect(recorrencia.intervalo, 2);

    expect(recorrencia.datasAnuais.length, 3);

    expect(recorrencia.datasAnuais[0].mes, 2);
    expect(recorrencia.datasAnuais[0].dia, 14);

    expect(recorrencia.datasAnuais[1].mes, 6);
    expect(recorrencia.datasAnuais[1].dia, 20);

    expect(recorrencia.datasAnuais[2].mes, 12);
    expect(recorrencia.datasAnuais[2].ultimoDia, true);

  });

}

void testarRecorrenciaSemanal() {

  test('Deve recuperar recorrência semanal com vários dias', () {

    // JSON simulado do Java
    final json = {
      'tipoRecorrencia': 'SEMANAL',
      'intervalo': 2,
      'dataInicio': '2026-01-05',
      'dataExecucao': null,
      'diasSemana': ['MONDAY', 'WEDNESDAY', 'FRIDAY'],
      'regraCalendario': 'DIA_DO_MES',
      'diasDoMes': [],
      'semanasMes': [],
      'datasAnuais': [],
    };

    // Recupera objeto
    final recorrencia = Recorrencia.fromJson(json);

    // Verificações
    expect(recorrencia.tipoRecorrencia, 'SEMANAL');
    expect(recorrencia.intervalo, 2);
    expect(recorrencia.dataInicio, DateTime(2026, 1, 5));
    expect(recorrencia.dataExecucao, isNull);

    expect(recorrencia.diasSemana.length, 3);
    expect(recorrencia.diasSemana[0], 'MONDAY');
    expect(recorrencia.diasSemana[1], 'WEDNESDAY');
    expect(recorrencia.diasSemana[2], 'FRIDAY');

  });
}

void testarRecorrenciaMensalPorSemana() {

  test('Deve recuperar recorrência mensal por posição da semana', () {

    // JSON simulado do Java
    final json = {
      'tipoRecorrencia': 'MENSAL',
      'intervalo': 1,
      'dataInicio': '2026-01-01',
      'dataExecucao': null,
      'diasSemana': [],
      'regraCalendario': 'DIA_DA_SEMANA',
      'diasDoMes': [],
      'semanasMes': [
        {'posicaoMes': 'PRIMEIRA', 'diaSemana': 'MONDAY'},
        {'posicaoMes': 'TERCEIRA', 'diaSemana': 'WEDNESDAY'},
        {'posicaoMes': 'ULTIMA', 'diaSemana': 'FRIDAY'},
      ],
      'datasAnuais': [],
    };

    // Recupera objeto
    final recorrencia = Recorrencia.fromJson(json);

    // Verificações
    expect(recorrencia.tipoRecorrencia, 'MENSAL');
    expect(recorrencia.regraCalendario, 'DIA_DA_SEMANA');

    expect(recorrencia.semanasMes.length, 3);

    expect(recorrencia.semanasMes[0].posicaoMes, 'PRIMEIRA');
    expect(recorrencia.semanasMes[0].diaSemana, 'MONDAY');

    expect(recorrencia.semanasMes[1].posicaoMes, 'TERCEIRA');
    expect(recorrencia.semanasMes[1].diaSemana, 'WEDNESDAY');

    expect(recorrencia.semanasMes[2].posicaoMes, 'ULTIMA');
    expect(recorrencia.semanasMes[2].diaSemana, 'FRIDAY');

  });
}

void testarRecorrenciaNunca() {

  test('Deve recuperar recorrência NUNCA com data de execução', () {

    // JSON simulado do Java
    final json = {
      'tipoRecorrencia': 'NUNCA',
      'intervalo': 1,
      'dataInicio': null,
      'dataExecucao': '2026-12-25',
      'diasSemana': [],
      'regraCalendario': 'DIA_DO_MES',
      'diasDoMes': [],
      'semanasMes': [],
      'datasAnuais': [],
    };

    // Recupera objeto
    final recorrencia = Recorrencia.fromJson(json);

    // Verificações
    expect(recorrencia.tipoRecorrencia, 'NUNCA');
    expect(recorrencia.dataInicio, isNull);
    expect(recorrencia.dataExecucao, DateTime(2026, 12, 25));
    expect(recorrencia.intervalo, 1);

    expect(recorrencia.diasSemana, isEmpty);
    expect(recorrencia.diasDoMes, isEmpty);
    expect(recorrencia.semanasMes, isEmpty);
    expect(recorrencia.datasAnuais, isEmpty);

  });
}

void testarConversaoJson() {

  test('Deve converter recorrência para JSON corretamente', () {

    // Cria objeto Recorrencia
    final recorrencia = Recorrencia(
      tipoRecorrencia: 'ANUAL',
      intervalo: 2,
      dataInicio: DateTime(2026, 1, 1),
      datasAnuais: [
        DataAnual(mes: 2, dia: 14),
        DataAnual(mes: 6, dia: 20),
        DataAnual(mes: 12, dia: 1, ultimoDia: true),
      ],
    );

    // Converte objeto para JSON
    final json = recorrencia.toJson();

    // Verificações
    expect(json['tipoRecorrencia'], 'ANUAL');
    expect(json['intervalo'], 2);
    expect(json['dataInicio'], '2026-01-01');
    expect(json['dataExecucao'], isNull);

    expect(json['datasAnuais'].length, 3);

    expect(json['datasAnuais'][0]['mes'], 2);
    expect(json['datasAnuais'][0]['dia'], 14);

    expect(json['datasAnuais'][2]['ultimoDia'], true);

  });
}


void testarConversaoCompletaJson() {

  test('Deve preservar todos os dados na conversão completa JSON', () {

    // Cria recorrência com todos os campos preenchidos
    final original = Recorrencia(
      tipoRecorrencia: 'ANUAL',
      intervalo: 2,
      dataInicio: DateTime(2026, 1, 1),
      dataExecucao: DateTime(2026, 2, 14),
      diasSemana: ['MONDAY', 'FRIDAY'],
      regraCalendario: 'DIA_DO_MES',

      diasDoMes: [
        DiaMes(dia: 10),
        DiaMes(dia: 20),
        DiaMes(ultimoDia: true),
      ],

      semanasMes: [
        SemanaMes(
          posicaoMes: 'PRIMEIRA',
          diaSemana: 'MONDAY',
        ),
        SemanaMes(
          posicaoMes: 'ULTIMA',
          diaSemana: 'FRIDAY',
        ),
      ],

      datasAnuais: [
        DataAnual(mes: 2, dia: 14),
        DataAnual(mes: 6, dia: 20),
        DataAnual(mes: 12, dia: 1, ultimoDia: true),
      ],
    );

    // Converte objeto para JSON
    final json = original.toJson();

    // Serializa e recupera o JSON
    final jsonSerializado = jsonEncode(json);
    final jsonRecuperado = jsonDecode(jsonSerializado);

    // Reconstrói o objeto
    final recuperada = Recorrencia.fromJson(jsonRecuperado);

    // Verifica atributos principais
    expect(recuperada.tipoRecorrencia, original.tipoRecorrencia);
    expect(recuperada.intervalo, original.intervalo);
    expect(recuperada.dataInicio, original.dataInicio);
    expect(recuperada.dataExecucao, original.dataExecucao);
    expect(recuperada.diasSemana, original.diasSemana);
    expect(recuperada.regraCalendario, original.regraCalendario);

    // Verifica dias do mês
    expect(recuperada.diasDoMes.length, 3);
    expect(recuperada.diasDoMes[0].dia, 10);
    expect(recuperada.diasDoMes[1].dia, 20);
    expect(recuperada.diasDoMes[2].ultimoDia, true);

    // Verifica semanas do mês
    expect(recuperada.semanasMes.length, 2);
    expect(recuperada.semanasMes[0].posicaoMes, 'PRIMEIRA');
    expect(recuperada.semanasMes[0].diaSemana, 'MONDAY');
    expect(recuperada.semanasMes[1].posicaoMes, 'ULTIMA');
    expect(recuperada.semanasMes[1].diaSemana, 'FRIDAY');

    // Verifica datas anuais
    expect(recuperada.datasAnuais.length, 3);
    expect(recuperada.datasAnuais[0].mes, 2);
    expect(recuperada.datasAnuais[0].dia, 14);
    expect(recuperada.datasAnuais[1].mes, 6);
    expect(recuperada.datasAnuais[1].dia, 20);
    expect(recuperada.datasAnuais[2].mes, 12);
    expect(recuperada.datasAnuais[2].ultimoDia, true);

  });
}


