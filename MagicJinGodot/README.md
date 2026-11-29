# MagicJin — la necromante spettrale

Remake **cupo e horror** del platform 2D *MagicJin*, rifatto in **Godot 4.7** (GDScript, rendering Forward+).
Resta tutto in **2D**: sprite disegnati da codice, luci 2D con ombre, nebbia, particelle e post-produzione.
Una **necromante col cappuccio e il volto mezzo cadaverico** attraversa un cimitero maledetto, le catacombe, un ossario
e la sala del Re delle Ossa, lanciando **fiamma**, **energia viola** e **anime erranti** contro orde di scheletri
(guerrieri, arcieri, scudieri e **fucilieri**), **spettri** e un **Custode** di pietra e ossa. Sotto un temporale,
tra **trappole** e **doni** degli altari, può anche **risvegliare** i resti degli scheletri caduti perché combattano per lei.

![Titolo](docs/01-titolo.jpg)

## Come si avvia

1. Doppio clic su **`Esportato\MagicJin.exe`**: è il gioco finito (versione *release*, un solo file di circa 106 MB). Non serve
   Godot e il titolo della finestra è «MagicJin», senza «(DEBUG)»; oppure
2. doppio clic su **`Play.bat`** (cerca `Godot_v4.7.2-stable_win64.exe` sul Desktop o in questa cartella: è la versione di
   sviluppo, con «(DEBUG)» nel titolo), oppure
3. doppio clic su **`Edit.bat`** per aprire il progetto nell'editor e premere **F5**.

