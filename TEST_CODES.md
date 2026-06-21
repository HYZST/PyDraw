# PyDraw 测试代码集

## 基础图表测试

### 1. 柱状图 (Bar Chart)
```python
import matplotlib
matplotlib.use('agg')
import matplotlib.pyplot as plt

labels = ['A','B','C','D','E']
values = [45,12,30,18,25]
plt.figure(figsize=(8,5))
plt.bar(labels, values, color=['#F85149','#3FB950','#58A6FF','#F0C929','#BC8CFF'])
for i,v in enumerate(values):
    plt.text(i, v+0.5, str(v), ha='center', fontweight='bold')
plt.title('柱状图测试', fontsize=14, fontweight='bold')
plt.xlabel('类别', fontsize=12)
plt.ylabel('数值', fontsize=12)
plt.grid(axis='y', alpha=0.3)
plt.tight_layout()
```

### 2. 折线图 (Line Chart)
```python
import matplotlib
matplotlib.use('agg')
import matplotlib.pyplot as plt
import numpy as np

x = np.linspace(0, 10, 100)
y1 = np.sin(x)
y2 = np.cos(x)

plt.figure(figsize=(10,6))
plt.plot(x, y1, label='sin(x)', color='#58A6FF', linewidth=2)
plt.plot(x, y2, label='cos(x)', color='#F85149', linewidth=2, linestyle='--')
plt.title('三角函数折线图', fontsize=14, fontweight='bold')
plt.xlabel('X 轴', fontsize=12)
plt.ylabel('Y 轴', fontsize=12)
plt.legend(fontsize=11)
plt.grid(True, alpha=0.3)
plt.tight_layout()
```

### 3. 饼图 (Pie Chart)
```python
import matplotlib
matplotlib.use('agg')
import matplotlib.pyplot as plt

sizes = [35, 25, 20, 15, 5]
labels = ['Python', 'JavaScript', 'Java', 'C++', 'Other']
colors = ['#F85149','#3FB950','#58A6FF','#F0C929','#BC8CFF']
explode = (0.1, 0, 0, 0, 0)

plt.figure(figsize=(8,8))
plt.pie(sizes, explode=explode, labels=labels, colors=colors, autopct='%1.1f%%', shadow=True, startangle=90)
plt.title('编程语言使用分布', fontsize=14, fontweight='bold')
plt.axis('equal')
plt.tight_layout()
```

### 4. 散点图 (Scatter Plot)
```python
import matplotlib
matplotlib.use('agg')
import matplotlib.pyplot as plt
import numpy as np

np.random.seed(42)
n = 100
x = np.random.rand(n)
y = np.random.rand(n)
colors = np.random.rand(n)
sizes = np.random.rand(n) * 100

plt.figure(figsize=(10,8))
scatter = plt.scatter(x, y, c=colors, s=sizes, alpha=0.6, cmap='viridis')
plt.colorbar(scatter)
plt.title('随机散点图', fontsize=14, fontweight='bold')
plt.xlabel('X 坐标', fontsize=12)
plt.ylabel('Y 坐标', fontsize=12)
plt.tight_layout()
```

### 5. 直方图 (Histogram)
```python
import matplotlib
matplotlib.use('agg')
import matplotlib.pyplot as plt
import numpy as np

np.random.seed(42)
data = np.random.randn(1000)

plt.figure(figsize=(10,6))
plt.hist(data, bins=30, color='#58A6FF', edgecolor='white', alpha=0.7)
plt.title('正态分布直方图', fontsize=14, fontweight='bold')
plt.xlabel('数值', fontsize=12)
plt.ylabel('频数', fontsize=12)
plt.grid(axis='y', alpha=0.3)
plt.tight_layout()
```

## 复杂图形测试

