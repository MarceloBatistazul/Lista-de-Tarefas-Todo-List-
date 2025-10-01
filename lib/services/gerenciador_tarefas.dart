import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/tarefa.dart';

class GerenciadorTarefas {
  List<Tarefa> _tarefas = [];
  int _proximoId = 1;
  static const String _chaveTarefas = 'tarefas';
  static const String _chaveProximoId = 'proximo_id';

  // Getters
  List<Tarefa> get todasTarefas => List.unmodifiable(_tarefas);
  List<Tarefa> get tarefasPendentes => _tarefas.where((t) => !t.concluida).toList();
  List<Tarefa> get tarefasConcluidas => _tarefas.where((t) => t.concluida).toList();
  int get totalTarefas => _tarefas.length;
  int get totalPendentes => tarefasPendentes.length;
  int get totalConcluidas => tarefasConcluidas.length;

  // Método para adicionar nova tarefa
  void adicionarTarefa(Tarefa tarefa) {
    tarefa.id = _proximoId++;
    _tarefas.add(tarefa);
    _salvarTarefas();
  }

  // Método para adicionar tarefa com título e descrição
  void adicionarNovaTarefa(String titulo, String descricao) {
    final novaTarefa = Tarefa.nova(
      id: _proximoId,
      titulo: titulo,
      descricao: descricao,
    );
    adicionarTarefa(novaTarefa);
  }

  // Método para remover tarefa por ID
  void removerTarefa(int id) {
    _tarefas.removeWhere((tarefa) => tarefa.id == id);
    _salvarTarefas();
  }

  // Método para marcar tarefa como concluída
  void marcarConcluida(int id) {
    final tarefa = _encontrarTarefaPorId(id);
    if (tarefa != null) {
      tarefa.marcarConcluida();
      _salvarTarefas();
    }
  }

  // Método para marcar tarefa como pendente
  void marcarPendente(int id) {
    final tarefa = _encontrarTarefaPorId(id);
    if (tarefa != null) {
      tarefa.marcarPendente();
      _salvarTarefas();
    }
  }

  // Método para alternar status da tarefa
  void alternarStatus(int id) {
    final tarefa = _encontrarTarefaPorId(id);
    if (tarefa != null) {
      tarefa.alternarStatus();
      _salvarTarefas();
    }
  }

  // Método para editar tarefa
  void editarTarefa(int id, {String? novoTitulo, String? novaDescricao}) {
    final tarefa = _encontrarTarefaPorId(id);
    if (tarefa != null) {
      tarefa.editar(novoTitulo: novoTitulo, novaDescricao: novaDescricao);
      _salvarTarefas();
    }
  }

  // Método para obter tarefas por status
  List<Tarefa> obterTarefasPorStatus(bool concluida) {
    return _tarefas.where((tarefa) => tarefa.concluida == concluida).toList();
  }

  // Método para obter todas as tarefas (filtro: todas)
  List<Tarefa> obterTodasTarefas() {
    return List.unmodifiable(_tarefas);
  }

  // Método para obter tarefas pendentes (filtro: pendentes)
  List<Tarefa> obterTarefasPendentes() {
    return obterTarefasPorStatus(false);
  }

  // Método para obter tarefas concluídas (filtro: concluídas)
  List<Tarefa> obterTarefasConcluidas() {
    return obterTarefasPorStatus(true);
  }

  // Método para encontrar tarefa por ID
  Tarefa? _encontrarTarefaPorId(int id) {
    try {
      return _tarefas.firstWhere((tarefa) => tarefa.id == id);
    } catch (e) {
      return null;
    }
  }

  // Método para obter tarefa por ID (público)
  Tarefa? obterTarefaPorId(int id) {
    return _encontrarTarefaPorId(id);
  }

  // Método para limpar todas as tarefas
  void limparTodasTarefas() {
    _tarefas.clear();
    _proximoId = 1;
    _salvarTarefas();
  }

  // Método para remover todas as tarefas concluídas
  void removerTarefasConcluidas() {
    _tarefas.removeWhere((tarefa) => tarefa.concluida);
    _salvarTarefas();
  }

  // Método para ordenar tarefas por data de criação
  void ordenarPorDataCriacao({bool crescente = true}) {
    _tarefas.sort((a, b) {
      if (crescente) {
        return a.dataCriacao.compareTo(b.dataCriacao);
      } else {
        return b.dataCriacao.compareTo(a.dataCriacao);
      }
    });
  }

  // Método para ordenar tarefas por título
  void ordenarPorTitulo({bool crescente = true}) {
    _tarefas.sort((a, b) {
      if (crescente) {
        return a.titulo.toLowerCase().compareTo(b.titulo.toLowerCase());
      } else {
        return b.titulo.toLowerCase().compareTo(a.titulo.toLowerCase());
      }
    });
  }

  // Método para buscar tarefas por texto
  List<Tarefa> buscarTarefas(String texto) {
    if (texto.isEmpty) return obterTodasTarefas();
    
    final textoLower = texto.toLowerCase();
    return _tarefas.where((tarefa) {
      return tarefa.titulo.toLowerCase().contains(textoLower) ||
             tarefa.descricao.toLowerCase().contains(textoLower);
    }).toList();
  }

  // Métodos de persistência
  Future<void> carregarTarefas() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tarefasJson = prefs.getString(_chaveTarefas);
      final proximoIdSalvo = prefs.getInt(_chaveProximoId);

      if (tarefasJson != null) {
        final List<dynamic> tarefasList = json.decode(tarefasJson);
        _tarefas = tarefasList.map((json) => Tarefa.fromJson(json)).toList();
      }

      if (proximoIdSalvo != null) {
        _proximoId = proximoIdSalvo;
      } else {
        // Se não há próximo ID salvo, calcular baseado nas tarefas existentes
        _proximoId = _tarefas.isEmpty ? 1 : _tarefas.map((t) => t.id).reduce((a, b) => a > b ? a : b) + 1;
      }
    } catch (e) {
      print('Erro ao carregar tarefas: $e');
      _tarefas = [];
      _proximoId = 1;
    }
  }

  Future<void> _salvarTarefas() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tarefasJson = json.encode(_tarefas.map((t) => t.toJson()).toList());
      await prefs.setString(_chaveTarefas, tarefasJson);
      await prefs.setInt(_chaveProximoId, _proximoId);
    } catch (e) {
      print('Erro ao salvar tarefas: $e');
    }
  }

  // Método para obter estatísticas
  Map<String, int> obterEstatisticas() {
    return {
      'total': totalTarefas,
      'pendentes': totalPendentes,
      'concluidas': totalConcluidas,
    };
  }

  // Método toString para debug
  @override
  String toString() {
    return 'GerenciadorTarefas{totalTarefas: $totalTarefas, '
           'pendentes: $totalPendentes, concluidas: $totalConcluidas}';
  }
}
