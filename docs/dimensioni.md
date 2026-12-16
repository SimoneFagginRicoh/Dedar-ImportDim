# Dimensioni caricate da `sp_Update_IncrementalImport_Dim`

Fonte: `prod_cfg.ETLStageImport` (righe con `TableType = 'DIM'`), estratta il 15/12/2026. Dimensioni in MB della tabella **DWH** di destinazione al 16/12/2026 (query 5 di `sql/diagnostica/`): sono la stima dello spazio che la copia in `#stg` occupa in tempdb.

| Sorgente | Destinazione | Import attivo | Righe DWH | MB DWH |
|---|---|---|---:|---:|
| prod_stg.DimSalesHeaderOrder | prod_dwh.DimSalesHeaderOrder | Y | 792.855 | 484 |
| prod_stg.DimSalesHeaderOrderHistory | prod_dwh.DimSalesHeaderOrder | N | 792.855 | 484 |
| prod_stg.DimBOM | prod_dwh.DimBOM | Y | 957.733 | 430 |
| prod_stg.DimProductVariant | prod_dwh.DimProductVariant | Y | 578.944 | 302 |
| prod_stg.DimProductionHeaderOrder | prod_dwh.DimProductionHeaderOrder | Y | 670.362 | 196 |
| prod_stg.DimProductCosts | prod_dwh.DimProductCosts | Y | 723.404 | 189 |
| prod_stg.DimProduct | prod_dwh.DimProduct | Y | 312.405 | 168 |
| prod_stg.DimSerialNumber | prod_dwh.DimSerialNumber | Y | 875.848 | 124 |
| prod_stg.DimSpecifier | prod_dwh.DimSpecifier | Y | 104.358 | 122 |
| prod_stg.DimExchangeRates | prod_dwh.DimExchangeRates | Y | 822.482 | 107 |
| prod_stg.DimCustomer | prod_dwh.DimCustomer | Y | 104.259 | 102 |
| prod_stg.DimSalesHeaderShipment | prod_dwh.DimSalesHeaderShipment | Y | 493.479 | 99 |
| prod_stg.DimSalesHeaderShipmentHistory | prod_dwh.DimSalesHeaderShipment | N | 493.479 | 99 |
| prod_stg.DimWorkerSalary | prod_dwh.DimWorkerSalary | Y | 1.174.626 | 84 |
| prod_stg.DimHeaderAdjustments | prod_dwh.DimSalesHeaderInvoice | Y | 397.736 | 80 |
| prod_stg.DimSalesHeaderInvoice | prod_dwh.DimSalesHeaderInvoice | Y | 397.736 | 80 |
| prod_stg.DimSalesHeaderInvoiceHistory | prod_dwh.DimSalesHeaderInvoice | N | 397.736 | 80 |
| prod_stg.DimPurchaseHeaderOrder | prod_dwh.DimPurchaseHeaderOrder | Y | 252.699 | 68 |
| prod_stg.DimPurchaseHeaderReceivement | prod_dwh.DimPurchaseHeaderReceivement | Y | 152.807 | 41 |
| prod_stg.DimVisit | prod_dwh.DimVisit | Y | 156.115 | 34 |
| prod_stg.DimPurchaseHeaderInvoice | prod_dwh.DimPurchaseHeaderInvoice | Y | 141.056 | 25 |
| prod_stg.DimSamplesBOM | prod_dwh.DimSamplesBOM | Y | 130.946 | 24 |
| prod_stg.DimProductionBom | prod_dwh.DimProductionBom | Y | 90.430 | 20 |
| prod_stg.DimBatch | prod_dwh.DimBatch | Y | 87.653 | 14 |
| prod_stg.DimFinancialProject | prod_dwh.DimFinancialProject | Y | 6.753 | 5 |
| prod_stg.DimFinancialProjectSKU | prod_dwh.DimFinancialProjectSKU | Y | 12.531 | 5 |
| prod_stg.DimVendor | prod_dwh.DimVendor | Y | 7.114 | 3 |
| prod_stg.DimSalesJob | prod_dwh.DimSalesJob | Y | 6.453 | 2 |
| prod_app.DimAccountCategoryPL | prod_dwh.DimAccountCategoryPL | Y |  | < 1 |
| prod_stg.DimAgent | prod_dwh.DimAgent | Y |  | < 1 |
| prod_app.DimBucketCostingSheet | prod_dwh.DimBucketCostingSheet | Y |  | < 1 |
| prod_stg.DimBusinessUnit | prod_dwh.DimBusinessUnit | Y |  | < 1 |
| prod_stg.DimCarrier | prod_dwh.DimCarrier | Y |  | < 1 |
| prod_stg.DimCompany | prod_dwh.DimCompany | Y |  | < 1 |
| prod_stg.DimCurrency | prod_dwh.DimCurrency | Y |  | < 1 |
| prod_stg.DimCustomerOwner | prod_dwh.DimCustomerOwner | Y |  | < 1 |
| prod_stg.DimFinancialAccount | prod_dwh.DimFinancialAccount | Y |  | < 1 |
| prod_stg.DimFinancialBrand | prod_dwh.DimFinancialBrand | Y |  | < 1 |
| prod_stg.DimFinancialCostCenter | prod_dwh.DimFinancialCostCenter | Y |  | < 1 |
| prod_stg.DimFinancialEmployeeNumber | prod_dwh.DimFinancialEmployeeNumber | Y |  | < 1 |
| prod_stg.DimFinancialIntercompany | prod_dwh.DimFinancialIntercompany | Y |  | < 1 |
| prod_stg.DimFinancialMarket | prod_dwh.DimFinancialMarket | Y |  | < 1 |
| prod_stg.DimFinancialMovementLog | prod_dwh.DimFinancialMovementLog | Y |  | < 1 |
| prod_stg.DimFinancialProductGroup | prod_dwh.DimFinancialProductGroup | Y |  | < 1 |
| prod_stg.DimGeography | prod_dwh.DimGeography | Y |  | < 1 |
| prod_stg.DimPriceList | prod_dwh.DimPriceList | Y |  | < 1 |
| prod_stg.DimProductionRoute | prod_dwh.DimProductionRoute | Y |  | < 1 |
| prod_stg.DimSalesResponsible | prod_dwh.DimSalesResponsible | Y |  | < 1 |
| prod_stg.DimSalesTaker | prod_dwh.DimSalesTaker | Y |  | < 1 |
| prod_stg.DimSalesUnit | prod_dwh.DimSalesUnit | Y |  | < 1 |
| prod_stg.DimSalesUnitMarket | prod_dwh.DimSalesUnitMarket | Y |  | < 1 |
| prod_stg.DimSite | prod_dwh.DimSite | Y |  | < 1 |
| prod_stg.DimUnitOfMeasure | prod_dwh.DimUnitOfMeasure | Y |  | < 1 |
| prod_stg.DimUser | prod_dwh.DimUser | Y |  | < 1 |
| prod_stg.DimWarehouse | prod_dwh.DimWarehouse | Y |  | < 1 |
| prod_stg.DimWarehouseInventStatus | prod_dwh.DimWarehouseInventStatus | Y |  | < 1 |
| prod_stg.DimWarehouseLocation | prod_dwh.DimWarehouseLocation | Y |  | < 1 |
| prod_stg.DimWarehouseMovementType | prod_dwh.DimWarehouseMovementType | Y |  | < 1 |
| prod_stg.DimWarehouseReason | prod_dwh.DimWarehouseReason | Y |  | < 1 |
| prod_stg.DimWorker | prod_dwh.DimWorker | Y |  | < 1 |
| prod_stg.DimWorkerAllocation | prod_dwh.DimWorkerAllocation | Y |  | < 1 |

Dimensioni con import attivo: **58** su 61. Somma delle destinazioni attive: **circa 2.7 GB** (le non elencate pesano meno di 1 MB).

Casi particolari:

- `prod_app.DimAccountCategoryPL` e `prod_app.DimBucketCostingSheet`: sorgente locale, non tabella esterna. Con la modifica fanno un passaggio in più in tempdb, trascurabile (sono piccole).
- `DimHeaderAdjustments` e `DimSalesHeaderInvoice` scrivono entrambe in `prod_dwh.DimSalesHeaderInvoice`: ognuna ha la propria `#stg`, il comportamento non cambia.
- Le tre `…History` hanno l'import disattivato.
- Le tabelle più grandi del DWH (`DimSpecifierCluster_historical*`, `DimSpecifierCluster_testGian`, backup `_BKP`/`_BCK`) non sono in questa configurazione: non passano da questa procedura.
