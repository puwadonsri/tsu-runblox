import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/game_store.dart';
import '../utils/app_colors.dart';
import '../widgets/brand.dart';
import '../widgets/common.dart';
import 'character_setup_screen.dart';

/// หน้าเข้าสู่ระบบนิสิต (TSU Student Login) พร้อมโหมดผู้เยี่ยมชม
class LoginScreen extends StatefulWidget {
  final GameStore store;

  const LoginScreen({super.key, required this.store});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _studentId = TextEditingController();
  final _password = TextEditingController();

  bool _obscure = true;
  String? _faculty;
  String? _major;

  @override
  void dispose() {
    _studentId.dispose();
    _password.dispose();
    super.dispose();
  }

  String _yearLabel(String id) {
    final prefix = id.length >= 2 ? int.tryParse(id.substring(0, 2)) : null;
    return switch (prefix) {
      67 => 'ป.1',
      66 => 'ป.2',
      65 => 'ป.3',
      64 => 'ป.4',
      63 => 'ป.5',
      _ => 'นิสิต',
    };
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final id = _studentId.text.trim();
    widget.store.startSession(
      studentId: id,
      faculty: _faculty!,
      major: _major!,
      year: _yearLabel(id),
      guest: false,
    );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => CharacterSetupScreen(store: widget.store)),
    );
  }

  void _guest() {
    widget.store.startSession(
      studentId: '',
      faculty: 'ผู้เยี่ยมชม',
      major: 'โหมดทดลองเล่น',
      year: 'Guest',
      guest: true,
    );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => CharacterSetupScreen(store: widget.store)),
    );
  }

  void _forgotPassword() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('ลืมรหัสผ่าน?', style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800, fontSize: 17)),
        content: const Text(
          'ติดต่อกองพัฒนานิสิตหรือสำนักงานคณะเพื่อรีเซ็ตรหัสผ่าน\n\n'
          'หมายเหตุ: นี่คือระบบสาธิต ใช้รหัสนิสิต 10 หลัก และรหัสผ่านใดก็ได้ตั้งแต่ 4 ตัวอักษร',
          style: TextStyle(color: AppColors.muted, height: 1.5, fontSize: 13.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('เข้าใจแล้ว', style: TextStyle(color: AppColors.navy, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final faculties = widget.store.config.faculties;
    final majors = faculties.where((f) => f.name == _faculty).expand((f) => f.majors).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 285,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF2E8FE0), Color(0xFF58AEF0), Color(0xFF8ECFF8)],
                ),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(34)),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          IconButton(
                            tooltip: 'ย้อนกลับ',
                            onPressed: () => Navigator.maybePop(context),
                            icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: Colors.white),
                          ),
                          const Spacer(),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset('assets/images/tsu_seal.png', height: 60, semanticLabel: 'ตรามหาวิทยาลัยทักษิณ'),
                          const SizedBox(width: 12),
                          const RunBloxLogo(width: 180, onDark: true, showTsu: true),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'เข้าสู่ระบบนิสิต ม.ทักษิณ',
                        style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '(TSU STUDENT LOGIN)',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                          color: Colors.white.withValues(alpha: .9),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(color: const Color(0x1F003070), blurRadius: 26, offset: const Offset(0, 10)),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TextFormField(
                                controller: _studentId,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(10),
                                ],
                                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.ink),
                                decoration: _decoration('รหัสนิสิต (Student ID)', 'เช่น 65xxxxxxxx'),
                                validator: (v) => (v ?? '').trim().length == 10 ? null : 'กรุณากรอกรหัสนิสิต 10 หลัก',
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _password,
                                obscureText: _obscure,
                                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.ink),
                                decoration: _decoration('รหัสผ่าน (Password)', '••••••••').copyWith(
                                  suffixIcon: IconButton(
                                    tooltip: _obscure ? 'แสดงรหัสผ่าน' : 'ซ่อนรหัสผ่าน',
                                    onPressed: () => setState(() => _obscure = !_obscure),
                                    icon: Icon(
                                      _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                      size: 20,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                ),
                                validator: (v) => (v ?? '').length >= 4 ? null : 'รหัสผ่านอย่างน้อย 4 ตัวอักษร',
                              ),
                              const SizedBox(height: 14),
                              DropdownButtonFormField<String>(
                                key: ValueKey('faculty-${_faculty ?? ''}'),
                                initialValue: _faculty,
                                isExpanded: true,
                                dropdownColor: Colors.white,
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.ink),
                                decoration: _decoration('คณะ (Faculty)', 'เลือกคณะ'),
                                items: [
                                  for (final f in faculties)
                                    DropdownMenuItem(
                                      value: f.name,
                                      child: Text(f.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                                    ),
                                ],
                                onChanged: (v) => setState(() {
                                  _faculty = v;
                                  _major = null;
                                }),
                                validator: (v) => v == null ? 'กรุณาเลือกคณะ' : null,
                              ),
                              const SizedBox(height: 14),
                              DropdownButtonFormField<String>(
                                key: ValueKey('major-${_faculty ?? ''}-${_major ?? ''}'),
                                initialValue: _major,
                                isExpanded: true,
                                dropdownColor: Colors.white,
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.ink),
                                decoration: _decoration('สาขาวิชา (Major)', 'เลือกสาขาวิชา'),
                                items: [
                                  for (final m in majors)
                                    DropdownMenuItem(
                                      value: m,
                                      child: Text(m, maxLines: 1, overflow: TextOverflow.ellipsis),
                                    ),
                                ],
                                onChanged: (v) => setState(() => _major = v),
                                validator: (v) => v == null ? 'กรุณาเลือกสาขาวิชา' : null,
                              ),
                              const SizedBox(height: 20),
                              GoldButton(
                                label: 'เข้าสู่เกม',
                                sublabel: 'LOGIN TO GAME',
                                height: 56,
                                onPressed: _submit,
                              ),
                              const SizedBox(height: 6),
                              TextButton(
                                onPressed: _forgotPassword,
                                child: const Text(
                                  'ลืมรหัสผ่าน?',
                                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.muted),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Center(
                                child: TextButton.icon(
                                  onPressed: _guest,
                                  icon: const Icon(Icons.person_outline_rounded, size: 18, color: AppColors.navy),
                                  label: const Text(
                                    'เข้าสู่ระบบฐานะผู้เยี่ยมชม (Guest Mode)',
                                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.navy),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                        decoration: BoxDecoration(
                          color: AppColors.orange.withValues(alpha: .12),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.orange.withValues(alpha: .45)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.science_rounded, size: 17, color: AppColors.orange),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'DEMO · ยังไม่เชื่อมระบบ TSU จริง กรอกรหัสนิสิต 10 หลัก และรหัสผ่านใดก็ได้ 4 ตัวขึ้นไป (ไม่มีการจัดเก็บรหัสผ่าน)',
                                style: TextStyle(fontSize: 11, height: 1.35, fontWeight: FontWeight.w600, color: AppColors.muted),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _decoration(String label, String hint) {
    OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color, width: width),
    );

    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: const Color(0xFFF4F7FC),
      labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navy),
      floatingLabelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navy),
      hintStyle: TextStyle(fontSize: 14, color: AppColors.muted.withValues(alpha: .55)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      border: border(AppColors.line),
      enabledBorder: border(AppColors.line),
      focusedBorder: border(AppColors.sky, 1.6),
      errorBorder: border(AppColors.red),
      focusedErrorBorder: border(AppColors.red, 1.6),
      errorStyle: const TextStyle(fontSize: 11.5),
    );
  }
}
