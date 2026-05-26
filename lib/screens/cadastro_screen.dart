import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/chamado.dart';
import '../providers/chamado_provider.dart';
import '../utils/constants.dart';

class CadastroScreen extends StatefulWidget {
  final Chamado? chamado;
  const CadastroScreen({super.key, this.chamado});

  @override
  State<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _tituloController = TextEditingController();
  final _descricaoController = TextEditingController();
  final _bairroController = TextEditingController();
  final _responsavelController = TextEditingController();

  String _categoria = categorias.first;
  String _prioridade = prioridades.first;
  String _status = statusList.first;
  bool _salvando = false;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  bool get _editando => widget.chamado != null;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );
    _slideAnim =
        Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );
    _animController.forward();

    if (_editando) {
      final c = widget.chamado!;
      _tituloController.text = c.titulo;
      _descricaoController.text = c.descricao;
      _bairroController.text = c.bairro;
      _responsavelController.text = c.responsavel;
      _categoria = c.categoria;
      _prioridade = c.prioridade;
      _status = c.status;
    }
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _descricaoController.dispose();
    _bairroController.dispose();
    _responsavelController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _salvando = true);

    final provider = context.read<ChamadoProvider>();
    final chamado = Chamado(
      id: widget.chamado?.id,
      titulo: _tituloController.text.trim(),
      descricao: _descricaoController.text.trim(),
      categoria: _categoria,
      prioridade: _prioridade,
      bairro: _bairroController.text.trim(),
      responsavel: _responsavelController.text.trim(),
      status: _status,
      dataCriacao: widget.chamado?.dataCriacao ?? DateTime.now(),
    );

    String? erro;
    if (_editando) {
      erro = await provider.atualizar(chamado);
    } else {
      erro = await provider.adicionar(chamado);
    }

    setState(() => _salvando = false);
    if (!mounted) return;

    if (erro != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(child: Text(erro)),
            ],
          ),
          backgroundColor: Colors.red[700],
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } else {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_outline, color: Colors.white),
              const SizedBox(width: 8),
              Text(_editando ? 'Chamado atualizado!' : 'Chamado registrado!'),
            ],
          ),
          backgroundColor: Colors.green[700],
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF0F0F1A) : const Color(0xFFF4F6FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          _editando ? 'Editar Chamado' : 'Novo Chamado',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SlideTransition(
          position: _slideAnim,
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Seção: Informações básicas
                _sectionLabel('Informações Básicas', Icons.info_outline, isDark),
                const SizedBox(height: 12),
                _buildField(
                  controller: _tituloController,
                  label: 'Título',
                  icon: Icons.title,
                  isDark: isDark,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Título obrigatório';
                    if (v.trim().length < 5) return 'Título muito curto';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                _buildField(
                  controller: _descricaoController,
                  label: 'Descrição',
                  icon: Icons.description,
                  isDark: isDark,
                  maxLines: 3,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Descrição obrigatória';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                _buildField(
                  controller: _bairroController,
                  label: 'Bairro',
                  icon: Icons.location_on,
                  isDark: isDark,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Bairro obrigatório';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                _buildField(
                  controller: _responsavelController,
                  label: 'Responsável',
                  icon: Icons.person,
                  isDark: isDark,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Responsável obrigatório';
                    return null;
                  },
                ),

                const SizedBox(height: 24),
                _sectionLabel('Classificação', Icons.tune, isDark),
                const SizedBox(height: 12),

                // Categoria
                _buildDropdown(
                  label: 'Categoria',
                  icon: Icons.category,
                  value: _categoria,
                  items: categorias,
                  isDark: isDark,
                  onChanged: (v) => setState(() => _categoria = v!),
                ),
                const SizedBox(height: 12),

                // Prioridade com cores
                _buildPrioridadeSelector(isDark),
                const SizedBox(height: 12),

                // Status
                _buildDropdown(
                  label: 'Status',
                  icon: Icons.info,
                  value: _status,
                  items: statusList,
                  isDark: isDark,
                  onChanged: (v) => setState(() => _status = v!),
                ),

                const SizedBox(height: 32),

                // Botão salvar
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _salvando ? null : _salvar,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1565C0),
                      foregroundColor: Colors.white,
                      elevation: _salvando ? 0 : 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _salvando
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.save_rounded, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                _editando ? 'Atualizar Chamado' : 'Registrar Chamado',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String label, IconData icon, bool isDark) {
    return Row(
      children: [
        Icon(icon,
            size: 16,
            color: isDark ? Colors.white54 : const Color(0xFF1565C0)),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white54 : const Color(0xFF1565C0),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Divider(
            color: isDark
                ? Colors.white12
                : const Color(0xFF1565C0).withOpacity(0.15),
          ),
        ),
      ],
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool isDark,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validator,
      style: TextStyle(color: isDark ? Colors.white : Colors.black87),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon,
            color: isDark ? Colors.white38 : const Color(0xFF1565C0)),
        filled: true,
        fillColor: isDark ? const Color(0xFF1E1E2E) : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: isDark ? Colors.white12 : Colors.grey.shade200,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF1565C0), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.red),
        ),
        labelStyle: TextStyle(
          color: isDark ? Colors.white38 : Colors.grey[500],
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required IconData icon,
    required String value,
    required List<String> items,
    required bool isDark,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      onChanged: onChanged,
      dropdownColor: isDark ? const Color(0xFF1E1E2E) : Colors.white,
      style: TextStyle(
        color: isDark ? Colors.white : Colors.black87,
        fontSize: 15,
      ),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon,
            color: isDark ? Colors.white38 : const Color(0xFF1565C0)),
        filled: true,
        fillColor: isDark ? const Color(0xFF1E1E2E) : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: isDark ? Colors.white12 : Colors.grey.shade200,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF1565C0), width: 2),
        ),
        labelStyle:
            TextStyle(color: isDark ? Colors.white38 : Colors.grey[500]),
      ),
      items: items
          .map((i) => DropdownMenuItem(value: i, child: Text(i)))
          .toList(),
    );
  }

  Widget _buildPrioridadeSelector(bool isDark) {
    final cores = {
      'Baixa': Colors.green,
      'Média': Colors.amber,
      'Alta': Colors.orange,
      'Crítica': Colors.red,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Prioridade',
          style: TextStyle(
            fontSize: 13,
            color: isDark ? Colors.white38 : Colors.grey[500],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: prioridades.map((p) {
            final cor = cores[p]!;
            final selecionado = _prioridade == p;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _prioridade = p),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: selecionado
                        ? cor.withOpacity(0.15)
                        : isDark
                            ? const Color(0xFF1E1E2E)
                            : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selecionado ? cor : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.flag_rounded,
                          color: selecionado ? cor : Colors.grey,
                          size: 20),
                      const SizedBox(height: 4),
                      Text(
                        p,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: selecionado
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: selecionado
                              ? cor
                              : isDark
                                  ? Colors.white38
                                  : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}