### 6. SR 触发器逻辑图
```python
import matplotlib
matplotlib.use('agg')
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle, Circle, FancyArrowPatch

fig, ax = plt.subplots(figsize=(12, 8))

# 绘制 SR 触发器主体
rect = Rectangle((2, 3), 4, 3, fill=False, edgecolor='#58A6FF', linewidth=3)
ax.add_patch(rect)

# 输入端标签
ax.text(1.5, 3.5, 'S', fontsize=16, fontweight='bold', ha='right', va='center', color='#3FB950')
ax.text(1.5, 5.5, 'R', fontsize=16, fontweight='bold', ha='right', va='center', color='#F85149')

# 输出端标签
ax.text(6.5, 3.5, 'Q', fontsize=16, fontweight='bold', ha='left', va='center', color='#58A6FF')
ax.text(6.5, 5.5, 'Q̄', fontsize=16, fontweight='bold', ha='left', va='center', color='#BC8CFF')

# 输入线
ax.plot([0.5, 2], [3.5, 3.5], color='#3FB950', linewidth=2)
ax.plot([0.5, 2], [5.5, 5.5], color='#F85149', linewidth=2)

# 输出线
ax.plot([6, 7.5], [3.5, 3.5], color='#58A6FF', linewidth=2)
ax.plot([6, 7.5], [5.5, 5.5], color='#BC8CFF', linewidth=2)

# 小圆圈（反相输出）
circle = Circle((6, 5.5), 0.15, fill=False, edgecolor='#BC8CFF', linewidth=2)
ax.add_patch(circle)

# 标题和说明
ax.text(4, 7, 'SR 触发器逻辑图', fontsize=16, fontweight='bold', ha='center')
ax.text(4, 1, 'S=Set (置位), R=Reset (复位), Q=输出, Q̄=反相输出', fontsize=10, ha='center', color='#8b949e')
ax.text(4, 0.5, '当 S=1, R=0 时：Q=1, Q̄=0 (置位)', fontsize=9, ha='center', color='#8b949e')
ax.text(4, 0, '当 S=0, R=1 时：Q=0, Q̄=1 (复位)', fontsize=9, ha='center', color='#8b949e')

ax.set_xlim(0, 8)
ax.set_ylim(-0.5, 7.5)
ax.set_aspect('equal')
ax.axis('off')
plt.tight_layout()
```

### 7. 小房子图形
```python
import matplotlib
matplotlib.use('agg')
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle, Polygon, Circle

fig, ax = plt.subplots(figsize=(10, 10))

# 房子主体
house = Rectangle((2, 2), 6, 4, fill=True, facecolor='#F0C929', edgecolor='#8b949e', linewidth=2)
ax.add_patch(house)

# 屋顶（三角形）
roof = Polygon([(1.5, 6), (5, 9), (8.5, 6)], fill=True, facecolor='#F85149', edgecolor='#8b949e', linewidth=2)
ax.add_patch(roof)

# 门
door = Rectangle((4, 2), 2, 2.5, fill=True, facecolor='#58A6FF', edgecolor='#8b949e', linewidth=2)
ax.add_patch(door)

# 门把手
door_knob = Circle((5.5, 3.2), 0.15, fill=True, facecolor='#F0C929')
ax.add_patch(door_knob)

# 窗户（左）
window1 = Rectangle((2.5, 4), 1.5, 1.5, fill=True, facecolor='#BC8CFF', edgecolor='#8b949e', linewidth=2)
ax.add_patch(window1)
ax.plot([3.25, 3.25], [4, 5.5], color='#8b949e', linewidth=1)
ax.plot([2.5, 4], [4.75, 4.75], color='#8b949e', linewidth=1)

# 窗户（右）
window2 = Rectangle((6, 4), 1.5, 1.5, fill=True, facecolor='#BC8CFF', edgecolor='#8b949e', linewidth=2)
ax.add_patch(window2)
ax.plot([6.75, 6.75], [4, 5.5], color='#8b949e', linewidth=1)
ax.plot([6, 7.5], [4.75, 4.75], color='#8b949e', linewidth=1)

# 烟囱
chimney = Rectangle((6.5, 6.5), 0.8, 2, fill=True, facecolor='#F85149', edgecolor='#8b949e', linewidth=2)
ax.add_patch(chimney)

# 太阳
sun = Circle((1, 8), 0.8, fill=True, facecolor='#F0C929', edgecolor='#F0C929')
ax.add_patch(sun)

# 草地
ax.fill_between([0, 10], 0, 2, color='#3FB950', alpha=0.5)

# 标题
ax.text(5, 10, '小房子', fontsize=18, fontweight='bold', ha='center')

ax.set_xlim(0, 10)
ax.set_ylim(0, 11)
ax.set_aspect('equal')
ax.axis('off')
plt.tight_layout()
```

