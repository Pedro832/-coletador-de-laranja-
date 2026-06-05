local trabalhando = false
local markerAtual
local blipAtual

function PainelLaranja()
    dxDrawRoundedRectangle( 525, 209, 315, 349, 15, tocolor( 46, 46, 46, 255))
    dxDrawImage( 633, 216, 100, 37, "src/assets/img/logo.png", 0, 0, 0, tocolor( 255, 255, 255, 255))

    dxDrawText("COLETADOR DE LARANJA", 565, 286, 235, 24, tocolor(255, 255, 255), 1.5, "bold", "center", "center")

    dxDrawImage( 618, 343, 129, 84, "src/assets/img/laranja.png", 0, 0, 0, tocolor( 255, 255, 255, 255))

     local ButtonText = trabalhando and "Finalizar Emprego" or "Iniciar Emprego"

    dxDrawButton("bottonEmprego", 555, 485, 256, 56, {23, 22, 22}, {46, 46, 46}, ButtonText, 200, "default-bold")

    
end
addEventHandler("onClientClick", root,
    function(button, state)
        if not isEventHandlerAdded("onClientRender", root, PainelLaranja) then
            return
        end
        if button == "left" and state == "down" then
            if isCursorOnElement(555, 485, 256, 56) then

                if trabalhando then
                    triggerServerEvent("Laranja:finalizarEmprego", localPlayer)
                    trabalhando = false
                else
                    triggerServerEvent("Laranja:iniciarEmprego", localPlayer)
                    trabalhando = true
                end

                removeEventHandler("onClientRender", root, PainelLaranja)
                showCursor(false)
            end
        end
    end
)


addEvent("Laranja:abrirPainel", true)
addEventHandler("Laranja:abrirPainel", root,
    function(statusEmprego)
        trabalhando = statusEmprego or false

        if not isEventHandlerAdded("onClientRender", root, PainelLaranja) then
            addEventHandler("onClientRender", root, PainelLaranja)
            showCursor(true)
        end
    end
)

bindKey("backspace", "down",
    function()
        if isEventHandlerAdded("onClientRender", root, PainelLaranja) then
            removeEventHandler("onClientRender", root, PainelLaranja)
            showCursor(false)
        end
    end
)



local function destruirRota()

    if isElement(markerAtual) then
        destroyElement(markerAtual)
        markerAtual = nil
    end

    if isElement(blipAtual) then
        destroyElement(blipAtual)
        blipAtual = nil
    end

end

addEvent("Laranja:criarRota", true)
addEventHandler("Laranja:criarRota", root,
    function(id)

        destruirRota()

        local pos = Config.Arvores[id]

        if not pos then
            return
        end

        markerAtual = exports[Config.Exports.Markers]:createMarker( "marker",  Vector3(pos[1], pos[2], pos[3]), 0)



        addEventHandler("onClientMarkerHit", markerAtual,
            function(hitElement)

                if hitElement ~= localPlayer then
                    return
                end

                triggerServerEvent(
                    "Laranja:coletar",
                    localPlayer,
                    id
                )

                destruirRota()
            end
        )
    end
)

addEvent("Laranja:removerRota", true)
addEventHandler("Laranja:removerRota", root,
    destruirRota
)
