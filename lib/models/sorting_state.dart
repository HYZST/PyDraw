/// [SortingState] 排序单步快照。
/// 包含数组状态 + 高亮索引 + 代码行高亮。
class SortingState {
  /// 当前数组副本
  final List<int> array;

  /// 正在比较的两个索引，-1 表示无
  final int compareIndex1;
  final int compareIndex2;

  /// 正在交换的两个索引，-1 表示无
  final int swapIndex1;
  final int swapIndex2;

  /// 基准值索引（快速排序），-1 表示无
  final int pivotIndex;

  /// 已排序的索引集合
  final Set<int> sortedIndices;

  /// 排序是否完成
  final bool isCompleted;

  /// 当前步骤应高亮的代码行号（0-based），-1 表示不高亮
  /// 用于右侧代码展示区的行同步滚动与高亮
  final int highlightedCodeLine;

  const SortingState({
    required this.array,
    this.compareIndex1 = -1,
    this.compareIndex2 = -1,
    this.swapIndex1 = -1,
    this.swapIndex2 = -1,
    this.pivotIndex = -1,
    this.sortedIndices = const {},
    this.isCompleted = false,
    this.highlightedCodeLine = -1,
  });

  factory SortingState.initial(List<int> array) =>
      SortingState(array: List.of(array));

  factory SortingState.completed(List<int> array) => SortingState(
        array: List.of(array),
        sortedIndices: Set.from(List.generate(array.length, (i) => i)),
        isCompleted: true,
        highlightedCodeLine: -1,
      );

  SortingState copyWith({
    List<int>? array,
    int? compareIndex1,
    int? compareIndex2,
    int? swapIndex1,
    int? swapIndex2,
    int? pivotIndex,
    Set<int>? sortedIndices,
    bool? isCompleted,
    int? highlightedCodeLine,
  }) =>
      SortingState(
        array: array ?? List.of(this.array),
        compareIndex1: compareIndex1 ?? this.compareIndex1,
        compareIndex2: compareIndex2 ?? this.compareIndex2,
        swapIndex1: swapIndex1 ?? this.swapIndex1,
        swapIndex2: swapIndex2 ?? this.swapIndex2,
        pivotIndex: pivotIndex ?? this.pivotIndex,
        sortedIndices: sortedIndices ?? this.sortedIndices,
        isCompleted: isCompleted ?? this.isCompleted,
        highlightedCodeLine: highlightedCodeLine ?? this.highlightedCodeLine,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SortingState &&
          array.length == other.array.length &&
          _listEq(array, other.array) &&
          compareIndex1 == other.compareIndex1 &&
          compareIndex2 == other.compareIndex2 &&
          swapIndex1 == other.swapIndex1 &&
          swapIndex2 == other.swapIndex2 &&
          pivotIndex == other.pivotIndex &&
          sortedIndices.length == other.sortedIndices.length &&
          isCompleted == other.isCompleted &&
          highlightedCodeLine == other.highlightedCodeLine;

  @override
  int get hashCode => Object.hash(
        array.length, compareIndex1, compareIndex2,
        swapIndex1, swapIndex2, pivotIndex,
        sortedIndices.length, isCompleted, highlightedCodeLine,
      );

  static bool _listEq(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) { if (a[i] != b[i]) { return false; } }
    return true;
  }
}
