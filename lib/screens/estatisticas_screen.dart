import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/chamado_provider.dart';
import '../utils/constants.dart';

class EstatisticasScreen extends StatefulWidget {
  const EstatisticasScreen({super.key});

  @override
  State<EstatisticasScreen> createState() => _EstatisticasScreenState();
}

class _EstatisticasScreenState extends State<EstatisticasScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  int _touchedIndex = -1;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChamadoProvider>();
    final chamados = provider.chamados;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Dados para gráfico de status
    final totalStatus = provider.totalChamados;
    final dadosStatus = [
      {'label': 'Abertos', 'valor': provider.abertos, 'cor': Colors.blue},
      {'label': 'Andamento', 'valor': provider.emAndamento, 'cor': Colors.orange},
      {'label': 'Concluídos', 'valor': provider.concluidos, 'cor': Colors.green},
      {'label': 'Críticos', 'valor': provider.criticos, 'cor': Colors.red},
    ];

    // Ranking de bairros
    final Map<String, int> contagemBairros = {};
    for (final c in chamados) {
      contagemBairros[c.bairro] = (contagemBairros[c.bairro] ?? 0) + 1;
    }
    final rankingBairros = contagemBairros.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topBairros = rankingBairros.take(5).toList();

    // Dados por categoria
    final Map<String, int> contagemCategorias = {};
    for (final c in chamados) {
      contagemCategorias[c.categoria] =
          (contagemCategorias[c.categoria] ?? 0) + 1;
    }

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF0F0F1A) : const Color(0xFFF4F6FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Estatísticas',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: chamados.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.bar_chart,
                        size: 72,
                        color: isDark ? Colors.white24 : Colors.grey[300]),
                    const SizedBox(height: 16),
                    Text(
                      'Nenhum dado disponível',
                      style: TextStyle(
                        color: isDark ? Colors.white38 : Colors.grey[400],
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  // Gráfico de pizza — status
                  _sectionTitle('Chamados por Status', Icons.donut_large, isDark),
                  const SizedBox(height: 12),
                  _cardContainer(
                    isDark,
                    child: totalStatus == 0
                        ? const Center(child: Text('Sem dados'))
                        : Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: SizedBox(
                                  height: 180,
                                  child: PieChart(
                                    PieChartData(
                                      pieTouchData: PieTouchData(
                                        touchCallback: (event, response) {
                                          setState(() {
                                            _touchedIndex = response
                                                    ?.touchedSection
                                                    ?.touchedSectionIndex ??
                                                -1;
                                          });
                                        },
                                      ),
                                      sectionsSpace: 3,
                                      centerSpaceRadius: 40,
                                      sections: dadosStatus
                                          .asMap()
                                          .entries
                                          .where((e) =>
                                              (e.value['valor'] as int) > 0)
                                          .map((e) {
                                        final isTouched =
                                            e.key == _touchedIndex;
                                        final valor = e.value['valor'] as int;
                                        final cor = e.value['cor'] as Color;
                                        final pct = totalStatus > 0
                                            ? (valor / totalStatus * 100)
                                                .toStringAsFixed(0)
                                            : '0';
                                        return PieChartSectionData(
                                          value: valor.toDouble(),
                                          color: cor,
                                          radius: isTouched ? 70 : 55,
                                          title: '$pct%',
                                          titleStyle: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: dadosStatus.map((d) {
                                    final valor = d['valor'] as int;
                                    final cor = d['cor'] as Color;
                                    final label = d['label'] as String;
                                    return Padding(
                                      padding:
                                          const EdgeInsets.symmetric(vertical: 4),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 12,
                                            height: 12,
                                            decoration: BoxDecoration(
                                              color: cor,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              label,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: isDark
                                                    ? Colors.white70
                                                    : Colors.grey[700],
                                              ),
                                            ),
                                          ),
                                          Text(
                                            '$valor',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: cor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],
                          ),
                  ),

                  const SizedBox(height: 24),

                  // Ranking de bairros
                  _sectionTitle(
                      'Ranking de Bairros', Icons.emoji_events, isDark),
                  const SizedBox(height: 12),
                  _cardContainer(
                    isDark,
                    child: topBairros.isEmpty
                        ? const Center(child: Text('Sem dados'))
                        : Column(
                            children: topBairros.asMap().entries.map((e) {
                              final index = e.key;
                              final bairro = e.value.key;
                              final count = e.value.value;
                              final maxCount = topBairros.first.value;
                              final pct = maxCount > 0
                                  ? count / maxCount
                                  : 0.0;

                              final medalColors = [
                                Colors.amber,
                                Colors.grey[400]!,
                                Colors.brown[300]!,
                                const Color(0xFF1565C0),
                                const Color(0xFF1565C0),
                              ];

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: Row(
                                  children: [
                                    // Posição
                                    Container(
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        color: medalColors[index]
                                            .withOpacity(0.15),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: Text(
                                          '${index + 1}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: medalColors[index],
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    // Bairro e barra
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                bairro,
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w600,
                                                  color: isDark
                                                      ? Colors.white
                                                      : Colors.black87,
                                                ),
                                              ),
                                              Text(
                                                '$count chamado${count > 1 ? 's' : ''}',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: isDark
                                                      ? Colors.white54
                                                      : Colors.grey[500],
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 5),
                                          TweenAnimationBuilder<double>(
                                            tween: Tween(begin: 0, end: pct),
                                            duration: Duration(
                                                milliseconds: 600 + index * 100),
                                            curve: Curves.easeOutCubic,
                                            builder: (_, value, __) =>
                                                LinearProgressIndicator(
                                              value: value,
                                              minHeight: 6,
                                              backgroundColor: isDark
                                                  ? Colors.white12
                                                  : Colors.grey[200],
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                      medalColors[index]),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                  ),

                  const SizedBox(height: 24),

                  // Gráfico de barras — categorias
                  _sectionTitle(
                      'Chamados por Categoria', Icons.bar_chart, isDark),
                  const SizedBox(height: 12),
                  _cardContainer(
                    isDark,
                    child: contagemCategorias.isEmpty
                        ? const Center(child: Text('Sem dados'))
                        : SizedBox(
                            height: 200,
                            child: BarChart(
                              BarChartData(
                                alignment: BarChartAlignment.spaceAround,
                                maxY: (contagemCategorias.values.isEmpty
                                        ? 1
                                        : contagemCategorias.values.reduce(
                                                (a, b) => a > b ? a : b) +
                                            1)
                                    .toDouble(),
                                barTouchData: BarTouchData(enabled: true),
                                titlesData: FlTitlesData(
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 24,
                                      getTitlesWidget: (value, _) => Text(
                                        value.toInt().toString(),
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: isDark
                                              ? Colors.white38
                                              : Colors.grey[500],
                                        ),
                                      ),
                                    ),
                                  ),
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 36,
                                      getTitlesWidget: (value, _) {
                                        final cats =
                                            contagemCategorias.keys.toList();
                                        final idx = value.toInt();
                                        if (idx < 0 || idx >= cats.length) {
                                          return const SizedBox.shrink();
                                        }
                                        final label = cats[idx].length > 6
                                            ? cats[idx].substring(0, 6)
                                            : cats[idx];
                                        return Padding(
                                          padding:
                                              const EdgeInsets.only(top: 6),
                                          child: Text(
                                            label,
                                            style: TextStyle(
                                              fontSize: 9,
                                              color: isDark
                                                  ? Colors.white54
                                                  : Colors.grey[600],
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  rightTitles: const AxisTitles(
                                      sideTitles:
                                          SideTitles(showTitles: false)),
                                  topTitles: const AxisTitles(
                                      sideTitles:
                                          SideTitles(showTitles: false)),
                                ),
                                gridData: FlGridData(
                                  show: true,
                                  drawVerticalLine: false,
                                  getDrawingHorizontalLine: (_) => FlLine(
                                    color: isDark
                                        ? Colors.white12
                                        : Colors.grey.shade200,
                                    strokeWidth: 1,
                                  ),
                                ),
                                borderData: FlBorderData(show: false),
                                barGroups: contagemCategorias.entries
                                    .toList()
                                    .asMap()
                                    .entries
                                    .map((e) {
                                  final idx = e.key;
                                  final count = e.value.value;
                                  final cat = e.value.key;
                                  return BarChartGroupData(
                                    x: idx,
                                    barRods: [
                                      BarChartRodData(
                                        toY: count.toDouble(),
                                        color: corPrioridade(
                                          cat == 'Trânsito'
                                              ? 'Alta'
                                              : cat == 'Iluminação'
                                                  ? 'Média'
                                                  : cat == 'Saneamento'
                                                      ? 'Baixa'
                                                      : cat == 'Segurança'
                                                          ? 'Crítica'
                                                          : cat ==
                                                                  'Limpeza Urbana'
                                                              ? 'Alta'
                                                              : 'Média',
                                        ),
                                        width: 18,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon, bool isDark) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF1565C0)),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : const Color(0xFF1A1A2E),
          ),
        ),
      ],
    );
  }

  Widget _cardContainer(bool isDark, {required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E2E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}