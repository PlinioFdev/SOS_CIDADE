import 'package:flutter/material.dart';
import '../models/chamado.dart';
import '../database/database_helper.dart';

// ChamadoProvider centraliza todo o estado da aplicação
// Segue o padrão ChangeNotifier do Provider
class ChamadoProvider extends ChangeNotifier {
  List<Chamado> _chamados = [];
  String _filtroBairro = '';
  String _filtroBusca = '';
  bool _darkMode = false;
  bool _carregando = false;

  // Getters públicos — a UI só lê, nunca escreve direto na lista
  List<Chamado> get chamados => _chamadosFiltrados();
  bool get darkMode => _darkMode;
  bool get carregando => _carregando;
  String get filtroBairro => _filtroBairro;
  String get filtroBusca => _filtroBusca;

  // Estatísticas calculadas dinamicamente para o dashboard
  int get totalChamados => _chamados.length;
  int get abertos => _chamados.where((c) => c.status == 'Aberto').length;
  int get emAndamento => _chamados.where((c) => c.status == 'Em Andamento').length;
  int get concluidos => _chamados.where((c) => c.status == 'Concluído').length;
  int get criticos => _chamados.where((c) => c.prioridade == 'Crítica').length;

  // Alerta visual quando há mais de 5 chamados críticos (regra de negócio)
  bool get alertaCriticos => criticos > 5;

  // Lista de bairros únicos extraída dos chamados (para o filtro)
  List<String> get bairros {
    final lista = _chamados.map((c) => c.bairro).toSet().toList();
    lista.sort();
    return lista;
  }

  // Aplica filtros e ordena por prioridade (críticos no topo)
  List<Chamado> _chamadosFiltrados() {
    List<Chamado> lista = List.from(_chamados);

    if (_filtroBairro.isNotEmpty) {
      lista = lista.where((c) => c.bairro == _filtroBairro).toList();
    }

    if (_filtroBusca.isNotEmpty) {
      final busca = _filtroBusca.toLowerCase();
      lista = lista.where((c) =>
        c.titulo.toLowerCase().contains(busca) ||
        c.bairro.toLowerCase().contains(busca) ||
        c.categoria.toLowerCase().contains(busca)
      ).toList();
    }

    // Regra de negócio: críticos e alta prioridade sempre no topo
    const ordem = {'Crítica': 0, 'Alta': 1, 'Média': 2, 'Baixa': 3};
    lista.sort((a, b) =>
      (ordem[a.prioridade] ?? 4).compareTo(ordem[b.prioridade] ?? 4)
    );

    return lista;
  }

  // Carrega chamados do banco com tratamento de erro
  Future<void> carregar() async {
    _carregando = true;
    notifyListeners();
    try {
      _chamados = await DatabaseHelper.instance.buscarTodos();
    } catch (e) {
      _chamados = [];
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  // Adiciona novo chamado após validar título duplicado
  Future<String?> adicionar(Chamado chamado) async {
    final existe = await DatabaseHelper.instance.tituloExiste(chamado.titulo);
    if (existe) return 'Já existe um chamado com esse título.';

    final id = await DatabaseHelper.instance.inserir(chamado);
    _chamados.add(chamado.copyWith(id: id));
    notifyListeners();
    return null;
  }

  // Atualiza chamado com validações de negócio
  // CORREÇÃO: orElse evita crash se chamado não existir na lista
  Future<String?> atualizar(Chamado chamado) async {
    final original = _chamados.firstWhere(
      (c) => c.id == chamado.id,
      orElse: () => chamado,
    );

    // Regra de negócio: chamados concluídos não podem ser editados
    if (original.status == 'Concluído') {
      return 'Chamados concluídos não podem ser editados.';
    }

    final existe = await DatabaseHelper.instance.tituloExiste(
      chamado.titulo,
      ignorarId: chamado.id,
    );
    if (existe) return 'Já existe um chamado com esse título.';

    await DatabaseHelper.instance.atualizar(chamado);
    final index = _chamados.indexWhere((c) => c.id == chamado.id);
    if (index != -1) _chamados[index] = chamado;
    notifyListeners();
    return null;
  }

  // Remove chamado do banco e da lista local
  Future<void> deletar(int id) async {
    await DatabaseHelper.instance.deletar(id);
    _chamados.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  void setFiltroBairro(String bairro) {
    _filtroBairro = bairro;
    notifyListeners();
  }

  void setFiltroBusca(String busca) {
    _filtroBusca = busca;
    notifyListeners();
  }

  void toggleDarkMode() {
    _darkMode = !_darkMode;
    notifyListeners();
  }
}