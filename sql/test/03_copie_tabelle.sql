/* 03 - TEST: due copie di ogni destinazione scelta per il test.
     _ORIG  la carica la procedura ATTUALE (prod_dwh.sp_Update_IncrementalImport_Dim)
     _TEST  la carica la procedura MODIFICATA (prod_dwh.sp_Update_IncrementalImport_Dim_TEST)
   Partono identiche, ricevono gli stessi dati dallo Stage: alla fine devono essere uguali.
   Database: Dedar_DWH. Scrive solo tabelle nuove con suffisso _ORIG/_TEST, le tabelle di produzione non vengono toccate.

   Le 4 dimensioni scelte e perché:
     DimSalesHeaderOrder     la più grande caricata da questa procedura (~792k righe, ~484 MB); è quella che il 16/12 ha girato 2h+
     DimSalesHeaderInvoice   destinazione condivisa: ci scrivono sia DimHeaderAdjustments sia DimSalesHeaderInvoice
     DimAccountCategoryPL    sorgente locale prod_app, non tabella esterna
     DimCurrency             dimensione piccola */

SELECT * INTO prod_dwh.DimSalesHeaderOrder_ORIG   FROM prod_dwh.DimSalesHeaderOrder;
SELECT * INTO prod_dwh.DimSalesHeaderOrder_TEST   FROM prod_dwh.DimSalesHeaderOrder;

SELECT * INTO prod_dwh.DimSalesHeaderInvoice_ORIG FROM prod_dwh.DimSalesHeaderInvoice;
SELECT * INTO prod_dwh.DimSalesHeaderInvoice_TEST FROM prod_dwh.DimSalesHeaderInvoice;

SELECT * INTO prod_dwh.DimAccountCategoryPL_ORIG  FROM prod_dwh.DimAccountCategoryPL;
SELECT * INTO prod_dwh.DimAccountCategoryPL_TEST  FROM prod_dwh.DimAccountCategoryPL;

SELECT * INTO prod_dwh.DimCurrency_ORIG           FROM prod_dwh.DimCurrency;
SELECT * INTO prod_dwh.DimCurrency_TEST           FROM prod_dwh.DimCurrency;
