import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_strings.dart';
import 'violation_priority_enum.dart';

enum ViolationTypes {
  fighting(
    id: 1,
    asset: ScalableAsset.fighting,
    name: AppStrings.fighting,
    priority: ViolationPriority.veryHigh,
  ),
  knife(
    id: 2,
    asset: ScalableAsset.knife,
    name: AppStrings.knife,
    priority: ViolationPriority.veryHigh,
  ),
  weapon(
    id: 3,
    asset: ScalableAsset.weapon,
    name: AppStrings.weapon,
    priority: ViolationPriority.veryHigh,
  ),
  smoking(
    id: 4,
    asset: ScalableAsset.smoking,
    name: AppStrings.smoking,
    priority: ViolationPriority.high,
  ),
  vaping(
    id: 5,
    asset: ScalableAsset.vaping,
    name: AppStrings.vaping,
    priority: ViolationPriority.high,
  ),
  alcohol(
    id: 6,
    asset: ScalableAsset.alcohol,
    name: AppStrings.alcohol,
    priority: ViolationPriority.high,
  ),
  theft(
    id: 7,
    asset: ScalableAsset.theft,
    name: AppStrings.theft,
    priority: ViolationPriority.high,
  ),
  sexualBehavior(
    id: 8,
    asset: ScalableAsset.sexualBehavior,
    name: AppStrings.sexualBehavior,
    priority: ViolationPriority.veryHigh,
  ),
  idViolation(
    id: 9,
    asset: ScalableAsset.idCard,
    name: AppStrings.idViolation,
    priority: ViolationPriority.low,
  ),
  inappropriateClothing(
    id: 10,
    asset: ScalableAsset.clothes,
    name: AppStrings.inappropriateClothing,
    priority: ViolationPriority.low,
  ),
  foodAndDrinks(
    id: 11,
    asset: ScalableAsset.foodAndDrinks,
    name: AppStrings.foodAndDrinks,
    priority: ViolationPriority.low,
  ),
  ignoringSecurityInstructions(
    id: 12,
    asset: ScalableAsset.securityGuard,
    name: AppStrings.ignoringSecurityInstructions,
    priority: ViolationPriority.medium,
  ),
  securityReluctance(
    id: 13,
    asset: ScalableAsset.confused,
    name: AppStrings.securityReluctance,
    priority: ViolationPriority.medium,
  ),
  unauthorizedAccess(
    id: 14,
    asset: ScalableAsset.banned,
    name: AppStrings.unauthorizedAccess,
    priority: ViolationPriority.medium,
  ),
  cheating(
    id: 15,
    asset: ScalableAsset.exam,
    name: AppStrings.cheating,
    priority: ViolationPriority.low,
  ),
  other(
    id: 16,
    asset: ScalableAsset.other,
    name: AppStrings.other,
    priority: ViolationPriority.low,
  );

  final int id;
  final String name, asset;
  final ViolationPriority priority;

  const ViolationTypes({
    required this.id,
    required this.name,
    required this.asset,
    required this.priority,
  });
}
