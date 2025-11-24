import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/emotion_viewmodel.dart';
import '../../viewmodels/child_viewmodel.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/storage_service.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_button.dart';
import 'package:intl/intl.dart';

class EmotionPickerScreen extends StatefulWidget {
  const EmotionPickerScreen({super.key});

  @override
  State<EmotionPickerScreen> createState() => _EmotionPickerScreenState();
}

class _EmotionPickerScreenState extends State<EmotionPickerScreen>
    with TickerProviderStateMixin {
  final StorageService _storageService = StorageService();
  String? _selectedMood;
  final _noteController = TextEditingController();
  late AnimationController _scaleController;
  int? _selectedChildId;

  final List<Map<String, dynamic>> _emotions = [
    {
      'value': 'happy',
      'label': 'Vui vẻ',
      'icon': Icons.sentiment_very_satisfied,
      'color': AppColors.moodHappy,
      'emoji': '😊',
    },
    {
      'value': 'calm',
      'label': 'Bình tĩnh',
      'icon': Icons.sentiment_neutral,
      'color': AppColors.moodCalm,
      'emoji': '😐',
    },
    {
      'value': 'sad',
      'label': 'Buồn',
      'icon': Icons.sentiment_very_dissatisfied,
      'color': AppColors.moodSad,
      'emoji': '😢',
    },
    {
      'value': 'angry',
      'label': 'Tức giận',
      'icon': Icons.sentiment_very_dissatisfied,
      'color': AppColors.moodAngry,
      'emoji': '😡',
    },
    {
      'value': 'excited',
      'label': 'Hào hứng',
      'icon': Icons.sentiment_satisfied_alt,
      'color': AppColors.moodExcited,
      'emoji': '🤩',
    },
  ];

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _loadData();
  }

  @override
  void dispose() {
    _noteController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final userData = await _storageService.getUserData();
    if (userData != null) {
      final childViewModel = Provider.of<ChildViewModel>(context, listen: false);
      await childViewModel.loadChildren(userData['id'] as int);
      if (childViewModel.children.isNotEmpty) {
        _selectedChildId = childViewModel.children.first.id;
      }
    }
  }

  void _selectMood(String mood) {
    setState(() {
      _selectedMood = mood;
    });
    _scaleController.forward().then((_) {
      _scaleController.reverse();
    });
  }

  Future<void> _saveEmotion() async {
    if (_selectedMood == null || _selectedChildId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Vui lòng chọn cảm xúc'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return;
    }

    final emotionViewModel = Provider.of<EmotionViewModel>(context, listen: false);
    final date = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final success = await emotionViewModel.createEmotion(
      childId: _selectedChildId!,
      mood: _selectedMood!,
      date: date,
      note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Đã lưu cảm xúc! 😊'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      Navigator.of(context).pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(emotionViewModel.errorMessage ?? 'Lưu cảm xúc thất bại'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Cảm xúc hôm nay'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            CustomCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.mood,
                      color: AppColors.textWhite,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Bạn cảm thấy thế nào?',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            // Emotion picker
            Text(
              'Chọn cảm xúc',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              alignment: WrapAlignment.center,
              children: _emotions.map((emotion) {
                final isSelected = _selectedMood == emotion['value'];
                return GestureDetector(
                  onTap: () => _selectMood(emotion['value'] as String),
                  child: AnimatedBuilder(
                    animation: _scaleController,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: isSelected && _scaleController.value > 0
                            ? 1.0 + (_scaleController.value * 0.1)
                            : 1.0,
                        child: Container(
                          width: 100,
                          height: 120,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? (emotion['color'] as Color).withOpacity(0.1)
                                : AppColors.backgroundWhite,
                            border: Border.all(
                              color: isSelected
                                  ? emotion['color'] as Color
                                  : AppColors.textLight.withOpacity(0.3),
                              width: isSelected ? 3 : 1,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: (emotion['color'] as Color).withOpacity(0.3),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                emotion['emoji'] as String,
                                style: const TextStyle(fontSize: 40),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                emotion['label'] as String,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                  color: emotion['color'] as Color,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
            // Note
            Text(
              'Ghi chú (tùy chọn)',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Viết ghi chú về cảm xúc của bạn...',
                prefixIcon: Icon(Icons.note_outlined),
              ),
            ),
            const SizedBox(height: 32),
            // Save button
            CustomButton(
              text: 'Lưu cảm xúc',
              onPressed: _saveEmotion,
              icon: Icons.check,
              useGradient: true,
            ),
          ],
        ),
      ),
    );
  }
}

