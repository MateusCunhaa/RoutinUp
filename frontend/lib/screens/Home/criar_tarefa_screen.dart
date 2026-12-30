import 'package:flutter/material.dart';
import 'package:routinup_app/models/categoria.dart';
import 'package:routinup_app/models/tarefa.dart';
import 'package:routinup_app/models/recorrencia.dart';
import 'package:routinup_app/screens/Home/criar_categoria_screen.dart';
import 'package:routinup_app/services/api_service.dart';

class CriarTarefaScreen extends StatefulWidget {
  final int usuarioId;

  const CriarTarefaScreen({super.key, required this.usuarioId});

  @override
  State<CriarTarefaScreen> createState() => _CriarTarefaScreenState();
}

class _CriarTarefaScreenState extends State<CriarTarefaScreen> {
  final TextEditingController nomeController = TextEditingController();

  final TextEditingController descricaoController = TextEditingController();

  final TextEditingController horarioController = TextEditingController();

  final TextEditingController duracaoController = TextEditingController();

  int prioridade = 1;

  bool salvandoTarefa = false;

  int? duracaoMinutos;

  int? indiceEtapaEditando;

  final TextEditingController etapaNomeController = TextEditingController();

  double pesoEtapaSelecionado = 0;

  bool mostrarFormularioEtapa = false;

  final List<Map<String, dynamic>> etapasSalvas = [];

  List<Categoria> categorias = [];

  Categoria? categoriaSelecionada;

  bool carregandoCategorias = true;

  String? erroCategorias;

  // Configuração da recorrência
  String tipoRecorrencia = '';

  int intervaloRecorrencia = 1;

  DateTime dataInicioRecorrencia = DateTime.now();

  DateTime dataExecucaoRecorrencia = DateTime.now();

  List<String> diasSemanaRecorrencia = [];

  String regraCalendario = 'DIA_DO_MES';

  List<DiaMes> diasDoMesSelecionados = [];

  bool ultimoDiaMes = false;

  Map<int, List<DiaMes>> diasPorMesAnual = {1: []};

  int? mesAnualExpandido = 1;

  Map<String, List<String>> diasPorSemanaMes = {
    'PRIMEIRA': [],
  };

  String? semanaMesExpandida = 'PRIMEIRA';

  // Metodos
  @override
  void initState() {
    super.initState();
    carregarCategorias();
  }

  Future<void> carregarCategorias() async {
    setState(() {
      carregandoCategorias = true;
      erroCategorias = null;
    });

    try {
      final resultado = await ApiService.listarCategorias(widget.usuarioId);

      if (!mounted) return;

      setState(() {
        categorias = resultado;
        categoriaSelecionada = null;
        carregandoCategorias = false;
      });
    } catch (e) {
      debugPrint('Erro ao carregar categorias: $e');

      if (!mounted) return;

      setState(() {
        erroCategorias = 'Não foi possível carregar as categorias.';
        carregandoCategorias = false;
      });
    }
  }

  Future<void> selecionarHorario() async {
    final TimeOfDay? horarioEscolhido = await showDialog<TimeOfDay>(
      context: context,
      builder: (context) => SeletorHorarioDialog(
        initialTime: TimeOfDay.now(),
        titulo: "Escolha o horário da tarefa",
      ),
    );

    if (horarioEscolhido == null || !mounted) {
      return;
    }

    setState(() {
      final hora = horarioEscolhido.hour.toString().padLeft(2, '0');
      final minuto = horarioEscolhido.minute.toString().padLeft(2, '0');

      horarioController.text = "$hora:$minuto";
    });
  }

  Future<void> selecionarDuracao() async {
    final TimeOfDay inicial = duracaoMinutos == null
        ? const TimeOfDay(hour: 1, minute: 0)
        : TimeOfDay(hour: duracaoMinutos! ~/ 60, minute: duracaoMinutos! % 60);

    final TimeOfDay? escolhida = await showDialog<TimeOfDay>(
      context: context,
      builder: (context) => SeletorHorarioDialog(
        initialTime: inicial,
        titulo: "Escolha a duração",
      ),
    );

    if (escolhida == null || !mounted) {
      return;
    }

    final total = escolhida.hour * 60 + escolhida.minute;
    final horas = total ~/ 60;
    final minutos = total % 60;

    setState(() {
      duracaoMinutos = total;

      if (horas > 0 && minutos > 0) {
        duracaoController.text = "${horas}h ${minutos}min";
      } else if (horas > 0) {
        duracaoController.text = "${horas}h";
      } else {
        duracaoController.text = "$minutos min";
      }
    });
  }

  Color corDaCategoria(String valor) {
    try {
      String hex = valor.replaceAll('#', '');

      if (hex.length == 6) {
        hex = 'FF$hex';
      }

      return Color(int.parse(hex, radix: 16));
    } catch (_) {
      return const Color(0xFF737B87);
    }
  }

  IconData iconeDaCategoria(String? nome) {
    const icones = <String, IconData>{
      'category': Icons.category_outlined,
      'school': Icons.school_outlined,
      'work': Icons.work_outline,
      'home': Icons.home_outlined,
      'favorite': Icons.favorite_border,
      'fitness_center': Icons.fitness_center,
      'restaurant': Icons.restaurant_outlined,
      'sports_esports': Icons.sports_esports,
      'payments': Icons.payments_outlined,
      'palette': Icons.palette_outlined,
      'book': Icons.menu_book_outlined,
      'checklist': Icons.checklist,
      'shopping': Icons.shopping_bag_outlined,
      'directions_run': Icons.directions_run,
      'music': Icons.music_note,
      'flight': Icons.flight,
      'pets': Icons.pets,
      'coffee': Icons.local_cafe_outlined,
      'cleaning': Icons.cleaning_services_outlined,
      'build': Icons.build_outlined,
    };

    return icones[nome] ?? Icons.category_outlined;
  }

