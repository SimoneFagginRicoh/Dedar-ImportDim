# Dedar-ImportDim

Ottimizzazione di `prod_dwh.sp_Update_IncrementalImport_Dim`, la procedura con cui ADF (pipeline **PROD DWH Import DIM**) carica le dimensioni da Dedar_Stage a Dedar_DWH.

**Stato al 16/12/2026: proposta, non rilasciata.** La procedura in produzione è ancora quella di `sql/originale/`.

## Cosa è successo il 16/12/2026

Il caricamento pomeridiano delle dimensioni è rimasto in esecuzione più di 2 ore su una sola tabella, `DimSalesHeaderOrder`; tutte le altre dimensioni avevano finito da tempo.

Dalle DMV (query in `sql/diagnostica/`):

- **nessun blocco** (`blocking_session_id = 0`), sessione da ADF (`Data Integration-…`, utente `BiUserAD`);
- **CPU al 100% per tutto il tempo**: `cpu_s` 7829 su `elapsed_s` 7916;
- era nella fase **INSERT**: l'UPDATE era già finito (le 791.158 righe di `row_count` sono, con ogni probabilità, quelle aggiornate dall'UPDATE);
- il piano dell'INSERT era un anti-join: **Remote Query** sulla tabella esterna `prod_stg.DimSalesHeaderOrder` (783k righe lette su 791k, stima dell'ottimizzatore 1.000) → Hash Match → Table Scan di `prod_dwh.DimSalesHeaderOrder` (792k righe, heap senza indici);
- righe: Stage 791.444, DWH 792.569, quindi l'INSERT doveva aggiungere poche righe o nessuna.

Conclusione: quasi tutto il tempo se ne va a **leggere la tabella esterna dallo Stage** (righe larghe, 45 colonne, molte di testo), e la procedura lo fa **due volte**: una per l'UPDATE e una per l'INSERT.

## La modifica proposta

Leggere la tabella sorgente **una volta sola**, copiarla in una tabella temporanea `#stg` e far leggere UPDATE e INSERT da lì.

- File: `sql/modifica/prod_dwh.sp_Update_IncrementalImport_Dim.sql` (`ALTER`). Le righe originali sono lasciate commentate con `[prima del 20261216]` e ogni punto cambiato ha sopra un commento `SF 20261216 lettura unica dello Stage: …`.
- Logica invariata: stesse colonne (prese da `INFORMATION_SCHEMA.COLUMNS` della sorgente), stesso join su `Hash_PK`, stesso UPDATE di tutte le colonne sulle righe esistenti e INSERT delle mancanti, stessa riga di log, stessi parametri. Cambia solo **da dove** leggono UPDATE e INSERT.
- `#stg` viene creata in testa allo stesso batch dinamico di UPDATE e INSERT (un solo `EXEC(@sql)`), quindi è visibile a entrambi; in fondo al batch c'è un `DROP TABLE IF EXISTS #stg` esplicito (se il batch si interrompe prima per errore, SQL Server la elimina comunque a fine `EXEC`).

### Perché è sicura (ragionamenti fatti il 16/12)

- **Una sola fotografia dello Stage**: oggi UPDATE e INSERT leggono lo Stage in due momenti diversi; con la copia leggono gli stessi dati. Se mai, è più coerente.
- **Tipi e collation**: `SELECT … INTO` mantiene tipi e collation delle colonne sorgente, i confronti su `Hash_PK` non cambiano.
- **Caricamenti in parallelo**: ADF carica le dimensioni in parallelo; `#stg` è una tabella temporanea di sessione, quindi ogni esecuzione ha la sua. Una tabella fisica condivisa, invece, darebbe conflitti.
- **Nessun indice su `#stg`** (scelta voluta): se `Hash_PK` fosse un tipo non indicizzabile (`max` o oltre 900 byte) la `CREATE INDEX` farebbe fallire tutte le dimensioni. Le statistiche automatiche di `#stg` (al posto della stima fissa di 1.000 righe della tabella esterna) bastano all'ottimizzatore per scegliere un hash join.
- **Spazio in tempdb**: somma delle dimensioni attive circa **2,8 GB** nel caso peggiore (tutte in corso insieme), contro un massimo di tempdb di **384 GB**. Dettaglio in `docs/dimensioni.md`. Nessuna soglia necessaria: la modifica vale per tutte le dimensioni.
- **Casi particolari della configurazione** (`docs/dimensioni.md`): sorgenti locali `prod_app` (solo un passaggio in più, trascurabile), due sorgenti verso `DimSalesHeaderInvoice` (ognuna con la propria `#stg`), `…History` disattivate.

### Cosa non si sa ancora

- **Quanto si guadagna**: si elimina una delle due letture dallo Stage, ma il 16/12 non era misurabile quanto delle 2 ore fosse UPDATE e quanto INSERT. Lo dice il test (`04`).
- Se la lentezza del 16/12 fosse eccezionale: va confrontata con la durata di **PROD DWH Import DIM** nei giorni precedenti in ADF.

### Altre idee non incluse

- Indice su `Hash_PK` nella tabella DWH (`prod_dwh.DimSalesHeaderOrder` è un heap): modifica separata, da valutare a parte.
- Per l'INSERT, leggere dallo Stage prima solo `Hash_PK`, trovare le mancanti e prendere le righe complete solo per quelle: superata dalla copia in `#stg`.

## File

| Percorso | Contenuto |
|---|---|
| `sql/originale/prod_dwh.sp_Update_IncrementalImport_Dim.sql` | procedura attuale, come estratta da SSMS il 16/12/2026 |
| `sql/rollback/rollback_sp_Update_IncrementalImport_Dim.sql` | rollback pronto da lanciare: l'originale con `ALTER` al posto di `CREATE` |
| `sql/modifica/prod_dwh.sp_Update_IncrementalImport_Dim.sql` | procedura modificata (`ALTER`), da rilasciare dopo i test |
| `sql/test/01…06, 99` | test su copie, senza toccare la produzione |
| `sql/diagnostica/diagnostica_import_dim.sql` | query usate il 16/12 per capire dove era ferma |
| `docs/test.md` | come testare ed esito atteso |
| `docs/rilascio.md` | passi di rilascio, controlli, rollback |
| `docs/dimensioni.md` | elenco delle dimensioni in `ETLStageImport` con righe e MB |