### 8. 流程图示例
```python
import matplotlib
matplotlib.use('agg')
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle, FancyArrowPatch, Circle

fig, ax = plt.subplots(figsize=(10, 12))

# 开始节点（椭圆）
start = Circle((5, 11), 0.6, fill=True, facecolor='#3FB950', edgecolor='#8b949e', linewidth=2)
ax.add_patch(start)
ax.text(5, 11, '开始', fontsize=12, ha='center', va='center', fontweight='bold')

# 处理框1
proc1 = Rectangle((3, 8.5), 4, 1.5, fill=True, facecolor='#58A6FF', edgecolor='#8b949e', linewidth=2)
ax.add_patch(proc1)
ax.text(5, 9.25, '输入数据', fontsize=11, ha='center', va='center')

# 判断框（菱形用多边形表示）
diamond = plt.Polygon([(5, 7.5), (7, 6), (5, 4.5), (3, 6)], fill=True, facecolor='#F0C929', edgecolor='#8b949e', linewidth=2)
ax.add_patch(diamond)
ax.text(5, 6, '条件?', fontsize=11, ha='center', va='center', fontweight='bold')

# 处理框2（是）
proc2 = Rectangle((7, 4), 2, 1.5, fill=True, facecolor='#3FB950', edgecolor='#8b949e', linewidth=2)
ax.add_patch(proc2)
ax.text(8, 4.75, '处理A', fontsize=11, ha='center', va='center')

# 处理框3（否）
proc3 = Rectangle((1, 4), 2, 1.5, fill=True, facecolor='#F85149', edgecolor='#8b949e', linewidth=2)
ax.add_patch(proc3)
ax.text(2, 4.75, '处理B', fontsize=11, ha='center', va='center')

# 结束节点
end = Circle((5, 2), 0.6, fill=True, facecolor='#F85149', edgecolor='#8b949e', linewidth=2)
ax.add_patch(end)
ax.text(5, 2, '结束', fontsize=12, ha='center', va='center', fontweight='bold')

# 箭头
ax.annotate('', xy=(5, 10.4), xytext=(5, 11.6), arrowprops=dict(arrowstyle='->', color='#8b949e', lw=2))
ax.annotate('', xy=(5, 7.5), xytext=(5, 8.5), arrowprops=dict(arrowstyle='->', color='#8b949e', lw=2))
ax.annotate('', xy=(7, 6), xytext=(5.8, 6), arrowprops=dict(arrowstyle='->', color='#3FB950', lw=2))
ax.annotate('', xy=(3, 6), xytext=(4.2, 6), arrowprops=dict(arrowstyle='->', color='#F85149', lw=2))
ax.annotate('', xy=(8, 4), xytext=(8, 6), arrowprops=dict(arrowstyle='->', color='#8b949e', lw=2))
ax.annotate('', xy=(2, 4), xytext=(2, 6), arrowprops=dict(arrowstyle='->', color='#8b949e', lw=2))
ax.annotate('', xy=(5, 2.6), xytext=(5, 3.5), arrowprops=dict(arrowstyle='->', color='#8b949e', lw=2))

# 标签
ax.text(6.5, 6.3, '是', fontsize=10, color='#3FB950', fontweight='bold')
ax.text(3.5, 6.3, '否', fontsize=10, color='#F85149', fontweight='bold')

ax.text(5, 12.5, '流程图示例', fontsize=16, fontweight='bold', ha='center')

ax.set_xlim(0, 10)
ax.set_ylim(0, 13)
ax.set_aspect('equal')
ax.axis('off')
plt.tight_layout()
```

