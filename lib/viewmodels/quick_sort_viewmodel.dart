import '../models/sorting_state.dart';
import 'base_sort_viewmodel.dart';

/// [QuickSortViewModel] 快速排序 ViewModel。
class QuickSortViewModel extends BaseSortViewModel {
  @override
  List<String> get codeLines => [
        'quickSort(arr, low, high):',
        '  if low >= high: return',
        '  pivot = arr[high]',
        '  i = low - 1',
        '  for j = low to high-1:',
        '    if arr[j] < pivot:',
        '      i++; swap(arr[i], arr[j])',
        '  swap(arr[i+1], arr[high])',
        '  quickSort(arr, low, i)',
        '  quickSort(arr, i+2, high)',
      ];

  @override
  List<SortingState> computeSteps(List<int> input) {
    final steps = <SortingState>[];
    final arr = List<int>.of(input);
    _sort(arr, 0, arr.length - 1, steps, const {});
    steps.add(SortingState.completed(arr));
    return steps;
  }

  void _sort(List<int> arr, int low, int high, List<SortingState> steps, Set<int> sorted) {
    if (low >= high) {
      if (low == high) {
        final s = {...sorted, low};
        steps.add(SortingState(array: List.of(arr), sortedIndices: s, highlightedCodeLine: 1));
      }
      return;
    }

    final pivotIdx = high;
    // pivot 选择（行2）
    steps.add(_build(arr, pivotIndex: pivotIdx, line: 2, sorted: sorted));
    var i = low - 1;

    for (var j = low; j < high; j++) {
      // 循环（行4）
      steps.add(_build(arr, compareIndex1: j, compareIndex2: pivotIdx, pivotIndex: pivotIdx, line: 4, sorted: sorted));
      if (arr[j] < arr[pivotIdx]) {
        // 条件成立（行5）
        steps.add(_build(arr, compareIndex1: j, compareIndex2: pivotIdx, pivotIndex: pivotIdx, line: 5, sorted: sorted));
        i++;
        if (i != j) {
          // 交换（行6）
          steps.add(_build(arr, swapIndex1: i, swapIndex2: j, pivotIndex: pivotIdx, line: 6, sorted: sorted));
          final t = arr[i]; arr[i] = arr[j]; arr[j] = t;
          steps.add(_build(arr, pivotIndex: pivotIdx, sorted: sorted));
        }
      }
    }

    // pivot 归位（行7）
    final pi = i + 1;
    if (pi != pivotIdx) {
      steps.add(_build(arr, swapIndex1: pi, swapIndex2: pivotIdx, line: 7, sorted: sorted));
      final t = arr[pi]; arr[pi] = arr[pivotIdx]; arr[pivotIdx] = t;
    }
    final newSorted = {...sorted, pi};
    steps.add(SortingState(array: List.of(arr), sortedIndices: newSorted));

    // 递归左右（行8, 9）
    steps.add(SortingState(array: List.of(arr), sortedIndices: newSorted, highlightedCodeLine: 8));
    _sort(arr, low, pi - 1, steps, newSorted);
    steps.add(SortingState(array: List.of(arr), sortedIndices: newSorted, highlightedCodeLine: 9));
    _sort(arr, pi + 1, high, steps, newSorted);
  }

  SortingState _build(List<int> arr, {int compareIndex1 = -1, int compareIndex2 = -1, int swapIndex1 = -1, int swapIndex2 = -1, int pivotIndex = -1, int line = -1, required Set<int> sorted}) =>
      SortingState(
        array: List.of(arr),
        compareIndex1: compareIndex1,
        compareIndex2: compareIndex2,
        swapIndex1: swapIndex1,
        swapIndex2: swapIndex2,
        pivotIndex: pivotIndex,
        highlightedCodeLine: line,
        sortedIndices: sorted,
      );
}
