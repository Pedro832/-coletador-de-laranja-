local sx, sy = guiGetScreenSize()

local function respX(v)
    return v * sx / 1366
end

local function respY(v)
    return v * sy / 768
end

local textures = {
    fundo = dxCreateTexture("src/assets/img/base.png"),
    laranja = dxCreateTexture("src/assets/img/laranja.png"),
    botao = dxCreateTexture("src/assets/img/retangulo.png")
}

local painel = false
local trabalhando = false
local arvores = {}

local ultimaArvore = nil
local ultimoAviso = 0

local button = {
    x = respX(530),
    y = respY(475),
    w = respX(256),
    h = respY(56)
}

local function isMouseOn(x, y, w, h)

    if not isCursorShowing() then
        return false
    end

    local mx, my = getCursorPosition()

    if not mx then
        return false
    end

    mx, my = mx * sx, my * sy

    return mx >= x and mx <= x + w and my >= y and my <= y + h
end

local function renderPainel()

    dxDrawImage( respX(500), respY(209), respX(315), respY(349), textures.fundo)

    dxDrawText("COLETADOR DE LARANJA", respX(500), respY(270), respX(815), respY(310), tocolor(255,255,255), 1.4, "default-bold", "center", "center")

    dxDrawImage( respX(590), respY(340), respX(129), respY(84), textures.laranja)

    dxDrawImage( button.x, button.y, button.w, button.h, textures.botao, 0, 0, 0, isMouseOn(button.x, button.y, button.w, button.h) and tocolor(255,255,255,220) or tocolor(255,255,255,180))

    dxDrawText( trabalhando and "FINALIZAR O TRABALHO" or "COMEÇAR A TRABALHAR", button.x, button.y, button.x + button.w, button.y + button.h, tocolor(255,255,255), 1.2, "default-bold", "center", "center"
    )
end

local function abrirPainel()

    if painel then
        return
    end

    painel = true

    showCursor(true)
    addEventHandler("onClientRender", root, renderPainel)
end

local function fecharPainel()

    if not painel then
        return
    end

    painel = false

    showCursor(false)
    removeEventHandler("onClientRender", root, renderPainel)
end

addEvent("Laraja:abrirPainel", true)
addEventHandler("Laraja:abrirPainel", resourceRoot, abrirPainel)

addEvent("Laraja:fecharPainel", true)
addEventHandler("Laraja:fecharPainel", resourceRoot, fecharPainel)

bindKey("backspace", "down", fecharPainel)

addEventHandler("onClientResourceStart", resourceRoot,
    function()

        setTimer(function()

            for _, marker in ipairs(getElementsByType("marker")) do

                local id = getElementData(marker, "laranja:id")

                if id then
                    arvores[id] = marker
                end

            end

        end, 1000, 1)

    end
)

addEventHandler("onClientClick", root,
    function(buttonClick, state)

        if not painel then
            return
        end

        if buttonClick ~= "left" or state ~= "down" then
            return
        end

        if not isMouseOn(button.x, button.y, button.w, button.h) then
            return
        end

        trabalhando = not trabalhando

        triggerServerEvent(
            trabalhando and "Laraja:iniciarEmprego" or "Laraja:finalizarEmprego",
            localPlayer
        )

        if trabalhando then
            fecharPainel()
        end

    end
)

bindKey("e", "down",
    function()

        if not trabalhando then
            return
        end

        local px, py, pz = getElementPosition(localPlayer)

        for id, marker in pairs(arvores) do

            if isElement(marker) then

                local mx, my, mz = getElementPosition(marker)

                if getDistanceBetweenPoints3D( px, py, pz, mx, my, mz) <= 2 then

                    triggerServerEvent( "Laraja:coletar", localPlayer, id)
                    return
                end
            end
        end

    end
)

setTimer(function()

    if not trabalhando then
        ultimaArvore = nil
        return
    end

    local px, py, pz = getElementPosition(localPlayer)

    for id, marker in pairs(arvores) do

        if isElement(marker) then

            local mx, my, mz = getElementPosition(marker)

            if getDistanceBetweenPoints3D(px, py, pz, mx, my, mz) <= 2 then

                if ultimaArvore ~= id or getTickCount() - ultimoAviso > 5000 then

                    exports["[HS]Notify_System"]:notify("Pressione E para coletar as laranjas.","info")

                    ultimaArvore = id
                    ultimoAviso = getTickCount()
                end
                return
            end
        end
    end

    ultimaArvore = nil

end, 1000, 0)