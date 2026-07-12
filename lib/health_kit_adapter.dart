// 健康数据穿戴设备适配器（适配器模式）
// 架构目标（对应需求文档第六.2条）：
//   "IM、AI、推送、OSS 文件存储全部统一封装适配器，
//    后期更换第三方服务商无需大面积修改业务代码"
//
// 本文件封装健康数据源适配器。业务层（health_screen 等）
// 只依赖 HealthKitAdapter 抽象接口，不依赖任何具体厂商 SDK。
// 切换/新增厂商时，只需新增 Adapter 实现，业务代码零修改。
//
// 当前实现：
//   - HuaweiHealthKitAdapter：华为 Health Kit（HMS Core）
//     真实接入需 Android 平台 + HMS Core SDK + 华为开发者账号授权
//     Demo 用模拟数据回流，展示同步效果
//   - AppleHealthKitAdapter：Apple Health（预留，iOS 真实接入时实现）
//   - XiaomiHealthAdapter：小米运动健康（预留）
//
// 真实接入华为 Health Kit 的步骤（落地参考）：
//   1. 华为开发者联盟注册应用，申请 Health Kit 权限
//   2. Flutter 项目集成 hms_health 系列插件（pubspec.yaml 添加依赖）
//   3. 在 Android 原生层配置 agconnect-services.json
//   4. 运行时调用 HuaweiIdAuthService 申请账号授权
//   5. 调用 HealthKit 接口：
//      - HiHealthDataController.readTodayStepData
//      - HiHealthDataController.readHeartRateData
//      - HiHealthDataController.readSleepData
//   6. 数据格式：DTO → 统一 DeviceHealthData（本文件定义）
//
// 权限与合规要点：
//   - 必须在隐私协议中告知用户将读取健康数据
//   - 动态申请 HMS Core 健康数据权限
//   - 用户可随时撤销授权，App 需处理授权失败降级

import 'dart:math';

/// 统一健康数据 DTO（设备同步回来的原始数据）
/// 业务层只认这个结构，不认任何厂商私有格式
class DeviceHealthData {
  final int steps;
  final int heartRate; // 静息心率 次/分
  final int sleepMinutes; // 睡眠时长（分钟）
  final int systolic; // 收缩压（如设备支持）
  final int diastolic; // 舒张压
  final DateTime timestamp;
  final String source; // 数据来源标识
  // 睡眠详情（华为 Health Kit sleep segment）
  final String? bedTime; // 入睡时间 HH:mm
  final String? wakeTime; // 起床时间 HH:mm
  final int? deepSleepMinutes; // 深睡时长（分钟）
  final int? lightSleepMinutes; // 浅睡时长（分钟）
  final int? remSleepMinutes; // 快速眼动时长（分钟）
  final int? awakeCount; // 夜间清醒次数
  // 扩展体征
  final int? spo2; // 血氧饱和度 %
  final int? stress; // 压力指数 0-100
  final int? calories; // 消耗热量 kcal
  final int? activeMinutes; // 活动时长（分钟）

  const DeviceHealthData({
    required this.steps,
    required this.heartRate,
    required this.sleepMinutes,
    required this.systolic,
    required this.diastolic,
    required this.timestamp,
    required this.source,
    this.bedTime,
    this.wakeTime,
    this.deepSleepMinutes,
    this.lightSleepMinutes,
    this.remSleepMinutes,
    this.awakeCount,
    this.spo2,
    this.stress,
    this.calories,
    this.activeMinutes,
  });

  factory DeviceHealthData.empty() => DeviceHealthData(
        steps: 0,
        heartRate: 0,
        sleepMinutes: 0,
        systolic: 0,
        diastolic: 0,
        timestamp: DateTime.now(),
        source: '',
      );
}

/// 同步状态
enum SyncStatus { idle, connecting, syncing, success, failed, denied }

/// 健康数据适配器抽象（适配器模式核心接口）
/// 所有厂商实现必须实现此接口；业务层只依赖此抽象
abstract class HealthKitAdapter {
  /// 适配器显示名（如"华为运动健康"）
  String get displayName;

  /// 厂商标识（如 huawei / apple / xiaomi）
  String get vendorId;

  /// 图标标识（用于 UI）
  String get iconAsset;

  /// 是否已授权
  Future<bool> isAuthorized();

  /// 申请授权（弹出厂商授权页）
  Future<bool> requestAuth();

  /// 同步今日健康数据
  /// 返回 null 表示同步失败
  Future<DeviceHealthData?> syncToday();

  /// 同步历史 N 天数据（用于初始化导入）
  Future<List<DeviceHealthData>> syncHistory(int days);
}

/// ============== 华为 Health Kit 适配器 ==============
class HuaweiHealthKitAdapter implements HealthKitAdapter {
  @override
  String get displayName => '华为运动健康';

  @override
  String get vendorId => 'huawei';

  @override
  String get iconAsset => 'huawei_health';

  bool _authorized = false;

  @override
  Future<bool> isAuthorized() async {
    // 真实实现：查询 HMS Core Auth Hat
    await Future.delayed(const Duration(milliseconds: 100));
    return _authorized;
  }

