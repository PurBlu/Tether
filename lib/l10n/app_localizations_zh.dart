// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Tether';

  @override
  String get navTouchpad => '触摸板';

  @override
  String get navKeyboard => '键盘';

  @override
  String get navDevice => '设备';

  @override
  String get navSettings => '设置';

  @override
  String connectedTo(String name) {
    return '已连接 $name';
  }

  @override
  String get notConnected => '未连接';

  @override
  String get notConnectedMac => '未连接 Mac';

  @override
  String get recovering => '正在恢复连接…';

  @override
  String get sendFailedOffline => '发送失败：当前未连接 Mac';

  @override
  String get refresh => '刷新';

  @override
  String get clear => '清空';

  @override
  String get copy => '复制';

  @override
  String get done => '完成';

  @override
  String get back => '返回';

  @override
  String get online => '在线';

  @override
  String get tpHintConnected => '单指移动 · 轻点左键 · 双指滚动 · 双指轻点为右键 · 连点两下为双击';

  @override
  String get tpHintDisconnected => '请先在「设备」页开启配对模式，再于 Mac 蓝牙列表中选择 Tether';

  @override
  String get tpPadHintConnected => '在此区域滑动即可控制 Mac 指针';

  @override
  String get tpPadHintDisconnected => '未连接';

  @override
  String get tpPadLegendConnected => '轻点：左键　双指轻点：右键　双指滑动：滚动';

  @override
  String get tpPadLegendDisconnected => '连接成功后此区域方可使用';

  @override
  String get tpWarnNotConnected => '尚未连接 Mac，请先在「设备」页开启配对模式';

  @override
  String get tpHelpTitle => '手势说明';

  @override
  String get tpHelpMoveName => '单指滑动';

  @override
  String get tpHelpMoveDesc => '移动 Mac 指针';

  @override
  String get tpHelpTapName => '单指轻点';

  @override
  String get tpHelpTapDesc => '鼠标左键；连点两下为双击';

  @override
  String get tpHelpTwoTapName => '双指轻点';

  @override
  String get tpHelpTwoTapDesc => '鼠标右键';

  @override
  String get tpHelpScrollName => '双指滑动';

  @override
  String get tpHelpScrollDesc => '页面滚动';

  @override
  String get tpHelpDragName => '按住后滑动';

  @override
  String get tpHelpDragDesc => '拖动窗口或选中文字';

  @override
  String get mediaVolumeDown => '音量−';

  @override
  String get mediaPlayPause => '播放/暂停';

  @override
  String get mediaVolumeUp => '音量+';

  @override
  String get mediaMute => '静音';

  @override
  String get mediaFallbackNote => '媒体键当前为兼容模式：发送 F10/F11/F12/F14';

  @override
  String get kbTitle => '键盘';

  @override
  String get kbImeHelpTooltip => '中文输入说明';

  @override
  String get kbWarnTitle => '输入中文需启用「Unicode 十六进制输入」';

  @override
  String get kbWarnBody =>
      'Mac 端：系统设置 → 键盘 → 输入法 → 编辑 → 添加「Unicode 十六进制输入」，随后在本页启用下方开关。未启用时仅可输入英文与符号。';

  @override
  String get kbUnicodeSwitch => '已启用 Unicode Hex 模式';

  @override
  String get kbHintZh => '输入要发送的文字（支持中文）';

  @override
  String get kbHintAscii => '输入要发送的文字（仅 ASCII）';

  @override
  String get kbClear => '清空';

  @override
  String get kbCjkWarning => '检测到中文内容，但 Unicode Hex 模式尚未启用，当前无法输出字符，请先启用上方开关。';

  @override
  String get kbPreparing => '准备发送…';

  @override
  String kbSending(int done, int total) {
    return '发送中 $done/$total';
  }

  @override
  String get kbSend => '发送到 Mac';

  @override
  String get kbSendOffline => '发送（未连接）';

  @override
  String get kbEnter => 'Return';

  @override
  String get kbShortcutsTitle => '常用快捷键';

  @override
  String get kbShortcutsHint => '点击即可发送至 Mac';

  @override
  String kbSent(int count) {
    return '已发送 $count 个字符';
  }

  @override
  String kbSentShortcut(String combo) {
    return '已发送 $combo';
  }

  @override
  String get kbSendFailed => '发送失败：未连接';

  @override
  String get kbEmptyInput => '请先输入要发送的内容';

  @override
  String get kbNotPaired => '尚未连接 Mac，请先完成配对';

  @override
  String get kbImeSheetTitle => '在 Mac 上输入中文的步骤';

  @override
  String get kbImeStep1 => '1. 在 Mac 上打开「系统设置 → 键盘 → 输入法 → 编辑」';

  @override
  String get kbImeStep2 => '2. 点击「+」，搜索 Unicode，添加「Unicode 十六进制输入」';

  @override
  String get kbImeStep3 => '3. 在 Mac 右上角菜单切换至该输入法';

  @override
  String get kbImeStep4 => '4. 返回本页，启用「Unicode Hex 模式」';

  @override
  String get kbImeStep5 => '5. 输入中文后点击发送（每个字符约 0.2 秒）';

  @override
  String get kbImeNote =>
      '该方案依赖 Mac 自带输入法将 4 位十六进制转换为字符，因此必须切换至该输入法，否则中文无法输出。基本多文种平面之外的字符（例如多数表情符号）不受支持。';

  @override
  String get scCopy => '复制';

  @override
  String get scPaste => '粘贴';

  @override
  String get scCut => '剪切';

  @override
  String get scSelectAll => '全选';

  @override
  String get scUndo => '撤销';

  @override
  String get scRedo => '重做';

  @override
  String get scSave => '保存';

  @override
  String get scFind => '查找';

  @override
  String get scCloseWindow => '关闭窗口';

  @override
  String get scQuit => '退出 App';

  @override
  String get scHide => '隐藏窗口';

  @override
  String get scAppSwitcher => '切换 App';

  @override
  String get scWindowSwitcher => '切换窗口';

  @override
  String get scSpotlight => '聚焦搜索';

  @override
  String get scInputSource => '切换输入法';

  @override
  String get scLockScreen => '锁屏';

  @override
  String get scForceQuit => '强制退出';

  @override
  String get scScreenshotFull => '截全屏';

  @override
  String get scScreenshotArea => '截图选区';

  @override
  String get scLineStart => '行首';

  @override
  String get scLineEnd => '行尾';

  @override
  String get dvTitle => '设备';

  @override
  String get dvRefreshTooltip => '刷新状态';

  @override
  String get dvRefreshed => '状态已刷新';

  @override
  String get dvRecoveringHint => '已保持 HID 广播，Mac 唤醒后会自动连回来，无需重新配对';

  @override
  String get dvRegisteredHint => 'HID 已注册，等待 Mac 连接';

  @override
  String get dvUnregisteredHint => 'HID 未注册，请点击下方按钮';

  @override
  String get dvLogTitle => '调试日志（最近 100 条）';

  @override
  String get dvLogHint => '指针或按键无响应时，请点击「复制」并提交日志以便定位问题';

  @override
  String get dvLocalInfo => '本机信息';

  @override
  String get dvDeviceName => '设备名';

  @override
  String get dvBtAddress => '蓝牙地址';

  @override
  String get dvNeedPermission => '需要蓝牙权限';

  @override
  String get dvSystem => '系统';

  @override
  String get dvDiscoverable => '可被发现';

  @override
  String get dvYes => '是（5 分钟内）';

  @override
  String get dvNo => '否';

  @override
  String get dvEnablePairing => '开启配对模式';

  @override
  String get dvReenablePairing => '重新开启配对模式';

  @override
  String get dvPairingOn => '已开启可被发现，请在 Mac 上连接 Tether';

  @override
  String get dvPairingFail => '未能开启，请检查蓝牙开关与权限设置';

  @override
  String get dvOpenBtSettings => '打开本机蓝牙设置';

  @override
  String get dvRebroadcast => '连接异常时重新广播 HID（无需重新配对）';

  @override
  String get dvRebroadcastDone => '已重新广播，请在 Mac 蓝牙列表中点击 Tether';

  @override
  String get dvPairStepsTitle => '配对步骤';

  @override
  String get dvPairStepsSub => '首次连接约需 30 秒';

  @override
  String get dvStep1Title => '点击上方「开启配对模式」';

  @override
  String get dvStep1Desc => '系统提示「允许被附近设备发现」时，请选择允许';

  @override
  String get dvStep2Title => '在 Mac 上打开「系统设置 → 蓝牙」';

  @override
  String get dvStep2Desc => '无需在手机上搜索 Mac，连接由 Mac 发起';

  @override
  String get dvStep3Title => '在设备列表中选择 Tether';

  @override
  String get dvStep3Desc => '若列表未显示，请等待 10 秒后重新打开蓝牙列表';

  @override
  String get dvStep4Title => '在 Mac 上接受配对请求';

  @override
  String get dvStep4Desc => '若手机通知栏同时出现配对请求，请一并允许';

  @override
  String get dvStep5Title => '返回本页显示「已连接」后即可使用';

  @override
  String get dvStep5Desc => 'macOS 会将其识别为标准的蓝牙键盘与鼠标';

  @override
  String get dvFaqTitle => '连接故障排查';

  @override
  String get dvFaq1Title => '① 系统版本';

  @override
  String get dvFaq1Body => '蓝牙 HID 需要 Android 9 及以上版本，低于该版本的设备不支持此功能。';

  @override
  String get dvFaq2Title => '② 权限';

  @override
  String get dvFaq2Body =>
      '小米、华为、OPPO、vivo 等定制系统：进入「设置 → 应用 → Tether → 权限」，将「附近的设备」设为允许，并将省电策略设为「不限制」。';

  @override
  String get dvFaq3Title => '③ 连接方向';

  @override
  String get dvFaq3Body => '连接由 Mac 主动发起，手机端仅需开启「可被发现」，无需搜索 Mac。';

  @override
  String get dvFaq4Title => '④ 移除旧的设备记录';

  @override
  String get dvFaq4Body =>
      '若 Mac 蓝牙列表中已存在 Tether，请先选择「移除设备」再重新配对。残留记录会导致连接停留在「已配对未连接」状态。';

  @override
  String get dvFaq5Title => '⑤ 系统弹窗';

  @override
  String get dvFaq5Body => '手机通知栏出现「蓝牙配对请求」时必须选择允许，此项最易被忽略。';

  @override
  String get dvFaq6Title => '⑥ 干扰';

  @override
  String get dvFaq6Body =>
      '建议手机与 Mac 保持在 3 米范围内并避免隔墙；2.4GHz Wi-Fi 与蓝牙同时使用时可能出现偶发不稳定。';

  @override
  String get dvFaq7Title => '⑦ 已连接但无响应';

  @override
  String get dvFaq7Body =>
      '请查看下方调试日志：滑动触摸板时若无 SEND 记录，说明触摸事件未送达；若存在 SEND 记录但 Mac 无响应，请复制日志以便进一步分析。';

  @override
  String get dvKeepAwakeTitle => '连上后保持屏幕常亮';

  @override
  String get dvKeepAwakeSub => '避免手机息屏导致蓝牙降速';

  @override
  String get dvUptime => '已连接时长';

  @override
  String get dvHidState => 'HID 状态';

  @override
  String get dvRegistered => '已注册';

  @override
  String get dvUnregistered => '未注册';

  @override
  String get dvDisconnect => '断开连接';

  @override
  String get dvDisconnectedToast => '已断开，且不会自动重连';

  @override
  String get dvManualDisconnectHint => '主动断开后应用不会自动重连，如需恢复请点击下方按钮。';

  @override
  String get dvReconnectPairing => '重新连接 / 再次开启配对';

  @override
  String get dvReconnectedToast => '已重新开启配对模式，请在 Mac 上连接';

  @override
  String get stTitle => '设置';

  @override
  String get stPointerSection => '指针';

  @override
  String get stPointerSub => '调整指针与滚动的响应速度';

  @override
  String get stSpeed => '指针速度';

  @override
  String get stSpeedHint1 => '滑杆按指数增长：左侧调节精细，右侧最高可至 8 倍。';

  @override
  String get stSpeedHint2 => '27 寸显示器通常落在 2.5× 至 4× 区间；若 3× 仍偏慢，请继续向右调节。';

  @override
  String get stAccel => '指针加速';

  @override
  String get stScrollSpeed => '滚动速度';

  @override
  String get stScrollHint => '双指上下滑动时的滚动幅度';

  @override
  String get stInvertScroll => '反转滚动方向';

  @override
  String get stInvertScrollSub => '当滚动方向与手指移动方向相反时启用';

  @override
  String get stCalibSection => '方向校准';

  @override
  String get stConnectedChip => '已连接';

  @override
  String get stCalibButton => '一键指针校准向导';

  @override
  String get stCalibHint => '如不确定如何设置，可使用校准向导：依次确认四个方向，系统会自动修正下方开关。';

  @override
  String get stSwapXY => '交换 X / Y 轴';

  @override
  String get stSwapXYSub => '当上下移动表现为左右移动时启用';

  @override
  String get stInvertX => '反转 X 轴';

  @override
  String get stInvertXSub => '当左右方向相反时启用';

  @override
  String get stInvertY => '反转 Y 轴';

  @override
  String get stInvertYSub => '当上下方向相反时启用';

  @override
  String get stReset => '恢复默认';

  @override
  String get stResetDone => '已恢复默认方向与灵敏度';

  @override
  String get stInputSection => '输入';

  @override
  String get stUnicode => 'Unicode Hex 模式（输入中文用）';

  @override
  String get stUnicodeSub => '需先在 Mac 中添加「Unicode 十六进制输入」输入法并切换至该输入法';

  @override
  String get stMediaFallback => '媒体键改用 F 键（兼容模式）';

  @override
  String get stMediaFallbackSub => '媒体键无响应时启用，改为发送 F10/F11/F12/F14';

  @override
  String get stSystemSection => '系统';

  @override
  String get stLockKeep => '锁屏后保持连接';

  @override
  String get stLockKeepSub => '通过前台服务与唤醒锁维持连接，锁屏或 Mac 休眠后可自动恢复，无需重新配对';

  @override
  String get stLockKeepSubEnd => '（会略微增加耗电，建议开启）';

  @override
  String get stLockKeepOn => '已开启：锁屏后连接会尽量保持';

  @override
  String get stLockKeepOff => '已关闭：锁屏后可能断连';

  @override
  String get stKeepAwake => '保持屏幕常亮';

  @override
  String get stKeepAwakeSub => '使用期间保持屏幕常亮';

  @override
  String get stAutoReconnect => '启动时自动重连';

  @override
  String get stAutoReconnectSub => '仅在应用冷启动时尝试一次；主动断开的连接不会被自动恢复';

  @override
  String get stAutoReconnectOn => '下次启动会尝试自动重连';

  @override
  String get stAutoReconnectOff => '已关闭自动重连';

  @override
  String get stAboutTitle => '关于 Tether';

  @override
  String get stGainLevel1 => '精细：适合小屏逐像素点选';

  @override
  String get stGainLevel2 => '标准：接近 Mac 触控板';

  @override
  String get stGainLevel3 => '快：日常大屏常用';

  @override
  String get stGainLevel4 => '很快：27 寸 / 多屏';

  @override
  String get stGainLevel5 => '极快：4K 大屏';

  @override
  String get stAccelLevel1 => '关闭：慢移快移同一速度，最可控';

  @override
  String get stAccelLevel2 => '轻：慢移精细，快扫略加速';

  @override
  String get stAccelLevel3 => '标准：类似 macOS 触控板';

  @override
  String get stAccelLevel4 => '强：轻扫即跨越半个屏幕';

  @override
  String get stAxisDefault => '默认方向';

  @override
  String get stAxisSwap => 'X/Y 已交换';

  @override
  String get stAxisInvX => 'X 已反转';

  @override
  String get stAxisInvY => 'Y 已反转';

  @override
  String get calTitle => '指针校准向导';

  @override
  String calStep(int index) {
    return '第 $index / 4 步';
  }

  @override
  String calFixedTimes(int count) {
    return '已自动修正 $count 次';
  }

  @override
  String calMoving(String dir) {
    return '正在把指针往「$dir」推…';
  }

  @override
  String get calWatch => '请观察 Mac 屏幕上的指针';

  @override
  String get calQuestion => '刚才那一下，指针实际往哪个方向走了？';

  @override
  String get calHowTo => '点击下方按钮后，应用将固定移动 40 像素，请观察后再作答。';

  @override
  String calTest(String dir) {
    return '测试$dir';
  }

  @override
  String get calWhereNow => '指针实际往哪走了？';

  @override
  String get calNoMovement => '完全没动';

  @override
  String get calManualTitle => '自动修正未生效，请手动调整下列选项';

  @override
  String get calSwapSub => '上下移动变成了左右移动';

  @override
  String get calInvXSub => '左右相反';

  @override
  String get calInvYSub => '上下相反';

  @override
  String get calRetest => '改好了，再测一次';

  @override
  String get calSkip => '跳过这一步';

  @override
  String get calNeedConnection => '校准需要先连接 Mac';

  @override
  String get calNeedConnectionBody => '校准依赖真实的指针反馈判断方向，请先在「设备」页完成配对。';

  @override
  String get calDoneTitle => '校准完成，已保存';

  @override
  String get calDoneBody => '四个方向已全部匹配。更换手机或重装应用后可再次校准。';

  @override
  String get calFinish => '完成';

  @override
  String get calAgain => '再校准一次';

  @override
  String get calNoMovementToast => '指针未移动：请先确认「设备」页显示已连接；若已连接仍无响应，请复制调试日志以便分析';

  @override
  String calCorrectToast(String dir) {
    return '「$dir」方向正确';
  }

  @override
  String get calManualFallbackToast => '自动修正两次仍未生效，请手动调整下方开关';

  @override
  String get calFixInvX => '检测到左右反向，已自动勾选【反转 X 轴】';

  @override
  String get calFixInvY => '检测到上下反向，已自动勾选【反转 Y 轴】';

  @override
  String get calFixSwap => '检测到轴序错乱，已自动交换【X/Y 轴】';

  @override
  String get dirRight => '右';

  @override
  String get dirLeft => '左';

  @override
  String get dirUp => '上';

  @override
  String get dirDown => '下';

  @override
  String get logTitle => '运行日志';

  @override
  String get logCopyAll => '复制全部日志';

  @override
  String get logCopied => '日志已复制，可直接粘贴提交';

  @override
  String get logEmpty => '暂无日志';

  @override
  String durHours(int h, int m) {
    return '$h 小时 $m 分';
  }

  @override
  String durMinutes(int m, int s) {
    return '$m 分 $s 秒';
  }

  @override
  String durSeconds(int s) {
    return '$s 秒';
  }

  @override
  String get stHelpSection => '帮助';

  @override
  String get stReplayGuide => '重新查看使用向导';

  @override
  String get stReplayGuideSub => '再次演示配对流程与可调整的选项';

  @override
  String get stAboutVersion => '版本 1.2.0';

  @override
  String get stSectionPointer => '指针';

  @override
  String get stSectionCalibration => '校准';

  @override
  String get stSectionInput => '输入';

  @override
  String get stSectionConnection => '连接';

  @override
  String get stSectionAbout => '关于';

  @override
  String get obSkip => '跳过';

  @override
  String get obNext => '下一步';

  @override
  String get obStart => '开始使用';

  @override
  String obStep(int i, int n) {
    return '第 $i 步，共 $n 步';
  }

  @override
  String get obWelcomeTitle => '让手机成为 Mac 的键盘';

  @override
  String get obWelcomeBody =>
      'Tether 将手机作为标准的蓝牙键盘与触控板提供给 Mac。Mac 端无需安装任何软件，数据不出本机。';

  @override
  String get obPoint1Title => '触控板与键盘';

  @override
  String get obPoint1Body => '手势操作、21 项 macOS 快捷键、自由文本输入与独立 Return 键。';

  @override
  String get obPoint2Title => '中文输入';

  @override
  String get obPoint2Body => '借助 macOS 的 Unicode 十六进制输入法实现，应用内提供设置步骤。';

  @override
  String get obPoint3Title => '连接稳定';

  @override
  String get obPoint3Body => '锁屏后连接保持，异常断开后自动恢复。';

  @override
  String get obPairTitle => '与 Mac 配对';

  @override
  String get obPairBody => '点击下方按钮并允许系统弹窗，随后在 Mac 的「系统设置 → 蓝牙」中选择 Tether。';

  @override
  String get obPairAction => '开启配对模式';

  @override
  String get obPairWaiting => '等待 Mac 连接…';

  @override
  String get obPairDone => 'Mac 已连接。';

  @override
  String get obPairTip => '连接由 Mac 发起，手机仅负责可被发现。';

  @override
  String get obDoneTitle => '设置完成';

  @override
  String get obDoneBody => '指针速度、滚动、方向校准与输入选项均可随时在设置中调整。';

  @override
  String get obDoneHint => '如需再次查看，请前往「设置 → 帮助」。';
}
