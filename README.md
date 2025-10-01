# Lista de Tarefas (Todo List) - Flutter

Uma aplicação Flutter completa para gerenciar lista de tarefas com persistência local e interface moderna.

## Funcionalidades

### ✅ Funcionalidades Implementadas

- **Adicionar nova tarefa**: Interface intuitiva para criar tarefas com título e descrição
- **Marcar como concluída**: Checkbox para alternar status das tarefas
- **Editar tarefa existente**: Modal para modificar título e descrição
- **Excluir tarefa**: Confirmação antes de remover tarefas
- **Filtrar por status**: Filtros para todas, pendentes e concluídas
- **Busca**: Campo de busca para encontrar tarefas por título ou descrição
- **Persistência local**: Dados salvos automaticamente com SharedPreferences
- **Estatísticas**: Contadores de total, pendentes e concluídas
- **Interface moderna**: Design Material 3 com animações suaves

### 🏗️ Estrutura do Projeto

```
lib/
├── main.dart                    # Ponto de entrada da aplicação
├── models/
│   └── tarefa.dart             # Classe Tarefa com todos os campos e métodos
├── services/
│   └── gerenciador_tarefas.dart # Classe GerenciadorTarefas com lógica de negócio
├── screens/
│   └── todo_list_screen.dart   # Tela principal da aplicação
└── widgets/
    ├── tarefa_card.dart        # Widget para exibir cada tarefa
    ├── adicionar_tarefa_dialog.dart # Modal para adicionar tarefas
    └── editar_tarefa_dialog.dart    # Modal para editar tarefas
```

## Classes Implementadas

### Classe Tarefa

```dart
class Tarefa {
  int id;
  String titulo;
  String descricao;
  bool concluida;
  DateTime dataCriacao;
  
  // Construtores e métodos implementados
}
```

**Métodos principais:**
- `Tarefa.nova()` - Construtor para nova tarefa
- `Tarefa.fromJson()` - Construtor para carregar do armazenamento
- `toJson()` - Converter para JSON
- `marcarConcluida()` - Marcar como concluída
- `marcarPendente()` - Marcar como pendente
- `alternarStatus()` - Alternar entre concluída/pendente
- `editar()` - Editar título e descrição

### Classe GerenciadorTarefas

```dart
class GerenciadorTarefas {
  List<Tarefa> _tarefas = [];
  
  // Métodos implementados conforme especificação
  void adicionarTarefa(Tarefa tarefa) { }
  void removerTarefa(int id) { }
  void marcarConcluida(int id) { }
  List<Tarefa> obterTarefasPorStatus(bool concluida) { }
}
```

**Funcionalidades adicionais:**
- Persistência automática com SharedPreferences
- Busca por texto
- Ordenação por data ou título
- Estatísticas completas
- Limpeza de tarefas concluídas

## Como Executar

1. **Instalar dependências:**
   ```bash
   flutter pub get
   ```

2. **Executar a aplicação:**
   ```bash
   flutter run
   ```

## Dependências

- `flutter`: SDK do Flutter
- `shared_preferences`: ^2.2.2 - Para persistência local
- `cupertino_icons`: ^1.0.2 - Ícones do iOS

## Características Técnicas

- **Arquitetura**: Separação clara entre modelos, serviços e interface
- **Estado**: Gerenciamento de estado com StatefulWidget
- **Persistência**: SharedPreferences para armazenamento local
- **Validação**: Validação de formulários com Form e TextFormField
- **UX**: Feedback visual com SnackBars e confirmações
- **Responsividade**: Interface adaptável para diferentes tamanhos de tela

## Funcionalidades da Interface

### Tela Principal
- Lista de tarefas com cards informativos
- Barra de busca em tempo real
- Filtros por status (Todas, Pendentes, Concluídas)
- Estatísticas visuais (Total, Pendentes, Concluídas)
- Botão flutuante para adicionar tarefas
- Menu de ações para cada tarefa

### Cards de Tarefa
- Checkbox para marcar como concluída
- Título e descrição da tarefa
- Data de criação
- Status visual (badge colorido)
- Menu de contexto (Editar/Excluir)
- Efeito visual para tarefas concluídas (riscado)

### Modais
- **Adicionar Tarefa**: Formulário com validação
- **Editar Tarefa**: Formulário pré-preenchido
- **Confirmar Exclusão**: Diálogo de confirmação
- **Limpar Concluídas**: Confirmação para limpeza em massa

## Melhorias Implementadas

Além das funcionalidades solicitadas, foram adicionadas:

1. **Busca inteligente** por título e descrição
2. **Estatísticas visuais** com contadores
3. **Confirmações** para ações destrutivas
4. **Feedback visual** com SnackBars
5. **Validação de formulários** robusta
6. **Interface responsiva** e moderna
7. **Persistência automática** dos dados
8. **Ordenação** por data e título
9. **Limpeza em massa** de tarefas concluídas
10. **Tratamento de erros** com try-catch

A aplicação está pronta para uso e demonstra boas práticas de desenvolvimento Flutter com arquitetura limpa e interface moderna.
