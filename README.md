# CloudGX-Coder-30B-A3B

![license](https://img.shields.io/badge/license-Apache--2.0-green)
![params](https://img.shields.io/badge/params-30.5B_total_%2F_3.3B_active-blue)
![quant](https://img.shields.io/badge/quant-Q4_K_M-orange)
![vram](https://img.shields.io/badge/VRAM-20GB_consumer-red)
![context](https://img.shields.io/badge/context-128k_MIX-purple)

Coder completo per lo sviluppo software: backend e API, frontend e siti vetrina,
app, database, script e tooling, refactoring e debug con training LoRA che aggiunge
una specializzazione reale su Unity (giochi 3D, 2.5D, open world). Pensato per girare
su schede consumer da 20+ GB di VRAM.

## Highlights

- **MoE da 30.5B che gira come un 8B**: 3.3B di parametri attivi per token,
 circa 118 tok/s misurati su RX 7900 XT contro circa 32 di un denso 27B pari quant.
- **128k di contesto su 20GB**: pesi in VRAM, KV-cache in MIX VRAM+RAM.
- **Sviluppo software a tutto campo**: backend, API REST, frontend, siti vetrina, app,
 database, script, refactoring, debug e tool calling agentico.
- **Specializzazione Unity verificata**: controller 3D terza persona, isometrico 2.5D,
 chunk manager open world, save system, object pool, EnemyAI testati a mano uno per uno.
- **Pronto per gli agent**: endpoint OpenAI-compatible, config opencode inclusa.

## Il modello: perche A3B

| Voce | Valore |
|---|---|
| Architettura | MoE causale |
| Parametri totali / attivi | 30.5B / 3.3B |
| Layer / attention | 48, GQA 32 Q / 4 KV |
| Expert | 128 totali, 8 attivi per token |
| Contesto nativo | 262144 token |
| Quant servita qui | Q4_K_M 17.28 GB |
| Finetune | QLoRA r16 su attention+MLP+expert (2.06% dei pesi, 50 step) |

Il punto dell A3B: la qualita scala coi parametri totali, la velocita e la VRAM
scalano con quelli attivi. Un denso 30B calcola 30B per token, questo ne
calcola 3.3 e la conoscenza resta quella di un 30B coder.

### Benchmark misurati qui (RX 7900 XT, ROCm)

| Modello | VRAM | Prompt | Generazione |
|---|---|---|---|
| CloudGX-Coder-30B-A3B Q4_K_M (8k ctx) | 17.3 GB | circa 770 tok/s | circa 118 tok/s |
| CloudGX-Coder-30B-A3B Q4_K_M (128k ctx, KV 8bit) | 17.3 + spill RAM | | circa 76 tok/s |
| Denso 27B Q4_K (riferimento) | 16.2 GB | circa 560 tok/s | circa 32 tok/s |
## MIX VRAM + RAM per il contesto

Con 17.3 GB di pesi su 20 GB di VRAM restano circa 3 GB liberi: troppo pochi per
la KV di un contesto lungo (128k = circa 25 GB in FP16). La configurazione servita:

```mermaid
flowchart LR
 P[Pesi 17.3 GB] --> V[VRAM 20 GB]
 KVr[KV recente circa 3 GB] --> V
 KVh[KV storica circa 10 GB] --> R[RAM 32 GB]
 V --> GPU[GPU: calcola sempre lei]
 R --> GPU
```

- pesi sempre in VRAM,
- KV quantizzata a 8 bit,
- i token recenti restano in VRAM, il resto vive in RAM di sistema.

Il prezzo del contesto lungo e dichiarato: circa 76 tok/s a 128k contro 118 a 8k.

## Prefill dell orchestrazione Mind

Il server parte con prompt-cache attiva e un warmup all avvio che
pre-riempie la KV con il preamble standard dell orchestrazione, cosi le
richieste condividono il prefisso e partono subito senza ricalcolarlo.
Vedi scripts/warmup.ps1 e la configurazione in configs/.

Orchestrazione: https://github.com/Kyriga-CGX/mind-system
## Quickstart

llama-server (consigliato, web UI inclusa): vedi configs/server-128k-mix.txt
per i flag esatti, poi apri http://127.0.0.1:8081 nel browser.

Unsloth Studio: aggiungi la cartella del GGUF con
"Add a folder to scan for models". Nota: con contesto alto lo Studio puo
andare OOM se il server tiene gia occupata la VRAM spegni uno dei due.

opencode: provider cloudgx gia pronto (endpoint locale
http://127.0.0.1:8081/v1, modello cloudgx-coder, 128k).

## Cosa sa fare (verificato a mano)

- Third-person controller 3D con camera orbitale + collision + salto.
- Isometrico 2.5D a 8 direzioni con depth sorting, ombra, salto.
- Chunk manager open world con pool e render distance.
- Save system versionato, object pool generico, EnemyAI con NavMesh.

﻿## Il modello in profondita

CloudGX-Coder-30B-A3B e un coder MoE: 30.5 miliardi di parametri totali,
3.3 miliardi attivi per token. La conoscenza scala coi totali, la velocita
e la VRAM scalano con gli attivi per questo ragiona da grande e gira da
piccolo: 17.3 GB in Q4_K_M, circa 130 tok/s su una consumer da 20 GB.

```mermaid
flowchart LR
 T[Token in] --> R[Router]
 R -->|top-8 su 128 expert| A[3.3B params attivi]
 R -->|126 expert spenti| S[27B a riposo]
 A --> O[Token out]
```

### Come si comporta

Risponde come CloudGX, creato da Giovanni Faggiano. Scrive codice di
produzione backend, API REST, frontend, siti vetrina, app, database,
script, refactoring e debug con tool calling agentico. Ha un training
specializzato su Unity verificato a mano, pezzo per pezzo: controller 3D
terza persona, isometrico 2.5D, chunk manager open world, save system
versionato, object pool, EnemyAI con NavMesh.

### Orchestrazione dentro

Il server parte con prompt-cache attiva e un warmup che pre-riempie la KV
con il preamble operativo: le richieste condividono il prefisso e partono
subito. Perche cosi: il grosso del tempo non e nel modello ma nel prefill
del contesto operativo (misurato: 145s a 20k token contro 3s a 2k).
L orchestrazione e intercambiabile scripts/warmup.ps1 e configs/ mostrano
come montarne una diversa senza toccare i pesi.

### Studio dei giochi, training nostro

Per la direzione artistica e tecnica abbiamo mappato circa 1300 namespace
di sistemi di giochi esistenti (senza nominarli e senza copiarne una riga):
pooling, culling, meteo, sincronizzazione vista, loading screen, audio
middleware, bundle async, netcode deterministico. Abbiamo studiato meshing,
texture, asset, movimenti, stili di combattimento ed effetti particellari
come pattern e allenato il modello solo su reimplementazioni originali
scritte da noi in quello spirito. Ogni generazione deve differire dal
riferimento: e un gate, non un auspicio.

I pesi saranno presto pubblici su Hugging Face. Questo repo: codice e docs.
## Roadmap

- Contesto: 131072 token serviti oggi (KV 8bit in MIX). Prossimo: 262144 nativi,
  a patto di reggere il prezzo (KV doppia, piu spill su RAM). Prima misuriamo
  task veri oltre i 100k, poi decidiamo.
- Gate di non regressione: ogni futuro training passa identita + 3 task Unity
  inediti o viene scartato. Niente merge al buio.
- Dataset originale in crescita: reimplementazioni nostre in stile action-RPG,
  con regola varianza obbligatoria. E il vero patrimonio, non i pesi.
- Pubblicazione pesi su Hugging Face dopo la verifica della v4.
- Orchestrazione v3-beta in prova sul lavoro reale prima dell adozione.