### 9. 数学函数图形（正弦波叠加）
```python
import matplotlib
matplotlib.use('agg')
import matplotlib.pyplot as plt
import numpy as np

x = np.linspace(0, 4*np.pi, 1000)
y1 = np.sin(x)
y2 = np.sin(2*x) * 0.5
y3 = np.sin(3*x) * 0.3
y_sum = y1 + y2 + y3

plt.figure(figsize=(12, 7))
plt.plot(x, y1, label='sin(x)', color='#58A6FF', linewidth=1.5, alpha=0.7)
plt.plot(x, y2, label='0.5·sin(2x)', color='#3FB950', linewidth=1.5, alpha=0.7)
plt.plot(x, y3, label='0.3·sin(3x)', color='#F0C929', linewidth=1.5, alpha=0.7)
plt.plot(x, y_sum, label='叠加结果', color='#F85149', linewidth=2.5)
plt.title('正弦波叠加演示', fontsize=14, fontweight='bold')
plt.xlabel('X (弧度)', fontsize=12)
plt.ylabel('振幅', fontsize=12)
plt.legend(fontsize=10)
plt.grid(True, alpha=0.3)
plt.axhline(y=0, color='#8b949e', linewidth=0.5)
plt.tight_layout()
```

### 10. 子图组合（2x2 网格）
```python
import matplotlib
matplotlib.use('agg')
import matplotlib.pyplot as plt
import numpy as np

fig, axes = plt.subplots(2, 2, figsize=(12, 10))

# 子图1：柱状图
axes[0,0].bar(['A','B','C','D'], [10,20,15,25], color=['#F85149','#3FB950','#58A6FF','#F0C929'])
axes[0,0].set_title('柱状图', fontsize=12, fontweight='bold')
axes[0,0].grid(axis='y', alpha=0.3)

# 子图2：折线图
x = np.linspace(0, 10, 100)
axes[0,1].plot(x, np.sin(x), color='#58A6FF', linewidth=2)
axes[0,1].set_title('正弦曲线', fontsize=12, fontweight='bold')
axes[0,1].grid(True, alpha=0.3)

# 子图3：散点图
np.random.seed(42)
axes[1,0].scatter(np.random.rand(50), np.random.rand(50), c='#3FB950', alpha=0.6)
axes[1,0].set_title('随机散点', fontsize=12, fontweight='bold')

# 子图4：饼图
axes[1,1].pie([30,25,20,15,10], labels=['A','B','C','D','E'], autopct='%1.0f%%', colors=['#F85149','#3FB950','#58A6FF','#F0C929','#BC8CFF'])
axes[1,1].set_title('饼图', fontsize=12, fontweight='bold')

plt.suptitle('多子图组合示例', fontsize=16, fontweight='bold', y=1.02)
plt.tight_layout()
```

### 11. 3D 图形（如果支持）
```python
import matplotlib
matplotlib.use('agg')
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d import Axes3D
import numpy as np

fig = plt.figure(figsize=(10, 8))
ax = fig.add_subplot(111, projection='3d')

x = np.linspace(-5, 5, 100)
y = np.linspace(-5, 5, 100)
X, Y = np.meshgrid(x, y)
Z = np.sin(np.sqrt(X**2 + Y**2))

surf = ax.plot_surface(X, Y, Z, cmap='viridis', edgecolor='none', alpha=0.8)
ax.set_title('3D 曲面图', fontsize=14, fontweight='bold')
ax.set_xlabel('X 轴')
ax.set_ylabel('Y 轴')
ax.set_zlabel('Z 轴')
plt.colorbar(surf, shrink=0.5, aspect=5)
plt.tight_layout()
```

### 12. 热力图 (Heatmap)
```python
import matplotlib
matplotlib.use('agg')
import matplotlib.pyplot as plt
import numpy as np

np.random.seed(42)
data = np.random.rand(10, 10)

fig, ax = plt.subplots(figsize=(10, 8))
im = ax.imshow(data, cmap='YlOrRd', aspect='auto')

# 添加颜色条
cbar = plt.colorbar(im, ax=ax, shrink=0.8)
cbar.set_label('数值大小', fontsize=11)

# 添加网格
ax.set_xticks(np.arange(-0.5, 10, 1), minor=True)
ax.set_yticks(np.arange(-0.5, 10, 1), minor=True)
ax.grid(which='minor', color='#8b949e', linestyle='-', linewidth=0.5)

ax.set_title('热力图示例', fontsize=14, fontweight='bold')
ax.set_xlabel('X 轴', fontsize=12)
ax.set_ylabel('Y 轴', fontsize=12)
plt.tight_layout()
```