  Future<void> abrirSeletorCategoria() async {
    final resultado = await showModalBottomSheet<dynamic>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1C1C1C),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(sheetContext).size.height * 0.65,
            child: Column(
              children: [
                const SizedBox(height: 12),

                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white38,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Escolha uma categoria',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        icon: const Icon(Icons.close, color: Colors.white70),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: ListView.builder(
                    itemCount: categorias.length + 1,
                    itemBuilder: (context, index) {
                      // OPÇÃO PARA CRIAR UMA NOVA CATEGORIA
                      if (index == categorias.length) {
                        return Column(
                          children: [
                            const Divider(color: Color(0xFF404040), height: 1),

                            ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: Color(0xFF332A0D),
                                child: Icon(
                                  Icons.add,
                                  color: Color(0xFFFFB900),
                                ),
                              ),
                              title: const Text(
                                'Criar nova categoria',
                                style: TextStyle(
                                  color: Color(0xFFFFB900),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: const Text(
                                'Personalize nome, cor e ícone',
                                style: TextStyle(color: Colors.white54),
                              ),
                              trailing: const Icon(
                                Icons.chevron_right,
                                color: Color(0xFFFFB900),
                              ),
                              onTap: () {
                                Navigator.pop(sheetContext, 'criar');
                              },
                            ),
                          ],
                        );
                      }

                      // CATEGORIAS EXISTENTES
                      final categoria = categorias[index];
                      final cor = corDaCategoria(categoria.cor);

                      final selecionada =
                          categoriaSelecionada?.id == categoria.id;

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: cor.withValues(alpha: 0.20),
                          child: Icon(
                            iconeDaCategoria(categoria.icone),
                            color: cor,
                          ),
                        ),

                        title: Text(
                          categoria.nome,
                          style: const TextStyle(color: Colors.white),
                        ),

                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              selecionada
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              color: selecionada
                                  ? const Color(0xFFFFB900)
                                  : Colors.white38,
                            ),

                            if (categoria.usuarioId == widget.usuarioId)
                              PopupMenuButton<String>(
                                tooltip: 'Gerenciar categoria',
                                icon: const Icon(
                                  Icons.more_vert,
                                  color: Colors.white70,
                                ),
                                color: const Color(0xFF252525),

                                onSelected: (acao) {
                                  Navigator.pop(sheetContext, {
                                    'acao': acao,
                                    'categoria': categoria,
                                  });
                                },

                                itemBuilder: (context) => [
                                  const PopupMenuItem<String>(
                                    value: 'editar',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.edit_outlined,
                                          color: Colors.white,
                                        ),
                                        SizedBox(width: 12),
                                        Text(
                                          'Editar',
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const PopupMenuItem<String>(
                                    value: 'excluir',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.delete_outline,
                                          color: Colors.redAccent,
                                        ),
                                        SizedBox(width: 12),
                                        Text(
                                          'Excluir',
                                          style: TextStyle(
                                            color: Colors.redAccent,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),

                        onTap: () {
                          Navigator.pop(sheetContext, categoria);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || resultado == null) {
      return;
    }

    if (resultado is Map && resultado['categoria'] is Categoria) {
      final acao = resultado['acao'] as String;
      final categoria = resultado['categoria'] as Categoria;

      if (acao == 'editar') {
        await editarCategoria(categoria);
      } else if (acao == 'excluir') {
        await excluirCategoria(categoria);
      }

      return;
    }

    // USUÁRIO ESCOLHEU CRIAR UMA CATEGORIA
    if (resultado == 'criar') {
      final Map<String, dynamic>? dados =
          await Navigator.push<Map<String, dynamic>>(
            context,
            MaterialPageRoute(
              builder: (_) => CriarCategoriaScreen(usuarioId: widget.usuarioId),
            ),
          );

      if (dados == null || !mounted) {
        return;
      }

      final novaCategoria = Categoria.fromJson(dados);

      setState(() {
        final indice = categorias.indexWhere(
          (categoria) => categoria.id == novaCategoria.id,
        );

        if (indice == -1) {
          categorias.add(novaCategoria);
        } else {
          categorias[indice] = novaCategoria;
        }

        categoriaSelecionada = novaCategoria;
      });

      return;
    }

    // USUÁRIO ESCOLHEU UMA CATEGORIA EXISTENTE
    if (resultado is Categoria) {
      setState(() {
        categoriaSelecionada = resultado;
      });
    }
  }

  Future<void> editarCategoria(Categoria categoria) async {
    final dados = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => CriarCategoriaScreen(
          usuarioId: widget.usuarioId,
          categoriaParaEditar: categoria,
        ),
      ),
    );

    if (dados == null || !mounted) return;

    final categoriaAtualizada = Categoria.fromJson(dados);

    setState(() {
      final indice = categorias.indexWhere(
        (item) => item.id == categoriaAtualizada.id,
      );

      if (indice != -1) {
        categorias[indice] = categoriaAtualizada;
      }

      if (categoriaSelecionada?.id == categoriaAtualizada.id) {
        categoriaSelecionada = categoriaAtualizada;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Categoria atualizada com sucesso!')),
    );
  }

  Future<void> excluirCategoria(Categoria categoria) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF1C1C1C),
        title: const Text(
          'Excluir categoria?',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Deseja excluir "${categoria.nome}"? '
          'As tarefas associadas continuarão existindo, '
          'mas ficarão sem essa categoria.',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Excluir',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;

    try {
      await ApiService.excluirCategoria(categoriaId: categoria.id);

      if (!mounted) return;

      setState(() {
        categorias.removeWhere((item) => item.id == categoria.id);

        if (categoriaSelecionada?.id == categoria.id) {
          categoriaSelecionada = null;
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Categoria excluída com sucesso!')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // SOMA DOS PESOS DE TODAS AS ETAPAS
  int get pesoTotalEtapas {
    return etapasSalvas.fold<int>(
      0,
      (total, etapa) => total + (etapa['peso'] as num).round(),
    );
  }

  // SOMA DOS PESOS DAS OUTRAS ETAPAS
  int get pesoOutrasEtapas {
    return etapasSalvas
        .asMap()
        .entries
        .where((entry) => entry.key != indiceEtapaEditando)
        .fold<int>(
          0,
          (total, entry) => total + (entry.value['peso'] as num).round(),
        );
  }

  // LIMITE DISPONÍVEL PARA A ETAPA ATUAL
  int get pesoMaximoEtapa {
    return (100 - pesoOutrasEtapas).clamp(0, 100).toInt();
  }

  void salvarEtapa() {
    final nome = etapaNomeController.text.trim();

    if (nome.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Digite o nome da etapa.')));
      return;
    }

    final pesoNovo = pesoEtapaSelecionado.round();

    if (pesoOutrasEtapas + pesoNovo > 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('A soma dos pesos não pode ultrapassar 100%.'),
        ),
      );

      return;
    }

    setState(() {
      final etapaAtualizada = <String, dynamic>{
        'nome': nome,
        'peso': pesoEtapaSelecionado.round(),
      };

      if (indiceEtapaEditando != null) {
        etapasSalvas[indiceEtapaEditando!] = etapaAtualizada;
      } else {
        etapasSalvas.add(etapaAtualizada);
      }

      etapaNomeController.clear();
      pesoEtapaSelecionado = 0;
      indiceEtapaEditando = null;
      mostrarFormularioEtapa = false;
    });
  }

  void removerEtapaSalva(int index) {
    setState(() {
      etapasSalvas.removeAt(index);
    });
  }

  void editarEtapa(int index) {
    final etapa = etapasSalvas[index];

    setState(() {
      etapaNomeController.text = etapa['nome'].toString();

      pesoEtapaSelecionado = (etapa['peso'] as num).toDouble();

      indiceEtapaEditando = index;
      mostrarFormularioEtapa = true;
    });
  }

  bool validarPesoEtapas() {
    // Etapas são opcionais.
    if (etapasSalvas.isEmpty) {
      return true;
    }

    if (pesoTotalEtapas == 100) {
      return true;
    }

    final mensagem = pesoTotalEtapas < 100
        ? 'Faltam ${100 - pesoTotalEtapas}% nos pesos das etapas.'
        : 'Os pesos das etapas ultrapassam 100%.';

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensagem)));

    return false;
  }

  @override
  void dispose() {
    etapaNomeController.dispose();
    descricaoController.dispose();
    horarioController.dispose();
    duracaoController.dispose();

    super.dispose();
  }

  //

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Nova Tarefa"), centerTitle: true),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Nova Tarefa",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 24),

            // NOME
            TextField(
              controller: nomeController,
              decoration: const InputDecoration(
                labelText: "Nome da Tarefa",
                prefixIcon: Icon(Icons.task_alt),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            // DESCRIÇÃO
            TextField(
              controller: descricaoController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: "Descrição",
                prefixIcon: Icon(Icons.description),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            // HORÁRIO
            TextField(
              controller: horarioController,
              readOnly: true,
              onTap: selecionarHorario,
              decoration: const InputDecoration(
                labelText: "Horário",
                hintText: "Escolher horário",
                prefixIcon: Icon(Icons.access_time),
                suffixIcon: Icon(Icons.arrow_drop_down),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            // DURAÇÃO
            TextField(
              controller: duracaoController,
              readOnly: true,
              onTap: selecionarDuracao,
              decoration: const InputDecoration(
                labelText: "Duração",
                hintText: "Escolher duração",
                prefixIcon: Icon(Icons.timer),
                suffixIcon: Icon(Icons.arrow_drop_down),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 24),

            const SizedBox(height: 24),

            // RECORRÊNCIA

            // RECORRÊNCIA
            const Text(
              'Repetição',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 14),

            GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              mainAxisExtent: 64,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),

              children:
                  [
                    {
                      'tipo': 'NUNCA',
                      'nome': 'Nunca',
                      'icone': Icons.block_outlined,
                    },
                    {
                      'tipo': 'DIARIA',
                      'nome': 'Diariamente',
                      'icone': Icons.wb_sunny_outlined,
                    },
                    {
                      'tipo': 'SEMANAL',
                      'nome': 'Semanalmente',
                      'icone': Icons.calendar_view_week_outlined,
                    },
                    {
                      'tipo': 'MENSAL',
                      'nome': 'Mensalmente',
                      'icone': Icons.calendar_month_outlined,
                    },
                    {
                      'tipo': 'ANUAL',
                      'nome': 'Anualmente',
                      'icone': Icons.event_repeat_outlined,
                    },
                  ].map((opcao) {
                    final tipo = opcao['tipo'] as String;
                    final nome = opcao['nome'] as String;
                    final icone = opcao['icone'] as IconData;

                    final selecionado = tipoRecorrencia == tipo;

                    return InkWell(
                      borderRadius: BorderRadius.circular(13),

                      onTap: () {
                        setState(() {
                          tipoRecorrencia = tipo;
                        });
                      },

                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),

                        padding: const EdgeInsets.symmetric(horizontal: 12),

                        decoration: BoxDecoration(
                          color: selecionado
                              ? const Color(0xFF332A0D)
                              : const Color(0xFF141414),

                          borderRadius: BorderRadius.circular(13),

                          border: Border.all(
                            color: selecionado
                                ? const Color(0xFFFFB900)
                                : const Color(0xFF383838),
                            width: selecionado ? 1.5 : 1,
                          ),
                        ),

                        child: Row(
                          children: [
                            Icon(
                              icone,
                              size: 20,
                              color: selecionado
                                  ? const Color(0xFFFFB900)
                                  : Colors.white54,
                            ),

                            const SizedBox(width: 9),

                            Expanded(
                              child: Text(
                                nome,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: selecionado
                                      ? const Color(0xFFFFB900)
                                      : Colors.white70,
                                  fontSize: 13,
                                  fontWeight: selecionado
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                ),
                              ),
                            ),

                            if (selecionado)
                              const Icon(
                                Icons.check_circle,
                                color: Color(0xFFFFB900),
                                size: 17,
                              ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
            ),

            const SizedBox(height: 8),

            // CONFIGURAÇÕES DA RECORRÊNCIA
            if (tipoRecorrencia == 'DIARIA' || tipoRecorrencia == 'SEMANAL')
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // INTERVALO DA RECORRÊNCIA

                  // INTERVALO DA RECORRÊNCIA
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Frequência',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(height: 12),

                      GestureDetector(
                        onTap: selecionarIntervaloRecorrencia,
                        child: Container(
                          width: double.infinity,
                          height: 52,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 0,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF111111),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFFFFB900),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Text(
                                'A cada ',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                ),
                              ),

                              Text(
                                '$intervaloRecorrencia',
                                style: const TextStyle(
                                  color: Color(0xFFFFB900),
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(width: 8),

                              Text(
                                tipoRecorrencia == 'DIARIA'
                                    ? 'dia(s)'
                                    : 'semana(s)',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                ),
                              ),

                              const Spacer(),

                              const Icon(
                                Icons.unfold_more,
                                color: Color(0xFFFFB900),
                                size: 25,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  // DIAS DA SEMANA
                  if (tipoRecorrencia == 'SEMANAL') ...[
                    const SizedBox(height: 20),

                    const Text(
                      'Dias:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ...{
                          'SEG': 'MONDAY',
                          'TER': 'TUESDAY',
                          'QUA': 'WEDNESDAY',
                          'QUI': 'THURSDAY',
                          'SEX': 'FRIDAY',
                          'SÁB': 'SATURDAY',
                          'DOM': 'SUNDAY',
                        }.entries.map((dia) {
                          final selecionado = diasSemanaRecorrencia.contains(
                            dia.value,
                          );

                          return ChoiceChip(
                            label: Text(dia.key),
                            selected: selecionado,
                            selectedColor: const Color(0xFFFFB300),
                            backgroundColor: const Color(0xFF1C1C1C),
                            labelStyle: TextStyle(
                              color: selecionado ? Colors.black : Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                            onSelected: (_) {
                              setState(() {
                                if (selecionado) {
                                  diasSemanaRecorrencia.remove(dia.value);
                                } else {
                                  diasSemanaRecorrencia.add(dia.value);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ],
                    ),
                  ],
                ],
              ),

            // CONFIGURAÇÃO MENSAL
            if (tipoRecorrencia == 'MENSAL') ...[
              const SizedBox(height: 20),

              const Text(
                'Frequência',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 12),

              // SELETOR DO DIA ESPECÍFICO DO MÊS

              // ALTERNÂNCIA ENTRE AS REGRAS MENSAIS
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFF1C1C1C),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            regraCalendario = 'DIA_DO_MES';
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          decoration: BoxDecoration(
                            color: regraCalendario == 'DIA_DO_MES'
                                ? const Color(0xFFFFB900)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Dia específico',
                            style: TextStyle(
                              color: regraCalendario == 'DIA_DO_MES'
                                  ? Colors.black
                                  : Colors.white70,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ),

                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            regraCalendario = 'DIA_DA_SEMANA';
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          decoration: BoxDecoration(
                            color: regraCalendario == 'DIA_DA_SEMANA'
                                ? const Color(0xFFFFB900)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Dia da semana',
                            style: TextStyle(
                              color: regraCalendario == 'DIA_DA_SEMANA'
                                  ? Colors.black
                                  : Colors.white70,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // CONFIGURAÇÃO DO DIA ESPECÍFICO
              if (regraCalendario == 'DIA_DO_MES') ...[
                GestureDetector(
                  onTap: selecionarDiaDoMes,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF111111),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFFBA00)),
                    ),
                    child: const Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Dia específico:',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                        Text(
                          'Adicionar',
                          style: TextStyle(
                            color: Color(0xFFFFBA00),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.add, color: Color(0xFFFFBA00)),
                      ],
                    ),
                  ),
                ),

                if (diasDoMesSelecionados.isNotEmpty) ...[
                  const SizedBox(height: 10),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: diasDoMesSelecionados.map((item) {
                      return Chip(
                        label: Text(
                          item.ultimoDia ? 'Último dia' : '${item.dia}',
                          style: const TextStyle(color: Color(0xFFFFBA00)),
                        ),
                        backgroundColor: const Color(0xFF111111),
                        side: const BorderSide(color: Color(0xFFFFBA00)),
                        deleteIcon: const Icon(
                          Icons.close,
                          size: 16,
                          color: Color(0xFFFFBA00),
                        ),
                        onDeleted: () {
                          setState(() {
                            diasDoMesSelecionados.remove(item);
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
              ],

              // CONFIGURAÇÃO DO DIA DA SEMANA
              if (regraCalendario == 'DIA_DA_SEMANA') ...[
                // CONFIGURAÇÃO DO DIA DA SEMANA
                if (regraCalendario == 'DIA_DA_SEMANA') ...[
                  ...diasPorSemanaMes.entries.map((entrada) {
                    final semana = entrada.key;
                    final diasSelecionados = entrada.value;
                    final expandido = semanaMesExpandida == semana;

                    const nomesSemanas = {
                      'PRIMEIRA': 'Primeira',
                      'SEGUNDA': 'Segunda',
                      'TERCEIRA': 'Terceira',
                      'QUARTA': 'Quarta',
                      'ULTIMA': 'Última',
                    };

                    const nomesDias = {
                      'SEG': 'MONDAY',
                      'TER': 'TUESDAY',
                      'QUA': 'WEDNESDAY',
                      'QUI': 'THURSDAY',
                      'SEX': 'FRIDAY',
                      'SÁB': 'SATURDAY',
                      'DOM': 'SUNDAY',
                    };

                    final resumoDias = nomesDias.entries
                        .where((dia) => diasSelecionados.contains(dia.value))
                        .map((dia) => dia.key)
                        .join(' • ');

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF111111),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFFB900)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // CABEÇALHO DA SEMANA
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () {
                                    setState(() {
                                      semanaMesExpandida = expandido
                                          ? null
                                          : semana;
                                    });
                                  },
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              width: double.infinity,
                                              height: 46,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF1C1C1C),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                border: Border.all(
                                                  color: const Color(
                                                    0xFFFFB900,
                                                  ),
                                                  width: 1,
                                                ),
                                              ),
                                              child: DropdownButtonHideUnderline(
                                                child: DropdownButton<String>(
                                                  value: semana,
                                                  isDense: true,
                                                  isExpanded: true,
                                                  dropdownColor: const Color(
                                                    0xFF1C1C1C,
                                                  ),
                                                  icon: const Icon(
                                                    Icons.keyboard_arrow_down,
                                                    color: Color(0xFFFFB900),
                                                  ),
                                                  style: const TextStyle(
                                                    color: Color(0xFFFFB900),
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                  items: nomesSemanas.entries
                                                      .where(
                                                        (opcao) =>
                                                            opcao.key ==
                                                                semana ||
                                                            !diasPorSemanaMes
                                                                .containsKey(
                                                                  opcao.key,
                                                                ),
                                                      )
                                                      .map((opcao) {
                                                        return DropdownMenuItem<
                                                          String
                                                        >(
                                                          value: opcao.key,
                                                          child: Text(
                                                            '${opcao.value} semana',
                                                            style: TextStyle(
                                                              color:
                                                                  opcao.key ==
                                                                      semana
                                                                  ? const Color(
                                                                      0xFFFFB900,
                                                                    )
                                                                  : Colors
                                                                        .white,
                                                            ),
                                                          ),
                                                        );
                                                      })
                                                      .toList(),
                                                  onChanged: (novaSemana) {
                                                    if (novaSemana == null ||
                                                        novaSemana == semana) {
                                                      return;
                                                    }

                                                    setState(() {
                                                      diasPorSemanaMes = {
                                                        for (final item
                                                            in diasPorSemanaMes
                                                                .entries)
                                                          (item.key == semana
                                                                  ? novaSemana
                                                                  : item.key):
                                                              item.value,
                                                      };

                                                      if (semanaMesExpandida ==
                                                          semana) {
                                                        semanaMesExpandida =
                                                            novaSemana;
                                                      }
                                                    });
                                                  },
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              resumoDias.isEmpty
                                                  ? 'Nenhum dia selecionado'
                                                  : resumoDias,
                                              style: const TextStyle(
                                                color: Colors.white70,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.only(top: 10),
                                        child: Icon(
                                          expandido
                                              ? Icons.expand_less
                                              : Icons.expand_more,
                                          color: const Color(0xFFFFB900),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // REMOVER SEMANA
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    diasPorSemanaMes.remove(semana);

                                    if (semanaMesExpandida == semana) {
                                      semanaMesExpandida = null;
                                    }
                                  });
                                },
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Color(0xFFFFB900),
                                ),
                              ),
                            ],
                          ),

                          // CONTEÚDO EXPANSÍVEL
                          if (expandido) ...[
                            const SizedBox(height: 16),

                            const Text(
                              'Dia da semana:',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            const SizedBox(height: 10),

                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: nomesDias.entries.map((dia) {
                                final selecionado = diasSelecionados.contains(
                                  dia.value,
                                );

                                return FilterChip(
                                  label: Text(dia.key),
                                  selected: selecionado,
                                  selectedColor: const Color(0xFFFFB300),
                                  backgroundColor: const Color(0xFF1C1C1C),
                                  checkmarkColor: Colors.black,
                                  labelStyle: TextStyle(
                                    color: selecionado
                                        ? Colors.black
                                        : Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  onSelected: (valor) {
                                    setState(() {
                                      if (valor) {
                                        diasSelecionados.add(dia.value);
                                      } else {
                                        diasSelecionados.remove(dia.value);
                                      }
                                    });
                                  },
                                );
                              }).toList(),
                            ),
                          ],
                        ],
                      ),
                    );
                  }),

                  // BOTÃO PARA ADICIONAR SEMANA
                  GestureDetector(
                    onTap: selecionarPosicaoMes,
                    child: Container(
                      width: double.infinity,
                      height: 52,
                      decoration: BoxDecoration(
                        color: const Color(0xFF111111),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFFB300)),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add, color: Color(0xFFFFFFFF)),
                          SizedBox(width: 8),
                          Text(
                            'Adicionar semana',
                            style: TextStyle(
                              color: Color(0xFFFFFFFF),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ],

            // CONFIGURAÇÃO ANUAL

            // CONFIGURAÇÃO ANUAL
            // CONFIGURAÇÃO ANUAL
            if (tipoRecorrencia == 'ANUAL') ...[
              const SizedBox(height: 20),

              const Text(
                'Data da repetição',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 12),

              ...diasPorMesAnual.entries.map((entrada) {
                final mes = entrada.key;
                final dias = entrada.value;
                final expandido = mesAnualExpandido == mes;

                const nomesMeses = {
                  1: 'Janeiro',
                  2: 'Fevereiro',
                  3: 'Março',
                  4: 'Abril',
                  5: 'Maio',
                  6: 'Junho',
                  7: 'Julho',
                  8: 'Agosto',
                  9: 'Setembro',
                  10: 'Outubro',
                  11: 'Novembro',
                  12: 'Dezembro',
                };

                final resumoDias = dias
                    .map((item) {
                      return item.ultimoDia ? 'Último dia' : '${item.dia}';
                    })
                    .join(' • ');

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111111),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFFB900)),
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // CABEÇALHO DO MÊS
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: double.infinity,
                                  height: 46,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1C1C1C),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: const Color(0xFFFFB900),
                                    ),
                                  ),

                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<int>(
                                      value: mes,
                                      isDense: true,
                                      isExpanded: true,
                                      dropdownColor: const Color(0xFF1C1C1C),

                                      icon: const Icon(
                                        Icons.keyboard_arrow_down,
                                        color: Color(0xFFFFB900),
                                      ),

                                      style: const TextStyle(
                                        color: Color(0xFFFFB900),
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                      ),

                                      items: nomesMeses.entries
                                          .where(
                                            (opcao) =>
                                                opcao.key == mes ||
                                                !diasPorMesAnual.containsKey(
                                                  opcao.key,
                                                ),
                                          )
                                          .map((opcao) {
                                            return DropdownMenuItem<int>(
                                              value: opcao.key,
                                              child: Text(
                                                opcao.value,
                                                style: TextStyle(
                                                  color: opcao.key == mes
                                                      ? const Color(0xFFFFB900)
                                                      : Colors.white,
                                                ),
                                              ),
                                            );
                                          })
                                          .toList(),

                                      onChanged: (novoMes) {
                                        if (novoMes == null || novoMes == mes) {
                                          return;
                                        }

                                        setState(() {
                                          diasPorMesAnual = {
                                            for (final item
                                                in diasPorMesAnual.entries)
                                              (item.key == mes
                                                      ? novoMes
                                                      : item.key):
                                                  item.value,
                                          };

                                          if (mesAnualExpandido == mes) {
                                            mesAnualExpandido = novoMes;
                                          }
                                        });
                                      },
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 6),

                                Text(
                                  resumoDias.isEmpty
                                      ? 'Nenhum dia selecionado'
                                      : resumoDias,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // EXPANDIR OU RECOLHER MÊS
                          SizedBox(
                            width: 28,
                            height: 46,
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              onPressed: () {
                                setState(() {
                                  mesAnualExpandido = expandido ? null : mes;
                                });
                              },
                              icon: Icon(
                                expandido
                                    ? Icons.expand_less
                                    : Icons.expand_more,
                                color: const Color(0xFFFFB900),
                              ),
                            ),
                          ),

                          // REMOVER MÊS
                          SizedBox(
                            width: 28,
                            height: 46,
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              onPressed: () {
                                setState(() {
                                  diasPorMesAnual.remove(mes);

                                  if (mesAnualExpandido == mes) {
                                    mesAnualExpandido = null;
                                  }
                                });
                              },
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Color(0xFFFFB900),
                              ),
                            ),
                          ),
                        ],
                      ),

                      // CONTEÚDO EXPANSÍVEL
                      if (expandido) ...[
                        const SizedBox(height: 16),

                        GestureDetector(
                          onTap: () => selecionarDiaAnual(mes),
                          child: Container(
                            width: double.infinity,
                            height: 46,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1C1C1C),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: const Color(0xFFFFB900),
                              ),
                            ),
                            child: const Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Dia específico:',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                                Text(
                                  'Adicionar',
                                  style: TextStyle(
                                    color: Color(0xFFFFB900),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(Icons.add, color: Color(0xFFFFB900)),
                              ],
                            ),
                          ),
                        ),

                        if (dias.isNotEmpty) ...[
                          const SizedBox(height: 10),

                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: dias.map((item) {
                              return Chip(
                                label: Text(
                                  item.ultimoDia ? 'Último dia' : '${item.dia}',
                                  style: const TextStyle(
                                    color: Color(0xFFFFB900),
                                  ),
                                ),
                                backgroundColor: const Color(0xFF111111),
                                side: const BorderSide(
                                  color: Color(0xFFFFB900),
                                ),
                                deleteIcon: const Icon(
                                  Icons.close,
                                  size: 16,
                                  color: Color(0xFFFFB900),
                                ),
                                onDeleted: () {
                                  setState(() {
                                    dias.remove(item);
                                  });
                                },
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                    ],
                  ),
                );
              }),

              // ADICIONAR MÊS
              GestureDetector(
                onTap: selecionarMesDoAno,
                child: Container(
                  width: double.infinity,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFF111111),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFFB900)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add, color: Color(0xFFFFFFFF)),
                      SizedBox(width: 8),
                      Text(
                        'Adicionar mês',
                        style: TextStyle(
                          color: Color(0xFFFFFFFF),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            if (tipoRecorrencia.isNotEmpty &&
                tipoRecorrencia != 'NUNCA') ...[

              const SizedBox(height: 20),

              const Text(
                'Data de Início',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 10),

              InkWell(
                onTap: selecionarDataInicioRecorrencia,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1C1C1C),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFECAA00)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_month_outlined,
                        color: Color(0xFFFFB300),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: Text(
                          '${dataInicioRecorrencia.day.toString().padLeft(2, '0')}/'
                          '${dataInicioRecorrencia.month.toString().padLeft(2, '0')}/'
                          '${dataInicioRecorrencia.year}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      ),

                      const Icon(
                        Icons.keyboard_arrow_down,
                        color: Colors.white70,
                      ),
                    ],
                  ),
                ),
              ),
            ],

            if (tipoRecorrencia == 'NUNCA') ...[
              const SizedBox(height: 20),

              const Text(
                'Data de Execução',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 10),

              InkWell(
                onTap: selecionarDataExecucaoRecorrencia,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1C1C1C),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFECAA00)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_month_outlined,
                        color: Color(0xFFFFB300),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: Text(
                          '${dataExecucaoRecorrencia.day.toString().padLeft(2, '0')}/'
                          '${dataExecucaoRecorrencia.month.toString().padLeft(2, '0')}/'
                          '${dataExecucaoRecorrencia.year}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      ),

                      const Icon(
                        Icons.keyboard_arrow_down,
                        color: Colors.white70,
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 20),

            // CATEGORIA
            const Text(
              'Categoria',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 12),

            if (carregandoCategorias)
              const Center(child: CircularProgressIndicator())
            else if (erroCategorias != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(erroCategorias!),
                  TextButton(
                    onPressed: carregarCategorias,
                    child: const Text("Tentar novamente"),
                  ),
                ],
              )
            else
              InkWell(
                onTap: categorias.isEmpty ? null : abrirSeletorCategoria,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: double.infinity,
                  height: 58,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFECAA00),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      // LADO ESQUERDO: RÓTULO
                      SizedBox(
                        width: 120,
                        child: Row(
                          children: const [
                            Icon(
                              Icons.category_outlined,
                              color: Colors.white,
                              size: 22,
                            ),
                            SizedBox(width: 12),
                            Text(
                              "Categoria",
                              style: TextStyle(
                                color: Colors.white60,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // DIVISÓRIA
                      Container(width: 1, height: 26, color: Colors.white24),

                      const SizedBox(width: 12),

                      // LADO DIREITO: CATEGORIA SELECIONADA
                      Expanded(
                        child: Container(
                          height: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: categoriaSelecionada == null
                                ? Colors.transparent
                                : corDaCategoria(categoriaSelecionada!.cor)
                                      .withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: categoriaSelecionada == null
                              ? const Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    "Selecionar",
                                    style: TextStyle(
                                      color: Colors.white54,
                                      fontSize: 14,
                                    ),
                                  ),
                                )
                              : Row(
                                  children: [
                                    Icon(
                                      iconeDaCategoria(
                                        categoriaSelecionada!.icone,
                                      ),
                                      color: corDaCategoria(
                                        categoriaSelecionada!.cor,
                                      ),
                                      size: 20,
                                    ),

                                    const SizedBox(width: 9),

                                    Expanded(
                                      child: Text(
                                        categoriaSelecionada!.nome,
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),

                      const SizedBox(width: 8),

                      // SETA DO SELETOR
                      const Icon(
                        Icons.keyboard_arrow_down,
                        color: Colors.white70,
                        size: 23,
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 24),

            // PRIORIDADE
            const Text(
              "Prioridade",
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),

            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 6,
                activeTrackColor: const Color(0xFFFFB300),
                inactiveTrackColor: const Color(0xFF424242),
                thumbColor: const Color(0xFFFFB300),
                overlayColor: const Color(0x29FFB300),
              ),
              child: Slider(
                value: prioridade.toDouble(),
                min: 1,
                max: 5,
                divisions: 4,
                onChanged: (valor) {
                  setState(() {
                    prioridade = valor.toInt();
                  });
                },
              ),
            ),

            Center(
              child: Text(
                "$prioridade de 5",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Etapas da Tarefa',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 16),

            // ETAPAS JÁ SALVAS
            ...List.generate(etapasSalvas.length, (index) {
              final etapa = etapasSalvas[index];

              return Container(
                margin: const EdgeInsets.only(bottom: 12),

                // ALTURA DO CONTORNO: AJUSTE AQUI
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),

                decoration: BoxDecoration(
                  color: const Color(0xFF101010),
                  border: Border.all(
                    color: const Color(0xFFFFB900),
                    width: 1.3,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),

                child: Row(
                  children: [
                    // ÍCONE CIRCULAR
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFFFB900),
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.check,
                        color: Color(0xFFFFB900),
                        size: 22,
                      ),
                    ),

                    const SizedBox(width: 12),

                    // NOME DA ETAPA
                    SizedBox(
                      width: 85,
                      child: Text(
                        etapa['nome'].toString(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    const SizedBox(width: 30),

                    // DIVISÓRIA
                    Container(width: 1, height: 44, color: Colors.white24),

                    const Spacer(),

                    const SizedBox(width: 10),

                    // CAIXINHA DO PESO
                    Container(
                      width: 70,

                      // ALTURA DA CAIXINHA DO PESO
                      padding: const EdgeInsets.symmetric(vertical: 6),

                      decoration: BoxDecoration(
                        color: const Color(0xFF171717),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF383838),
                          width: 1,
                        ),
                      ),

                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Peso',
                            style: TextStyle(
                              color: Colors.white60,
                              fontSize: 12,
                            ),
                          ),

                          const SizedBox(height: 2),

                          Text(
                            '${etapa['peso']}%',
                            style: const TextStyle(
                              color: Color(0xFFFFC400),
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 14),

                    // Tres pontinhos
                    PopupMenuButton<String>(
                      tooltip: 'Opções da etapa',

                      color: const Color(0xFF242424),

                      icon: const Icon(
                        Icons.more_vert,
                        color: Colors.white70,
                        size: 24,
                      ),

                      onSelected: (acao) {
                        if (acao == 'editar') {
                          editarEtapa(index);
                        } else if (acao == 'excluir') {
                          removerEtapaSalva(index);
                        }
                      },

                      itemBuilder: (context) => [
                        // OPÇÃO EDITAR
                        const PopupMenuItem<String>(
                          value: 'editar',
                          child: Row(
                            children: [
                              Icon(
                                Icons.edit_outlined,
                                color: Colors.white,
                                size: 20,
                              ),
                              SizedBox(width: 12),
                              Text(
                                'Editar',
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),

                        // OPÇÃO EXCLUIR
                        const PopupMenuItem<String>(
                          value: 'excluir',
                          child: Row(
                            children: [
                              Icon(
                                Icons.delete_outline,
                                color: Color(0xFFFF5252),
                                size: 20,
                              ),
                              SizedBox(width: 12),
                              Text(
                                'Excluir',
                                style: TextStyle(color: Color(0xFFFF5252)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),

            // FORMULÁRIO OPCIONAL
            if (mostrarFormularioEtapa) ...[
              const SizedBox(height: 8),

              TextField(
                controller: etapaNomeController,
                decoration: const InputDecoration(
                  labelText: 'Nome ',
                  prefixIcon: Icon(Icons.check_circle_outline),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 16),

              const Text(
                'Peso da etapa',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),

              Slider(
                value: pesoEtapaSelecionado
                    .clamp(0, pesoMaximoEtapa.toDouble())
                    .toDouble(),
                min: 0,
                max: pesoMaximoEtapa.toDouble(),
                divisions: pesoMaximoEtapa > 0 ? pesoMaximoEtapa : null,
                onChanged: (valor) {
                  setState(() {
                    pesoEtapaSelecionado = valor;
                  });
                },
              ),

              Center(
                child: Text(
                  '${pesoEtapaSelecionado.round()}%',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),

              Text(
                'Máximo disponível: $pesoMaximoEtapa%',
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        setState(() {
                          etapaNomeController.clear();
                          pesoEtapaSelecionado = 0;
                          mostrarFormularioEtapa = false;
                        });
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white38),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('CANCELAR'),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: salvarEtapa,
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('SALVAR ETAPA'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFB300),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ],

            // BOTÃO PARA ABRIR O FORMULÁRIO
            if (!mostrarFormularioEtapa)
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      mostrarFormularioEtapa = true;
                    });
                  },
                  icon: const Icon(Icons.add),
                  label: const Text(
                    'CRIAR ETAPA',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFFFB900),
                    side: const BorderSide(color: Color(0xFFFFB900)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 24),

            // BOTÃO CRIAR
            SizedBox(
              width: double.infinity,
              height: 52,

              child: ElevatedButton(
                onPressed: salvandoTarefa ? null : salvarTarefa,

                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFB300),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),

                child: const Text(
                  "CRIAR TAREFA",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool validarTarefa() {
    String? erro;

    if (nomeController.text.trim().isEmpty) {
      erro = 'Informe o nome da tarefa.';
    } else if (horarioController.text.isEmpty) {
      erro = 'Selecione um horário.';
    } else if (duracaoMinutos == null || duracaoMinutos! <= 0) {
      erro = 'Selecione uma duração válida.';
    } else if (categoriaSelecionada == null) {
      erro = 'Selecione uma categoria.';
    } else if (tipoRecorrencia.isEmpty) {
      erro = 'Selecione o tipo de repetição.';
    } else if (intervaloRecorrencia < 1 &&
        tipoRecorrencia != 'NUNCA') {
      erro = 'Selecione um intervalo válido.';
    } else if (tipoRecorrencia == 'SEMANAL' &&
        diasSemanaRecorrencia.isEmpty) {
      erro = 'Selecione pelo menos um dia da semana.';
    } else if (tipoRecorrencia == 'MENSAL') {
      if (regraCalendario == 'DIA_DO_MES') {
        if (diasDoMesSelecionados.isEmpty) {
          erro = 'Selecione pelo menos um dia do mês.';
        }
      } else if (regraCalendario == 'DIA_DA_SEMANA') {
        if (diasPorSemanaMes.isEmpty ||
            diasPorSemanaMes.values.any((dias) => dias.isEmpty)) {
          erro = 'Selecione os dias de cada semana adicionada.';
        }
      } else {
        erro = 'Selecione a frequência mensal.';
      }
    } else if (tipoRecorrencia == 'ANUAL') {
      if (diasPorMesAnual.isEmpty ||
          diasPorMesAnual.values.any((dias) => dias.isEmpty)) {
        erro = 'Selecione os dias de cada mês adicionado.';
      }
    }

    if (erro != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(erro)),
      );

      return false;
    }

    return validarPesoEtapas();
  }

  Future<void> salvarTarefa() async {
    if (!validarTarefa()) return;
    if (salvandoTarefa) return;
    if (nomeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe o nome da tarefa.')),
      );
      return;
    }

    if (categoriaSelecionada == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Selecione uma categoria.')));
      return;
    }

    setState(() {
      salvandoTarefa = true;
    });

    try {
      final recorrencia = Recorrencia.fromJson(montarRecorrencia());

      final tarefa = Tarefa(
        usuarioId: widget.usuarioId,
        nome: nomeController.text.trim(),
        descricao: descricaoController.text.trim(),
        categoria: categoriaSelecionada!.nome,
        categoriaId: categoriaSelecionada!.id,
        horario: horarioController.text,
        duracao: duracaoMinutos?.toDouble() ?? 0,
        prioridade: prioridade,
        sequencia: 0,
        xp: 0,
        concluida: false,
        etapas: List<Map<String, dynamic>>.from(etapasSalvas),
        recorrencia: recorrencia,
      );

      debugPrint('Recorrência: ${recorrencia.toJson()}');

      await ApiService.criarTarefa(tarefa: tarefa);

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      debugPrint('Erro ao criar tarefa: $e');

      if (!mounted) return;

      setState(() {
        salvandoTarefa = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao criar tarefa: $e')));
    }
  }

  Map<String, dynamic> montarRecorrencia() {
    return {
      'tipoRecorrencia': tipoRecorrencia,

      'intervalo':
      tipoRecorrencia == 'DIARIA' ||
          tipoRecorrencia == 'SEMANAL'
          ? intervaloRecorrencia
          : 1,

      'dataInicio': tipoRecorrencia != 'NUNCA'
          ? dataInicioRecorrencia.toIso8601String().split('T').first
          : null,

      'dataExecucao': tipoRecorrencia == 'NUNCA'
          ? dataExecucaoRecorrencia.toIso8601String().split('T').first
          : null,

      'diasSemana': tipoRecorrencia == 'SEMANAL'
          ? diasSemanaRecorrencia
          : [],

      'regraCalendario': tipoRecorrencia == 'MENSAL'
          ? regraCalendario
          : null,

      'diasDoMes': [
        if (tipoRecorrencia == 'MENSAL' &&
            regraCalendario == 'DIA_DO_MES')
          for (final dia in diasDoMesSelecionados)
            {
              'dia': dia.dia,
              'ultimoDia': dia.ultimoDia,
            },
      ],

      'semanasMes': [
        if (tipoRecorrencia == 'MENSAL' &&
            regraCalendario == 'DIA_DA_SEMANA')
          for (final semana in diasPorSemanaMes.entries)
            for (final dia in semana.value)
              {
                'posicaoMes': semana.key,
                'diaSemana': dia,
              },
      ],

      'datasAnuais': [
        if (tipoRecorrencia == 'ANUAL')
          for (final mes in diasPorMesAnual.entries)
            for (final dia in mes.value)
              {
                'mes': mes.key,
                'dia': dia.dia ?? 1,
                'ultimoDia': dia.ultimoDia,
              },
      ],
    };
  }

  Future<void> selecionarPosicaoMes() async {
    final List<String> opcoes = [
      'PRIMEIRA',
      'SEGUNDA',
      'TERCEIRA',
      'QUARTA',
      'ULTIMA',
    ];

    final List<String> nomes = [
      'Primeira',
      'Segunda',
      'Terceira',
      'Quarta',
      'Última',
    ];

    int indiceSelecionado = 0;

    if (indiceSelecionado < 0) {
      indiceSelecionado = 0;
    }

    final controller = FixedExtentScrollController(
      initialItem: indiceSelecionado,
    );

    final resultado = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF111111),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),

      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (contextModal, atualizarModal) {
            return SafeArea(
              child: SizedBox(
                height: 350,
                child: Padding(
                  padding: const EdgeInsets.all(20),

                  child: Column(
                    children: [
                      // INDICADOR SUPERIOR
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white30,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // TÍTULO
                      const Text(
                        'Posição no mês',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      const Text(
                        'Deslize para selecionar',
                        style: TextStyle(color: Colors.white54, fontSize: 13),
                      ),

                      const SizedBox(height: 20),

                      // SELETOR COM ROLAGEM
                      Expanded(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // DESTAQUE DA OPÇÃO SELECIONADA
                            IgnorePointer(
                              child: Container(
                                height: 48,
                                decoration: BoxDecoration(
                                  color: const Color(0x22FFB300),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.symmetric(
                                    horizontal: BorderSide(
                                      color: const Color(0xFFFFB300),
                                      width: 0.8,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            ListWheelScrollView(
                              controller: controller,
                              itemExtent: 48,
                              physics: const FixedExtentScrollPhysics(),
                              diameterRatio: 1.5,

                              onSelectedItemChanged: (indice) {
                                atualizarModal(() {
                                  indiceSelecionado = indice;
                                });
                              },

                              children: List.generate(nomes.length, (indice) {
                                final selecionado = indice == indiceSelecionado;

                                return Center(
                                  child: Text(
                                    nomes[indice],
                                    style: TextStyle(
                                      color: selecionado
                                          ? const Color(0xFFFFB300)
                                          : Colors.white54,
                                      fontSize: selecionado ? 22 : 19,
                                      fontWeight: selecionado
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // BOTÃO CONFIRMAR
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(
                              sheetContext,
                              opcoes[indiceSelecionado],
                            );
                          },

                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFFB300),
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),

                          child: const Text(
                            'CONFIRMAR',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    controller.dispose();

    if (resultado == null || !mounted) {
      return;
    }

    setState(() {
      diasPorSemanaMes.putIfAbsent(resultado, () => []);

      semanaMesExpandida = resultado;
    });
  }

  Future<void> selecionarDiaDoMes() async {
    // Define o item inicialmente selecionado
    int indiceSelecionado = diasDoMesSelecionados.isNotEmpty
        ? (diasDoMesSelecionados.first.ultimoDia
              ? 31
              : (diasDoMesSelecionados.first.dia ?? 1) - 1)
        : 0;

    // Controla a posição inicial da rolagem
    final controller = FixedExtentScrollController(
      initialItem: indiceSelecionado,
    );

    // Abre a aba de seleção
    final resultado = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: const Color(0xFF111111),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),

      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (contextModal, atualizarModal) {
            return SafeArea(
              child: SizedBox(
                height: 350,
                child: Padding(
                  padding: const EdgeInsets.all(20),

                  child: Column(
                    children: [
                      // INDICADOR SUPERIOR
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white30,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // TÍTULO
                      const Text(
                        'Dia do mês',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      const Text(
                        'Deslize para selecionar',
                        style: TextStyle(color: Colors.white54, fontSize: 13),
                      ),

                      const SizedBox(height: 20),

                      // SELETOR COM ROLAGEM
                      Expanded(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // DESTAQUE DA OPÇÃO SELECIONADA
                            IgnorePointer(
                              child: Container(
                                height: 48,
                                decoration: BoxDecoration(
                                  color: const Color(0x22FFB300),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.symmetric(
                                    horizontal: BorderSide(
                                      color: const Color(0xFFFFB300),
                                      width: 0.8,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            ListWheelScrollView(
                              controller: controller,
                              itemExtent: 48,
                              physics: const FixedExtentScrollPhysics(),
                              diameterRatio: 1.5,

                              onSelectedItemChanged: (indice) {
                                atualizarModal(() {
                                  indiceSelecionado = indice;
                                });
                              },

                              children: List.generate(32, (indice) {
                                final selecionado = indice == indiceSelecionado;

                                final texto = indice == 31
                                    ? 'Último dia do mês'
                                    : '${indice + 1}';

                                return Center(
                                  child: Text(
                                    texto,
                                    style: TextStyle(
                                      color: selecionado
                                          ? const Color(0xFFFFB300)
                                          : Colors.white54,
                                      fontSize: selecionado ? 22 : 19,
                                      fontWeight: selecionado
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // BOTÃO CONFIRMAR
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(sheetContext, indiceSelecionado);
                          },

                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFFB300),
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),

                          child: const Text(
                            'CONFIRMAR',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    // Libera o controlador
    controller.dispose();

    if (resultado == null || !mounted) {
      return;
    }

    // Atualiza a configuração da recorrência

    final novoDia = DiaMes(
      dia: resultado == 31 ? null : resultado + 1,
      ultimoDia: resultado == 31,
    );

    setState(() {
      regraCalendario = 'DIA_DO_MES';

      final jaExiste = diasDoMesSelecionados.any(
        (item) =>
            item.dia == novoDia.dia && item.ultimoDia == novoDia.ultimoDia,
      );

      if (!jaExiste) {
        diasDoMesSelecionados.add(novoDia);

        diasDoMesSelecionados.sort((a, b) {
          final diaA = a.ultimoDia ? 32 : a.dia!;
          final diaB = b.ultimoDia ? 32 : b.dia!;

          return diaA.compareTo(diaB);
        });
      }
    });
  }

  Future<void> selecionarMesDoAno() async {
    const meses = [
      'Janeiro',
      'Fevereiro',
      'Março',
      'Abril',
      'Maio',
      'Junho',
      'Julho',
      'Agosto',
      'Setembro',
      'Outubro',
      'Novembro',
      'Dezembro',
    ];

    int valorSelecionado = 0;

    final controller = FixedExtentScrollController(
      initialItem: valorSelecionado,
    );

    final resultado = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: const Color(0xFF111111),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),

      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (contextModal, atualizarModal) {
            return SafeArea(
              child: SizedBox(
                height: 350,
                child: Padding(
                  padding: const EdgeInsets.all(20),

                  child: Column(
                    children: [
                      // INDICADOR SUPERIOR
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white30,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // TÍTULO
                      const Text(
                        'Mês da repetição',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      const Text(
                        'Deslize para selecionar',
                        style: TextStyle(color: Colors.white54, fontSize: 13),
                      ),

                      const SizedBox(height: 20),

                      // SELETOR COM ROLAGEM
                      Expanded(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            IgnorePointer(
                              child: Container(
                                height: 48,
                                decoration: BoxDecoration(
                                  color: const Color(0x22FFB300),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.symmetric(
                                    horizontal: BorderSide(
                                      color: const Color(0xFFFFB300),
                                      width: 0.8,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            ListWheelScrollView(
                              controller: controller,
                              itemExtent: 48,
                              physics: const FixedExtentScrollPhysics(),
                              diameterRatio: 1.5,

                              onSelectedItemChanged: (indice) {
                                atualizarModal(() {
                                  valorSelecionado = indice;
                                });
                              },

                              children: List.generate(meses.length, (indice) {
                                final selecionado = indice == valorSelecionado;

                                return Center(
                                  child: Text(
                                    meses[indice],
                                    style: TextStyle(
                                      color: selecionado
                                          ? const Color(0xFFFFB300)
                                          : Colors.white54,
                                      fontSize: selecionado ? 22 : 19,
                                      fontWeight: selecionado
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // BOTÃO CONFIRMAR
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(sheetContext, valorSelecionado + 1);
                          },

                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFFB300),
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),

                          child: const Text(
                            'CONFIRMAR',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    controller.dispose();

    if (resultado == null || !mounted) {
      return;
    }

    setState(() {
      diasPorMesAnual.putIfAbsent(resultado, () => []);

      mesAnualExpandido = resultado;
    });
  }

  Future<void> selecionarDiaAnual(int mes) async {
    int indiceSelecionado = 0;

    final controller = FixedExtentScrollController(
      initialItem: indiceSelecionado,
    );

    final resultado = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      backgroundColor: const Color(0xFF111111),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),

      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (contextModal, atualizarModal) {
            return SafeArea(
              child: SizedBox(
                height: 350,
                child: Padding(
                  padding: const EdgeInsets.all(20),

                  child: Column(
                    children: [
                      // INDICADOR SUPERIOR
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white30,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // TÍTULO
                      const Text(
                        'Dia da repetição',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      const Text(
                        'Deslize para selecionar',
                        style: TextStyle(color: Colors.white54, fontSize: 13),
                      ),

                      const SizedBox(height: 20),

                      // SELETOR COM ROLAGEM
                      Expanded(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // DESTAQUE DA OPÇÃO SELECIONADA
                            IgnorePointer(
                              child: Container(
                                height: 48,
                                decoration: BoxDecoration(
                                  color: const Color(0x22FFB300),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.symmetric(
                                    horizontal: BorderSide(
                                      color: const Color(0xFFFFB300),
                                      width: 0.8,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            ListWheelScrollView(
                              controller: controller,
                              itemExtent: 48,
                              physics: const FixedExtentScrollPhysics(),
                              diameterRatio: 1.5,

                              onSelectedItemChanged: (indice) {
                                atualizarModal(() {
                                  indiceSelecionado = indice;
                                });
                              },

                              children: List.generate(32, (indice) {
                                final selecionado = indice == indiceSelecionado;

                                final texto = indice == 31
                                    ? 'Último dia do mês'
                                    : '${indice + 1}';

                                return Center(
                                  child: Text(
                                    texto,
                                    style: TextStyle(
                                      color: selecionado
                                          ? const Color(0xFFFFB300)
                                          : Colors.white54,
                                      fontSize: selecionado ? 22 : 19,
                                      fontWeight: selecionado
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // BOTÃO CONFIRMAR
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(sheetContext, {
                              'ultimoDiaMes': indiceSelecionado == 31,
                              'diaDoMes': indiceSelecionado == 31
                                  ? null
                                  : indiceSelecionado + 1,
                            });
                          },

                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFFB300),
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),

                          child: const Text(
                            'CONFIRMAR',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    controller.dispose();

    if (resultado == null || !mounted) {
      return;
    }

    setState(() {
      final dias = diasPorMesAnual[mes];

      if (dias == null) return;

      final ultimoDia = resultado['ultimoDiaMes'] as bool;

      final novoDia = DiaMes(
        dia: ultimoDia ? null : resultado['diaDoMes'] as int,
        ultimoDia: ultimoDia,
      );

      final jaExiste = dias.any(
        (item) =>
            item.dia == novoDia.dia && item.ultimoDia == novoDia.ultimoDia,
      );

      if (!jaExiste) {
        dias.add(novoDia);

        dias.sort((a, b) {
          final diaA = a.ultimoDia ? 32 : a.dia!;
          final diaB = b.ultimoDia ? 32 : b.dia!;

          return diaA.compareTo(diaB);
        });
      }
    });
  }

  Future<void> selecionarIntervaloRecorrencia() async {
    int valorSelecionado = intervaloRecorrencia;

    final controller = FixedExtentScrollController(
      initialItem: intervaloRecorrencia - 1,
    );

    final resultado = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: const Color(0xFF111111),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),

      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (contextModal, atualizarModal) {
            return SafeArea(
              child: SizedBox(
                height: 350,
                child: Padding(
                  padding: const EdgeInsets.all(20),

                  child: Column(
                    children: [
                      // INDICADOR SUPERIOR
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white30,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // TÍTULO
                      const Text(
                        'Intervalo de Repetição',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      const Text(
                        'Deslize para selecionar',
                        style: TextStyle(color: Colors.white54, fontSize: 13),
                      ),

                      const SizedBox(height: 20),

                      // SELETOR COM ROLAGEM
                      Expanded(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // DESTAQUE DO NÚMERO SELECIONADO
                            IgnorePointer(
                              child: Container(
                                height: 48,
                                decoration: BoxDecoration(
                                  color: const Color(0x22FFB300),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.symmetric(
                                    horizontal: BorderSide(
                                      color: const Color(0xFFFFB300),
                                      width: 0.8,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            ListWheelScrollView(
                              controller: controller,
                              itemExtent: 48,
                              physics: const FixedExtentScrollPhysics(),
                              diameterRatio: 1.5,

                              onSelectedItemChanged: (indice) {
                                atualizarModal(() {
                                  valorSelecionado = indice + 1;
                                });
                              },

                              children: List.generate(30, (indice) {
                                final numero = indice + 1;

                                final selecionado = numero == valorSelecionado;

                                return Center(
                                  child: Text(
                                    '$numero',
                                    style: TextStyle(
                                      color: selecionado
                                          ? const Color(0xFFFFB300)
                                          : Colors.white54,
                                      fontSize: selecionado ? 26 : 19,
                                      fontWeight: selecionado
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // BOTÃO CONFIRMAR
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(sheetContext, valorSelecionado);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFFB300),
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'CONFIRMAR',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    controller.dispose();

    if (resultado == null || !mounted) {
      return;
    }

    setState(() {
      intervaloRecorrencia = resultado;
    });
  }

  Future<void> selecionarDataInicioRecorrencia() async {
    final DateTime? dataEscolhida = await showDatePicker(
      context: context,
      initialDate: dataInicioRecorrencia,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFFFB300),
              onPrimary: Colors.black,
              surface: Color(0xFF1C1C1C),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (dataEscolhida == null || !mounted) return;

    setState(() {
      dataInicioRecorrencia = dataEscolhida;
    });
  }

  Future<void> selecionarDataExecucaoRecorrencia() async {
    final DateTime? dataEscolhida = await showDatePicker(
      context: context,
      initialDate: dataExecucaoRecorrencia,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFFFB300),
              onPrimary: Colors.black,
              surface: Color(0xFF1C1C1C),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (dataEscolhida == null || !mounted) return;

    setState(() {
      dataExecucaoRecorrencia = dataEscolhida;
    });
  }
}

class SeletorHorarioDialog extends StatefulWidget {
  final TimeOfDay initialTime;
  final String titulo;

  const SeletorHorarioDialog({
    super.key,
    required this.initialTime,
    required this.titulo,
  });

  @override
  State<SeletorHorarioDialog> createState() => _SeletorHorarioDialogState();
}

class _SeletorHorarioDialogState extends State<SeletorHorarioDialog> {
  late int hora;
  late int minuto;

  late FixedExtentScrollController horasController;
  late FixedExtentScrollController minutosController;

  @override
  void initState() {
    super.initState();

    hora = widget.initialTime.hour;
    minuto = widget.initialTime.minute;

    horasController = FixedExtentScrollController(initialItem: hora);

    minutosController = FixedExtentScrollController(initialItem: minuto);
  }

  @override
  void dispose() {
    horasController.dispose();
    minutosController.dispose();
    super.dispose();
  }

  Widget construirRoda({
    required String titulo,
    required int quantidade,
    required int selecionado,
    required FixedExtentScrollController controller,
    required ValueChanged<int> aoSelecionar,
  }) {
    return Expanded(
      child: Column(
        children: [
          Text(
            titulo,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),

          const SizedBox(height: 8),

          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                IgnorePointer(
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0x22FFB300),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.symmetric(
                        horizontal: BorderSide(
                          color: const Color(0xFFFFB300).withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                  ),
                ),

                ListWheelScrollView(
                  controller: controller,
                  itemExtent: 44,
                  physics: const FixedExtentScrollPhysics(),
                  diameterRatio: 1.5,
                  onSelectedItemChanged: aoSelecionar,

                  children: List.generate(quantidade, (index) {
                    final selecionadoAtual = index == selecionado;

                    return Center(
                      child: Text(
                        index.toString().padLeft(2, '0'),
                        style: TextStyle(
                          color: selecionadoAtual
                              ? const Color(0xFFFFB300)
                              : Colors.white54,
                          fontSize: selecionadoAtual ? 26 : 20,
                          fontWeight: selecionadoAtual
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF111111),

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: Color(0xFF333333)),
      ),

      child: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.titulo,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              height: 220,

              child: Row(
                children: [
                  construirRoda(
                    titulo: "Horas",
                    quantidade: 24,
                    selecionado: hora,
                    controller: horasController,
                    aoSelecionar: (valor) {
                      setState(() {
                        hora = valor;
                      });
                    },
                  ),

                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      ":",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  construirRoda(
                    titulo: "Minutos",
                    quantidade: 60,
                    selecionado: minuto,
                    controller: minutosController,
                    aoSelecionar: (valor) {
                      setState(() {
                        minuto = valor;
                      });
                    },
                  ),
                ],
              ),
            ),

            const Divider(color: Color(0xFF333333)),

            const SizedBox(height: 8),

            Row(
              children: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text(
                    "Cancelar",
                    style: TextStyle(color: Colors.white70),
                  ),
                ),

                const Spacer(),

                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(
                      context,
                      TimeOfDay(hour: hora, minute: minuto),
                    );
                  },

                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFB300),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),

                  child: const Text(
                    "OK",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
