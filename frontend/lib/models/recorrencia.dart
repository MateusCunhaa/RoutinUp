
class Recorrencia {

  // Atributos

  // Frequência da recorrência
  final String tipoRecorrencia;

  // Intervalo entre as ocorrências
  final int intervalo;

  // Data de início
  final DateTime? dataInicio;
  final DateTime? dataExecucao;

  // Dias da semana selecionados
  final List<String> diasSemana;

  // Regra utilizada no calendário
  final String regraCalendario;

  final List<DiaMes> diasDoMes;
  final List<SemanaMes> semanasMes;
  final List<DataAnual> datasAnuais;


  // Construtor
  Recorrencia({

    required this.tipoRecorrencia,
    required this.intervalo,
    this.dataInicio,
    this.dataExecucao,
    this.regraCalendario = 'DIA_DO_MES',
    this.diasSemana = const [],
    this.diasDoMes = const [],
    this.semanasMes = const [],
    this.datasAnuais = const [],

  });


  // Converte objeto Recorrencia em JSON
  Map<String, dynamic> toJson() { // toJson = Envia dados

    return {

      'tipoRecorrencia': tipoRecorrencia,
      'intervalo': intervalo,
      'dataInicio': dataInicio?.toIso8601String().split('T').first,
      'dataExecucao': dataExecucao?.toIso8601String().split('T').first,
      'diasSemana': diasSemana,
      'regraCalendario': regraCalendario,
      'diasDoMes': diasDoMes.map((dia) => dia.toJson()).toList(),
      'semanasMes': semanasMes.map((semana) => semana.toJson()).toList(),
      'datasAnuais': datasAnuais.map((data) => data.toJson()).toList(),

    };
  }

  // Metodo

  // Converte JSON recebido do Java em objeto Recorrencia
  factory Recorrencia.fromJson(Map<String, dynamic> json) { // fromJson = Recupera os dados

    return Recorrencia(

      tipoRecorrencia: json['tipoRecorrencia'] ?? 'NUNCA',

      intervalo: (json['intervalo'] as num?)?.toInt() ?? 1,

      dataInicio: json['dataInicio'] != null
          ? DateTime.parse(json['dataInicio'])
          : null,

      dataExecucao: json['dataExecucao'] != null
          ? DateTime.parse(json['dataExecucao'])
          : null,

      diasSemana: (json['diasSemana'] as List<dynamic>?)
          ?.map((dia) => dia.toString())
          .toList() ?? [],

      regraCalendario:
      json['regraCalendario'] ?? 'DIA_DO_MES',

      diasDoMes: (json['diasDoMes'] as List<dynamic>?)
          ?.map((dia) => DiaMes.fromJson(
        Map<String, dynamic>.from(dia),
      ))
          .toList() ?? [],

      semanasMes: (json['semanasMes'] as List<dynamic>?)
          ?.map((semana) => SemanaMes.fromJson(
        Map<String, dynamic>.from(semana),
      ))
          .toList() ?? [],

      datasAnuais: (json['datasAnuais'] as List<dynamic>?)
          ?.map((data) => DataAnual.fromJson(
        Map<String, dynamic>.from(data),
      ))
          .toList() ?? [],

    );
  }
}

// Classes Auxiliares
class DiaMes {

  final int? dia;
  final bool ultimoDia;

  DiaMes({
    this.dia,
    this.ultimoDia = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'dia': dia,
      'ultimoDia': ultimoDia,
    };
  }

  factory DiaMes.fromJson(Map<String, dynamic> json) {
    return DiaMes(
      dia: (json['dia'] as num?)?.toInt(),
      ultimoDia: json['ultimoDia'] == true,
    );
  }
}

class SemanaMes {

  final String posicaoMes;
  final String diaSemana;

  SemanaMes({
    required this.posicaoMes,
    required this.diaSemana,
  });

  Map<String, dynamic> toJson() {
    return {
      'posicaoMes': posicaoMes,
      'diaSemana': diaSemana,
    };
  }

  factory SemanaMes.fromJson(Map<String, dynamic> json) {
    return SemanaMes(
      posicaoMes: json['posicaoMes'],
      diaSemana: json['diaSemana'],
    );
  }
}

class DataAnual {

  final int mes;
  final int dia;
  final bool ultimoDia;

  DataAnual({
    required this.mes,
    required this.dia,
    this.ultimoDia = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'mes': mes,
      'dia': dia,
      'ultimoDia': ultimoDia,
    };
  }

  factory DataAnual.fromJson(Map<String, dynamic> json) {
    return DataAnual(
      mes: (json['mes'] as num).toInt(),
      dia: (json['dia'] as num).toInt(),
      ultimoDia: json['ultimoDia'] == true,
    );
  }
}
