--// ============================================
--// PL KEY SYSTEM - VERIFICAÇÃO AUTOMÁTICA + LOADER
--// Key salva localmente até expirar
--// Script principal carregado via loadstring após key válida
--// ============================================

local SITE_URL = "https://pl-key-system.guizinz-creator-scripts.workers.dev"
local MAIN_SCRIPT_URL = "https://raw.githubusercontent.com/guilhermersantoxavier2-cell/R7-FREE/refs/heads/main/main.lua"
local KEY_FILE = "PL_KeySystem.key"
local MAIN_SCRIPT_CACHE = "PL_MainScript.lua"

local HttpService = game:GetService("HttpService")
local enviarRequisicao = request or http_request or (syn and syn.request)

local verificando = false
local autorizado = false
local encerrado = false
local tentativa = 0

--// ============================================
--// SISTEMA DE MEMÓRIA DA KEY
--// ============================================

local function salvarKey(key)
    if type(writefile) == "function" then
        pcall(writefile, KEY_FILE, key)
    end
end

local function carregarKey()
    if type(isfile) ~= "function"
        or type(readfile) ~= "function" then
        return nil
    end

    local sucesso, key = pcall(function()
        if isfile(KEY_FILE) then
            return readfile(KEY_FILE)
        end
    end)

    if sucesso and type(key) == "string" and key ~= "" then
        return key
    end

    return nil
end

local function apagarKey()
    if type(isfile) == "function"
        and type(delfile) == "function" then

        pcall(function()
            if isfile(KEY_FILE) then
                delfile(KEY_FILE)
            end
        end)
    end
end

--// ============================================
--// CACHE DO SCRIPT PRINCIPAL
--// ============================================

local function salvarMainScript(conteudo)
    if type(writefile) == "function" then
        pcall(writefile, MAIN_SCRIPT_CACHE, conteudo)
    end
end

local function carregarMainScriptDoCache()
    if type(isfile) ~= "function"
        or type(readfile) ~= "function" then
        return nil
    end

    local sucesso, conteudo = pcall(function()
        if isfile(MAIN_SCRIPT_CACHE) then
            return readfile(MAIN_SCRIPT_CACHE)
        end
    end)

    if sucesso and type(conteudo) == "string" and #conteudo > 100 then
        return conteudo
    end

    return nil
end

local function apagarMainScriptCache()
    if type(isfile) == "function"
        and type(delfile) == "function" then

        pcall(function()
            if isfile(MAIN_SCRIPT_CACHE) then
                delfile(MAIN_SCRIPT_CACHE)
            end
        end)
    end
end

--// ============================================
--// SEU SCRIPT PRINCIPAL (LOADER)
--// ============================================

local function iniciarSeuScript()
    if type(loadstring) ~= "function" then
        warn("[KeyPanel] Executor sem suporte a loadstring.")
        return
    end

    if type(enviarRequisicao) ~= "function" then
        warn("[KeyPanel] Executor sem suporte a requisições HTTP.")
        return
    end

    -- Sempre consulta a URL atual; não reutiliza o cache antigo.
    local sucesso, resposta = pcall(function()
        return enviarRequisicao({
            Url = MAIN_SCRIPT_URL,
            Method = "GET"
        })
    end)

    if not sucesso or type(resposta) ~= "table" then
        warn("[KeyPanel] Falha ao baixar o script da URL configurada.")
        return
    end

    local status = tonumber(resposta.StatusCode or resposta.Status or 0) or 0
    if status < 200 or status >= 300 then
        warn("[KeyPanel] O servidor retornou HTTP " .. tostring(status) .. ".")
        return
    end

    local corpo = resposta.Body or resposta.body or ""
    if type(corpo) ~= "string" or #corpo < 100 then
        warn("[KeyPanel] O conteúdo recebido está vazio ou parece inválido.")
        return
    end

    -- Atualiza o cache apenas como cópia; ele não será usado nesta execução.
    salvarMainScript(corpo)

    local funcao, erro = loadstring(corpo)
    if not funcao then
        warn("[KeyPanel] Erro ao compilar o script: " .. tostring(erro))
        return
    end

    local ok, erroExecucao = pcall(funcao)
    if not ok then
        warn("[KeyPanel] Erro ao executar o script: " .. tostring(erroExecucao))
        return
    end

    print("[KeyPanel] Script da URL atual executado com sucesso!")
end

--// ============================================
--// INTERFACE (criação dos elementos)
--// ============================================

local player = game:GetService("Players").LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "PLKeySystem"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local painel = Instance.new("Frame")
painel.Name = "Painel"
painel.Size = UDim2.new(0, 380, 0, 220)
painel.Position = UDim2.new(0.5, -190, 0.5, -110)
painel.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
painel.BorderSizePixel = 0
painel.Active = true
painel.Draggable = true
painel.Parent = screenGui

