# Brokerage Revenue Analytics

**Trading volume and fee analysis for a brokerage firm**

*[Versión en español](README.md)*

An **Excel + Power Query** workbook that gathers every trade ticket and debit note of an Argentine broker-dealer (ALyC) into a single table, and uses pivot tables to show how much was traded and how much was billed: by service line, market, operation type, client, account executive and introducing agent.

It has been the basis of the firm's financial analysis since June 2026: about 9,400 rows, more than 300 accounts and four markets (BYMA, MAV, A3 and mutual funds). This repository shows how it works, with screenshots of a **demo version with 100% fictitious data**. The workbook and full code are not public; I can walk through them in an interview.

![Data flow](docs/flujo.svg)

## The problem it solves

The back-office system exports each trade as text: the currency is glued to the amount ("USD 42.33"), the ticker sits in brackets next to an internal code, the exchange rate is buried in a sentence ("T.C.: USD 1 = ARS 1.437,96"), and some fees are not on the ticket at all but on separate debit notes. Nothing can be added up or compared that way. Answering "how much did we bill in Treasury auctions this month?" or "how much revenue does each executive's book generate?" used to take hours of manual spreadsheet work. With this workbook the routine is: paste the two exports, click **Refresh All** and filter.

## How it works

**Inputs** (Excel tables):

| Sheet | Content | Source |
| --- | --- | --- |
| Crudo | Trade report: one ticket per row, amounts as text | Back-office export |
| Crudo ND | Debit notes: portfolio management, commissions, bank charges, services | Back-office export |
| TC | Daily reference USD rate | Manual |
| Comit | Account master, with account executive (Com. Int) and introducing agent (Com. Ext) | Back-office export |

**Limpio (Power Query): from text to numbers.** The query splits the internal code from the ticker and the instrument description, the currency from the settlement term, and turns fees, expenses, taxes and exchange rate into numbers. Then:

```
Adjusted gross   = gross, except CME futures (quantity × price × 5)
                   and USD-linked grain futures (quantity × price × 100)
Gross in ARS     = adjusted gross × the ticket's exchange rate
Fees in ARS      = fees × exchange rate when charged in USD or USDL
Net in ARS       = gross − fees − expenses − taxes
Fee %            = fees ÷ gross
Market           = BYMA, MAV, A3 or FCI, from the operation type
Type             = BOL-I (BYMA and A3) · BOL-F (MAV) · FCI · OUT (marginal operations)
```

**Treasury auctions without double counting.** The system books the auction as a ticket with no fee and charges the fee on a separate debit note with no volume. Both rows stay in the table: volume is counted once and so is the fee.

![From raw export to consolidated table](docs/capturas/crudo-a-consolidado.png)

**Limpio ND (Power Query): revenue that does not come from a ticket.** It classifies each debit note by service (ADM portfolio management, CP commissions, TESO treasury charges, SERV invoiced services), removes VAT and rebuilds the underlying volume by dividing by the rate the firm charges:

```
Fees in ARS     = total ÷ 1.21 × that day's USD rate if in dollars
Implied volume  = fees net of VAT ÷ rate
                  (0.1699% management · 0.25% commissions and treasury · special rate for specific accounts)
```

**Consolidado.** Appends both queries into one table (one record per ticket or debit note) and adds, with formulas, the executive and the introducing agent of each account. Every pivot table is built on it.

**Dashboards.** *TD DATO* shows revenue by service, market, operation type, instrument and day, with a timeline, a type slicer and the turnover of managed portfolios. *TD COM* shows the same by account executive, introducing agent and client.

![Revenue by service](docs/capturas/tablero-servicio.png)

![Effective fee rate and turnover](docs/capturas/tablero-operaciones.png)

![Revenue by executive and agent](docs/capturas/tablero-comercial.png)

## Code excerpts

- [`fragmentos/mercado_y_tipo.pq`](fragmentos/mercado_y_tipo.pq): futures gross adjustment, conversion to pesos and classification by market and service (Power Query).
- [`fragmentos/volumen_implicito_nd.pq`](fragmentos/volumen_implicito_nd.pq): debit notes by service, net of VAT, with rebuilt volume (Power Query).
- [`fragmentos/formulas_y_rotacion.txt`](fragmentos/formulas_y_rotacion.txt): Excel formula columns and portfolio turnover (Spanish).

The cleaning and the dashboards are also replicated in Python to verify the workbook's results.

## Tech

Excel · Power Query (M) · pivot tables with slicers and timelines · Python (verification and test data)

## Author

Marcos — portfolio manager and financial tools developer.
[LinkedIn](https://www.linkedin.com/in/arcemarcos95) · marcossantiagoarce@gmail.com

© 2026 Marcos. All rights reserved (see [LICENSE](LICENSE)).
