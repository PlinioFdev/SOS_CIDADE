import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/chamado_provider.dart';
import '../widgets/chamado_card.dart';
import 'cadastro_screen.dart';
import 'estatisticas_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  final _buscaController = TextEditingController();
  late AnimationController _headerController;
  late Animation<double> _headerFade;
  late Animation<Offset> _headerSlide;

  @override
  void initState() {
    super.initState();
    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _headerFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _headerController, curve: Curves.easeOut),
    );
    _headerSlide =
        Tween<Offset>(begin: const Offset(0, -0.2), end: Offset.zero).animate(
      CurvedAnimation(parent: _headerController, curve: Curves.easeOut),
    );
    _headerController.forward();
    Future.microtask(() => context.read<ChamadoProvider>().carregar());
  }

  @override
  void dispose() {
    _buscaController.dispose();
    _headerController.dispose();
    super.dispose();
  }

  void _abrirCadastro({chamado}) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, anim, __) => CadastroScreen(chamado: chamado),
        transitionsBuilder: (_, anim, __, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  void _confirmarDelete(BuildContext context, int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red),
            SizedBox(width: 8),
            Text('Deletar Chamado'),
          ],
        ),
        content: const Text('Tem certeza que deseja deletar este chamado?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              context.read<ChamadoProvider>().deletar(id);
              Navigator.pop(context);
            },
            child: const Text('Deletar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChamadoProvider>();
    final chamados = provider.chamados;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F0F1A) : const Color(0xFFF4F6FA),
      body: SafeArea(
        child: Column(
          children: [
            // Header animado
            SlideTransition(
              position: _headerSlide,
              child: FadeTransition(
                opacity: _headerFade,
                child: _buildHeader(context, provider, isDark),
              ),
            ),

            // Alerta críticos
            if (provider.alertaCriticos)
              _buildAlertaBanner(provider),

            // Cards de stats
            _buildStatsRow(provider, isDark),

            // Busca e filtro
            _buildBuscaFiltro(context, provider, isDark),

            // Lista
            Expanded(
              child: chamados.isEmpty
                  ? _buildEmpty(isDark)
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 100),
                      itemCount: chamados.length,
                      itemBuilder: (context, index) {
                        final chamado = chamados[index];
                        return ChamadoCard(
                          chamado: chamado,
                          onTap: () => _abrirCadastro(chamado: chamado),
                          onDelete: () =>
                              _confirmarDelete(context, chamado.id!),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: _buildFAB(context, isDark),
    );
  }

  Widget _buildHeader(
      BuildContext context, ChamadoProvider provider, bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1565C0) : const Color(0xFF1565C0),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '🚨 SOS Cidade',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    _dataHoraAtual(),
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${provider.totalChamados} chamados',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
IconButton(
  icon: const Icon(Icons.bar_chart, color: Colors.white),
  onPressed: () => Navigator.push(
    context,
    PageRouteBuilder(
      pageBuilder: (_, anim, __) => EstatisticasScreen(),
      transitionsBuilder: (_, anim, __, child) => SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
        child: child,
      ),
      transitionDuration: const Duration(milliseconds: 400),
    ),
  ),
),
IconButton(
  icon: Icon(
    provider.darkMode ? Icons.light_mode : Icons.dark_mode,
    color: Colors.white,
  ),
  onPressed: () =>
      context.read<ChamadoProvider>().toggleDarkMode(),
),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAlertaBanner(ChamadoProvider provider) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 500),
      builder: (_, value, child) => Opacity(
        opacity: value,
        child: child,
      ),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: Row(
          children: [
            const Icon(Icons.warning_amber_rounded,
                color: Colors.red, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${provider.criticos} chamados críticos ativos!',
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsRow(ChamadoProvider provider, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          _animatedStatCard('Abertos', provider.abertos, Colors.blue, Icons.folder_open, isDark),
          const SizedBox(width: 8),
          _animatedStatCard('Andamento', provider.emAndamento, Colors.orange, Icons.pending_actions, isDark),
          const SizedBox(width: 8),
          _animatedStatCard('Concluídos', provider.concluidos, Colors.green, Icons.check_circle_outline, isDark),
          const SizedBox(width: 8),
          _animatedStatCard('Críticos', provider.criticos, Colors.red, Icons.bolt, isDark),
        ],
      ),
    );
  }

  Widget _animatedStatCard(
      String label, int valor, Color cor, IconData icon, bool isDark) {
    return Expanded(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutBack,
        builder: (_, v, child) => Transform.scale(scale: v, child: child),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E2E) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: cor.withOpacity(0.2)),
            boxShadow: [
              BoxShadow(
                color: cor.withOpacity(0.08),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: [
              Icon(icon, color: cor, size: 20),
              const SizedBox(height: 4),
              Text(
                '$valor',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: cor,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: isDark ? Colors.white54 : Colors.grey[500],
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBuscaFiltro(
      BuildContext context, ChamadoProvider provider, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E1E2E) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _buscaController,
                decoration: InputDecoration(
                  hintText: 'Buscar chamado...',
                  hintStyle: TextStyle(
                    color: isDark ? Colors.white38 : Colors.grey[400],
                    fontSize: 14,
                  ),
                  prefixIcon: Icon(Icons.search,
                      color: isDark ? Colors.white38 : Colors.grey[400]),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onChanged: (v) =>
                    context.read<ChamadoProvider>().setFiltroBusca(v),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E2E) : Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: PopupMenuButton<String>(
              icon: Icon(Icons.tune,
                  color: isDark ? Colors.white60 : Colors.grey[600]),
              tooltip: 'Filtrar por bairro',
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              onSelected: (v) =>
                  context.read<ChamadoProvider>().setFiltroBairro(v),
              itemBuilder: (_) => [
                const PopupMenuItem(
                    value: '', child: Text('Todos os bairros')),
                ...provider.bairros.map(
                  (b) => PopupMenuItem(value: b, child: Text(b)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty(bool isDark) {
    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 600),
        builder: (_, v, child) => Opacity(opacity: v, child: child),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined,
                size: 72,
                color: isDark ? Colors.white24 : Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'Nenhum chamado encontrado',
              style: TextStyle(
                color: isDark ? Colors.white38 : Colors.grey[400],
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Toque em + para registrar um novo chamado',
              style: TextStyle(
                color: isDark ? Colors.white24 : Colors.grey[300],
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAB(BuildContext context, bool isDark) {
    return FloatingActionButton.extended(
      onPressed: () => _abrirCadastro(),
      icon: const Icon(Icons.add, color: Colors.white),
      label: const Text(
        'Novo Chamado',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
      backgroundColor: const Color(0xFF1565C0),
      elevation: 6,
    );
  }

  String _dataHoraAtual() {
    final now = DateTime.now();
    return '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}  '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }
}