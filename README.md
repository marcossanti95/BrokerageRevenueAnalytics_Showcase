# Brokerage Revenue Analytics

**Análisis de volumen y aranceles de un agente de bolsa**

*[English version](README.en.md)*

Libro de **Excel + Power Query** que reúne todos los boletos y notas de débito de un agente de liquidación y compensación (ALyC) en una sola tabla, y muestra en tablas dinámicas cuánto se operó y cuánto se facturó: por línea de servicio, mercado, tipo de operación, cliente, ejecutivo de cuentas y productor.

Es la base del análisis financiero de la empresa desde junio de 2026: unas 9.400 filas, más de 300 cuentas y cuatro mercados (BYMA, MAV, A3 y fondos comunes). Este repositorio muestra cómo funciona, con capturas de una **versión de demostración con datos 100% ficticios**. El libro y el código completo no son públicos; puedo mostrarlos en una entrevista.

![Flujo de datos](docs/flujo.svg)

## Qué problema resuelve

El sistema de back office exporta cada operación como texto: la moneda va pegada al importe ("USD 42.33"), el ticker entre corchetes junto al código interno, el tipo de cambio dentro de una frase ("T.C.: USD 1 = ARS 1.437,96"), y algunas comisiones no figuran en el boleto sino en notas de débito aparte. Así no se puede sumar ni comparar nada. Responder "cuánto facturamos este mes en licitaciones" o "qué cartera genera cada ejecutivo" llevaba horas de planilla manual. Con este libro la rutina es pegar las dos exportaciones, apretar **Actualizar todo** y filtrar.

## Cómo funciona

**Entradas** (tablas de Excel):

| Hoja | Contenido | Cómo se carga |
| --- | --- | --- |
| Crudo | Informe de operaciones: un boleto por fila, con montos como texto | Exportación del back office |
| Crudo ND | Notas de débito: administración de cartera, comisiones, cargos bancarios, servicios | Exportación del back office |
| TC | Dólar de referencia de cada día | Carga manual |
| Comit | Maestro de cuentas, con ejecutivo (Com. Int) y productor (Com. Ext) | Exportación del back office |

**Limpio (Power Query): de texto a números.** La consulta separa el código del ticker y del detalle del instrumento, la moneda del plazo de liquidación, y convierte aranceles, gastos, impuestos y tipo de cambio en números. Después:

```
Bruto ajustado        = bruto, salvo futuros CME (cantidad × precio × 5)
                        y futuros agrícolas en USDL (cantidad × precio × 100)
Bruto Pesificado      = bruto ajustado × tipo de cambio del boleto
Aranceles Pesificados = aranceles × tipo de cambio si están en USD o USDL
Neto Pesificado       = bruto − aranceles − gastos − impuestos
% Arancel             = aranceles ÷ bruto
Mercado               = BYMA, MAV, A3 o FCI según el tipo de operación
Tipo                  = BOL-I (BYMA y A3) · BOL-F (MAV) · FCI · OUT (operaciones marginales)
```

**Licitaciones sin doble conteo.** El sistema emite la licitación como un boleto sin arancel y cobra el arancel en una nota de débito aparte, sin volumen. Las dos filas quedan en la base: el volumen se cuenta una vez y el arancel también.

![Del crudo al consolidado](docs/capturas/crudo-a-consolidado.png)

**Limpio ND (Power Query): ingresos que no pasan por un boleto.** Clasifica cada nota de débito por servicio (ADM administración, CP comisiones, TESO cargos de tesorería, SERV servicios facturados), le saca el IVA y reconstruye el volumen que la originó dividiendo por la tasa que cobra la empresa:

```
Aranceles Pesificados = total ÷ 1,21 × TC del día si es en dólares
Volumen implícito     = aranceles sin IVA ÷ tasa
                        (0,1699% administración · 0,25% comisiones y tesorería · tasa especial en cuentas puntuales)
```

**Consolidado.** Une las dos consultas en una sola tabla (un registro por boleto o nota de débito) y le agrega con fórmulas el ejecutivo y el productor de cada cuenta. Sobre ella se arman todas las tablas dinámicas.

**Tableros.** *TD DATO* muestra ingresos por servicio, mercado, tipo de operación, instrumento y día, con línea de tiempo, segmentación por tipo y la rotación de las carteras administradas. *TD COM* muestra lo mismo por ejecutivo de cuentas, productor y cliente.

![Panel por servicio](docs/capturas/tablero-servicio.png)

![Arancel efectivo y rotación](docs/capturas/tablero-operaciones.png)

![Panel comercial](docs/capturas/tablero-comercial.png)

## Fragmentos de código

- [`fragmentos/mercado_y_tipo.pq`](fragmentos/mercado_y_tipo.pq): ajuste del bruto de futuros, pesificación y clasificación por mercado y servicio (Power Query).
- [`fragmentos/volumen_implicito_nd.pq`](fragmentos/volumen_implicito_nd.pq): notas de débito por servicio, sin IVA y con volumen reconstruido (Power Query).
- [`fragmentos/formulas_y_rotacion.txt`](fragmentos/formulas_y_rotacion.txt): columnas con fórmula de Excel y rotación de cartera.

La limpieza y los tableros también están replicados en Python para verificar los resultados del libro.

## Tecnologías

Excel · Power Query (M) · tablas dinámicas con segmentaciones y líneas de tiempo · Python (verificación y datos de prueba)

## Autor

Marcos — portfolio manager y desarrollador de herramientas financieras.
[LinkedIn](https://www.linkedin.com/in/arcemarcos95) · marcossantiagoarce@gmail.com

© 2026 Marcos. Todos los derechos reservados (ver [LICENSE](LICENSE)).
