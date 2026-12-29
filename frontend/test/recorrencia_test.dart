
import 'package:flutter_test/flutter_test.dart';
import 'package:routinup_app/models/recorrencia.dart';

void main() {

  testarRecorrenciaMensal();
  testarRecorrenciaAnual();
  testarRecorrenciaSemanal();
  testarRecorrenciaMensalPorSemana();
  testarRecorrenciaNunca();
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

