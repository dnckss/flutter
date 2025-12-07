import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/plan.dart';
import '../providers/plan_providers.dart';
import '../utils/date_utils.dart';

/// 계획 생성/수정 화면
class PlanEditScreen extends ConsumerStatefulWidget {
  final Plan? plan;
  final DateTime? initialDate;

  const PlanEditScreen({
    super.key,
    this.plan,
    this.initialDate,
  });

  @override
  ConsumerState<PlanEditScreen> createState() => _PlanEditScreenState();
}

class _PlanEditScreenState extends ConsumerState<PlanEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _subjectController;
  late TextEditingController _targetTimeController;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.plan?.title ?? '');
    _subjectController = TextEditingController(text: widget.plan?.subject ?? '');
    _targetTimeController = TextEditingController(
      text: widget.plan?.targetTime.toString() ?? '25',
    );
    _selectedDate = widget.plan?.date ?? widget.initialDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subjectController.dispose();
    _targetTimeController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final planNotifier = ref.read(planNotifierProvider.notifier);
    final plan = Plan(
      id: widget.plan?.id ?? const Uuid().v4(),
      title: _titleController.text.trim(),
      subject: _subjectController.text.trim(),
      date: _selectedDate,
      targetTime: int.tryParse(_targetTimeController.text) ?? 0,
      actualTime: widget.plan?.actualTime ?? 0,
    );

    try {
      if (widget.plan == null) {
        await planNotifier.createPlan(plan);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('계획이 생성되었습니다')),
        );
      } else {
        await planNotifier.updatePlan(plan);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('계획이 수정되었습니다')),
        );
      }
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('저장 실패: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.plan == null ? '새 계획' : '계획 수정'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: '제목',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return '제목을 입력해주세요';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _subjectController,
              decoration: const InputDecoration(
                labelText: '과목',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return '과목을 입력해주세요';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _selectDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: '날짜',
                  border: OutlineInputBorder(),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(PlannerDateUtils.formatDate(_selectedDate)),
                    const Icon(Icons.calendar_today),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _targetTimeController,
              decoration: const InputDecoration(
                labelText: '목표 시간 (분)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return '목표 시간을 입력해주세요';
                }
                final time = int.tryParse(value);
                if (time == null || time < 0) {
                  return '올바른 시간을 입력해주세요';
                }
                return null;
              },
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(widget.plan == null ? '생성' : '수정'),
            ),
          ],
        ),
      ),
    );
  }
}

