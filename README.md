CloudGX-Coder-30B-A3B
=====================
Modello coder per giochi 3D e 2.5D su Unity (C# di qualita AAA), pensato per schede consumer da 20+ GB di VRAM.

Come gira su 20GB
-----------------
Pesi Q4_K_M (17.3 GB) in VRAM + KV-cache in MIX: i token recenti restano in VRAM,
il resto della finestra va in RAM di sistema. Con KV a 8 bit si arriva a 128k di
contesto su una singola GPU consumer. Prompt processing ~700-1700 tok/s,
generazione ~75-120 tok/s misurati su AMD RX 7900 XT via ROCm.

Prefill dell orchestrazione Mind
---------------------------------
Il collo di bottiglia non e il modello ma i 20k token di system prompt
dell orchestrazione. Il server parte con prompt-cache attiva e un warmup
all avvio che pre-riempie la KV con il preamble standard, cosi le richieste
condividono il prefisso e saltano il prefill.
Vedi scripts/warmup.ps1 e la configurazione in configs/.

Orchestrazione: https://github.com/INSERIRE-LINK-MIND-QUI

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
