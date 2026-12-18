import Cocoa
import CryptoKit

let fm = FileManager.default
struct Failure: LocalizedError {
    let message: String
    init(_ s: String) { message = s }
    var errorDescription: String? { message }
}
struct Source: Decodable {
    let url: String
    let sha256: String
    let paths: [String:String]
}
func hash(_ data: Data) -> String {
    SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
}
func run(_ tool: String, _ args: [String], _ message: String) throws -> Data {
    let p = Process(), pipe = Pipe()
    p.executableURL = URL(fileURLWithPath: "/usr/bin/"+tool)
    p.arguments = args
    p.environment = ["PATH":"/usr/bin:/bin","LC_ALL":"C"]
    p.standardOutput = pipe
    p.standardError = FileHandle.nullDevice
    try p.run()
    let data = pipe.fileHandleForReading.readDataToEndOfFile()
    p.waitUntilExit()
    guard p.terminationStatus == 0 else { throw Failure(message) }
    return data
}

func build(_ audio: Bool, into parent: URL, status: (String,Double)->Void) throws -> URL {
    guard let resources = Bundle.main.resourceURL else {throw Failure("Missing app resources.")}
    let temp = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try fm.createDirectory(at: temp, withIntermediateDirectories: false, attributes: [.posixPermissions:0o700])
    defer { try? fm.removeItem(at: temp) }
    let folder = temp.appendingPathComponent("Output")
    let root = folder.appendingPathComponent("EFI")
    let sources = try JSONDecoder().decode([String:Source].self, from: Data(contentsOf: resources.appendingPathComponent("sources.json")))
    let text = try String(contentsOf: resources.appendingPathComponent("reference.sha256"),encoding:.utf8)
    var refs = [String:String]()
    for line in text.split(separator:"\n") {
        refs[String(line.dropFirst(66))] = String(line.prefix(64))
    }
    let template = resources.appendingPathComponent("template.zip")
    _ = try run("unzip",["-qq",template.path,"-d",folder.path],"Could not read the app template.")
    let names = sources.keys.sorted().filter { audio || !$0.hasPrefix("SimpleHDA") }
    var count = 0
    for name in names {
        guard let source = sources[name],source.url.hasPrefix("https://github.com/") else { throw Failure("Invalid release URL.") }
        status("Downloading \(name.components(separatedBy:"-").first ?? name)  ·  \(count+1) of \(names.count)", Double(count)/Double(names.count+1))
        let file = temp.appendingPathComponent("download.zip")
        _ = try run("curl",["-q","-fsSL","--proto","=https","--proto-redir","=https","--connect-timeout","20","--max-time","180","--retry","2","-o",file.path,source.url],"Download failed for \(name). Check your connection and try again.")
        guard try hash(Data(contentsOf:file)) == source.sha256 else { throw Failure("Unexpected download for \(name). Check for a newer builder.") }
        for (target,member) in source.paths {
            guard !target.contains(".."),!target.hasPrefix("/") else {throw Failure("Invalid target.")}
            let data = try run("unzip",["-p",file.path,member],"Cannot extract \(member).")
            guard hash(data) == refs[target] else {throw Failure("Checksum mismatch for \(target).")}
            let output = root.appendingPathComponent(target)
            try fm.createDirectory(at:output.deletingLastPathComponent(),withIntermediateDirectories:true)
            try data.write(to:output,options:.withoutOverwriting)
        }
        count += 1
    }
    status("Verifying the Victus configuration…",0.95)
    let i2c = root.appendingPathComponent("OC/Kexts/VoodooI2C.kext/Contents")
    let original = try String(contentsOf:i2c.appendingPathComponent("Info.plist"),encoding:.utf8)
    let modified = original.replacingOccurrences(of:"0x34e88086&amp;0xFFFCFFFF</string>",with:"0x34e88086&amp;0xFFFCFFFF 0x51e88086</string>")
    try Data(modified.utf8).write(to:i2c.appendingPathComponent("Info-Victus-51E8.plist"),options:.withoutOverwriting)
    var total = 0
    guard let walker = fm.enumerator(atPath:root.path) else {throw Failure("Missing EFI.")}
    for case let path as String in walker {
        let url = root.appendingPathComponent(path)
        guard try url.resourceValues(forKeys:[.isRegularFileKey]).isRegularFile == true else {continue}
        guard try hash(Data(contentsOf:url)) == refs[path] else {throw Failure("File verification failed for \(path).")}
        total += 1
    }
    guard total == (audio ? 82 : 80) else {throw Failure("Incomplete EFI.")}
    let cfg = root.appendingPathComponent("OC/config.plist")
    typealias Dict = [String:Any]
    guard var plist = try PropertyListSerialization.propertyList(from:Data(contentsOf:cfg),format:nil) as? Dict,
          var kernel = plist["Kernel"] as? Dict, let entries = kernel["Add"] as? [Dict] else {throw Failure("Invalid configuration.")}
    kernel["Add"] = entries.filter {
        ($0["Enabled"] as? Bool == true) && !["24.99.99","25.5.99"].contains($0["MaxKernel"] as? String ?? "") &&
        (audio || $0["BundlePath"] as? String != "SimpleHDA.kext")
    }
    plist["Kernel"] = kernel
    try PropertyListSerialization.data(fromPropertyList:plist,format:.xml,options:0).write(to:cfg,options:.atomic)
    var dest = parent.appendingPathComponent("Victus-Tahoe")
    var n = 1
    while fm.fileExists(atPath:dest.path) {
        n += 1
        dest = parent.appendingPathComponent("Victus-Tahoe \(n)")
    }
    try fm.moveItem(at:folder,to:dest)
    return dest
}

