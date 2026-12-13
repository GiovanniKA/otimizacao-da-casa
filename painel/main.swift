// Painel Otimização: ícone na barra de menus para ver e cancelar o que roda.
// Só lê quando o menu abre; parado, não mede nada.
import AppKit

let casa = NSHomeDirectory()
let base = ProcessInfo.processInfo.environment["PAINEL_DIR"] ?? casa + "/.claude/painel"
let repo = Bundle.main.object(forInfoDictionaryKey: "Repo") as? String ?? FileManager.default.currentDirectoryPath
let parar = base + "/parar"
let fm = FileManager.default

@discardableResult
func roda(_ programa: String, _ args: [String], env: [String: String] = [:]) -> String {
    let p = Process(), saida = Pipe()
    p.executableURL = URL(fileURLWithPath: programa)
    p.arguments = args
    p.environment = ProcessInfo.processInfo.environment.merging(env) { _, novo in novo }
    p.standardOutput = saida
    p.standardError = FileHandle.nullDevice
    do { try p.run() } catch { return "" }
    let dados = saida.fileHandleForReading.readDataToEndOfFile()
    p.waitUntilExit()
    return String(decoding: dados, as: UTF8.self)
}

func registra(_ o_que: String, _ detalhe: String) {
    try? fm.createDirectory(atPath: base, withIntermediateDirectories: true)
    let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd HH:mm:ss"
    let linha = "\(f.string(from: Date()))\t\(o_que)\t\(detalhe)\n"
    let caminho = base + "/registro.log"
    if !fm.fileExists(atPath: caminho) { fm.createFile(atPath: caminho, contents: nil) }
    if let h = FileHandle(forWritingAtPath: caminho) { h.seekToEndOfFile(); h.write(Data(linha.utf8)); try? h.close() }
}

struct Proc { let pid: Int32; let pai: Int32; let cpu: Double; let cmd: String }

func processos() -> [Proc] {
    roda("/bin/ps", ["-axww", "-o", "pid=,ppid=,%cpu=,command="], env: ["LC_ALL": "en_US.UTF-8"]).split(separator: "\n").compactMap { l in
        let c = l.split(separator: " ", maxSplits: 3, omittingEmptySubsequences: true)
        guard c.count == 4, let pid = Int32(c[0]), let pai = Int32(c[1]),
              let cpu = Double(c[2].replacingOccurrences(of: ",", with: ".")) else { return nil }
        return Proc(pid: pid, pai: pai, cpu: cpu, cmd: String(c[3]))
    }
}

// Processos abertos por uma sessão do Claude Code (comandos meus e auxiliares).
func doClaude(_ todos: [Proc]) -> [Proc] {
    let sessoes = Set(todos.filter { p in
        p.cmd.contains("claude.app/Contents/MacOS/claude ") || p.cmd.hasPrefix("claude ") || p.cmd == "claude"
    }.map { $0.pid })
    return todos.filter { sessoes.contains($0.pai) && !sessoes.contains($0.pid) && $0.pid != getpid() }
}

// Mostra o comando que foi pedido, sem o envelope do shell.
func nome(_ cmd: String) -> String {
    var s = cmd
    // Os auxiliares (conectores) do Claude vêm embrulhados num shell; o que importa é o fim da linha.
    if s.hasPrefix("/bin/sh -c exec 3<&0") { return "auxiliar: …" + s.suffix(55) }
    if let r = s.range(of: "eval '") {
        s = String(s[r.upperBound...])
        if let fim = s.range(of: "' < /dev/null") ?? s.range(of: "' && pwd -P") { s = String(s[..<fim.lowerBound]) }
    }
    s = s.replacingOccurrences(of: "\\012", with: " ").replacingOccurrences(of: "\n", with: " ")
    s = s.replacingOccurrences(of: "'\"'\"'", with: "'")
    return s.count > 70 ? String(s.prefix(70)) + "…" : s
}

func encerraArvore(_ pid: Int32, _ todos: [Proc]) {
    for filho in todos where filho.pai == pid { encerraArvore(filho.pid, todos) }
    kill(pid, SIGTERM)
}

func planejadas() -> [(id: String, titulo: String)] {
    let dir = base + "/plano"
    return ((try? fm.contentsOfDirectory(atPath: dir)) ?? []).sorted().compactMap { id in
        guard let t = try? String(contentsOfFile: dir + "/" + id, encoding: .utf8),
              let primeira = t.split(separator: "\n").first else { return nil }
        return (id, String(primeira.dropFirst(2)))
    }
}

func numero(_ chave: String, _ texto: String) -> Double? {
    guard let r = texto.range(of: "\"\(chave)\" ?= ?[0-9]+", options: .regularExpression) else { return nil }
    return Double(texto[r].split(separator: "=").last!.trimmingCharacters(in: .whitespaces))
}

