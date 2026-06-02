local arvoreCooldown = {}
local coletando = {}

local arvores = {
    {-701.758, 983.496, 12.381},
    {-675.517, 998.419, 12.133},
    {-667.147, 1001.719, 12.126},
    {-657.642, 997.445, 12.133}
}

local function notify(player, mensagem, tipo)
    exports["[HS]Notify_System"]:notify(player, mensagem, tipo)
end

local markerEmprego = createMarker( -695.435, 970.780, 11, "cylinder", 1.5, 255, 165, 0, 150)

addEventHandler("onMarkerHit", markerEmprego,
    function(player, dim)

        if getElementType(player) ~= "player" or not dim then
            return
        end

        triggerClientEvent(player, "Laraja:abrirPainel", resourceRoot)
    end
)

addEventHandler("onMarkerLeave", markerEmprego,
    function(player, dim)

        if getElementType(player) ~= "player" or not dim then
            return
        end

        triggerClientEvent(player, "Laraja:fecharPainel", resourceRoot)
    end
)

for id, pos in ipairs(arvores) do

    local marker = createMarker( pos[1], pos[2], pos[3] - 1, "cylinder", 1, 0, 255, 0, 80)

    setElementData(marker, "laranja:id", id)

    addEventHandler("onMarkerHit", marker,
        function(player, dim)

            if getElementType(player) ~= "player" or not dim then
                return
            end

            if getElementData(player, "Emprego") ~= "Catador" then
                return
            end

            notify (player,"Pressione E para colher as laranjas.", "info")
        end
    )
end

addEvent("Laraja:iniciarEmprego", true)
addEventHandler("Laraja:iniciarEmprego", root,
    function()

        setElementData(client, "Emprego", "Catador")

        notify( client, "Você entrou em serviço.", "success" )
    end
)

addEvent("Laraja:finalizarEmprego", true)
addEventHandler("Laraja:finalizarEmprego", root,
    function()

        removeElementData(client, "Emprego")

        notify(client,"Você saiu de serviço.", "warning")
    end
)

local function finalizarColeta(player, id)

    if not isElement(player) then
        return
    end

    coletando[player] = nil

    setPedAnimation(player)
    setElementFrozen(player, false)

    local total = (getElementData(player, "Laranjas") or 0) + 1

    setElementData(player, "Laranjas", total)

    notify( player, "Você coletou uma laranja. Total: "..total, "success")

    arvoreCooldown[id] = getTickCount() + 300000
end

addEvent("Laraja:coletar", true)
addEventHandler("Laraja:coletar", root,
    function(id)

        local player = client

        if getElementData(player, "Emprego") ~= "Catador" then
            return
        end

        if coletando[player] then
            return
        end

        local cooldown = arvoreCooldown[id]

        if cooldown and cooldown > getTickCount() then

            local restante = math.ceil((cooldown - getTickCount()) / 1000)

            notify( player, "Esta árvore está sem frutos. Aguarde "..restante.." segundos.", "error")

            return
        end

        coletando[player] = true

        setElementFrozen(player, true)

        setPedAnimation( player, "BOMBER", "BOM_Plant", -1, true, false, false)

        notify( player, "Você começou a colher laranjas.", "info")

        setTimer( finalizarColeta, 5000, 1, player, id)
    end
)

addEventHandler("onPlayerQuit", root,
    function()
        coletando[source] = nil
    end
)

addEventHandler("onResourceStart", resourceRoot,
    function()
        outputDebugString(
            "["..getResourceName(getThisResource()).."] carregado com sucesso. qualquer Duvida entre em contato com @pedrodev"
        )
    end
)