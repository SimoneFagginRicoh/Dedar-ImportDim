# Rilascio della modifica

Da fare **solo dopo** che i test di `docs/test.md` hanno dato esito positivo.

## Prima

1. Controllare che la procedura in produzione sia ancora quella di `sql/originale/` (nessuno l'ha modificata nel frattempo):
   ```sql
   SELECT modify_date FROM sys.procedures WHERE object_id = OBJECT_ID('prod_dwh.sp_Update_IncrementalImport_Dim');
   EXEC sp_helptext 'prod_dwh.sp_Update_IncrementalImport_Dim';
   ```
   Se è cambiata, riportare la modifica (5 punti marcati `SF 20261216`) sulla versione attuale invece di usare il file così com'è.
2. Scegliere un momento in cui la pipeline **PROD DWH Import DIM** non è in esecuzione (la procedura viene sostituita mentre ADF potrebbe chiamarla).

## Rilascio

1. Lanciare `sql/modifica/prod_dwh.sp_Update_IncrementalImport_Dim.sql` su Dedar_DWH (è un `ALTER`).
2. Lasciar girare il primo caricamento schedulato di ADF.

## Dopo

- In ADF: durata di **PROD DWH Import DIM** confrontata con i giorni precedenti, e nessun errore sulle singole dimensioni.
- In `prod_log.Log_Procedure`: una riga per ogni dimensione caricata, come prima.
- A campione, conteggi delle dimensioni grandi uguali a quelli del giorno prima più le righe nuove.

## Rollback

Lanciare `sql/rollback/rollback_sp_Update_IncrementalImport_Dim.sql` così com'è (è l'originale con `ALTER` al posto di `CREATE`). La modifica non tocca tabelle né dati, quindi il rollback è solo il ripristino del codice.
