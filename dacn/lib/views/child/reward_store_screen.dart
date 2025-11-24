import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import '../../viewmodels/points_viewmodel.dart';
import '../../viewmodels/child_viewmodel.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/storage_service.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_button.dart';

class RewardStoreScreen extends StatefulWidget {
  const RewardStoreScreen({super.key});

  @override
  State<RewardStoreScreen> createState() => _RewardStoreScreenState();
}

class _RewardStoreScreenState extends State<RewardStoreScreen> {
  final StorageService _storageService = StorageService();
  int? _selectedChildId;
  late ConfettiController _confettiController;

  final List<Map<String, dynamic>> _rewards = [
    {
      'name': 'Xem TV 30 phút',
      'points': 50,
      'icon': Icons.tv,
      'color': AppColors.primaryBlue,
      'emoji': '📺',
    },
    {
      'name': 'Chơi game 1 giờ',
      'points': 100,
      'icon': Icons.sports_esports,
      'color': AppColors.secondaryOrange,
      'emoji': '🎮',
    },
    {
      'name': 'Đi công viên',
      'points': 150,
      'icon': Icons.park,
      'color': AppColors.accentGreen,
      'emoji': '🌳',
    },
    {
      'name': 'Mua đồ chơi nhỏ',
      'points': 200,
      'icon': Icons.toys,
      'color': AppColors.accentPink,
      'emoji': '🧸',
    },
    {
      'name': 'Đi xem phim',
      'points': 300,
      'icon': Icons.movie,
      'color': AppColors.accentPurple,
      'emoji': '🎬',
    },
    {
      'name': 'Mua sách mới',
      'points': 250,
      'icon': Icons.menu_book,
      'color': AppColors.primaryBlue,
      'emoji': '📚',
    },
  ];

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    _loadData();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final userData = await _storageService.getUserData();
    if (userData != null) {
      final childViewModel = Provider.of<ChildViewModel>(context, listen: false);
      await childViewModel.loadChildren(userData['id'] as int);
      if (childViewModel.children.isNotEmpty) {
        _selectedChildId = childViewModel.children.first.id;
        final pointsViewModel = Provider.of<PointsViewModel>(context, listen: false);
        await pointsViewModel.loadPoints(_selectedChildId!);
      }
    }
  }

  Future<void> _redeemReward(Map<String, dynamic> reward) async {
    if (_selectedChildId == null) return;

    final rewardPoints = reward['points'] as int;
    final pointsViewModel = Provider.of<PointsViewModel>(context, listen: false);

    if (pointsViewModel.totalPoints < rewardPoints) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Không đủ điểm để đổi thưởng'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return;
    }

    final success = await pointsViewModel.addPoints(
      childId: _selectedChildId!,
      points: -rewardPoints,
      note: 'Đổi thưởng: ${reward['name']}',
    );

    if (success && mounted) {
      _confettiController.play();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đã đổi thưởng: ${reward['name']} 🎉'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
      await _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Cửa hàng phần thưởng'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          Consumer<PointsViewModel>(
            builder: (context, pointsViewModel, _) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Points card
                    CustomCard(
                      padding: const EdgeInsets.all(24),
                      useGradient: true,
                      child: Row(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              gradient: AppColors.secondaryGradient,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.secondaryOrange.withOpacity(0.3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.star,
                              color: AppColors.textWhite,
                              size: 40,
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Điểm hiện có',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${pointsViewModel.totalPoints}',
                                  style: const TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.accentYellow,
                                  ),
                                ),
                                const Text(
                                  'điểm',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Phần thưởng có sẵn 🎁',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Rewards grid
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 0.75,
                      ),
                      itemCount: _rewards.length,
                      itemBuilder: (context, index) {
                        final reward = _rewards[index];
                        final rewardPoints = reward['points'] as int;
                        final canAfford = pointsViewModel.totalPoints >= rewardPoints;

                        return CustomCard(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                reward['emoji'] as String,
                                style: const TextStyle(fontSize: 40),
                              ),
                              const SizedBox(height: 8),
                              Flexible(
                                child: Text(
                                  reward['name'] as String,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.accentYellow.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.star,
                                      size: 14,
                                      color: AppColors.accentYellow,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '$rewardPoints',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.accentYellow,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              CustomButton(
                                text: canAfford ? 'Đổi ngay' : 'Không đủ điểm',
                                onPressed: canAfford
                                    ? () => _redeemReward(reward)
                                    : null,
                                height: 36,
                                backgroundColor: canAfford
                                    ? AppColors.accentGreen
                                    : AppColors.textLight,
                                width: double.infinity,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          ),
          // Confetti overlay
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: 3.14 / 2,
              maxBlastForce: 5,
              minBlastForce: 2,
              emissionFrequency: 0.05,
              numberOfParticles: 20,
              gravity: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

