import 'package:flutter/material.dart';
import '../services/cloud_render_service.dart';

class CloudStudioScreen extends StatefulWidget {
  const CloudStudioScreen({super.key});

  @override
  State<CloudStudioScreen> createState() => _CloudStudioScreenState();
}

class _CloudStudioScreenState extends State<CloudStudioScreen> {
  final _ownerCtrl = TextEditingController(text: 'Zakaria8888');
  final _repoCtrl = TextEditingController(text: 'PitchPulse-FC');
  final _tokenCtrl = TextEditingController();
  final _textCtrl = TextEditingController();
  int _duration = 30;
  bool _loading = false;
  String? _status;

  static const _bg = Color(0xFF0B0A08);
  static const _card = Color(0xFF16130E);
  static const _gold = Color(0xFFD4A84F);

  Future<void> _trigger() async {
    final token = _tokenCtrl.text.trim();
    final text = _textCtrl.text.trim();
    if (token.isEmpty || text.isEmpty) {
      setState(() => _status = 'أدخل GitHub Token والنص أولاً');
      return;
    }

    setState(() {
      _loading = true;
      _status = 'جاري إرسال طلب المونتاج (30s) إلى GitHub Actions...';
    });

    final service = CloudRenderService(
      owner: _ownerCtrl.text.trim(),
      repo: _repoCtrl.text.trim(),
    );

    try {
      final ok = await service.triggerRender30s(
        githubToken: token,
        text: text,
        durationSeconds: _duration,
      );
      setState(() {
        _status = ok
            ? 'تم إرسال المهمة بنجاح! تابع Artifact: pitchpulse-reel-30s'
            : 'فشل الإرسال — تحقق من صلاحية Token (Actions write)';
      });
    } catch (e) {
      setState(() => _status = 'خطأ: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _ownerCtrl.dispose();
    _repoCtrl.dispose();
    _tokenCtrl.dispose();
    _textCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: _bg,
          foregroundColor: _gold,
          title: const Text('استوديو الكلاود (30 ثانية)'),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _field(_ownerCtrl, 'اسم المالك (Owner)'),
            const SizedBox(height: 10),
            _field(_repoCtrl, 'اسم المستودع (Repo)'),
            const SizedBox(height: 10),
            _field(_tokenCtrl, 'GitHub Token', obscure: true),
            const SizedBox(height: 10),
            _field(_textCtrl, 'النص أو الأبيات (حتى 30 ثانية)', maxLines: 5),
            const SizedBox(height: 14),
            Row(
              children: [
                const Text('المدة:', style: TextStyle(color: Colors.white70)),
                Expanded(
                  child: Slider(
                    value: _duration.toDouble(),
                    min: 5,
                    max: 30,
                    divisions: 25,
                    activeColor: _gold,
                    label: '$_duration ثانية',
                    onChanged: (v) => setState(() => _duration = v.round()),
                  ),
                ),
                Text('$_duration ث', style: const TextStyle(color: _gold)),
              ],
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _gold,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: _loading ? null : _trigger,
              child: Text(_loading ? 'جاري الإرسال...' : 'تشغيل مونتاج الكلاود'),
            ),
            if (_status != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _gold.withValues(alpha: 0.35)),
                ),
                child: Text(_status!, style: const TextStyle(color: Colors.white)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController c,
    String label, {
    int maxLines = 1,
    bool obscure = false,
  }) {
    return TextField(
      controller: c,
      maxLines: maxLines,
      obscureText: obscure,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: _gold),
        filled: true,
        fillColor: _card,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _gold.withValues(alpha: 0.25)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _gold),
        ),
      ),
    );
  }
}
