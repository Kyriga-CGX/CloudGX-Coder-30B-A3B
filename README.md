CloudGX-Coder-30B-A3B
=====================
Coder con training LoRA fatto per Unity, per fare giochi 3D, 2.5D e open world, pensato per schede consumer da 20+ GB di VRAM.

Come gira su 20GB
-----------------
Pesi Q4_K_M (17.3 GB) in VRAM + KV-cache in MIX: i token recenti restano in VRAM,
il resto della finestra va in RAM di sistema. Con KV a 8 bit si arriva a 128k di
contesto su una singola GPU consumer. Prompt processing ~700-1700 tok/s,
generazione ~75-120 tok/s misurati su AMD RX 7900 XT via ROCm.

Prefill dell orchestrazione Mind
---------------------------------
Il server parte con prompt-cache attiva e un warmup all avvio che
pre-riempie la KV con il preamble standard dell orchestrazione, cosi le
richieste condividono il prefisso e partono subito senza ricalcolarlo.
Vedi scripts/warmup.ps1 e la configurazione in configs/.

Orchestrazione: https://github.com/Kyriga-CGX/mind-system

Struttura
---------
- configs/server-128k-mix.txt : flag llama-server usati
- scripts/warmup.ps1          : warmup + misura primo token
- training/                   : nota sul training QLoRA (base + LoRA), dataset
- NOTICE                      : attribuzioni di licenza

Pesi
----
I pesi verranno pubblicati su Hugging Face dopo il giro di miglioramento
(identita + dataset Unity reale). Questo repo contiene codice e docs, non i pesi.


## Il modello: perche A3B

CloudGX-Coder-30B-A3B e una Mixture-of-Experts: **30.5 miliardi di parametri
totali, ~3 miliardi attivi per token**. Valori misurati su questa build:

| Voce | Misura |
|---|---|
| Parametri totali | 30.53 B (da meta GGUF) |
| Expert | 128 routed, top-k sparso (dal log di training) |
| Parametri attivi per token | ~3 B |
| Quantizzazione servita | Q4_K_M, 17.28 GB su disco |
| Contesto nativo di training | 256k (n_ctx_train dai meta) |
| Contesto servito qui | 128k con KV a 8 bit |
| Finestra coperta in VRAM+RAM | pesi in VRAM, KV in MIX (vedi sotto) |

Il punto dell A3B: la qualita scala coi parametri totali (conoscenza,
ragionamento sul codice), mentre velocita e VRAM scalano con quelli attivi.
Un denso da 30B calcola tutti i 30B per ogni token; questa MoE ne calcola 3.
Risultato misurato su RX 7900 XT: **~118 tok/s in generazione contro ~32 di
un denso 27B in pari quantizzazione**, con 17.3 GB occupati in entrambi i casi.

### Perche non un denso da 8B

L 8B sta in 4.7 GB e fa 115 tok/s, ma su task Unity complessi (controller +
camera + pooling che interagiscono) perde coerenza prima: meno capacita,
contesto utile piu corto. Il 30B-A3B tiene il sistema in testa e resta
veloce perche ne attiva 3.

## MIX VRAM + RAM per il contesto

Con 17.3 GB di pesi su 20 GB di VRAM restano ~3 GB liberi: troppo pochi per
la KV di un contesto lungo (a 128k servono ~25 GB in FP16). La configurazione
servita qui:

- pesi sempre in VRAM,
- KV quantizzata a 8 bit (\--cache-type-k q8_0 --cache-type-v q8_0\),
- i token recenti restano in VRAM, il resto della finestra vive in RAM di
  sistema (32 GB sulla macchina di riferimento).

Misurato: 128k di contesto con ~76 tok/s in generazione contro ~118 a 8k.
Il prezzo del contesto lungo e noto e dichiarato, non nascosto.

## Prefill dell orchestrazione Mind

Il server parte con prompt-cache attiva e un warmup all avvio che
pre-riempie la KV con il preamble standard dell orchestrazione, cosi le
richieste condividono il prefisso e partono subito senza ricalcolarlo.
Vedi scripts/warmup.ps1 e la configurazione in configs/.

Orchestrazione: https://github.com/Kyriga-CGX/mind-system