func medidas() -> String {
    let gpu = numero("Device Utilization %", roda("/usr/sbin/ioreg", ["-r", "-d", "1", "-c", "IOAccelerator"]))
    let bat = roda("/usr/sbin/ioreg", ["-r", "-n", "AppleSmartBattery", "-w0"])
    let w = numero("SystemLoad", bat).map { String(format: "%.1f W", $0 / 1000) } ?? "? W"
    let t = numero("Temperature", bat).map { String(format: "%.0f °C", $0 / 100) } ?? "? °C"
    return "GPU \(gpu.map { "\(Int($0))%" } ?? "?")  ·  \(w)  ·  bateria \(t)"
}

// Serviços que a própria pessoa tem em ~/Library/LaunchAgents (fora dos três grupos).
func meusServicos() -> [(rotulo: String, plist: String, bloqueado: Bool)] {
    let dir = casa + "/Library/LaunchAgents"
    let bloqueados = roda("/bin/launchctl", ["print-disabled", "gui/\(getuid())"])
    return ((try? fm.contentsOfDirectory(atPath: dir)) ?? []).sorted().compactMap { f in
        if !f.hasSuffix(".plist") || ["com.adobe.", "com.autodesk.", "com.epson."].contains(where: { f.hasPrefix($0) }) { return nil }
        guard let d = NSDictionary(contentsOfFile: dir + "/" + f), let r = d["Label"] as? String else { return nil }
        return (r, dir + "/" + f, bloqueados.contains("\"\(r)\" => disabled"))
    }
}

class Painel: NSObject, NSApplicationDelegate, NSMenuDelegate {
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    let menu = NSMenu()

    func applicationDidFinishLaunching(_ n: Notification) {
        menu.delegate = self
        item.menu = menu
        icone()
    }

    func icone() {
        let pausado = fm.fileExists(atPath: parar)
        item.button?.image = NSImage(systemSymbolName: pausado ? "pause.circle.fill" : "gauge.medium",
                                     accessibilityDescription: "Painel Otimização")
    }

    func titulo(_ t: String, separa: Bool = true) {
        if separa { menu.addItem(.separator()) }
        let i = NSMenuItem(title: t, action: nil, keyEquivalent: "")
        i.isEnabled = false
        menu.addItem(i)
    }

