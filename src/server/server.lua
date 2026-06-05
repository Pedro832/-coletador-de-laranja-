local arvoreCooldown = {}
local coletando = {}
local markerEmprego = exports[Config.Exports.Markers]:createMarker( "job", Config.MarkerEmprego.pos, 0)
local markersArvores = {}
local inventory = exports[Config.Exports.Inventory]

local function notify(player, mensagem, tipo)
    exports[Config.Exports.Notify]:notify(player, mensagem, tipo)
end

local pedVenda = createPed(Config.PedVenda.skin, Config.PedVenda.pos.x, Config.PedVenda.pos.y, Config.PedVenda.pos.z, Config.PedVenda.rot)

setElementFrozen(pedVenda, true)
setPedAnimation(pedVenda, false)

addEventHandler("onMarkerHit", markerEmprego,
    function(player)
        if getElementType(player) ~= "player" then
            return
        end
        local trabalhando = getElementData(player, "Emprego") == "Coletador"
        triggerClientEvent(player, "Laranja:abrirPainel", player, trabalhando)
    end
)

addEvent("Laranja:iniciarEmprego", true)
addEventHandler("Laranja:iniciarEmprego", root,
    function()
        setElementData(client, "Emprego", "Coletador")
        enviarProximaArvore(client)
        notify(client, "Você entrou em serviço.", "success")
    end
)

addEvent("Laranja:finalizarEmprego", true)
addEventHandler("Laranja:finalizarEmprego", root,
    function()
        removeElementData(client, "Emprego")
        triggerClientEvent(client, "Laranja:removerRota", client)
        notify(client, "Você saiu de serviço.", "warning")
    end
)

function finalizarColeta(player, id)
    if not isElement(player) then
        return
    end

    coletando[player] = nil

    setPedAnimation(player)
    setElementFrozen(player, false)

    local total = (getElementData(player, Config.ItemLaranja) or 0) + 1
    setElementData(player, Config.ItemLaranja, total)

    inventory:giveItem(player, Config.ItemLaranja, 1)

    notify(player, "Você coletou uma laranja. Total: " .. total, "success")

    arvoreCooldown[id] = getTickCount() + Config.CooldownArvore
    enviarProximaArvore(player)
end

function enviarProximaArvore(player)
    local id = math.random(#Config.Arvores)

    triggerClientEvent(player, "Laranja:criarRota", player, id)


end

addEvent("Laranja:coletar", true)
addEventHandler("Laranja:coletar", root,
    function(id)
        local player = client

        if getElementData(player, "Emprego") ~= "Coletador" then
            return
        end

        if coletando[player] then
            return
        end

        local cooldown = arvoreCooldown[id]

        if cooldown and cooldown > getTickCount() then
            local restante = math.ceil((cooldown - getTickCount()) / 1000)
            notify(player, "Esta árvore está sem frutos. Aguarde " .. restante .. " segundos.", "error")
            enviarProximaArvore(player)
            return
        end

        coletando[player] = true

        setElementFrozen(player, true)
        setPedAnimation(player, "BOMBER", "BOM_Plant", -1, true, false, false)

        notify(player, "Você começou a colher laranjas.", "info")

        setTimer(finalizarColeta, Config.TempoColeta, 1, player, id)
    end
)

addEventHandler("onElementClicked", root,
    function(button, state, player)
        if source ~= pedVenda then
            return
        end

        if button ~= "left" or state ~= "down" then
            return
        end

        local quantidade = inventory:getItem(player, Config.ItemLaranja)

        if not quantidade or quantidade <= 0 then
            notify(player, "Você não possui laranjas para vender.", "error")
            return
        end

        local valorUnitario = math.random(Config.ValorPorLaranja[1], Config.ValorPorLaranja[2])
        local pagamento = quantidade * valorUnitario

        inventory:takeItem(player, Config.ItemLaranja, quantidade)
        givePlayerMoney(player, pagamento)

        notify(
            player,
            "Você vendeu " .. quantidade .. " laranjas por R$ " .. pagamento .. ".",
            "success"
        )
    end
)

addEventHandler("onPlayerQuit", root,
    function()
        coletando[source] = nil
    end
)

addEventHandler("onResourceStart", resourceRoot,
    function()
        for _, player in ipairs(getElementsByType("player")) do
            removeElementData(player, "Emprego")
        end
        outputDebugString(
            "[" .. getResourceName(getThisResource()) .. "] carregado com sucesso. qualquer Duvida entre em contato com @pedrodev"
        )
    end
)