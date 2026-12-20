
import 'package:flutter/material.dart';

import '../../services/data_service.dart';
import '../../widgets/aurora_background.dart';
import '../../widgets/glass_card.dart';

class AddEpisodeScreen extends StatefulWidget {
  final String? episodeId;
  final Map<String, dynamic>? initialData;

  const AddEpisodeScreen({
    super.key,
    this.episodeId,
    this.initialData,
  });

  @override
  State<AddEpisodeScreen> createState() => _AddEpisodeScreenState();
}

class _AddEpisodeScreenState extends State<AddEpisodeScreen> {
  final DataService _dataService = DataService();

  final TextEditingController _notes = TextEditingController();
  final TextEditingController _duration = TextEditingController();

  double _severity = 5;
  final Set<String> _symptoms = {};
  final Set<String> _triggers = {};

  bool _saving = false;

  bool get _isEditing => widget.episodeId != null;

  final List<String> _symptomOptions = [
    'Throbbing pain',
    'Nausea',
    'Sensitivity to light',
    'Sensitivity to sound',
    'Aura',
    'Dizziness',
    'Fatigue',
  ];

  final List<String> _triggerOptions = [
    'Stress',
    'Poor sleep',
    'Skipped meal',
    'Dehydration',
    'Certain food',
    'Weather',
    'Screen time',
  ];

  @override
  void initState() {
    super.initState();

    final data = widget.initialData;

    if (data != null) {
      _severity = ((data['severity'] as num?) ?? 5).toDouble()
          .clamp(1.0, 10.0);

      _duration.text = (data['duration'] ?? '').toString();
      _notes.text = (data['notes'] ?? '').toString();

      final savedSymptoms = data['symptoms'];
      if (savedSymptoms is List) {
        _symptoms.addAll(savedSymptoms.whereType<String>());
      }

      final savedTriggers = data['triggers'];
      if (savedTriggers is List) {
        _triggers.addAll(savedTriggers.whereType<String>());
      }
    }
  }

  Future<void> _save() async {
    if (_saving) return;

    final duration = _duration.text.trim();

    if (duration.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter the migraine duration.'),
        ),
      );
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      final episodeData = <String, dynamic>{
        'severity': _severity.round(),
        'duration': duration,
        'symptoms': _symptoms.toList(),
        'triggers': _triggers.toList(),
        'notes': _notes.text.trim(),
      };

      if (_isEditing) {
        await _dataService.update(
          'episodes',
          widget.episodeId!,
          episodeData,
        );
      } else {
        await _dataService.add('episodes', {
          ...episodeData,
          'date': DateTime.now(),
        });
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Migraine entry updated successfully!'
                : 'Migraine entry saved successfully!',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e, stackTrace) {
      debugPrint('DIARY SAVE ERROR: $e');
      debugPrint('DIARY SAVE STACK TRACE: $stackTrace');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save entry: $e'),
          duration: const Duration(seconds: 8),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  Widget _chips(List<String> options, Set<String> selected) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: options.map((option) {
        return FilterChip(
          label: Text(option),
          selected: selected.contains(option),
          onSelected: _saving
              ? null
              : (value) {
                  setState(() {
                    if (value) {
                      selected.add(option);
                    } else {
                      selected.remove(option);
                    }
                  });
                },
        );
      }).toList(),
    );
  }

  @override
  void dispose() {
    _notes.dispose();
    _duration.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit migraine entry' : 'New migraine entry',
        ),
        backgroundColor: Colors.transparent,
      ),
      body: AuroraBackground(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'How intense was it?',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${_severity.round()} / 10',
                    style: const TextStyle(
                      color: Color(0xFFFF70B7),
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Slider(
                    value: _severity,
                    min: 1,
                    max: 10,
                    divisions: 9,
                    onChanged: _saving
                        ? null
                        : (value) {
                            setState(() {
                              _severity = value;
                            });
                          },
                  ),
                  TextField(
                    controller: _duration,
                    enabled: !_saving,
                    decoration: const InputDecoration(
                      labelText: 'Duration',
                      hintText: 'e.g. 2 hours',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Symptoms',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _chips(_symptomOptions, _symptoms),
                ],
              ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Possible triggers',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _chips(_triggerOptions, _triggers),
                ],
              ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: TextField(
                controller: _notes,
                enabled: !_saving,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Additional notes',
                  hintText: 'What else would you like to remember?',
                ),
              ),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: _saving
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          ),
                          SizedBox(width: 12),
                          Text('Saving entry...'),
                        ],
                      )
                    : Text(
                        _isEditing ? 'Update entry' : 'Save entry',
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
