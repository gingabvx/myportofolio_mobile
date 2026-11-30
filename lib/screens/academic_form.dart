import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/academic.dart';
import 'package:myportofolio_mobile/screens/academic_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class AcademicFormPage extends StatefulWidget {
  const AcademicFormPage({super.key});

  @override
  State<AcademicFormPage> createState() => _AcademicFormPageState();
}

class _AcademicFormPageState extends State<AcademicFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _institutionController = TextEditingController();
  final _startYearController = TextEditingController();
  final _endYearController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _logoUrlController = TextEditingController();
  final _orderController = TextEditingController();

  bool _isOngoing = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _institutionController.dispose();
    _startYearController.dispose();
    _endYearController.dispose();
    _descriptionController.dispose();
    _logoUrlController.dispose();
    _orderController.dispose();
    super.dispose();
  }

  InputDecoration _decoration(
    String label, {
    String? hint,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(5.0)),
    );
  }

  Future<void> _pickYear(TextEditingController controller) async {
    final now = DateTime.now();
    final initialYear = int.tryParse(controller.text) ?? now.year;

    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(initialYear),
      firstDate: DateTime(1970),
      lastDate: DateTime(now.year + 10),
      initialDatePickerMode: DatePickerMode.year,
    );

    if (picked == null || !mounted) return;
    setState(() {
      controller.text = picked.year.toString();
    });
  }

  String? _validateInstitution(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Nama institusi tidak boleh kosong!';
    }
    if (text.length < 3) {
      return 'Nama institusi minimal 3 karakter!';
    }
    if (text.length > 100) {
      return 'Nama institusi maksimal 100 karakter!';
    }
    return null;
  }

  String? _validateStartYear(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Tahun mulai wajib dipilih!';
    }
    return null;
  }

  String? _validateEndYear(String? value) {
    if (_isOngoing) return null;

    if (value == null || value.trim().isEmpty) {
      return "Tahun selesai wajib dipilih atau aktifkan 'Masih berlangsung'!";
    }
    final start = int.tryParse(_startYearController.text);
    final end = int.tryParse(value);
    if (start != null && end != null && end < start) {
      return 'Tahun selesai tidak boleh lebih awal dari tahun mulai!';
    }
    return null;
  }

  String? _validateDescription(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Deskripsi tidak boleh kosong!';
    }
    if (text.length < 10) {
      return 'Deskripsi minimal 10 karakter!';
    }
    if (text.length > 500) {
      return 'Deskripsi maksimal 500 karakter!';
    }
    return null;
  }

  String? _validateLogoUrl(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;

    final uri = Uri.tryParse(text);
    final isValid =
        uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
    if (!isValid) {
      return 'URL logo harus diawali http:// atau https:// dan valid!';
    }
    return null;
  }

  String? _validateOrder(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Urutan tidak boleh kosong!';
    }
    final order = int.tryParse(text);
    if (order == null) {
      return 'Urutan harus berupa angka bulat!';
    }
    if (order < 0 || order > 999) {
      return 'Urutan harus antara 0 sampai 999!';
    }
    return null;
  }

  void _resetForm() {
    _formKey.currentState!.reset();
    setState(() {
      _isOngoing = false;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!await ensureLoggedIn(context) || !mounted) return;
    final token = context.read<AuthState>().token;
    if (token == null) return;

    final institution = _institutionController.text.trim();
    final period =
        '${_startYearController.text} - ${_isOngoing ? 'Present' : _endYearController.text}';
    final description = _descriptionController.text.trim();
    final logoUrl = _logoUrlController.text.trim();
    final order = int.parse(_orderController.text.trim());

    setState(() => _isSubmitting = true);
    try {
      await context.read<ApiClient>().createAcademic(
        Academic(
          institution: institution,
          period: period,
          description: description,
          image: logoUrl.isEmpty ? null : logoUrl,
          order: order,
        ),
        token: token,
      );
      if (!mounted) return;
      final viewList = await _showSuccessDialog(
        institution: institution,
        period: period,
        description: description,
        logoUrl: logoUrl,
        order: order,
      );
      if (!mounted) return;
      if (viewList ?? false) {
        // A fresh list screen fetches again, so the new entry shows up.
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AcademicListScreen()),
        );
      } else {
        _resetForm();
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.statusCode == 401) {
        await context.read<AuthState>().logout();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Session expired. Please log in again.'),
          ),
        );
        await ensureLoggedIn(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Could not save academic record (HTTP ${error.statusCode}): '
              '${error.message}',
            ),
          ),
        );
      }
    } on http.ClientException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cannot reach the server. Please try again.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  /// Returns `true` when the user chooses to open the academic list.
  Future<bool?> _showSuccessDialog({
    required String institution,
    required String period,
    required String description,
    required String logoUrl,
    required int order,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Data akademik berhasil ditambahkan!'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Institusi: $institution'),
                const SizedBox(height: 8),
                Text('Periode: $period'),
                const SizedBox(height: 8),
                Text('Deskripsi: $description'),
                const SizedBox(height: 8),
                Text('URL Logo: ${logoUrl.isEmpty ? '-' : logoUrl}'),
                const SizedBox(height: 8),
                Text('Urutan: $order'),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Tutup'),
              onPressed: () => Navigator.pop(context, false),
            ),
            TextButton(
              child: const Text('Lihat Daftar'),
              onPressed: () => Navigator.pop(context, true),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Academic Form'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // === Institution / School Name ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: _institutionController,
                  decoration: _decoration(
                    'Nama Institusi / Sekolah',
                    hint: 'Contoh: Universitas Indonesia',
                  ),
                  validator: _validateInstitution,
                ),
              ),

              // === Start Year ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: _startYearController,
                  readOnly: true,
                  onTap: () => _pickYear(_startYearController),
                  decoration: _decoration(
                    'Tahun Mulai',
                    hint: 'Pilih tahun mulai',
                    suffixIcon: const Icon(Icons.calendar_today),
                  ),
                  validator: _validateStartYear,
                ),
              ),

              // === Ongoing Switch ===
              SwitchListTile(
                title: const Text('Masih berlangsung (Present)'),
                value: _isOngoing,
                onChanged: (bool value) {
                  setState(() {
                    _isOngoing = value;
                    if (value) _endYearController.clear();
                  });
                },
              ),

              // === End Year ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  key: ValueKey(_isOngoing),
                  controller: _endYearController,
                  readOnly: true,
                  enabled: !_isOngoing,
                  onTap: () => _pickYear(_endYearController),
                  decoration: _decoration(
                    'Tahun Selesai',
                    hint: _isOngoing ? 'Present' : 'Pilih tahun selesai',
                    suffixIcon: const Icon(Icons.calendar_today),
                  ),
                  validator: _validateEndYear,
                ),
              ),

              // === Description ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: _descriptionController,
                  maxLines: 5,
                  decoration: _decoration(
                    'Deskripsi',
                    hint: 'Contoh: Program Sarjana Ilmu Komputer',
                  ),
                  validator: _validateDescription,
                ),
              ),

              // === Logo URL (opsional) ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: _logoUrlController,
                  keyboardType: TextInputType.url,
                  decoration: _decoration(
                    'URL Logo / Gambar (opsional)',
                    hint: 'https://contoh.com/logo.png',
                  ),
                  validator: _validateLogoUrl,
                ),
              ),

              // === Order ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: _orderController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: _decoration(
                    'Urutan',
                    hint: 'Angka 0 - 999 (semakin kecil tampil lebih dulu)',
                  ),
                  validator: _validateOrder,
                ),
              ),

              // === Tombol Simpan ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: _isSubmitting ? null : _submit,
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Simpan'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
