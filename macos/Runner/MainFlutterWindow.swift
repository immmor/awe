import Cocoa
import EventKit
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let minSize = NSSize(width: 380, height: 600)

    self.minSize = minSize
    self.contentViewController = flutterViewController

    var frame = self.frame
    frame.size.width = max(frame.size.width, minSize.width)
    frame.size.height = max(frame.size.height, minSize.height)
    self.setFrame(frame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    let channel = FlutterMethodChannel(
      name: "awe/calendar",
      binaryMessenger: flutterViewController.engine.binaryMessenger
    )
    CalendarChannel.register(with: channel)

    super.awakeFromNib()
  }
}

/// 通过 EventKit 读取本机日历，由系统弹窗完成授权。
private enum CalendarChannel {
  private static let store = EKEventStore()

  static func register(with channel: FlutterMethodChannel) {
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "todayEvents":
        fetchToday(result: result)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private static func fetchToday(result: @escaping FlutterResult) {
    requestAccess { granted in
      guard granted else {
        DispatchQueue.main.async {
          result(FlutterError(
            code: "denied",
            message: "日历权限被拒绝，请在系统设置 → 隐私与安全性 → 日历中允许 awe。",
            details: nil
          ))
        }
        return
      }

      let calendar = Calendar.current
      let start = calendar.startOfDay(for: Date())
      guard let end = calendar.date(byAdding: .day, value: 1, to: start) else {
        DispatchQueue.main.async {
          result(FlutterError(code: "range", message: "无法计算今天的日期范围", details: nil))
        }
        return
      }

      let predicate = store.predicateForEvents(withStart: start, end: end, calendars: nil)
      let events = store.events(matching: predicate).sorted { $0.startDate < $1.startDate }

      let formatter = ISO8601DateFormatter()
      let payload: [[String: Any]] = events.map { event in
        [
          "title": event.title ?? "未命名日程",
          "start": formatter.string(from: event.startDate),
          "end": formatter.string(from: event.endDate),
          "location": event.location ?? "",
          "allDay": event.isAllDay,
        ]
      }

      DispatchQueue.main.async { result(payload) }
    }
  }

  private static func requestAccess(_ completion: @escaping (Bool) -> Void) {
    if #available(macOS 14.0, *) {
      store.requestFullAccessToEvents { granted, _ in completion(granted) }
    } else {
      store.requestAccess(to: .event) { granted, _ in completion(granted) }
    }
  }
}
