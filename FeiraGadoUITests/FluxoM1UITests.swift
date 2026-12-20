import XCTest

@MainActor
final class FluxoM1UITests: XCTestCase {
    private let app = XCUIApplication()
    // Conta fictícia, única por execução e excluída pela própria tela.
    private let email = "qa.ficticio.\(UUID().uuidString.prefix(8).lowercased())@exemplo.test"
    private let senha = "senha-ficticia-123"
    private let nome = "Pessoa Ficticia"
    private var contaCriada = false

    override func setUp() async throws {
        continueAfterFailure = false
        XCUIDevice.shared.appearance = .light
    }

    override func tearDown() async throws {
        XCUIDevice.shared.appearance = .light
        if contaCriada { excluirContaQueSobrou() }
    }

    /// Se o teste parar no meio, a conta fictícia não pode ficar no servidor.
    private func excluirContaQueSobrou() {
        continueAfterFailure = true
        abrir()
        app.tabBars.buttons["Conta"].tap()
        if app.buttons["Entrar"].waitForExistence(timeout: 5) {
            preencher(app.textFields["E-mail"], email)
            preencherSenha(app.secureTextFields["Senha"], senha)
            dispensarSalvarSenha()
        }
        guard app.buttons["Excluir conta"].waitForExistence(timeout: 15) else { return }
        tocar(app.buttons["Excluir conta"])
        app.alerts["Excluir sua conta?"].buttons["Excluir conta"].tap()
        XCTAssertTrue(app.buttons["Entrar"].waitForExistence(timeout: 15), "sobrou a conta \(email)")
    }

    func testCadastroLoginHomeSairExcluir() {
        abrir()
        XCTAssertTrue(app.tabBars.buttons["Início"].waitForExistence(timeout: 10))
        conferirHome()
        capturarNosDoisModos("1-home-visitante")

        irParaVisitante()
        capturarNosDoisModos("2-entrar")

        tocar(app.buttons["Criar conta"])
        XCTAssertTrue(app.textFields["Nome"].waitForExistence(timeout: 5))
        capturarNosDoisModos("3-criar-conta")
        preencher(app.textFields["Nome"], nome)
        preencher(app.textFields["E-mail"], email)
        contaCriada = true
        preencherSenha(app.secureTextFields.firstMatch, senha)
        dispensarSalvarSenha()

        XCTAssertTrue(app.staticTexts.containing(contendo(email)).firstMatch.waitForExistence(timeout: 15), "cadastro não logou")
        capturarNosDoisModos("4-conta-logada")

        app.tabBars.buttons["Início"].tap()
        conferirHome()
        capturarNosDoisModos("5-home-logado")

        app.tabBars.buttons["Conta"].tap()
        tocar(app.buttons["Sair"])
        XCTAssertTrue(app.buttons["Entrar"].waitForExistence(timeout: 10), "sair não voltou a visitante")

        preencher(app.textFields["E-mail"], email)
        preencherSenha(app.secureTextFields["Senha"], "senha-errada-123")
        dispensarSalvarSenha()
        XCTAssertTrue(app.staticTexts.containing(contendo("E-mail ou senha incorretos")).firstMatch.waitForExistence(timeout: 15))
        capturarNosDoisModos("6-senha-errada")

        // Reabrir limpa os campos.
        abrir()
        irParaVisitante()
        preencher(app.textFields["E-mail"], email)
        preencherSenha(app.secureTextFields["Senha"], senha)
        dispensarSalvarSenha()
        XCTAssertTrue(app.buttons["Sair"].waitForExistence(timeout: 15), "login falhou")

        abrir()
        app.tabBars.buttons["Conta"].tap()
        XCTAssertTrue(app.buttons["Sair"].waitForExistence(timeout: 15), "sessão não persistiu")

        tocar(app.buttons["Excluir conta"])
        let alerta = app.alerts["Excluir sua conta?"]
        XCTAssertTrue(alerta.waitForExistence(timeout: 5))
        capturarNosDoisModos("7-excluir-confirmacao")
        alerta.buttons["Cancelar"].tap()
        XCTAssertTrue(app.buttons["Sair"].waitForExistence(timeout: 5), "cancelar excluiu")
        tocar(app.buttons["Excluir conta"])
        alerta.buttons["Excluir conta"].tap()
        XCTAssertTrue(app.buttons["Entrar"].waitForExistence(timeout: 15), "conta não foi excluída")
        contaCriada = false

        preencher(app.textFields["E-mail"], email)
        preencherSenha(app.secureTextFields["Senha"], senha)
        dispensarSalvarSenha()
        XCTAssertTrue(app.staticTexts.containing(contendo("E-mail ou senha incorretos")).firstMatch.waitForExistence(timeout: 15), "conta excluída ainda entra")
    }