### 13. 箱线图 (Box Plot)
```python
import matplotlib
matplotlib.use('agg')
import matplotlib.pyplot as plt
import numpy as np

np.random.seed(42)
data = [np.random.randn(100) for i in range(5)]

fig, ax = plt.subplots(figsize=(10, 7))
bp = ax.boxplot(data, labels=['组1','组2','组3','组4','组5'], patch_artist=True)

# 设置颜色
colors = ['#F85149','#3FB950','#58A6FF','#F0C929','#BC8CFF']
for patch, color in zip(bp['boxes'], colors):
    patch.set_facecolor(color)
    patch.set_alpha(0.7)

ax.set_title('箱线图示例', fontsize=14, fontweight='bold')
ax.set_xlabel('分组', fontsize=12)
ax.set_ylabel('数值', fontsize=12)
ax.grid(axis='y', alpha=0.3)
plt.tight_layout()
```

### 14. 雷达图 (Radar Chart)
```python
import matplotlib
matplotlib.use('agg')
import matplotlib.pyplot as plt
import numpy as np

categories = ['速度', '力量', '防御', '魔法', '幸运']
N = len(categories)

values1 = [80, 90, 70, 85, 95]
values2 = [70, 75, 85, 90, 80]

angles = [n / float(N) * 2 * np.pi for n in range(N)]
angles += angles[:1]

values1 += values1[:1]
values2 += values2[:1]

fig, ax = plt.subplots(figsize=(8, 8), subplot_kw=dict(polar=True))

ax.plot(angles, values1, 'o-', linewidth=2, label='角色A', color='#58A6FF')
ax.fill(angles, values1, alpha=0.25, color='#58A6FF')

ax.plot(angles, values2, 's-', linewidth=2, label='角色B', color='#F85149')
ax.fill(angles, values2, alpha=0.25, color='#F85149')

ax.set_xticks(angles[:-1])
ax.set_xticklabels(categories, fontsize=11)
ax.set_ylim(0, 100)
ax.set_title('雷达图 - 角色能力对比', fontsize=14, fontweight='bold', pad=20)
ax.legend(loc='upper right', bbox_to_anchor=(1.3, 1.1), fontsize=10)
plt.tight_layout()
```

### 15. 时间序列图
```python
import matplotlib
matplotlib.use('agg')
import matplotlib.pyplot as plt
import numpy as np
from datetime import datetime, timedelta

np.random.seed(42)
days = 30
dates = [datetime.now() - timedelta(days=days-i) for i in range(days)]
values = np.cumsum(np.random.randn(days)) + 100

fig, ax = plt.subplots(figsize=(12, 6))
ax.plot(dates, values, color='#58A6FF', linewidth=2, marker='o', markersize=4)
ax.fill_between(dates, values, alpha=0.3, color='#58A6FF')

ax.set_title('30天趋势图', fontsize=14, fontweight='bold')
ax.set_xlabel('日期', fontsize=12)
ax.set_ylabel('数值', fontsize=12)
ax.grid(True, alpha=0.3)

# 格式化x轴日期
plt.xticks(rotation=45)
fig.autofmt_xdate()
plt.tight_layout()
```

## 使用说明

1. 在 App 中点击右上角菜单选择示例
2. 或复制以上任意代码到编辑器
3. 点击 Run Code 执行
4. 观察生成的图表

这些测试代码覆盖了：
- 基础图表类型（柱状图、折线图、饼图、散点图等）
- 复杂图形组合（逻辑图、流程图、小房子）
- 高级图表（3D、热力图、雷达图）
- 多子图布局
- 数学函数可视化
