# LumaGlass

**面向 Android 体验优化的 Flutter Liquid Glass 风格渲染参考实现，并附带一个轻量的 Android Canvas 静态渲染器。**

LumaGlass 适合希望实现半透明、具有景深感和边缘折射感的玻璃界面的开发者。它不是一套完整的 App UI 框架，也不追求物理级光学模拟，而是提供一套**可读、可复用、容易调参，并且尽量控制每帧渲染成本**的实现思路。

核心思路包括：

- 使用真实的 `BackdropFilter` / `ImageFilter.blur` 实现实时背景模糊；
- 根据 `clarity` 动态调整玻璃填充和模糊强度；
- 通过多层窄边缘高光表现玻璃厚度、折射和透光感；
- 将景深阴影绘制在裁剪区域之外，避免玻璃卡片显得“贴”在背景上；
- 使用三个径向渐变光源构造轻量的动态环境光；
- 提供雨水、雪花、流星、星河、爱心等低成本氛围纹理；
- 使用确定性的动画相位，便于静态冻结和 Android Canvas 导出复现；
- 尽量使用 Gradient、Transform、RepaintBoundary 等 GPU 友好的组合，而不是堆叠高成本的全屏动态模糊和复杂路径。

> LumaGlass 是一个独立实现，与 Apple Inc. 无关联，也未获得 Apple 的认可或背书。这里使用 “Liquid Glass” 仅用于描述一种玻璃质感的视觉风格。

---

## 适合什么场景

LumaGlass 更适合作为：

- Liquid Glass 风格的实现参考；
- Flutter 项目中的玻璃卡片、按钮和背景模板；
- Android 上进行 Glass UI 性能实验的起点；
- 将实时 Flutter 视觉近似复现到 Android `Bitmap` / `Canvas` 导出中的示例。

它**不是**：

- Apple Liquid Glass 的官方或等价实现；
- 物理准确的折射 / 光线追踪系统；
- Jetpack Compose UI 组件库；
- 粒子系统或天气模拟引擎；
- 一套完整的应用设计系统。

---

## 功能概览

### Flutter 实时渲染

目前公开 API 保持得比较小。

背景：

```dart
LumaGlassBackdrop(
  mode: LumaGlassBackdropMode.aurora,
  texture: LumaGlassTexture.snowflakes,
  palette: LumaGlassPalette.midnight,
  child: Scaffold(
    backgroundColor: Colors.transparent,
    body: ...,
  ),
)
```

玻璃容器：

```dart
LumaGlassSurface(
  clarity: 55,
  radius: 28,
  padding: const EdgeInsets.all(20),
  child: const Text('Glass content'),
)
```

`clarity` 范围为 `0 ~ 100`：

- `0`：更强的背景模糊和更明显的乳白填充；
- `100`：接近透明，同时保留边缘和景深处理。

---

## 背景模式

LumaGlass 提供三种背景运动方式：

### `static`

冻结在一个确定的视觉相位。

适合：

- 需要低功耗的界面；
- 截图；
- 静态展示；
- 不希望背景持续运动的场景。

### `flow`

三个柔和的径向渐变光源沿屏幕外围缓慢运动。

视觉上有持续流动感，但实际主要依靠：

```text
gradient
+ translation
```

而不是复杂的实时光照模拟。

### `aurora`

仍然只使用三团环境光，但将轨道移到屏幕内部，并加入：

- 不同的椭圆宽高比；
- 不同基础旋转角；
- 很轻的形状呼吸；
- 小幅度旋转摆动。

因此看起来更接近有机的极光光场，但计算成本仍然保持较低。

---

## 氛围纹理

当前包含：

```dart
LumaGlassTexture.none
LumaGlassTexture.rain
LumaGlassTexture.snowflakes
LumaGlassTexture.meteors
LumaGlassTexture.galaxy
LumaGlassTexture.hearts
```

这些效果刻意保持简单。