final class App: NSObject, NSApplicationDelegate {
    let window = NSWindow(contentRect:NSRect(x:0,y:0,width:475,height:130),styleMask:[.titled],backing:.buffered,defer:false)
    let progress = NSProgressIndicator(frame:NSRect(x:26,y:38,width:423,height:16))
    let label = NSTextField(labelWithString:"Preparing your EFI…")
    func applicationDidFinishLaunching(_ note:Notification) {
        NSApp.activate(ignoringOtherApps:true)
        let start = NSAlert()
        start.messageText = "Build your Victus EFI"
        start.informativeText = "HP Victus 15-fa0353tx  •  macOS Tahoe 26.7.3\n\nDownload verified components into a new folder in Downloads. Your boot drive stays untouched. You’ll need your own SMBIOS details before booting.\n\nThe reference reduces SIP and disables SecureBootModel. Include SimpleHDA only if authorized to use its proprietary audio components."
        let audio = NSButton(checkboxWithTitle:"Include SimpleHDA audio (authorized use only)",target:nil,action:nil)
        audio.frame = NSRect(x:0,y:0,width:365,height:26)
        start.accessoryView = audio
        start.addButton(withTitle:"Build EFI")
        start.addButton(withTitle:"Cancel")
        start.addButton(withTitle:"Terms & details")
        while true {
            let reply = start.runModal()
            if reply == .alertFirstButtonReturn {break}
            if reply == .alertSecondButtonReturn {NSApp.terminate(nil);return}
            NSWorkspace.shared.open(URL(string:"https://github.com/IbadS17/OpenCoreLab/blob/v1.2/kit/RIGHTS.md")!)
        }
        let include = audio.state == .on
        window.title = "OpenCoreLab  •  Victus 15"
        window.center()
        label.frame = NSRect(x:26,y:70,width:423,height:23)
        label.font = .systemFont(ofSize:15,weight:.medium)
        progress.isIndeterminate = false
        progress.maxValue = 1
        window.contentView?.addSubview(label)
        window.contentView?.addSubview(progress)
        window.makeKeyAndOrderFront(nil)
        DispatchQueue.global(qos:.userInitiated).async {
            let result = Result {
                let parent = try fm.url(for:.downloadsDirectory,in:.userDomainMask,appropriateFor:nil,create:true)
                return try build(include,into:parent) { message,value in
                    DispatchQueue.main.async { self.label.stringValue = message; self.progress.doubleValue = value }
                }
            }
            DispatchQueue.main.async {
                self.window.orderOut(nil)
                let done = NSAlert()
                switch result {
                case .success(let dest):
                    done.messageText = "EFI built and verified"
                    done.informativeText = "Saved in Downloads → \(dest.lastPathComponent).\n\nSet SystemSerialNumber, MLB, SystemUUID and ROM in EFI/OC/config.plist. Validate the configuration and test on a spare USB before using it."
                    done.addButton(withTitle:"Show in Finder")
                    done.addButton(withTitle:"Close")
                    if done.runModal() == .alertFirstButtonReturn {NSWorkspace.shared.open(dest)}
                case .failure(let error):
                    done.alertStyle = .warning
                    done.messageText = "Build stopped"
                    done.informativeText = error.localizedDescription
                    done.runModal()
                }
                NSApp.terminate(nil)
            }
        }
    }
}

if CommandLine.arguments.count == 3 && CommandLine.arguments[1] == "--test" {
    let base = URL(fileURLWithPath:CommandLine.arguments[2],isDirectory:true)
    for audio in [true,false] {
        print(try build(audio,into:base) { msg,_ in print(msg) }.lastPathComponent)
    }
} else {
    let app = NSApplication.shared
    let delegate = App()
    app.delegate = delegate
    app.setActivationPolicy(.regular)
    app.run()
}
