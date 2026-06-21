import '../models/sorting_state.dart';
import 'base_sort_viewmodel.dart';

/// [BubbleSortViewModel] 冒泡排序 ViewModel。
class BubbleSortViewModel extends BaseSortViewModel {
  @override
  List<String> get codeLines => [
        'for i = 0 to n-1:',
        '  for j = 0 to n-1-i:',
        '    if arr[j] > arr[j+1]:',
        '      swap(arr[j], arr[j+1])',
        '  // 本轮无交换 → 提前结束',
      ];

  @override
  List<SortingState> computeSteps(List<int> input) {
    final steps = <SortingState>[];
    final arr = List<int>.of(input);
    final n = arr.length;

    for (var i = 0; i < n - 1; i++) {
      var swapped = false;
      // 外层循环  (行 0)
      steps.add(_mk(arr, highlightedCodeLine: 0, sorted: _tail(n, i)));

      for (var j = 0; j < n - 1 - i; j++) {
        // 内层循环  (行 1)
        steps.add(_mk(arr, compareIndex1: j, compareIndex2: j+1, highlightedCodeLine: 1, sorted: _tail(n, i)));

        if (arr[j] > arr[j+1]) {
          // 比较条件成立  (行 2)
          steps.add(_mk(arr, compareIndex1: j, compareIndex2: j+1, highlightedCodeLine: 2, sorted: _tail(n, i)));

          // 交换  (行 3)
          steps.add(_mk(arr, swapIndex1: j, swapIndex2: j+1, highlightedCodeLine: 3, sorted: _tail(n, i)));
          final t = arr[j]; arr[j] = arr[j+1]; arr[j+1] = t;

          steps.add(_mk(arr, sorted: _tail(n, i)));
          swapped = true;
        }
      }

      if (!swapped) {
        // 提前结束  (行 4)
        steps.add(_mk(arr, highlightedCodeLine: 4, sorted: _tail(n, i)));
        // 标记剩余为已排序
        final allSorted = <int>{};
        for (var k = 0; k < n; k++) { allSorted.add(k); }
        steps.add(SortingState(array: List.of(arr), sortedIndices: allSorted));
        break;
      }
    }

    steps.add(SortingState.completed(arr));
    return steps;
  }

  SortingState _mk(List<int> arr, {int compareIndex1 = -1, int compareIndex2 = -1, int swapIndex1 = -1, int swapIndex2 = -1, int highlightedCodeLine = -1, Set<int>? sorted}) =>
      SortingState(array: List.of(arr), compareIndex1: compareIndex1, compareIndex2: compareIndex2, swapIndex1: swapIndex1, swapIndex2: swapIndex2, sortedIndices: sorted ?? const {}, highlightedCodeLine: highlightedCodeLine);

  Set<int> _tail(int n, int pass) {
    final s = <int>{};
    for (var k = n - 1; k >= n - 1 - pass && k >= 0; k--) { s.add(k); }
    return s;
  }
}