它们的目标是增加环境氛围，而不是模拟真实天气或粒子物理。

例如雨水、雪花和流星使用固定随机种子生成稳定布局，再由动画相位控制移动，因此不会在每一帧重新生成整个粒子分布。

---

## Glass Surface 是怎么做出来的

很多玻璃效果可以简单理解成：

```text
blur
+ translucent white fill
+ bright border
```

这样确实能得到“磨砂卡片”，但通常很难表现出具有厚度的透明材质。

LumaGlass 将效果拆成几个独立层。

### 1. 背景模糊

Flutter 端使用：

```dart
BackdropFilter
ImageFilter.blur
```

当前实现大致让 `clarity` 对应：

```text
clarity 0   -> sigma ≈ 30
clarity 50  -> sigma ≈ 15
clarity 100 -> sigma ≈ 0
```

---

### 2. 半透明填充

填充不是线性变化，而是使用平方衰减：

```text
fade = 1 - clarity
fill ≈ baseAlpha × fade²
```

这样高透明度区域不会一直残留一层明显的“白雾”。

---

### 3. 阴影放在裁剪区域之外

阴影由外层容器绘制，而不是放进 `ClipRRect`。

这点很重要。

如果阴影和玻璃内部一起裁剪，卡片会失去悬浮感，看起来像直接贴在背景上。

---

### 4. 三层窄边缘

玻璃边缘主要由三层非常窄的光学边缘组成。

#### Directional outer rim

使用细的方向性渐变，建立主要光照方向。

#### Refractive sweep ring

使用很薄的 `SweepGradient`，在边缘交替加入亮色、主题色和暗部，让边缘略微产生类似镜片的膨胀感。

#### Inner transmission rim

最内侧再加入一层轻微的明暗差，表现材质厚度和透光方向。

这些额外效果整体基本控制在距离边缘约 **2 ~ 2.5 logical pixels** 的区域。

中心部分尽量保持安静。

这是 LumaGlass 一个很重要的设计原则：

> **Glass 感主要应该发生在边缘，而不是让整张卡片发光。**

详细说明见：

[`docs/rendering-model.md`](docs/rendering-model.md)

---

## 为什么它可以比较流畅

手机当然有 GPU，Flutter 在 Android 上的图形最终也会交给底层图形管线和 GPU 处理。

但 LumaGlass 的性能思路不是：

> “有 GPU，所以可以随便画。”

而是：

> **尽量只让每一帧做 GPU 擅长、成本相对可控的工作。**

主要策略是：

```text
少量大尺寸 Gradient
+ Transform
+ 确定性动画
+ RepaintBoundary
+ 很窄的边缘效果
+ 低对象分配
```

尽量避免：

```text
每帧复杂的全屏 CustomPainter
+ 大量 Path
+ 数十条动态光线
+ 大范围 MaskFilter.blur
+ 每帧 Random / List / Path 重建
+ 多个全屏 Painter 与 BackdropFilter 叠加
```

例如 Aurora 看起来有比较复杂的有机运动，但实际只是三团径向渐变光：

```text
position
+ scaleX
+ scaleY
+ rotation
```

随时间缓慢变化。

没有在每一帧生成一整片真实极光场。

### Static 模式

如果关闭运动，动画控制器会真正停止，而不是保持每帧 tick 但把变化幅度设为 0。

这对低功耗和长时间展示也很重要。

详细说明见：

[`docs/performance.md`](docs/performance.md)

---

## Android Canvas 参考渲染器

`android-renderer/` 中包含一个基于 `android.graphics.Canvas` 的静态参考实现。

它可以近似复现：

- 三光源背景；
- Flow / Aurora 在指定动画相位下的位置；
- 雨水；
- 雪花；
- 流星；
- 星河；
- 爱心；
- 半透明玻璃填充；
- 三层窄边缘。

典型用途：

- 图片导出；
- 分享图片；
- 缩略图；
- 离屏生成；
- 作为未来 Compose 实现的参考。

