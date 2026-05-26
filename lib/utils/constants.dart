import 'package:flutter/material.dart';

// Categorias
const List<String> categorias = [
  'Trânsito',
  'Iluminação',
  'Saneamento',
  'Segurança',
  'Limpeza Urbana',
  'Desastre Natural',
];

// Prioridades
const List<String> prioridades = [
  'Baixa',
  'Média',
  'Alta',
  'Crítica',
];

// Status
const List<String> statusList = [
  'Aberto',
  'Em Andamento',
  'Concluído',
];

// Cores por prioridade
Color corPrioridade(String prioridade) {
  switch (prioridade) {
    case 'Crítica':
      return Colors.red;
    case 'Alta':
      return Colors.orange;
    case 'Média':
      return Colors.amber;
    case 'Baixa':
      return Colors.green;
    default:
      return Colors.grey;
  }
}

// Cores por status
Color corStatus(String status) {
  switch (status) {
    case 'Aberto':
      return Colors.blue;
    case 'Em Andamento':
      return Colors.orange;
    case 'Concluído':
      return Colors.green;
    default:
      return Colors.grey;
  }
}

// Ícones por categoria
IconData iconCategoria(String categoria) {
  switch (categoria) {
    case 'Trânsito':
      return Icons.traffic;
    case 'Iluminação':
      return Icons.lightbulb;
    case 'Saneamento':
      return Icons.water_drop;
    case 'Segurança':
      return Icons.security;
    case 'Limpeza Urbana':
      return Icons.delete;
    case 'Desastre Natural':
      return Icons.flood;
    default:
      return Icons.report_problem;
  }
}