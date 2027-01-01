import AppKit

// Observe only the unmodified app opened by the installed launcher on a disposable Mac.
@main enum InstalledWindow {
  @MainActor static func wait(seconds: TimeInterval, until ready: () -> Bool) -> Bool {
    let deadline = ProcessInfo.processInfo.systemUptime + seconds
    repeat {
      if ready() { return true }
      RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.1))
    } while ProcessInfo.processInfo.systemUptime < deadline
    return false
  }

  @MainActor static func main() {
    let env = ProcessInfo.processInfo.environment
    guard env["GITHUB_ACTIONS"] == "true", env["RUNNER_ENVIRONMENT"] == "github-hosted",
      getuid() != 0, CommandLine.arguments.count == 2
    else { exit(2) }
    let app = URL(fileURLWithPath: CommandLine.arguments[1]).resolvingSymlinksInPath()
    let executable = app.appendingPathComponent("Contents/MacOS/AtomHop")
    guard app.path.contains("/Cellar/atomhop-desktop/"), app.path.hasSuffix("/libexec/AtomHop.app"),
      FileManager.default.isExecutableFile(atPath: executable.path)
    else { print("Unexpected installation path", app.path); exit(2) }

    var owned: NSRunningApplication?
    let visible = wait(seconds: 30) {
      let instances = NSRunningApplication.runningApplications(
        withBundleIdentifier: "io.atomhop.desktop")
      guard instances.count == 1, let instance = instances.first,
        instance.bundleURL?.resolvingSymlinksInPath().path == app.path,
        instance.executableURL?.resolvingSymlinksInPath().path == executable.path
      else { return false }
      owned = instance
      guard instance.isFinishedLaunching, !instance.isTerminated,
        let windows = CGWindowListCopyWindowInfo(.optionOnScreenOnly, kCGNullWindowID)
          as? [[String: Any]]
      else { return false }
      for window in windows {
        guard window[kCGWindowOwnerPID as String] as? pid_t == instance.processIdentifier,
          window[kCGWindowLayer as String] as? Int == 0,
          let bounds = window[kCGWindowBounds as String] as? [String: Any],
          let width = bounds["Width"] as? Double, let height = bounds["Height"] as? Double,
          width >= 900, height >= 580
        else { continue }
        print("Visible main window \(Int(width))x\(Int(height)), PID \(instance.processIdentifier), \(app.path)")
        return true
      }
      return false
    }
    guard let instance = owned else {
      print("Launch Services did not open the installed application", app.path)
      exit(1)
    }
    guard instance.terminate(), wait(seconds: 15, until: { instance.isTerminated }) else {
      print("The installed application did not quit normally")
      exit(1)
    }
    guard visible else { print("No visible main window for the installed application"); exit(1) }
    print("The installed application quit normally")
  }
}