### 注意：Canvas 版本不提供真正的实时 Backdrop Blur

单独一个 `Canvas` 并不会自动知道玻璃后面的实时内容。

如果需要导出带模糊的玻璃效果，通常可以：

1. 先渲染完整背景 / 内容 Bitmap；
2. 对需要的区域做模糊；
3. 把模糊结果合成回输出图片；
4. 再使用 Canvas renderer 绘制填充和玻璃边缘。

Android 说明见：

[`docs/android-notes.md`](docs/android-notes.md)

---

## 项目结构

```text
LumaGlass/
├── lib/
│   ├── luma_glass.dart
│   └── src/
│       ├── backdrop.dart
│       ├── config.dart
│       ├── palette.dart
│       └── surface.dart
│
├── example/
│   └── lib/main.dart
│
├── android-renderer/
│   └── src/main/java/io/github/lumaglass/
│
├── docs/
│   ├── rendering-model.md
│   ├── performance.md
│   ├── android-notes.md
│   └── design-guidelines.md
│
├── test/
├── CHANGELOG.md
├── CONTRIBUTING.md
└── LICENSE
```

---

## 运行示例

仓库默认不提交 Flutter 自动生成的平台工程。

如果 `example/android/` 尚不存在：

```bash
cd example
flutter create --platforms=android .
flutter pub get
flutter run
```

如果已经生成 Android 工程：

```bash
cd example
flutter pub get
flutter run
```

指定 Android 设备：

```bash
flutter devices
flutter run -d <device-id>
```

生成 Release APK：

```bash
flutter build apk --release
```

输出通常位于：

```text
example/build/app/outputs/flutter-apk/app-release.apk
```

---

## 本地引用

在另一个 Flutter 工程中：

```yaml
dependencies:
  luma_glass:
    path: ../LumaGlass
```

然后：

```dart
import 'package:luma_glass/luma_glass.dart';
```

---

## 开发与检查

仓库根目录：

```bash
flutter pub get
flutter analyze
flutter test
```

示例工程：

```bash
cd example
flutter pub get
flutter run
```

建议最终在**真实 Android 设备**上测试，因为模拟器的 GPU、驱动和合成性能不能完全代表真实手机。

尤其应检查：

- 多个 Glass Surface 同时出现时的性能；
- 背景运动时的滚动；
- Aurora 模式；
- Rain / Snowflakes 动画；
- 不同 clarity 下的模糊成本；
- Release 模式而不是仅使用 Debug 判断性能。

---

## 当前定位

`0.1.0` 是一个**参考实现级的第一版**。

它当前最关注：

- 代码是否容易阅读；
- Liquid Glass 的视觉思路是否容易理解；
- 在 Android Flutter 应用中是否具有可预测的性能；
- 是否方便开发者继续实验和修改；
- Flutter 和 Android Canvas 两端是否能共享相似的视觉语言。

它不承诺：

- 完全物理准确；
- 与任何平台官方 Glass 实现完全一致；
- 所有设备上具有相同的性能表现。

可能的后续方向包括：

- Jetpack Compose 版本；
- 通用 Glass Navigation Bar；
- Golden Image Tests；
- Flutter / Android renderer 的视觉一致性测试；
- 更完整的参数化 API。

---

## 性能建议

在正式应用中使用前，建议：

1. 在中端 Android 真机上做 Profile；
2. 观察 UI / Raster 帧耗时；
3. 测试多个玻璃层同时存在的页面；
4. 测试背景动画运行时的滚动；
5. 优先减少纹理密度，而不是继续提高模糊复杂度；
6. 不要因为设备有 GPU，就默认所有实时光学效果都是免费的。

一句话总结：

> **流畅的 Liquid Glass，不是靠堆更多特效，而是把有限的视觉预算花在最能产生玻璃感的地方。**

---

## License

Apache License 2.0。

详见 [`LICENSE`](LICENSE)。