  @override
  Future<bool> requestAuth() async {
    // 真实实现：
    //   final auth = HuaweiIdAuthServiceImpl();
    //   final result = await auth.signIn();
    //   _authorized = result.status == 0;
    // Demo：模拟授权流程
    await Future.delayed(const Duration(milliseconds: 800));
    _authorized = true;
    return _authorized;
  }

  @override
  Future<DeviceHealthData?> syncToday() async {
    if (!_authorized) {
      final ok = await requestAuth();
      if (!ok) return null;
    }
    // 真实实现：
    //   final ctrl = HiHealthDataController();
    //   final steps = await ctrl.readTodayStepData();
    //   final hr = await ctrl.readHeartRateData();
    //   final sleep = await ctrl.readSleepData();
    //   final sample = await ctrl.readSpO2Data();
    //   final stress = await ctrl.readStressData();
    // Demo：模拟华为手表数据回流（含睡眠详情、血氧、压力等）
    await Future.delayed(const Duration(milliseconds: 1200));
    final rnd = Random();
    final sleepMin = 360 + rnd.nextInt(120);
    final deep = (sleepMin * 0.22).round();
    final light = (sleepMin * 0.55).round();
    final rem = sleepMin - deep - light;
    return DeviceHealthData(
      steps: 4000 + rnd.nextInt(6000),
      heartRate: 68 + rnd.nextInt(20),
      sleepMinutes: sleepMin,
      systolic: 118 + rnd.nextInt(20),
      diastolic: 72 + rnd.nextInt(16),
      timestamp: DateTime.now(),
      source: '华为手表 GT4',
      bedTime: '23:${rnd.nextBool() ? "12" : "38"}',
      wakeTime: '06:${rnd.nextBool() ? "45" : "20"}',
      deepSleepMinutes: deep,
      lightSleepMinutes: light,
      remSleepMinutes: rem,
      awakeCount: rnd.nextInt(3),
      spo2: 95 + rnd.nextInt(4),
      stress: 25 + rnd.nextInt(40),
      calories: 1400 + rnd.nextInt(600),
      activeMinutes: 30 + rnd.nextInt(60),
    );
  }

  @override
  Future<List<DeviceHealthData>> syncHistory(int days) async {
    if (!_authorized) {
      final ok = await requestAuth();
      if (!ok) return [];
    }
    await Future.delayed(const Duration(milliseconds: 800));
    final rnd = Random();
    final now = DateTime.now();
    return List.generate(days, (i) {
      final d = now.subtract(Duration(days: i));
      return DeviceHealthData(
        steps: 3000 + rnd.nextInt(8000),
        heartRate: 65 + rnd.nextInt(20),
        sleepMinutes: 330 + rnd.nextInt(150),
        systolic: 115 + rnd.nextInt(25),
        diastolic: 70 + rnd.nextInt(18),
        timestamp: d,
        source: '华为手表 GT4',
      );
    });
  }
}

/// ============== Apple Health 适配器（预留，iOS 真实接入时实现） ==============
class AppleHealthKitAdapter implements HealthKitAdapter {
  @override
  String get displayName => 'Apple 健康';

  @override
  String get vendorId => 'apple';

  @override
  String get iconAsset => 'apple_health';

  @override
  Future<bool> isAuthorized() async => false;

  @override
  Future<bool> requestAuth() async => false;

  @override
  Future<DeviceHealthData?> syncToday() async => null;

  @override
  Future<List<DeviceHealthData>> syncHistory(int days) async => [];
}

/// ============== 小米运动健康适配器（预留） ==============
class XiaomiHealthAdapter implements HealthKitAdapter {
  @override
  String get displayName => '小米运动健康';

  @override
  String get vendorId => 'xiaomi';

  @override
  String get iconAsset => 'xiaomi_health';

  @override
  Future<bool> isAuthorized() async => false;

  @override
  Future<bool> requestAuth() async => false;

  @override
  Future<DeviceHealthData?> syncToday() async => null;

  @override
  Future<List<DeviceHealthData>> syncHistory(int days) async => [];
}

/// ============== 适配器注册中心（工厂 + 切换） ==============
/// 业务层通过 HealthKitRegistry 获取当前适配器，
/// 切换厂商时只需改 current 指向，业务代码零修改
class HealthKitRegistry {
  HealthKitRegistry._();
  static final HealthKitRegistry instance = HealthKitRegistry._();

  /// 已注册的全部适配器
  final List<HealthKitAdapter> _adapters = [
    HuaweiHealthKitAdapter(),
    AppleHealthKitAdapter(),
    XiaomiHealthAdapter(),
  ];
  List<HealthKitAdapter> get all => List.unmodifiable(_adapters);

  /// 当前选中的适配器（默认华为）
  HealthKitAdapter _current = HuaweiHealthKitAdapter();
  HealthKitAdapter get current => _current;

  /// 切换适配器
  void switchTo(String vendorId) {
    for (final a in _adapters) {
      if (a.vendorId == vendorId) {
        _current = a;
        return;
      }
    }
  }
}
