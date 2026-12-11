// Extracto de la consulta Limpio ND (Power Query, M).
// Clasifica las notas de débito por servicio, quita el IVA y reconstruye el volumen que las originó.

#"Servicio" = Table.AddColumn(Previo, "Tipo", each
    if Text.StartsWith([concepto], "Cargos bancarios") then "TESO"
    else if Text.StartsWith([concepto], "Comisión por operaciones") then "CP"
    else if [concepto] = "Administración" or Text.Contains([concepto], "Aranceles por Adm de Cartera") then "ADM"
    else if Text.StartsWith([tipoNumeroComprobante], "FACA") then "SERV"
    else "OUT"),
#"Sin IVA" = Table.AddColumn(#"Servicio", "Aranceles Pesificados", each [Total] / 1.21),
#"Tasa" = Table.AddColumn(#"Sin IVA", "% Arancel", each
    if [Tipo] = "ADM" then 0.001699                                    // administración de cartera, mensual
    else if List.Contains(CuentasTasaEspecial, [Cuenta]) then 0.000826446  // acuerdos puntuales
    else 0.0025),                                                      // comisiones y tesorería
#"Volumen" = Table.AddColumn(#"Tasa", "Bruto Pesificado", each [Aranceles Pesificados] / [#"% Arancel"]),

// Dólar del día para las notas en USD
#"Con TC" = Table.ExpandTableColumn(Table.NestedJoin(#"Volumen", {"Concertación"}, TC, {"Fecha"}, "TC", JoinKind.LeftOuter),
                                    "TC", {"Referencia"}, {"TC Referencia"}),
#"Factor" = Table.AddColumn(#"Con TC", "TC", each if [Moneda] = "USD" then [TC Referencia] else 1),
#"Pesificado" = Table.ReplaceValue(Table.ReplaceValue(#"Factor",
        each [Aranceles Pesificados], each [Aranceles Pesificados] * [TC], Replacer.ReplaceValue, {"Aranceles Pesificados"}),
        each [Bruto Pesificado], each [Bruto Pesificado] * [TC], Replacer.ReplaceValue, {"Bruto Pesificado"})