local canto = Instance.new("UICorner")
canto.CornerRadius = UDim.new(0, 10)
canto.Parent = painel

local borda = Instance.new("UIStroke")
borda.Color = Color3.fromRGB(60, 60, 70)
borda.Thickness = 1
borda.Parent = painel

local titulo = Instance.new("TextLabel")
titulo.Name = "Titulo"
titulo.Size = UDim2.new(1, -30, 0, 30)
titulo.Position = UDim2.new(0, 15, 0, 15)
titulo.BackgroundTransparency = 1
titulo.Text = "PL KEY SYSTEM"
titulo.TextColor3 = Color3.fromRGB(220, 220, 230)
titulo.TextSize = 20
titulo.Font = Enum.Font.GothamBold
titulo.TextXAlignment = Enum.TextXAlignment.Left
titulo.Parent = painel

local subtitulo = Instance.new("TextLabel")
subtitulo.Name = "Subtitulo"
subtitulo.BackgroundTransparency = 1
subtitulo.Text = "Insira sua key para acessar o script."
subtitulo.TextColor3 = Color3.fromRGB(150, 230, 180)
subtitulo.TextSize = 13
subtitulo.Font = Enum.Font.Gotham
subtitulo.TextXAlignment = Enum.TextXAlignment.Left
subtitulo.TextYAlignment = Enum.TextYAlignment.Top
subtitulo.Parent = painel

local caixaTexto = Instance.new("TextBox")
caixaTexto.Name = "CaixaTexto"
caixaTexto.Size = UDim2.new(1, -30, 0, 35)
caixaTexto.Position = UDim2.new(0, 15, 0, 100)
caixaTexto.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
caixaTexto.BorderSizePixel = 0
caixaTexto.Text = ""
caixaTexto.PlaceholderText = "Cole sua key aqui..."
caixaTexto.TextColor3 = Color3.fromRGB(220, 220, 230)
caixaTexto.PlaceholderColor3 = Color3.fromRGB(120, 120, 130)
caixaTexto.TextSize = 13
caixaTexto.Font = Enum.Font.Gotham
caixaTexto.ClearTextOnFocus = false
caixaTexto.Parent = painel

local cantoTexto = Instance.new("UICorner")
cantoTexto.CornerRadius = UDim.new(0, 6)
cantoTexto.Parent = caixaTexto

local botaoVerificar = Instance.new("TextButton")
botaoVerificar.Name = "BotaoVerificar"
botaoVerificar.Size = UDim2.new(1, -30, 0, 38)
botaoVerificar.Position = UDim2.new(0, 15, 0, 145)
botaoVerificar.BackgroundColor3 = Color3.fromRGB(70, 140, 100)
botaoVerificar.BorderSizePixel = 0
botaoVerificar.Text = "VERIFICAR ACESSO"
botaoVerificar.TextColor3 = Color3.fromRGB(240, 240, 240)
botaoVerificar.TextSize = 14
botaoVerificar.Font = Enum.Font.GothamBold
botaoVerificar.AutoButtonColor = true
botaoVerificar.Parent = painel

local cantoBotao = Instance.new("UICorner")
cantoBotao.CornerRadius = UDim.new(0, 6)
cantoBotao.Parent = botaoVerificar

local botaoGerar = Instance.new("TextButton")
botaoGerar.Name = "BotaoGerar"
botaoGerar.Size = UDim2.new(1, -30, 0, 22)
botaoGerar.Position = UDim2.new(0, 15, 1, -30)
botaoGerar.BackgroundTransparency = 1
botaoGerar.Text = "Não tem key? Clique aqui para gerar"
botaoGerar.TextColor3 = Color3.fromRGB(130, 170, 255)
botaoGerar.TextSize = 12
botaoGerar.Font = Enum.Font.Gotham
botaoGerar.Parent = painel

local rodape = Instance.new("TextLabel")
rodape.Name = "Rodape"
rodape.Size = UDim2.new(1, -30, 0, 20)
rodape.Position = UDim2.new(0, 15, 1, -52)
rodape.BackgroundTransparency = 1
rodape.Text = "PL Key System • Key válida por 24h"
rodape.TextColor3 = Color3.fromRGB(110, 110, 120)
rodape.TextSize = 11
rodape.Font = Enum.Font.Gotham
rodape.TextXAlignment = Enum.TextXAlignment.Left
rodape.Parent = painel

--// ============================================
--// AJUSTES FINAIS DE INTERFACE
--// ============================================

subtitulo.Size = UDim2.new(1, -30, 0, 35)
subtitulo.Position = UDim2.new(0, 15, 0, 55)
subtitulo.TextWrapped = true

rodape.Text = "PL Key System • Key válida por 24h"

local function mensagem(texto, erro)
    if encerrado then return end

    subtitulo.Text = texto
    subtitulo.TextColor3 = erro
        and Color3.fromRGB(255, 140, 140)
        or Color3.fromRGB(150, 230, 180)
