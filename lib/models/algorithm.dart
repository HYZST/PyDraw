/// [Algorithm] 算法数据模型。
/// 描述一个算法的完整信息：基本信息、复杂度、原理解释。
class Algorithm {
  final String id;
  final String name;
  final String nameEn;
  final String description;
  final String timeComplexity;
  final String spaceComplexity;
  final String bestTime;     // 最优时间复杂度
  final String worstTime;    // 最差时间复杂度
  final String avgTime;      // 平均时间复杂度
  final String principle;    // 中文原理解释
  final String category;
  final String icon;

  const Algorithm({
    required this.id,
    required this.name,
    required this.nameEn,
    required this.description,
    required this.timeComplexity,
    required this.spaceComplexity,
    required this.bestTime,
    required this.worstTime,
    required this.avgTime,
    required this.principle,
    required this.category,
    required this.icon,
  });
}
