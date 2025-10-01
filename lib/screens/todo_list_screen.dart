import 'package:flutter/material.dart';
import '../models/tarefa.dart';
import '../services/gerenciador_tarefas.dart';
import '../widgets/tarefa_card.dart';
import '../widgets/adicionar_tarefa_dialog.dart';
import '../widgets/editar_tarefa_dialog.dart';

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  final GerenciadorTarefas _gerenciador = GerenciadorTarefas();
  List<Tarefa> _tarefasExibidas = [];
  String _filtroAtual = 'Todas';
  final TextEditingController _controllerBusca = TextEditingController();
  bool _carregando = true;

  final List<String> _filtros = ['Todas', 'Pendentes', 'Concluídas'];

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  Future<void> _carregarDados() async {
    setState(() => _carregando = true);
    await _gerenciador.carregarTarefas();
    _aplicarFiltro();
    setState(() => _carregando = false);
  }

  void _aplicarFiltro() {
    setState(() {
      switch (_filtroAtual) {
        case 'Pendentes':
          _tarefasExibidas = _gerenciador.obterTarefasPendentes();
          break;
        case 'Concluídas':
          _tarefasExibidas = _gerenciador.obterTarefasConcluidas();
          break;
        default:
          _tarefasExibidas = _gerenciador.obterTodasTarefas();
      }
    });
  }

  void _buscarTarefas(String texto) {
    setState(() {
      if (texto.isEmpty) {
        _aplicarFiltro();
      } else {
        _tarefasExibidas = _gerenciador.buscarTarefas(texto);
      }
    });
  }

  void _adicionarTarefa() async {
    final result = await showDialog<Tarefa>(
      context: context,
      builder: (context) => const AdicionarTarefaDialog(),
    );

    if (result != null) {
      _gerenciador.adicionarTarefa(result);
      _aplicarFiltro();
    }
  }

  void _editarTarefa(Tarefa tarefa) async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) => EditarTarefaDialog(tarefa: tarefa),
    );

    if (result != null) {
      _gerenciador.editarTarefa(
        tarefa.id,
        novoTitulo: result['titulo'],
        novaDescricao: result['descricao'],
      );
      _aplicarFiltro();
    }
  }

  void _alternarStatus(Tarefa tarefa) {
    _gerenciador.alternarStatus(tarefa.id);
    _aplicarFiltro();
  }

  void _removerTarefa(Tarefa tarefa) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Exclusão'),
        content: Text('Deseja realmente excluir a tarefa "${tarefa.titulo}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              _gerenciador.removerTarefa(tarefa.id);
              _aplicarFiltro();
              Navigator.of(context).pop();
            },
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }

  void _limparTarefasConcluidas() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Limpar Tarefas Concluídas'),
        content: const Text('Deseja realmente remover todas as tarefas concluídas?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              _gerenciador.removerTarefasConcluidas();
              _aplicarFiltro();
              Navigator.of(context).pop();
            },
            child: const Text('Limpar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de Tarefas'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          if (_gerenciador.totalConcluidas > 0)
            IconButton(
              onPressed: _limparTarefasConcluidas,
              icon: const Icon(Icons.clear_all),
              tooltip: 'Limpar Concluídas',
            ),
        ],
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Barra de busca
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    controller: _controllerBusca,
                    decoration: InputDecoration(
                      hintText: 'Buscar tarefas...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _controllerBusca.text.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _controllerBusca.clear();
                                _buscarTarefas('');
                              },
                              icon: const Icon(Icons.clear),
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onChanged: _buscarTarefas,
                  ),
                ),
                
                // Filtros
                Container(
                  height: 50,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _filtros.length,
                    itemBuilder: (context, index) {
                      final filtro = _filtros[index];
                      final isSelected = _filtroAtual == filtro;
                      
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(filtro),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() => _filtroAtual = filtro);
                            _aplicarFiltro();
                          },
                          selectedColor: Theme.of(context).colorScheme.primaryContainer,
                        ),
                      );
                    },
                  ),
                ),
                
                // Estatísticas
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatCard('Total', _gerenciador.totalTarefas, Icons.list),
                      _buildStatCard('Pendentes', _gerenciador.totalPendentes, Icons.pending),
                      _buildStatCard('Concluídas', _gerenciador.totalConcluidas, Icons.check_circle),
                    ],
                  ),
                ),
                
                // Lista de tarefas
                Expanded(
                  child: _tarefasExibidas.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.task_alt,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _controllerBusca.text.isNotEmpty
                                    ? 'Nenhuma tarefa encontrada'
                                    : 'Nenhuma tarefa ${_filtroAtual.toLowerCase()}',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey[600],
                                ),
                              ),
                              if (_controllerBusca.text.isEmpty && _filtroAtual == 'Todas')
                                Padding(
                                  padding: const EdgeInsets.only(top: 16),
                                  child: ElevatedButton.icon(
                                    onPressed: _adicionarTarefa,
                                    icon: const Icon(Icons.add),
                                    label: const Text('Adicionar Primeira Tarefa'),
                                  ),
                                ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _tarefasExibidas.length,
                          itemBuilder: (context, index) {
                            final tarefa = _tarefasExibidas[index];
                            return TarefaCard(
                              tarefa: tarefa,
                              onToggle: () => _alternarStatus(tarefa),
                              onEdit: () => _editarTarefa(tarefa),
                              onDelete: () => _removerTarefa(tarefa),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _adicionarTarefa,
        tooltip: 'Adicionar Tarefa',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildStatCard(String label, int value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 24),
          const SizedBox(height: 4),
          Text(
            value.toString(),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controllerBusca.dispose();
    super.dispose();
  }
}
