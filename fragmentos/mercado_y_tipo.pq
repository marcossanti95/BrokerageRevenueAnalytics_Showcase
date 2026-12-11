// Extracto de la consulta Limpio (Power Query, M).
// Ajusta el bruto de los futuros, pesifica y clasifica cada boleto por mercado y tipo de servicio.

#"Bruto ajustado" = Table.AddColumn(Previo, "Bruto 2", each
    if Text.Contains([Ticker], ".CME/") then [Cantidad] * [Precio] * 5            // futuros CME
    else if [Moneda] = "USDL" and [Aranceles Moneda] = "USDL"
        then [Cantidad] * [Precio] * 100                                         // futuros agrícolas (100 t)
    else [Bruto]),
#"Bruto Pesificado" = Table.AddColumn(#"Bruto ajustado", "Bruto Pesificado", each [Bruto 2] * [Tipo de cambio]),
#"Aranceles Pesificados" = Table.AddColumn(#"Bruto Pesificado", "Aranceles Pesificados", each
    if List.Contains({"USD", "USDL"}, [Aranceles Moneda]) then [Aranceles] * [Tipo de cambio] else [Aranceles]),

#"Mercado" = Table.AddColumn(#"Aranceles Pesificados", "Mercado", each let Tipo = Text.Trim([Tipo de operación]) in
    if List.Contains({"Caución tomadora (Apertura)", "Caución tomadora (Cierre)", "Caución colocadora (Apertura)",
                      "Caución colocadora (Cierre)", "Contado Compra", "Contado - Venta", "Licitación"}, Tipo) then "BYMA"
    else if List.Contains({"ECHEQ - Subasta", "ECHEQ Compra", "Pagarés - Subasta"}, Tipo) then "MAV"
    else if List.Contains({"Futuros Agropecuarios - Venta", "Futuros Agropecuarios Compra", "Opciones Agropecuarios - Venta",
                           "Opciones Agropecuarios Compra", "Futuros Financieros Compra", "Futuros Financieros - Venta",
                           "Futuros Commodities - Venta", "Futuros Commodities Compra", "PPT Spot Garantizada (Venta)"}, Tipo) then "A3"
    else if List.Contains({"Rescate final", "Rescate provisional", "Suscripción final", "Suscripción provisional"}, Tipo) then "FCI"
    else null),
#"Tipo" = Table.AddColumn(#"Mercado", "Tipo", each
    if [Mercado] = "MAV" then "BOL-F"
    else if [Mercado] = "A3" or [Mercado] = "BYMA" then "BOL-I"
    else if [Mercado] = "FCI" then "FCI"
    else "OUT")
