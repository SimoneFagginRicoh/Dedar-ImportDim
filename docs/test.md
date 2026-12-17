# Come testare la modifica

Obiettivo: dimostrare che la procedura modificata produce **le stesse tabelle** della procedura attuale e misurare **quanto tempo fa risparmiare**, senza toccare la procedura di produzione né le tabelle di produzione.

Tutti gli script sono in `sql/test/` e vanno lanciati su **Dedar_DWH**, in ordine.

| Script | Cosa fa | Scrive |
|---|---|---|
| `01_crea_procedura_test.sql` | Crea `prod_dwh.sp_Update_IncrementalImport_Dim_TEST`, identica a `sql/modifica/` tranne il nome | una procedura nuova |
| `02_debug_sql_tutte_le_dim.sql` | Per tutte le dimensioni attive in `ETLStageImport` stampa lo SQL generato (`@Debug = 1`), senza eseguirlo | niente |
| `03_copie_tabelle.sql` | Crea due copie (`_ORIG` e `_TEST`) di 4 destinazioni rappresentative | 8 tabelle nuove |
| `04_esecuzione_e_tempi.sql` | Carica le `_ORIG` con la procedura attuale e le `_TEST` con la modificata, misurando i tempi | solo le copie e righe di log |
| `05_confronto_risultati.sql` | Confronta `_ORIG` e `_TEST` (conteggi ed `EXCEPT` nei due sensi) | niente |
| `06_parallelo_tempdb.sql` | Facoltativo: 4 dimensioni grandi in parallelo, monitorando tempdb | solo copie `_TEST` |
| `99_pulizia.sql` | Elimina procedura `_TEST`, copie e righe di log del test | — |

## Perché due copie (_ORIG e _TEST)

Se si confrontasse la copia `_TEST` con la tabella di produzione, le differenze potrebbero dipendere dal fatto che lo Stage è cambiato tra il caricamento di ADF e quello del test. Con due copie identiche, caricate una dopo l'altra dalle due procedure, l'unica differenza possibile è la procedura.

Il 04 va lanciato **quando ADF non sta ricaricando lo Stage**: le due procedure devono leggere gli stessi dati.

## Le 4 dimensioni scelte

| Dimensione | Perché |
|---|---|
| DimSalesHeaderOrder | la più grande (~792k righe, ~484 MB), quella che il 16/12 ha girato più di 2 ore: misura il guadagno vero |
| DimSalesHeaderInvoice | destinazione condivisa da due sorgenti (`DimSalesHeaderInvoice` e `DimHeaderAdjustments`), caricate una dopo l'altra come in produzione |
| DimAccountCategoryPL | sorgente locale `prod_app`, non tabella esterna |
| DimCurrency | dimensione piccola |

## Esito atteso

- **02**: per ogni dimensione lo SQL inizia con `SELECT * INTO #stg FROM <schema>.<tabella>`, UPDATE/INSERT leggono da `#stg` e il batch termina con `DROP TABLE IF EXISTS #stg`. Nessun errore. (PRINT tronca a 4000 caratteri: per le dimensioni con molte colonne la coda, compresa la `DROP`, può mancare nella stampa; succede anche oggi per l'INSERT.)
- **04**: per DimSalesHeaderOrder la modificata impiega sensibilmente meno della attuale. Quanto meno non è noto: il 16/12 non era misurabile quanto delle 2 ore fosse UPDATE e quanto INSERT. Per le piccole la differenza è nulla o di pochi secondi (possono anche essere leggermente più lente, per il passaggio in tempdb).
- **05**: `righe_orig = righe_test` e `solo_in_orig = solo_in_test = 0` per tutte e 4.
  Il confronto usa solo le colonne che la procedura scrive (quelle della sorgente): eventuali chiavi generate dal DWH sono escluse.
- **06**: tempdb occupato al massimo nell'ordine di 1–2 GB, contro un massimo di 384 GB.

## Se qualcosa non torna

- **Differenze nel 05**: rilanciare il 04 in un momento in cui lo Stage è fermo. Se restano, NON rilasciare: guardare le righe con l'`EXCEPT` completo (stessa query del 05 ma `SELECT *` invece di `COUNT(*)`).
- **Errore nel 01 o nel 04 sulla `SELECT … INTO #stg`**: annotare tabella e messaggio. La procedura di produzione non è toccata, ADF continua a funzionare.
- **Tempi non migliori**: la modifica non fa danni ma non serve; si può decidere di non rilasciarla.

Alla fine, sempre `99_pulizia.sql`.