end

local function atualizarBotao()
    if encerrado then return end

    botaoVerificar.Text = verificando
        and "VERIFICANDO..."
        or "VERIFICAR ACESSO"

    botaoVerificar.AutoButtonColor = not verificando
end

--// ============================================
--// CANCELAMENTO
--// ============================================

local function cancelar()
    encerrado = true
    tentativa = tentativa + 1
    verificando = false
end

screenGui.Destroying:Connect(cancelar)

painel:GetPropertyChangedSignal("Visible"):Connect(function()
    if not painel.Visible then
        cancelar()
    end
end)

--// ============================================
--// GERAR KEY
--// ============================================

botaoGerar.MouseButton1Click:Connect(function()
    if encerrado or verificando or autorizado then return end

    local copiar = setclipboard or toclipboard

    if type(copiar) == "function" then
        local copiou = pcall(copiar, SITE_URL)

        if copiou then
            mensagem("Link copiado! Abra no navegador para gerar sua key.", false)
            return
        end
    end

    caixaTexto.Text = SITE_URL
    caixaTexto:CaptureFocus()
    caixaTexto.CursorPosition = #caixaTexto.Text + 1
    caixaTexto.SelectionStart = 1

    mensagem("Copie o link acima e abra no navegador.", false)
end)

--// ============================================
--// VERIFICAÇÃO DA KEY
--// ============================================

local function verificarKey()

    if encerrado or verificando or autorizado then return end

    if type(enviarRequisicao) ~= "function" then
        mensagem("Seu executor não disponibilizou uma função HTTP compatível.", true)
        return
    end

    local key = caixaTexto.Text:match("^%s*(.-)%s*$") or ""

    if key == "" then
        mensagem("Cole sua key antes de verificar.", true)
        return
    end

    if #key ~= 67 or not key:match("^PL%-%x+$") then
        mensagem("Key em formato inválido. Copie a key completa do site.", true)
        return
    end

    verificando = true
    tentativa = tentativa + 1

    local tentativaAtual = tentativa

    atualizarBotao()
    mensagem("Consultando sua key no servidor...", false)

    task.delay(15, function()

        if encerrado or tentativa ~= tentativaAtual or not verificando then
            return
        end

        tentativa = tentativa + 1
        verificando = false

        atualizarBotao()
        mensagem("O servidor demorou a responder. Tente novamente.", true)

    end)

    task.spawn(function()

        local sucesso, resposta = pcall(function()

            return enviarRequisicao({
                Url = SITE_URL .. "/api/validate",
                Method = "POST",

                Headers = {
                    ["Content-Type"] = "application/json"
                },

                Body = HttpService:JSONEncode({
                    key = key
                })
            })

        end)

        if encerrado or tentativa ~= tentativaAtual then return end

        verificando = false
        atualizarBotao()

        if not sucesso or type(resposta) ~= "table" then
            mensagem("Falha na conexão. Confira sua internet e tente novamente.", true)
            return
        end

        local decodificou, dados = pcall(function()
            return HttpService:JSONDecode(resposta.Body or "")
        end)

        if not decodificou or type(dados) ~= "table" then
            mensagem("O servidor retornou uma resposta inválida.", true)
            return
        end

        local status = tonumber(resposta.StatusCode)

        --// KEY VÁLIDA
        if status == 200 and dados.ok == true and dados.valid == true then

            autorizado = true

            salvarKey(key)

            screenGui:Destroy()

            local iniciou, erro = pcall(iniciarSeuScript)

            if not iniciou then
                warn("[KeyPanel] Key aceita, mas o painel principal falhou: " .. tostring(erro))
            end

            return
        end

        --// KEY INVÁLIDA OU EXPIRADA
        if status == 400 or status == 401 or status == 403 then
            apagarKey()
        end

        if status == 429 then

            mensagem("Muitas tentativas. Aguarde um pouco e tente novamente.", true)

        elseif status and status >= 500 then

            mensagem("Servidor indisponível. Tente novamente mais tarde.", true)

        else

            mensagem(
                type(dados.error) == "string"
                    and dados.error
                    or "Key inválida ou vencida.",
                true
            )

        end

    end)
end

--// ============================================
--// BOTÃO VERIFICAR
--// ============================================

botaoVerificar.MouseButton1Click:Connect(verificarKey)

caixaTexto.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        verificarKey()
    end
end)

--// ============================================
--// CARREGAMENTO AUTOMÁTICO DA KEY
--// ============================================

task.defer(function()

    local keySalva = carregarKey()

    if keySalva and not encerrado then

        caixaTexto.Text = keySalva

        mensagem("Key encontrada! Verificando automaticamente...", false)

        verificarKey()

    end

end)

--// ============================================
--// FIM DO PL KEY SYSTEM
--// ============================================