Al primo avvio di `Play.bat` Godot importa i file (qualche secondo). Per sviluppare serve Godot **4.7.x standard** (la versione
.NET/C# non è necessaria). Se cambi il gioco, rifai l'esportazione (vedi *Esportare di nuovo*).

Funziona in finestra (da 1280 × 720 a 2560 × 1440) e a **schermo intero** (**F11**). Sugli schermi larghi (fino al 21:9,
ad esempio 3440 × 1440) si vede più mondo ai lati invece delle barre nere; oltre il 21:9 restano barre nere.

## Comandi

| Azione | Tastiera | Mouse / Gamepad |
|---|---|---|
| Muoversi | **A D** oppure frecce | stick sinistro / croce |
| Saltare (in aria: doppio salto) | **SPAZIO** (anche W / ↑) | A |
| **Salto a muro** (contro un muro, in aria) | **SPAZIO** | A |
| Scendere da una piattaforma sottile | **S** + **SPAZIO** | giù + A |
| **Passo d'ombra** (scatto, nessun colpo ti tocca) | **MAIUSC** | RB / LB / grilletto destro |
| **Fiamma** (3 danni, esplode, incendia i barili) | **J** o **Z** | clic sinistro (mira col mouse) / X |
| **Energia viola** (tieni premuto per caricarla) | **K** o **X** | clic destro (mira col mouse) / B |
| **Anime erranti** (3 teschi che cercano i nemici) | **L** o **C** | clic centrale / Y |
| **Risveglio** (i resti di uno scheletro combattono per te) | **E** o **R** | grilletto sinistro (LT) |
| Pausa e menu | **P** o **ESC** | START |
| Audio on/off · schermo intero · contatore fps | **M** · **F11** · **F3** | |
| Conferma nei menu | **INVIO** (o SPAZIO) | A |

Con la tastiera la mira degli incantesimi è automatica verso il nemico più vicino davanti a te (se non ce n'è, si tira dritto);
col mouse si mira dove si clicca.
Dalla pausa si arriva a **Impostazioni**, **Comandi**, **Ricomincia**, **Menu principale** ed **Esci**.

## Il menu Impostazioni

Si apre dal titolo e dalla pausa e salva tutto in `%APPDATA%\Godot\app_userdata\MagicJin\impostazioni.cfg`
(con i record: punti, tempo, reliquie).

- **Video**: schermo intero, dimensione della finestra, sincronia verticale, limite di fps (nessuno, 60 … 240),
  qualità grafica (*Bassa*: niente antialiasing, bagliore e ombre; *Media*: MSAA 2×; *Alta*: MSAA 4×), luminosità.
- **Audio**: volume di musica ed effetti.
- **Gioco**: scossoni dello schermo, contatore di fps, suggerimenti a schermo, **difficoltà** (*Facile* / *Normale* /
  *Difficile*: cambiano vita dei nemici, anima recuperata, ritmo degli attacchi e tempo di avviso del fuciliere).

## Come si gioca

- **Cuori** in alto a sinistra: 6 punti vita (8 con il dono *Cuore di cenere*). **Ampolla viola (ANIMA)**: serve per ogni incantesimo e si ricarica da sola;
  gli scheletri sconfitti lasciano **anime** (mana) e **cuori pulsanti** (vita).
- **Movimento**: corsa con inversione decisa, salto a altezza variabile (lascia SPAZIO per un salto corto), margine di
  tolleranza dopo aver lasciato il bordo e prima di toccare terra, doppio salto, **scivolata e salto a muro**.
  Il **Passo d'ombra** è uno scatto rapido (attesa 0,7 s; in aria uno solo, che si ricarica toccando terra o un muro):
  se un colpo ti manca mentre scatti è una **Schivata perfetta** (+22 anima e un attimo di rallentatore).
- **Incantesimi**: *Fiamma* (10 anima, veloce); *Energia viola* (8 anima: un tocco è un colpo rapido, tenendo premuto
  si carica fino a un raggio che **trapassa tutto**, scudi compresi); *Anime erranti* (30 anima: tre teschi guidati che
  attraversano i muri e restituiscono 4 anima per ogni nemico colpito); *Risveglio* (28 anima, tasto **E**: vedi sotto).
- **Risveglio**: uno scheletro abbattuto lascia per 16 secondi un **cerchio di rune verdi**. Se ti avvicini (entro circa
  7 tile, 460 px) e premi **E**, i suoi resti si alzano come **servo d'ombra**: per 20 secondi combatte per te, ferisce i nemici
  e può bloccare i proiettili. Ne puoi avere 2 insieme (4 con il dono *Legione*). Gli scheletri evocati dal Re non lasciano resti.
- **Nemici**: *guerriero* (spada), *arciere* (frecce da lontano), *scudiero* (blocca i colpi frontali: usa l'energia
  viola o attaccalo di fianco), **fuciliere** (mira con un **laser rosso** che si fa più sottile e poi lampeggia, spara
  un proiettile velocissimo, ricarica e si allontana se ti avvicini: scatta nel Passo d'ombra al momento giusto).
  Alcuni scheletri dormono sottoterra e si risvegliano quando ti avvicini.
- **Spettri**: incappucciati e fluttuanti, attraversano i muri e si avventano su di te dopo un attimo di avviso (occhi rossi).
  La fiamma li attraversa senza effetto: servono l'**energia viola**, le **anime erranti**, i servi o il corvo.
- **Il Custode del Mausoleo**: un colosso di ossa con uno scudo che custodisce il confine tra cimitero e catacombe. Spazza
  davanti a sé, schianta il suolo e lancia **onde d'urto**; lo scudo para i colpi frontali, ma l'energia viola, le anime
  erranti, il fuoco che continua a bruciare e gli spiriti (servi, corvo) lo superano. Ha la sua barra della vita in basso.
- **Combo**: i nemici uccisi in fila fanno salire il moltiplicatore dei punti (da ×1 a ×5).
- **Barili di polvere nera**: esplodono se li colpisci con un incantesimo, danneggiano i nemici vicini e aprono i
  **muri incrinati** che nascondono stanze segrete.
- **Reliquie** (5 nascoste nel livello, anche nelle stanze segrete): +100 punti ciascuna e contano per il **rango** finale
  (*Apprendista delle ombre*, *Evocatrice*, *Necromante*, *Arcilich*), che premia anche partita senza morti, tempo,
  combo e schivate perfette.
- **Epitaffi**: dieci lapidi con frasi da leggere avvicinandosi. **Vita di sfondo**: corvi sulle tombe che fuggono,
  pipistrelli che si destano sotto il soffitto, cenere e braci nell'aria.
- **Altari** (candele viola, ora quattro): sono i checkpoint e ti **offrono un dono**: il gioco si ferma, scegli una di tre
  carte (frecce, **1 2 3**, INVIO o clic) e il dono vale fino alla fine della partita. Cadere in una buca costa un cuore;
  gli spuntoni fanno male.
- **Trappole** (catacombe e ossario): **getti di fiamma** dalle grate (prima qualche scintilla di avviso, poi la colonna di
  fuoco: brucia anche gli scheletri), **pendoli con lama a sega** e **punte che cadono dal soffitto** quando ci passi sotto
  (si scuotono un attimo prima).
- **Temporale**: nel cimitero la pioggia va e viene (a tratti una pioggerella, a tratti uno scroscio, più forte con i lampi) e il
  vento ne cambia l'inclinazione. Le gocce sono corte e separate e cadono dall'alto in basso; sul terreno fanno schizzi e cerchi
  nell'acqua, sul cappuccio della strega rimbalzano. Ogni tanto un **fulmine** squarcia il cielo (con il tuono in ritardo).
- **Effetti**: l'esplosione di fuoco ha una palla di fiamme, un'onda d'urto che arriva dove arriva il danno, braci che salgono piano,
  fumo e il terreno che resta rosso un attimo; la palla di fuoco ha una coda di fiamma vera, l'energia viola una coda di cometa e,
  quando colpisce, scariche elettriche; gli scheletri, cadendo, sollevano polvere d'ossa e lasciano salire un'anima.
- **Zone**: Il Cimitero Maledetto → Le Catacombe → L'Ossario → La Sala del Re delle Ossa.
- **Il Re delle Ossa**: il cancello si chiude alle tue spalle. Schianto con onde d'urto, teschi guidati, evocazione di
  scheletri, carica; sotto metà vita si infuria. Quando cade si apre il **portale**: attraversalo per vincere.

![Il cimitero maledetto](docs/02-cimitero.jpg)

![Le catacombe](docs/03-cripta.jpg)

![Il fuciliere e il suo laser](docs/06-fuciliere.jpg)

![L'ossario](docs/04-ossario.jpg)

![La sala del Re delle Ossa](docs/05-sala-del-re.jpg)

### I dodici doni degli altari

Ogni altare ne propone tre a caso tra quelli che non hai ancora; si accumulano e restano in fila sotto l'ampolla dell'anima.

| Dono | Effetto |
|---|---|
| **Corvo spettrale** | un corvo di fumo ti segue e becca i nemici vicini |
| **Eco d'ombra** | il Passo d'ombra lascia un'eco che poi esplode |
| **Fiamma nera** | le esplosioni di fuoco sono più grandi e l'ustione passa da nemico a nemico |
| **Sete d'anime** | ogni scheletro distrutto ti restituisce anima |
| **Cuore di cenere** | due cuori in più, subito pieni |
| **Voce dell'abisso** | l'energia viola si carica in metà tempo e consuma meno anima |
| **Legione** | il Risveglio solleva due servi, fino a quattro, che durano più a lungo |
| **Passo del vento** | scatto più frequente e un secondo scatto in aria |
| **Sudario** | un velo d'ombra assorbe il prossimo colpo e si ricrea dopo 30 secondi |
| **Pira funebre** | gli scheletri che muoiono in fiamme esplodono e incendiano chi sta vicino |
| **Fuochi fatui** | cinque anime erranti invece di tre, e costano meno |
| **Ossa scoppiettanti** | i servi esplodono quando cadono |

![Il Risveglio: la strega solleva uno scheletro come servo](docs/07-risveglio.jpg)

![Un dono dell'altare: tre carte tra cui scegliere](docs/08-doni.jpg)

![Lo spettro incappucciato nelle catacombe](docs/09-spettro.jpg)

![Il Custode del Mausoleo](docs/10-custode.jpg)

![Il pendolo con la lama a sega](docs/11-trappole.jpg)

![Il temporale sul cimitero: gocce corte che cadono, inclinate dal vento](docs/12-pioggia.jpg)

![Un fulmine nel cielo del cimitero](docs/13-fulmine.jpg)

![Esplosione di fuoco e impatto dell'energia viola, in due momenti ciascuno](docs/14-effetti.jpg)

## Cosa c'è sotto il cofano

- **Illuminazione 2D vera**: `PointLight2D` con ombre da `LightOccluder2D` (torce, bracieri, lanterne, candele, anime
  fatue, luce della strega e delle magie), luna con `DirectionalLight2D` all'aperto, `CanvasModulate` per l'ambiente di ogni zona.
- **Terreno procedurale in shader**: distanza con segno esatta sulle tile, rilievo e normali per le luci (terra e muschio,
  mattoni, ossa e teschi, marmo nero), muro di fondo scuro per gli interni.
- **Cielo notturno in shader** (luna, nuvole, stelle, creste, skyline gotico) con parallasse e lampi nel cimitero.
- **Nebbia bassa** in shader che segue il suolo leggendo la mappa a tile; si accende vicino alle luci.
- **Personaggi disegnati da codice** con cinematica inversa, stoffa e capelli simulati (verlet), pose a passo "stop-motion",
  secondo passaggio additivo per l'alone spettrale. Strega, scheletri e boss usano lo stesso sistema. La testa della
  necromante (cappuccio strappato, muso scarnificato, carne cucita, mandibola che penzola) è geometria costante
  trasformata e disegnata con una sola chiamata.
- **Campo visivo adattivo** (`scripts/core/view.gd`): camera, cielo, nebbia, interfaccia e post-produzione leggono la
  stessa dimensione, quindi lo schermo intero 16:9, 21:9 e 4K funzionano senza barre né deformazioni.
- **Particelle CPU**, hit-stop, scossoni, rallentatore sulla morte del boss e sulla schivata perfetta.
- **Pioggia in post-produzione**: tre strati di gocce corte nello shader finale (`rain_layer` in `shaders/post.gdshader`). Lo
  schermo è diviso in celle e ogni cella ospita al massimo **una** goccia che non esce mai dalla propria cella: niente linee
  continue. Lo schermo ha l'origine in alto, quindi il tempo va *sottratto* dalla riga perché le gocce scendano (con il segno
  opposto salivano); il vento le inclina (`rain_slant`) e si vedono di più dove c'è luce. Schizzi, cerchi sul terreno e gocce sul
  cappuccio sono particelle (`Game._update_rain`), più un loop audio il cui volume segue l'intensità del temporale.
- **Effetti di contorno** (`scripts/fx/fx_extra.gd`, raggiungibile come `Fx.I.x`): anelli morbidi (`U.ring_tex`, al posto
  dell'arco sottile di prima), lingue di fuoco (`FlameArt`, palette 3 «esplosione», disegnate senza l'alone dietro perché molte
  fiamme nello stesso punto sommerebbero gli aloni), scariche elettriche, cerchi sul terreno e macchie di luce. Ogni elemento ha un
  tempo e ridisegna solo finché c'è qualcosa da mostrare. Il fulmine è un nodo (`scripts/world/lightning_bolt.gd`) dentro il
  `Backdrop`, sopra il cielo e sotto gli alberi, e prende la luminosità dal lampo.
- **Post-produzione**: aberrazione cromatica ai bordi, tonemapping filmico, vignettatura, grana, neri sollevati, effetti di
  danno e di vita bassa, luminosità regolabile.
- **Audio procedurale**: tutti i suoni e le due musiche (ambient cupo e tema del boss) sono generati da codice
  (`tools/bake_audio.py` con i moduli in `tools/audio/`, numpy + scipy) e salvati in `audio/*.wav`; riverbero di cripta e
  limitatore sul bus principale.

## Struttura

```
scenes/main.tscn          scena unica: crea tutto da codice
scripts/game.gd           ciclo di gioco, stati (titolo, gioco, pausa, morte, vittoria), camera, ambiente
scripts/core/             costanti, utilità, input, audio, impostazioni, campo visivo, ridisegni, misure, doni (boons.gd)
scripts/world/            mappa a tile, collisioni, terreno, cielo, props, luci, nebbia, fauna, muri segreti
scripts/actors/           strega, scheletri, fuciliere, spettro, Custode, boss, magie, servi e resti (Risveglio),
                          corvo, trappole, barili, epitaffi, oggetti, altari, portale
scripts/fx/               particelle, bagliori, scosse
scripts/ui/               HUD, carte dei doni, menu, schermate e impostazioni in italiano, font di sistema
scripts/dev/              pilota automatico di prova (bot)
shaders/                  terreno, muro di fondo, cielo, nebbia, post-produzione
audio/                    suoni e musiche (.wav)
docs/                     immagini di questo file
tools/                    prova_nascosta.ps1 (prove senza finestre) e generatore audio (Python)
export_presets.cfg        impostazioni dell'esportazione (preset «Windows», un solo file .exe)
Esportato/                MagicJin.exe: il gioco finito (si rifà con --export-release, vedi sotto)
```

Il livello è definito in `scripts/world/level_data.gd` (216 × 40 tile da 64 px); gli elementi di scena e le luci in
`scripts/world/prop_zones.gd` e `prop_zones2.gd`. I valori del movimento sono in `scripts/core/cfg.gd`
(velocità, gravità, salto, scatto, tempi di tolleranza).

## Strumenti per sviluppare e provare

Argomenti dopo `--` (ad esempio `Play.bat` modificato, o dalla riga di comando):

```
Godot_v4.7.2-stable_win64.exe --path . res://scenes/main.tscn -- --play --tp=106 --god --bot=auto
```

| Argomento | Effetto |
|---|---|
| `--play` | salta il titolo |
| `--tp=N` | parte dal tile N (sicuri: 21 cimitero, 91 e 106 catacombe, 153 ossario, 186 sala del Re; i tile 76–78, 96–103 e 140–149 sono buche) |
| `--god` | strega invulnerabile (dovunque, non solo col bot) |
| `--bot=auto\|showcase\|walk\|seq` | pilota automatico: `auto` percorre tutto il livello e vince (`--speed=4` per accelerare, `--quit=sec` per terminare); `seq` esegue `--seq="0.5:press:jump,0.9:release:jump,1.0:shot:nome"` (tempo:azione:valore) |
| eventi di `seq` | `press`, `release`, `shot` e `boom`: `boom:fire` / `boom:arcane` fa scoppiare subito una magia 260 px davanti alla strega, `boom:kill` uccide i nemici vivi, `boom:tongue` disegna una lingua di fuoco ferma |
| `--bolt=sec` | il primo fulmine arriva dopo `sec` secondi (di solito 9) |
| `--trace` | con il bot: stampa posizione, salti e vita ogni 0,15 s |
| `--spawn=warrior,archer,shield,rifle,boss,ghost,colossus` | mette nemici davanti alla strega |
| `--boon=raven,echo,...` · `--offer` | concede subito dei doni (id in `scripts/core/boons.gd`) · apre subito le tre carte di un altare |
| `--noai` · `--noenemies` · `--opensecrets` | nemici fermi, nessun nemico, muri incrinati già aperti |
| `--shot=nome --shot_t=sec` | salva `shots/nome.png` e chiude |
| `--zoom=N` · `--mute` · `--fullscreen` | zoom camera, audio spento, schermo intero senza toccare le impostazioni |
| `--state=title\|paused\|dead\|win` · `--page=settings\|controls` · `--sel=N` | forza uno stato, una pagina del menu, la voce selezionata |
| `--perf=sec` | per `sec` secondi stampa una riga al secondo (fps, immagine peggiore, tempo di script, render, fisica, GPU, ridisegni) e poi chiude |
| `--prof` · `--hitch=ms` · `--nowarm` | aggiunge il tempo di disegno per classe, soglia degli scatti da registrare, niente pre-riscaldamento dei caratteri |
| `--nofps` · `--nobake` · `--ticks=N` · `--classes` | niente contatore fps, niente texture per le pareti di teschi, passi di fisica al secondo, elenco dei nodi per tipo |
| `--hideclass=TreeLayer,Prop:grave` · `--propmask=0` | nasconde un tipo di nodo o di prop, oppure li toglie dalle luci (per scoprire cosa rallenta) |
| `--nohint` · `--nofog` · `--nolights` · `--noshadow` | niente suggerimenti a schermo, niente nebbia, niente luci, niente ombre (per confronti e prove) |

Per provare senza finestre né audio (il gioco gira su un desktop di Windows nascosto, senza disturbare):
`powershell -File tools/prova_nascosta.ps1 -GodotArgs "--disable-vsync --resolution 1600x900 -- --play --bot=auto --god --mute --perf=60"`.
Senza `--disable-vsync` gli fps si fermano al valore del monitor; con `--resolution 3440x1440` o `3840x2160` si prova una
finestra grande. Le prove con argomenti di sviluppo (`--bot`, `--perf`, `--shot`, `--spawn`, `--tp`, `--state`, `--noai`)
non leggono né scrivono le impostazioni e scrivono gli fps in `fps_log_dev.txt`, senza sporcare il tuo `fps_log.txt`.

Per provare il gioco esportato nello stesso modo aggiungi `-Esportato` (usa `Esportato\MagicJin.exe`, senza `--path`); con
`-TitoloDopo 5` scrive anche il titolo della finestra dopo 5 secondi, utile per controllare che non dica «(DEBUG)»:
`powershell -File tools/prova_nascosta.ps1 -Esportato -TitoloDopo 5 -GodotArgs "--quit-after 400 -- --state=title --mute"`.
Nel gioco esportato `--shot` salva nella cartella dell'eseguibile (`Esportato\shots\`), non in `shots\`.

Per rigenerare l'audio: `python tools/bake_audio.py`, poi `Godot --headless --path . --import`.

### Esportare di nuovo

Il file `.exe` contiene una copia dei dati del gioco: dopo ogni modifica l'esportazione va rifatta. Servono i modelli di
esportazione di Godot 4.7.2 per Windows in `%APPDATA%\Godot\export_templates\4.7.2.stable\` (già installati) e questo
comando, dalla cartella del progetto:

```
Godot_v4.7.2-stable_win64.exe --headless --path . --export-release Windows Esportato/MagicJin.exe
```

Le impostazioni (preset «Windows», dati dentro il `.exe`, nome e icona del prodotto, `docs/`, `shots/` e `tools/` esclusi) stanno
in `export_presets.cfg`. Gli argomenti di sviluppo della tabella qui sopra funzionano anche nel gioco esportato.

## Prestazioni

Misurate sul PC di sviluppo (i7-14700K, RTX 5060 Ti), con il bot che percorre tutto il livello (scontri, servi risvegliati,
doni scelti a caso, Custode, spettri, trappole, pioggia e Re delle Ossa), sincronia verticale spenta, build di debug
dell'editor. Il bot vince in circa un minuto senza morire.

| Finestra | fps medi per zona (cimitero · catacombe · ossario · sala del Re) | minimo | GPU per immagine |
|---|---|---|---|
| 1600 × 900 | 144 · 160 · 184 · 232 (PC occupato da altri programmi: a PC libero un po' di più) | 111 | 1,5–2,1 ms |
| 3440 × 1440 (21:9) | 124 · 121 · 123 · 134 | 97 | 5,0–7,3 ms |
| 4K (finestra circa 3840 × 2160) | 109 · 87 · 86 · 85 | 82 | 8,7–11,7 ms |

La riga a 3440 × 1440 è stata rimisurata dopo gli ultimi effetti (pioggia a gocce, esplosioni, fulmine): media di due prove a PC
libero (0,4–0,5 core occupati da altri programmi), nessun peggioramento rispetto a prima (122 · 121 · 124 · 130); il minimo è
il valore più basso di un singolo secondo di gioco (97 fps nella prima prova, 106 nella seconda). Le altre due righe non sono state rimisurate.

In 4K il limite è la scheda video (MSAA 4× e HDR 2D su 8 milioni di pixel): se serve, in **Impostazioni → Qualità grafica**
si scende a *Media* o *Bassa*. Gli scontri affollati costano circa il 10–20 % in più rispetto alla versione senza servi,
spettri e trappole (a 3440 × 1440 erano 157 · 143 · 142 · 145): questi numeri sono già dopo la messa a punto, che ha tolto i
frammenti d'osso fuori schermo dal disegno (costavano fino a 2 ms per immagine), ha ridotto le chiamate di disegno dei cuori e
dei quadranti dell'interfaccia a una sola per figura e ha spento la luce dei getti di fiamma quando sono calmi.
A 100 Hz con la sincronia verticale il margine a 3440 × 1440 è più stretto nelle zone più affollate; per questo conviene la
versione esportata (vedi sotto). Tutti i numeri per la tua macchina sono in `fps_log.txt` (vedi sotto).

**Versione esportata** (`Esportato\MagicJin.exe`, build *release*): è più veloce di quella di sviluppo. Provata a 1600 × 900 in
modo alternato (editor, esportata, editor, esportata), nelle stesse condizioni, ha fatto dall'8 % al 17 % di fps in più per zona,
con il tempo di script più basso di circa il 15 % e quello di fisica di circa il 30 %. In quelle prove il PC era occupato da altri
programmi (da 5 a 11 core), quindi i valori assoluti erano più bassi di quelli della tabella (che è della versione di sviluppo,
misurata a PC libero); a 3440 × 1440 (prima dei servi e delle trappole) la versione esportata ha comunque fatto 110–146 fps
per zona. Il confronto tra le due versioni vale; per i numeri assoluti rifai la prova a PC libero: `prova_nascosta.ps1`
scrive in fondo alla prima riga «altri processi: N core» e sopra circa 1,5 core gli fps non sono affidabili.
Dopo l'ultimo aggiornamento (pioggia a gocce, esplosioni, fulmine) la versione esportata, copiata da sola in una cartella vuota e
provata a 1600 × 900 con circa 0,3 core occupati da altri programmi, vince tutto il livello in 57 secondi senza errori e fa
174 · 180 · 184 · 250 fps per zona (minimo 120, nelle catacombe).

## Note

- Se cambi o aggiungi uno script con `class_name`, esegui una volta `Godot --headless --path . --import`.
- Prestazioni: **non chiamare `queue_redraw()` dentro i passi di fisica** (`tick`, `_physics_process`). Godot esegue i disegni in sospeso
  alla fine di ogni passo, e a 120 passi al secondo tutto veniva ridisegnato fino a 8 volte per immagine (il gioco andava a 12 fps).
  Si usa `Redraw.req(nodo)` (si ridisegna una volta per immagine, solo vicino alla camera), `Redraw.req_always(nodo)` per gli strati
  che disegnano in coordinate del mondo e `Redraw.req_lazy(nodo)` / `Redraw.lazy(nodo)` per le cose che cambiano piano (alone,
  HUD, scheletri lontani): si ridisegnano un'immagine su due quando il computer ha tempo da perdere, tornano a ogni immagine
  appena il tempo per immagine sale. Gli elementi fermi e pesanti si disegnano una volta in una texture (vedi `Prop._bake`).
- Prestazioni: ogni chiamata di disegno di GDScript costa circa 2–3 µs. Le figure fatte di molti pezzi (teschi, gabbie toraciche,
  teste, fiamme, ossa) hanno la geometria costruita una volta sola, trasformata in blocco con `Transform2D * PackedVector2Array`
  e disegnata con **una** chiamata a `RenderingServer.canvas_item_add_triangle_array`. Meglio `draw_multiline` di tante `draw_line`.
- Prestazioni: niente `antialiased=true` in `draw_line`, `draw_polyline` e `draw_arc`: con l'MSAA 2D non serve e costa CPU.
- Prestazioni: uno strato che disegna molti pezzi in coordinate del mondo (frammenti d'osso, particelle) deve saltare quelli fuori
  schermo: `Redraw.view` è il rettangolo visibile con un margine, aggiornato a ogni immagine. I ventagli di triangoli (cuori e
  quadranti dell'interfaccia) si disegnano con `HudArt.fan`, una sola chiamata invece di una per triangolo. Per sapere dove va
  il tempo si può avvolgere ogni `_draw` con `Prof.t0()` / `Prof.add("Nome", t)` e avviare una prova con `--prof`.
- Gli aloni additivi (nodo figlio con `U.add_mat()`) disegnano solo dentro la funzione collegata al loro segnale `draw`, e ogni
  chiamata deve essere `alone.draw_*(...)`: disegnare su un altro nodo dà errori a raffica.
- GDScript: `const PackedVector2Array([...])` non è una costante (usa `static var`, riempita al primo uso); un `static func`
  non può chiamarsi `reload` (è già una funzione di `GDScript`).
- Al primo uso un carattere grande con contorno (i titoli) costa 100–150 ms di rasterizzazione a 1440p e 4K: `GlyphWarm` li
  disegna in anticipo fuori schermo, pochi alla volta, e ricomincia quando cambia la dimensione della finestra.
- Il gioco scrive gli fps di ogni partita in `%APPDATA%\Godot\app_userdata\MagicJin\fps_log.txt` (scheda video, monitor, finestra, fps, scatti,
  tempo di script/render/GPU per zona). Se lagga, quel file dice dove. Il contatore a schermo si accende con **F3**.
- Il Godot "standard" (con editor) è una build di debug: la finestra mostra "(DEBUG)" ed è più lenta di un'esportazione finale.
  `Esportato\MagicJin.exe` è l'esportazione finale (build *release*): titolo senza «(DEBUG)» e più fps (vedi *Prestazioni*).
- Versione originale in HTML5 Canvas: nella cartella superiore (`index.html` e `js/`), rimasta invariata.