    func testTextoGrande() {
        abrir(["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXL"])
        XCTAssertTrue(app.tabBars.buttons["Início"].waitForExistence(timeout: 10))
        conferirHome()
        capturarNosDoisModos("8-texto-grande-home")
        irParaVisitante()
        capturarNosDoisModos("8-texto-grande-entrar")
        tocar(app.buttons["Criar conta"])
        XCTAssertTrue(app.textFields["Nome"].waitForExistence(timeout: 5))
        capturarNosDoisModos("8-texto-grande-criar-conta")
        rolarAte(app.buttons["Criar conta"])
        XCTAssertTrue(app.buttons["Criar conta"].isHittable)
    }

    private func abrir(_ argumentos: [String] = []) {
        app.launchArguments = argumentos
        app.launch()
    }

    private func irParaVisitante() {
        app.tabBars.buttons["Conta"].tap()
        let sair = app.buttons["Sair"]
        let entrar = app.buttons["Entrar"]
        if !entrar.waitForExistence(timeout: 5), sair.exists {
            tocar(sair)
        }
        XCTAssertTrue(entrar.waitForExistence(timeout: 10))
    }

    private func conferirHome() {
        XCTAssertTrue(app.scrollViews.firstMatch.waitForExistence(timeout: 15), "home sem conteúdo")
        XCTAssertFalse(app.staticTexts["Sem conexão"].exists, "home sem conexão")
        XCTAssertFalse(app.staticTexts["Algo deu errado"].exists, "home com erro")
        XCTAssertFalse(app.staticTexts["Nada por aqui ainda"].exists, "home vazia")
    }

    private func contendo(_ texto: String) -> NSPredicate {
        NSPredicate(format: "label CONTAINS %@", texto)
    }

    private func rolarAte(_ elemento: XCUIElement) {
        for _ in 0..<6 where !(elemento.exists && elemento.isHittable) {
            app.swipeUp()
        }
    }

    private func tocar(_ elemento: XCUIElement) {
        XCTAssertTrue(elemento.waitForExistence(timeout: 10), "\(elemento) não apareceu")
        rolarAte(elemento)
        XCTAssertGreaterThanOrEqual(elemento.frame.height, 43.5, "alvo de toque menor que 44 pt")
        elemento.tap()
    }

    private func preencher(_ campo: XCUIElement, _ texto: String) {
        XCTAssertTrue(campo.waitForExistence(timeout: 10), "\(campo) não apareceu")
        rolarAte(campo)
        campo.tap()
        campo.typeText(texto)
    }

    // Exige o preenchimento automático de senhas desligado no simulador (Ajustes, Geral, Preenchimento Automático):
    // o painel de senha forte engole as teclas.
    private func preencherSenha(_ campo: XCUIElement, _ texto: String) {
        preencher(campo, texto)
        XCTAssertEqual((campo.value as? String)?.count, texto.count, "senha não foi digitada inteira")
        campo.typeText("\n")
    }

    private func dispensarSalvarSenha() {
        for rotulo in ["Not Now", "Agora Não"] {
            let botao = app.buttons[rotulo]
            if botao.waitForExistence(timeout: 2) {
                botao.tap()
                return
            }
        }
    }

    private func capturarNosDoisModos(_ nome: String) {
        capturar(nome + "-claro")
        XCUIDevice.shared.appearance = .dark
        capturar(nome + "-escuro")
        XCUIDevice.shared.appearance = .light
    }

    private func capturar(_ nome: String) {
        _ = app.wait(for: .runningForeground, timeout: 2)
        Thread.sleep(forTimeInterval: 0.8)
        let aparelho = ProcessInfo.processInfo.environment["SIMULATOR_DEVICE_NAME"] ?? "simulador"
        let pasta = URL(filePath: #filePath).deletingLastPathComponent().appending(path: "Capturas")
        let prefixo = aparelho.contains("SE") ? "se" : "pro"
        let arquivo = pasta.appending(path: "\(prefixo)-\(nome).png")
        XCTAssertNoThrow(try XCUIScreen.main.screenshot().pngRepresentation.write(to: arquivo))
    }
}
