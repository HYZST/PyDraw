import 'package:flutter/foundation.dart';
import '../models/algorithm.dart';

/// [HomeViewModel] 首页状态管理。
class HomeViewModel extends ChangeNotifier {
  List<Algorithm> _algorithms = [];
  List<Algorithm> get algorithms => _algorithms;

  HomeViewModel() { _init(); }

  void _init() {
    _algorithms = [
      const Algorithm(
        id: 'bubble_sort',
        name: '冒泡排序',
        nameEn: 'Bubble Sort',
        description: '重复遍历数列，相邻两两比较并交换',
        timeComplexity: 'O(n²)',
        spaceComplexity: 'O(1)',
        bestTime: 'O(n)',
        worstTime: 'O(n²)',
        avgTime: 'O(n²)',
        principle: '冒泡排序重复遍历待排序的数列，依次比较相邻的两个元素。'
            '如果前一个比后一个大，就交换它们。'
            '每轮遍历会将当前未排序部分的最大值"冒泡"到末尾。'
            '当某一轮没有任何交换发生时，说明数列已全部有序，算法可提前结束。',
        category: 'sorting',
        icon: 'bubble_chart',
      ),
      const Algorithm(
        id: 'quick_sort',
        name: '快速排序',
        nameEn: 'Quick Sort',
        description: '选取基准值 pivot，分治递归排序',
        timeComplexity: 'O(n log n)',
        spaceComplexity: 'O(log n)',
        bestTime: 'O(n log n)',
        worstTime: 'O(n²)',
        avgTime: 'O(n log n)',
        principle: '快速排序采用"分治"策略：'
            '1. 从数组中选择一个基准值（pivot，一般取最右元素）；'
            '2. 将小于 pivot 的元素放到左侧，大于的放到右侧（分区）；'
            '3. 对左右两个子数组递归执行上述过程。'
            'pivot 归位后即位于其最终排序位置。',
        category: 'sorting',
        icon: 'speed',
      ),
    ];
    notifyListeners();
  }

  Algorithm? getAlgorithmById(String id) {
    try { return _algorithms.firstWhere((a) => a.id == id); } catch (_) { return null; }
  }
}