    func botao(_ t: String, _ acao: @escaping () -> Void, em: NSMenu? = nil) {
        let i = NSMenuItem(title: t, action: #selector(clicou(_:)), keyEquivalent: "")
        i.target = self
        i.representedObject = acao
        (em ?? menu).addItem(i)
    }

    @objc func clicou(_ i: NSMenuItem) {
        (i.representedObject as? () -> Void)?()
        icone()
    }

    func confirma(_ pergunta: String, _ detalhe: String, _ sim: String) -> Bool {
        NSApp.activate(ignoringOtherApps: true)
        let a = NSAlert()
        a.messageText = pergunta
        a.informativeText = detalhe
        a.addButton(withTitle: sim)
        a.addButton(withTitle: "Voltar")
        return a.runModal() == .alertFirstButtonReturn
    }

    func menuNeedsUpdate(_ m: NSMenu) {
        menu.removeAllItems()
        icone()
        if fm.fileExists(atPath: parar) {
            botao("Claude pausado — clique para liberar") { try? fm.removeItem(atPath: parar); registra("liberado", "Claude") }
        } else {
            botao("Pausar o Claude (bloqueia os próximos comandos)") {
                try? fm.createDirectory(atPath: base, withIntermediateDirectories: true)
                fm.createFile(atPath: parar, contents: nil)
                registra("pausado", "Claude")
            }
        }

        let todos = processos()
        titulo("Comandos do Claude rodando (clique para cancelar)")
        let meus = doClaude(todos)
        if meus.isEmpty { titulo("  nada", separa: false) }
        for p in meus {
            botao("  " + nome(p.cmd)) {
                if self.confirma("Cancelar este processo?", nome(p.cmd), "Cancelar processo") {
                    let agora = processos()
                    // O número do processo pode ter sido reaproveitado desde que o menu abriu.
                    if agora.contains(where: { $0.pid == p.pid && $0.cmd == p.cmd }) {
                        encerraArvore(p.pid, agora); registra("cancelado", nome(p.cmd))
                    }
                }
            }
        }

        titulo("Ações planejadas (clique para cancelar)")
        let fila = planejadas()
        if fila.isEmpty { titulo("  nenhuma", separa: false) }
        for a in fila {
            botao("  " + a.titulo) { roda("/bin/bash", [repo + "/plano.sh", "cancelar", a.id]) }
        }

        titulo(medidas())
        titulo("Apps abertos, por uso do processador (clique para fechar)", separa: false)
        let apps = NSWorkspace.shared.runningApplications.filter {
            $0.activationPolicy != .prohibited && $0.processIdentifier != getpid() && $0.bundleIdentifier != "com.apple.finder"
                && $0.executableURL?.path.hasPrefix("/System/") != true
        }
        // Soma o app com os processos auxiliares dele.
        func cpu(_ pid: Int32) -> Double {
            (todos.first { $0.pid == pid }?.cpu ?? 0) + todos.filter { $0.pai == pid }.reduce(0) { $0 + cpu($1.pid) }
        }
        for (app, uso) in apps.map({ ($0, cpu($0.processIdentifier)) }).sorted(by: { $0.1 > $1.1 }).prefix(8) {
            let n = app.localizedName ?? "?"
            botao(String(format: "  %@  %.0f%%", n, uso)) {
                if self.confirma("Fechar \(n)?", "O app recebe o pedido normal de sair e pode pedir para salvar.", "Fechar") {
                    app.terminate(); registra("fechado", n)
                }
            }
        }

        titulo("Serviços")
        for grupo in ["adobe", "autodesk", "epson"] {
            let linhas = roda("/bin/bash", [repo + "/servicos.sh", "estado", grupo]).split(separator: "\n")
            if linhas.isEmpty { continue }
            let rodando = linhas.filter { $0.contains("RODANDO") }.count
            let livres = linhas.filter { $0.contains("permitido") }.count
            let estado = (livres == 0 ? "bloqueado" : "liberado") + (rodando > 0 ? ", \(rodando) rodando" : "")
            let i = NSMenuItem(title: "  \(grupo.capitalized): \(estado)", action: nil, keyEquivalent: "")
            let sub = NSMenu()
            botao("Ligar (vou usar)", { self.servicos("ligar", grupo) }, em: sub)
            botao("Desligar", { self.servicos("desligar", grupo) }, em: sub)
            i.submenu = sub
            menu.addItem(i)
        }
        for s in meusServicos() {
            botao("  \(s.rotulo): \(s.bloqueado ? "bloqueado" : "liberado")") {
                let acao = s.bloqueado ? "Liberar" : "Bloquear"
                guard self.confirma("\(acao) \(s.rotulo)?", "Vale até você desfazer aqui.", acao) else { return }
                let alvo = "gui/\(getuid())/\(s.rotulo)"
                if s.bloqueado {
                    roda("/bin/launchctl", ["enable", alvo]); roda("/bin/launchctl", ["bootstrap", "gui/\(getuid())", s.plist])
                } else {
                    roda("/bin/launchctl", ["disable", alvo]); roda("/bin/launchctl", ["bootout", alvo])
                }
                registra(acao.lowercased(), s.rotulo)
            }
        }

        menu.addItem(.separator())
        botao("Abrir o registro de ações") {
            if !fm.fileExists(atPath: base + "/registro.log") { registra("aberto", "registro") }
            NSWorkspace.shared.open(URL(fileURLWithPath: base + "/registro.log"))
        }
        botao("Sair do painel") { NSApp.terminate(nil) }
    }

    // Primeiro sem senha; os serviços do sistema pedem a senha na janela do próprio macOS.
    func servicos(_ acao: String, _ grupo: String) {
        roda("/bin/bash", [repo + "/servicos.sh", acao, grupo])
        let temSistema = ((try? fm.contentsOfDirectory(atPath: "/Library/LaunchDaemons")) ?? []).contains { $0.hasPrefix("com.\(grupo).") }
        if temSistema {
            let caminho = "'" + (repo + "/servicos.sh").replacingOccurrences(of: "'", with: "'\\''") + "'"
            let cmd = "USUARIO_UID=\(getuid()) /bin/bash \(caminho) \(acao) \(grupo)"
            let escapado = cmd.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "\"", with: "\\\"")
            roda("/usr/bin/osascript", ["-e", "do shell script \"\(escapado)\" with administrator privileges"])
        }
    }
}

// Sem interface: usado pelos testes.
let args = Array(CommandLine.arguments.dropFirst())
if args.first == "--listar" {
    print(medidas())
    for p in doClaude(processos()) { print("comando\t\(p.pid)\t\(nome(p.cmd))") }
    for a in planejadas() { print("planejada\t\(a.id)\t\(a.titulo)") }
    for s in meusServicos() { print("servico\t\(s.rotulo)\t\(s.bloqueado ? "bloqueado" : "liberado")") }
} else if args.first == "--cancelar", args.count == 2, let pid = Int32(args[1]) {
    let todos = processos()
    guard let p = doClaude(todos).first(where: { $0.pid == pid }) else { print("não é um comando do Claude"); exit(1) }
    encerraArvore(pid, todos)
    registra("cancelado", nome(p.cmd))
    print("cancelado: \(nome(p.cmd))")
} else {
    let app = NSApplication.shared
    let painel = Painel()
    app.delegate = painel
    app.setActivationPolicy(.accessory)
    app.run()
}
