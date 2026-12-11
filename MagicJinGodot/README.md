# MagicJin — la necromante spettrale

Remake **cupo e horror** del platform 2D *MagicJin*, rifatto in **Godot 4.7** (GDScript, rendering Forward+) e diventato un
**rogue-lite**: in **La discesa** si scende per quattro piani di dungeon sempre diversi, con quattro boss e con reliquie,
arcani e poteri da trovare strada facendo. Resta tutto in **2D**: sprite disegnati da codice, luci 2D con ombre, nebbia,
particelle e post-produzione.
Una **necromante col cappuccio e il volto mezzo cadaverico** attraversa un cimitero maledetto, le catacombe, un ossario
e la sala del Re delle Ossa, lanciando **fiamma**, **energia viola** e **anime erranti** contro orde di scheletri
(guerrieri, arcieri, scudieri, **fucilieri** e **artificieri**), **spettri**, pipistrelli e **Custodi** di pietra e ossa.
Sotto un temporale, tra **trappole** e **doni** degli altari, può anche **risvegliare** i resti degli scheletri caduti
perché combattano per lei.

![Titolo](docs/01-titolo.jpg)

![Lo stile disegnato a mano (Impostazioni → Video → Stile disegnato): contorni a inchiostro, tratteggio nelle ombre e carta](docs/15-stile-disegnato.jpg)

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

## La discesa (rogue-lite)

È la prima voce del titolo. Ogni discesa è diversa dalla precedente e finisce con la morte o con la caduta del Re delle
Ossa: quando cadi si ricomincia dal primo piano, e di quello che avevi raccolto resta solo la **Cenere**, che al
**Santuario** compra potenziamenti permanenti.

![Un livello della discesa: in alto a destra la mappa, sotto l'anima le reliquie, in basso a destra l'arcano](docs/16-discesa.jpg)

Sono **4 piani**, ognuno con **2 livelli di dungeon** e poi l'**arena del boss**:

| Piano | Luogo | Stanze per livello | Chi si incontra | Boss |
|---|---|---|---|---|
| I | Il Cimitero Maledetto (un prato all'aperto con le cripte sotto) | 4 × 2, poi 5 × 2 | guerrieri, arcieri, fucilieri, artificieri, pipistrelli | **Il Becchino** |
| II | Le Catacombe | 5 × 3 | in più scudieri e spettri; compaiono le trappole | **La Dama Pallida** |
| III | L'Ossario | 5 × 3, poi 6 × 3 | in più i Custodi | **La Serpe d'Ossa** |
| IV | La Sala del Re | 5 × 3, poi 6 × 3 | soprattutto scudieri, fucilieri, Custodi e spettri | **Il Re delle Ossa** |

Scendendo, i nemici sono più numerosi, più coriacei (al piano IV hanno quasi il doppio della vita) e più spesso campioni.
Ogni livello è un labirinto di stanze collegate da porte e pozzi con piattaforme; in fondo al percorso c'è il **portale**.
La **mappa** in alto a destra si disegna man mano che esplori.

### Le stanze

| Stanza | Dove | Cosa si trova |
|---|---|---|
| **Altare** | in ogni livello | un **dono** (uno dei dodici descritti più sotto): tre carte tra cui scegliere |
| **Stanza del tesoro** | in ogni livello | un forziere |
| **Grimorio** | sempre nel primo livello della discesa, poi dal piano II in circa un livello su due | un **arcano** nuovo, o il tuo al grado successivo |
| **Bancarella del Becchino** | nel secondo livello di ogni piano | due reliquie, un arcano (90 ossa) e un cuore che ne rende due (25 ossa) |
| **La Sfida** | spesso dal piano II, più di rado sul I | la stanza si sigilla per **tre ondate**, l'ultima con un campione; il premio è un **reliquiario**: scegli una di due reliquie |
| **Fonte Nera** | a volte; dal piano II ce n'è sempre una anche prima del boss | una sola bevuta: tre cuori e l'anima piena |
| **Camera murata** | a volte | un forziere migliore dietro un **muro incrinato**, che salta con i barili di polvere nera e le bombe degli artificieri |

In più, circa una sala di combattimento su quattro (al chiuso e lontana dall'ingresso) **si sigilla** finché non la
ripulisci, manda un'ondata di rinforzo e poi lascia un forziere; certi **pavimenti incrinati** nascondono un forziere che si
raggiunge solo con lo *Schianto abissale*. Forzieri, bancarelle, grimori e fonti si usano avvicinandosi e premendo
**E** (o **F**).

![La Bancarella del Becchino: reliquie, un arcano e un cuore in cambio di ossa](docs/22-bancarella.jpg)

### Le strade, le ossa e la Cenere

Preso il portale del primo livello di un piano scegli come proseguire: la **Scala di pietra**, senza sorprese, oppure una
strada maledetta estratta a sorte, che vale per il secondo livello.

| Strada maledetta | Che cosa cambia |
|---|---|
| **L'Orda** | molti più nemici, ma il 50% di ossa in più |
| **Notte fonda** | il buio è più fitto, ma il 25% di Cenere in più |
| **I Campioni** | tre volte più campioni: più pericoli, più bottino |

- Le **ossa** valgono solo dentro la discesa: le lasciano i nemici (molte i campioni e i boss) e i forzieri, e si spendono
  alle bancarelle.
- La **Cenere** resta per sempre: si guadagna abbattendo nemici (di più con i campioni), ripulendo le sale sigillate,
  attraversando i portali, battendo i boss e vincendo. La tieni anche se muori, abbandoni o chiudi il gioco a metà.

### Le 22 reliquie

Si trovano in forzieri, bancarelle, reliquiari e tra i premi dei boss. Si accumulano: le icone restano sotto l'ampolla
dell'anima e in pausa se ne leggono gli effetti. Alle bancarelle le comuni costano 40 ossa, le rare 70, le leggendarie 130
e le maledette 80.

| Reliquia | Rarità | Effetto |
|---|---|---|
| **Scure del boia** | comune | +25% ai danni di tutte le magie |
| **Calamaio nero** | comune | l'anima si rigenera il 40% più in fretta |
| **Stivali del fuggiasco** | comune | corri e scatti il 15% più veloce |
| **Ampolla d'inchiostro** | comune | +30 anima massima |
| **Teschio avido** | comune | +50% di ossa raccolte |
| **Obolo di Caronte** | comune | le bancarelle costano il 30% in meno |
| **Lanterna del becchino** | comune | la mappa di ogni livello è già disegnata |
| **Rovo di spine** | comune | chi ti ferisce subisce un'esplosione d'ossa |
| **Cuore imbalsamato** | rara | +2 cuori, subito pieni |
| **Occhio del corvo** | rara | un colpo su cinque è critico: danno doppio |
| **Dente del lupo** | rara | ogni 20 nemici abbattuti recuperi un cuore |
| **Brace eterna** | rara | le esplosioni di fuoco lasciano il terreno in fiamme |
| **Prisma viola** | rara | l'energia viola si divide in tre raggi |
| **Campana dei morti** | rara | ogni terzo scatto suona un rintocco che ferisce |
| **Clessidra incrinata** | rara | quando resti con un cuore, il tempo rallenta |
| **Anima gemella** | rara | due anime erranti in più a ogni lancio |
| **Mantello di nebbia** | leggendaria | plani tenendo il salto e, ogni 20 secondi, schivi un colpo |
| **Piuma di fenice** | leggendaria | una volta ti rialzi dalla morte con metà vita |
| **Corona spezzata** | leggendaria | +50% ai danni e +1 cuore |
| **Maschera del boia** | maledetta | +60% ai danni, ma 2 cuori in meno |
| **Patto d'inchiostro** | maledetta | l'anima si rigenera il doppio, ma perdi un cuore |
| **Moneta maledetta** | maledetta | ossa raddoppiate, ma i nemici hanno il 30% di vita in più |

### Gli arcani (tasto Q)

Sono magie potenti a ricarica, e se ne porta una alla volta. Ritrovare lo stesso arcano lo alza al grado II e poi III:
ogni grado dà il 35% di danni in più, il 12% di ricarica in meno e un effetto più ampio (più bersagli, più meteore,
durata o raggio maggiori).

| Arcano | Ricarica | Effetto al grado I |
|---|---|---|
| **Catena di fulmini** | 7 s | un fulmine salta fra sei nemici |
| **Nova di gelo** | 12 s | un'onda gelida congela i nemici intorno e spegne i loro colpi |
| **Vortice d'ossa** | 14 s | un gorgo che risucchia i nemici e poi esplode |
| **Ronda d'ossa** | 16 s | sei ossa ti girano attorno: fermano i colpi e feriscono chi si avvicina |
| **Pioggia di meteore** | 18 s | dieci meteore di fuoco cadono dall'alto |
| **Forma spettrale** | 15 s | per pochi secondi niente ti tocca, vai più veloce e bruci chi attraversi |

### I poteri di movimento

Si ottengono battendo i boss e restano fino alla fine della discesa.

| Potere | Effetto |
|---|---|
| **Terzo respiro** | un terzo salto in aria |
| **Ali di cenere** | tieni premuto il salto per planare |
| **Schianto abissale** | in aria **S** + **MAIUSC** (giù + RB): precipiti invulnerabile, colpisci chi sta sotto e sfondi i pavimenti incrinati |
| **Scia ardente** | il Passo d'ombra lascia fiamme che bruciano chi attraversi |

### Nemici nuovi e campioni

- **Artificiere**: corre verso di te con un barilotto di polvere; da vicino accende la miccia (il ticchettio si fa fitto) e
  salta in aria. A miccia accesa i colpi non lo fermano; se lo abbatti col fuoco, o a miccia accesa, esplode comunque e
  porta con sé chi gli sta vicino.
- **Pipistrello delle tombe**: ti volteggia sopra, stride e si tuffa. È fragile, ma in gruppo non perdona.
- **Campioni**: nemici d'élite con un'aura colorata, più vita e più bottino.
  - **Ardente** (arancio): non brucia, e morendo lascia una pozza di fuoco.
  - **Corazzato** (azzurro chiaro): ha molta più vita e quasi non barcolla.
  - **Frenetico** (rosso): fa tutto il 40% più in fretta.
  - **Spettrale** (verde acqua): ogni tanto svanisce e ricompare alle tue spalle.

### I boss

Entrando nell'arena le cancellate si chiudono, e il portale si apre solo quando il boss cade. I colpi pesanti si
annunciano con un attimo di anticipo.

- **Il Becchino**: colpi di pala, schianti che fanno **eruttare le tombe**, lapidi lanciate ad arco; si **sotterra** e
  risale sotto i tuoi piedi. Sotto metà vita le tombe si spalancano: servi, fuoco spettrale e due scavi di fila.

![Il Becchino nel cimitero, sotto la pioggia](docs/17-becchino.jpg)

- **La Dama Pallida**: fluttua, svanisce quando la colpisci troppo, scaglia corone di globi, spazza la sala con un
  **raggio**, scende in picchiata, fa piovere lacrime ed evoca spettri. Quando **il velo si strappa** cala il buio,
  compaiono le sue eco e lancia un **urlo** da schivare.

![La Dama Pallida quando il velo si strappa](docs/18-dama.jpg)

- **La Serpe d'Ossa**: serpeggia nell'aria e si avventa (se sbatte resta **stordita** e subisce il 50% di danni in più), si
  inabissa ed emerge sotto di te, sputa schegge e fa piovere teschi. Ferita, perde pezzi di coda che scoppiano in corone
  di schegge.

![La Serpe d'Ossa](docs/19-serpe.jpg)

- **Il Re delle Ossa**: agli attacchi dell'Avventura (schianto con onde d'urto, teschi guidati, evocazione, carica, furia
  sotto metà vita) aggiunge una **terza fase**: sotto un quarto di vita **la corona si spezza**, la sala erutta punte a
  ondate, file di punte ti corrono incontro e dal soffitto piovono teschi.

![Il Re delle Ossa](docs/20-re-delle-ossa.jpg)

Battuto uno dei primi tre boss recuperi tre cuori e scegli il **premio** tra un **potere di movimento**, una **reliquia**
rara o leggendaria e un **arcano**. Caduto il Re si apre il portale della **vittoria**.

![Il premio di un boss: un potere, una reliquia, un arcano](docs/21-premio.jpg)

### Il Santuario

Ci si arriva dal titolo, o con **INVIO** dal riepilogo di fine discesa. La Cenere compra potenziamenti che restano per
sempre.

| Potenziamento | Effetto | Prezzo di ogni grado |
|---|---|---|
| **Vigore della cripta** | +1 cuore all'inizio di ogni discesa | 40 · 90 · 160 |
| **Pozzo d'inchiostro** | +10 anima massima | 30 · 70 · 130 |
| **Fame di cenere** | +15% di Cenere raccolta | 50 · 100 · 180 |
| **Borsa del becchino** | +25 ossa all'inizio | 25 · 60 · 100 |
| **Presagio** | in ogni discesa puoi rimescolare le carte di una scelta (**R**) una volta in più | 60 · 140 |
| **La quarta via** | agli altari scegli tra quattro doni | 150 |
| **Grimorio di famiglia** | inizi la discesa con un arcano a caso | 120 |
| **Amica dei mercanti** | −15% sui prezzi delle bancarelle | 50 · 110 |
| **Cuore di fenice** | una volta per discesa ti rialzi dalla morte | 250 |

![Il Santuario](docs/23-santuario.jpg)

![Il riepilogo di fine discesa](docs/24-riepilogo.jpg)

Cenere, potenziamenti e primati della discesa stanno in `%APPDATA%\Godot\app_userdata\MagicJin\progressi.cfg`:
cancellando quel file si riparte da zero. L'**Avventura**, l'unico grande livello di prima, resta nel menu.

## Comandi

| Azione | Tastiera | Mouse / Gamepad |
|---|---|---|
| Muoversi | **A D** oppure frecce | stick sinistro / croce |
| Saltare (in aria: doppio salto) | **SPAZIO** (anche W / ↑) | A |
| **Salto a muro** (contro un muro, in aria) | **SPAZIO** | A |
| Scendere da una piattaforma sottile | **S** + **SPAZIO** | giù + A |
| **Arcano** (nella discesa) | **Q** | tasto laterale del mouse / LB |
| Usare forzieri, bancarelle, grimori e fonti | **E** o **F** | grilletto sinistro (LT) |
| **Passo d'ombra** (scatto, nessun colpo ti tocca) | **MAIUSC** | RB / grilletto destro |
| **Fiamma** (3 danni, esplode, incendia i barili) | **J** o **Z** | clic sinistro (mira col mouse) / X |
| **Energia viola** (tieni premuto per caricarla) | **K** o **X** | clic destro (mira col mouse) / B |
| **Anime erranti** (3 teschi che cercano i nemici) | **L** o **C** | clic centrale / Y |
| **Risveglio** (i resti di uno scheletro combattono per te) | **E** o **R** | grilletto sinistro (LT) |
| Pausa e menu | **P** o **ESC** | START |
| Audio on/off · schermo intero · contatore fps | **M** · **F11** · **F3** | |
| Conferma nei menu | **INVIO** (o SPAZIO) | A |

Con la tastiera la mira degli incantesimi è automatica verso il nemico più vicino davanti a te (se non ce n'è, si tira dritto);
col mouse si mira dove si clicca. Davanti a una scelta di carte (doni, reliquie, arcani, premi, strade) si usano le frecce
e **INVIO**, i tasti **1 2 3 4** oppure il clic; **R** (**Y** sul gamepad) rimescola, se il *Presagio* del Santuario te lo
concede.

Nell'**Avventura** la pausa porta a **Impostazioni**, **Comandi**, **Ricomincia**, **Menu principale** ed **Esci dal gioco**.
Nella **discesa**, al posto di *Ricomincia* c'è **Abbandona la discesa**, e ai lati del menu si vede quello che hai raccolto
(reliquie da una parte; arcano, poteri e doni dall'altra).

## Il menu Impostazioni

Si apre dal titolo e dalla pausa e salva tutto in `%APPDATA%\Godot\app_userdata\MagicJin\impostazioni.cfg`
(con i record dell'Avventura: punti, tempo, reliquie). I progressi della discesa stanno invece in `progressi.cfg`, nella
stessa cartella.

- **Video**: schermo intero, dimensione della finestra, sincronia verticale, limite di fps (nessuno, 60 … 240),
  qualità grafica (*Bassa*: niente antialiasing, bagliore e ombre; *Media*: MSAA 2×; *Alta*: MSAA 4×), luminosità.
- **Stile disegnato a mano** (Impostazioni → Video → *Stile disegnato*): contorni a inchiostro, tratteggio nelle ombre e carta, con le linee che tremano un poco. Quattro cursori: *Intensità* (a zero torna la grafica liscia di prima), *Contorni*, *Tratteggio* e *Tremolio dei contorni*. «Valori predefiniti» riporta tutto ai valori di partenza.
- **Audio**: volume di musica ed effetti.
- **Gioco**: scossoni dello schermo, contatore di fps, suggerimenti a schermo, **difficoltà** (*Facile* / *Normale* /
  *Difficile*: cambiano vita dei nemici, anima recuperata, ritmo degli attacchi e tempo di avviso del fuciliere).

## Come si gioca

Vale per tutte e due le modalità, salvo dove è scritto *Avventura* o *discesa*.

- **Cuori** in alto a sinistra: 6 punti vita (8 con il dono *Cuore di cenere*; nella discesa li cambiano anche reliquie e
  Santuario). **Ampolla viola (ANIMA)**: serve per ogni incantesimo e si ricarica da sola;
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
  Nella discesa altri Custodi si incontrano nei piani III e IV.
- **Combo**: i nemici uccisi in fila fanno salire il moltiplicatore dei punti (da ×1 a ×5).
- **Barili di polvere nera**: esplodono se li colpisci con un incantesimo, danneggiano i nemici vicini e aprono i
  **muri incrinati** che nascondono stanze segrete.
- **Reliquie nascoste** (*Avventura*: 5 nel livello, anche nelle stanze segrete): +100 punti ciascuna e contano per il
  **rango** finale (*Apprendista delle ombre*, *Evocatrice*, *Necromante*, *Arcilich*), che premia anche partita senza
  morti, tempo, combo e schivate perfette.
- **Epitaffi**: lapidi con frasi da leggere avvicinandosi (dieci nell'*Avventura*). **Vita di sfondo**: corvi sulle tombe che
  fuggono, pipistrelli che si destano sotto il soffitto, cenere e braci nell'aria.
- **Altari** (candele viola): ti **offrono un dono**: il gioco si ferma, scegli una di tre carte e il dono vale fino alla fine
  della partita. Nell'*Avventura* sono quattro e fanno anche da checkpoint. Cadere in una buca costa un cuore; gli spuntoni
  fanno male.
- **Trappole** (catacombe e ossario nell'*Avventura*; dal piano II nella *discesa*): **getti di fiamma** dalle grate (prima
  qualche scintilla di avviso, poi la colonna di fuoco: brucia anche gli scheletri), **pendoli con lama a sega** e **punte che
  cadono dal soffitto** quando ci passi sotto (si scuotono un attimo prima).
- **Temporale**: nel cimitero la pioggia va e viene (a tratti una pioggerella, a tratti uno scroscio, più forte con i lampi) e il
  vento ne cambia l'inclinazione. Le gocce sono corte e separate e cadono dall'alto in basso; sul terreno fanno schizzi e cerchi
  nell'acqua, sul cappuccio della strega rimbalzano. Ogni tanto un **fulmine** squarcia il cielo (con il tuono in ritardo).
- **Effetti**: l'esplosione di fuoco ha una palla di fiamme, un'onda d'urto che arriva dove arriva il danno, braci che salgono piano,
  fumo e il terreno che resta rosso un attimo; la palla di fuoco ha una coda di fiamma vera, l'energia viola una coda di cometa e,
  quando colpisce, scariche elettriche; gli scheletri, cadendo, sollevano polvere d'ossa e lasciano salire un'anima.
- **Zone** dell'*Avventura*: Il Cimitero Maledetto → Le Catacombe → L'Ossario → La Sala del Re delle Ossa.
- **Il Re delle Ossa**: il cancello si chiude alle tue spalle. Schianto con onde d'urto, teschi guidati, evocazione di
  scheletri, carica; sotto metà vita si infuria (nella discesa ha anche una terza fase, vedi sopra). Quando cade si apre il
  **portale**: attraversalo per vincere.

![Il cimitero maledetto](docs/02-cimitero.jpg)

![Le catacombe](docs/03-cripta.jpg)

![Il fuciliere e il suo laser](docs/06-fuciliere.jpg)

![L'ossario](docs/04-ossario.jpg)

![La sala del Re delle Ossa](docs/05-sala-del-re.jpg)

### I dodici doni degli altari

Ogni altare ne propone tre a caso tra quelli che non hai ancora (quattro nella discesa, con *La quarta via* del Santuario);
si accumulano e restano in fila sotto l'ampolla dell'anima.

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
- **Stile disegnato a mano** (`draw_sketch` in `shaders/post.gdshader`, nello stesso passaggio): i contorni vengono da un Sobel sulla luminanza e tremano di pochi pixel a scatti; il tratteggio a 45 gradi copre solo le ombre, a macchie, e resta attaccato alle cose quando la camera si muove; carta e striature di matita chiudono l'effetto. L'interfaccia resta fuori da questo passaggio, quindi resta nitida.
- **Audio procedurale**: tutti i suoni e le due musiche (ambient cupo e tema del boss) sono generati da codice
  (`tools/bake_audio.py` con i moduli in `tools/audio/`, numpy + scipy) e salvati in `audio/*.wav`; riverbero di cripta e
  limitatore sul bus principale.
- **Livelli della discesa** (`scripts/rogue/`): una pianta di stanze su una griglia (percorso principale dall'ingresso
  all'uscita, rami laterali, stanze speciali di preferenza nei vicoli ciechi); ogni stanza viene da una libreria di modelli
  disegnati a caratteri, anche specchiati (`room_lib.gd`, `room_lib2.gd`), poi viene scavata, popolata e arredata. Prima di
  usarlo, `LevelCheck` verifica che il livello si possa percorrere davvero, altrimenti se ne genera un altro; lo stesso seme
  di discesa ridà le stesse piante. Il terreno è diviso in riquadri di 24 × 16 tile perché Godot applica al massimo 15 luci
  a ogni oggetto.

## Struttura

```
scenes/main.tscn          scena unica: crea tutto da codice
scripts/game.gd           ciclo di gioco, stati (titolo, gioco, pausa, morte, vittoria, riepilogo), camera, ambiente
scripts/core/             costanti, utilità, input, audio, impostazioni, campo visivo, ridisegni, misure, doni (boons.gd)
scripts/world/            mappa a tile, collisioni, terreno, cielo, props, luci, nebbia, fauna, muri segreti
scripts/actors/           strega, scheletri, fuciliere, artificiere, spettro, pipistrello, Custode, Re, magie, servi e
                          resti (Risveglio), corvo, trappole, barili, epitaffi, oggetti, altari, portale
scripts/rogue/            la discesa: piani, generazione dei livelli, stanze speciali, campioni, reliquie, arcani
                          (arcana/), poteri, boss (bosses/), pericoli (hazards/), Santuario (meta.gd), regia (director.gd)
scripts/fx/               particelle, bagliori, scosse
scripts/ui/               HUD, mappa, carte, menu, Santuario, riepilogo, schermate e impostazioni in italiano, font di sistema
scripts/dev/              pilota automatico di prova (bot.gd e rogue_bot.gd per la discesa) e comandi di prova (rogue_dev.gd)
shaders/                  terreno, muro di fondo, cielo, nebbia, post-produzione
audio/                    suoni e musiche (.wav)
docs/                     immagini di questo file
tools/                    prova_nascosta.ps1 (prove senza finestre) e generatore audio (Python)
export_presets.cfg        impostazioni dell'esportazione (preset «Windows», un solo file .exe)
Esportato/                MagicJin.exe: il gioco finito (si rifà con --export-release, vedi sotto)
```

Il livello dell'*Avventura* è definito in `scripts/world/level_data.gd` (216 × 40 tile da 64 px), con gli elementi di scena
e le luci in `scripts/world/prop_zones.gd` e `prop_zones2.gd`. I livelli della discesa nascono da
`scripts/rogue/dungeon_gen.gd` (arredi in `rogue_decor.gd` e `rogue_decor_arena.gd`, arene in `boss_arenas.gd`); i numeri
da ritoccare stanno in `floors.gd` (misure, nemici, trappole per piano), `items.gd`, `arcana.gd`, `powers.gd` e `meta.gd`
(Santuario). I valori del movimento sono in `scripts/core/cfg.gd` (velocità, gravità, salto, scatto, tempi di tolleranza).

## Strumenti per sviluppare e provare

Argomenti dopo `--` (ad esempio `Play.bat` modificato, o dalla riga di comando):

```
Godot_v4.7.2-stable_win64.exe --path . res://scenes/main.tscn -- --play --tp=106 --god --bot=auto
Godot_v4.7.2-stable_win64.exe --path . res://scenes/main.tscn -- --rogue=11 --floor=2.1 --god --bot=auto --quit=900
```

Il primo comando fa giocare al pilota l'*Avventura* dalle catacombe, il secondo una discesa dal piano II.

| Argomento | Effetto |
|---|---|
| `--play` | salta il titolo |
| `--tp=N` | parte dal tile N (sicuri: 21 cimitero, 91 e 106 catacombe, 153 ossario, 186 sala del Re; i tile 76–78, 96–103 e 140–149 sono buche) |
| `--god` | strega invulnerabile (dovunque, non solo col bot) |
| `--bot=auto\|showcase\|walk\|seq` | pilota automatico: `auto` percorre tutto il livello e vince (`--speed=4` per accelerare, `--quit=sec` per terminare); `seq` esegue `--seq="0.5:press:jump,0.9:release:jump,1.0:shot:nome"` (tempo:azione:valore) |
| eventi di `seq` | `press`, `release`, `shot` e `boom`: `boom:fire` / `boom:arcane` fa scoppiare subito una magia 260 px davanti alla strega, `boom:kill` uccide i nemici vivi, `boom:tongue` disegna una lingua di fuoco ferma |
| `--bolt=sec` | il primo fulmine arriva dopo `sec` secondi (di solito 9) |
| `--nosketch` | spegne lo stile disegnato a mano (per i confronti) |
| `--sk_int=0..1` · `--sk_ink=0..2` · `--sk_hatch=0..2` · `--sk_wob=0..2` | forza nello shader intensità, contorni, tratteggio e tremolio dello stile disegnato; il menu continua a mostrare il valore salvato |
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
| `--rogue=seme` | avvia subito una discesa con quel seme; con `--bot=auto` la gioca il pilota (di suo si ferma dopo 120 s: per una discesa intera serve `--quit` più lungo) |
| `--floor=P.L` | con `--rogue`: parte dal piano P, livello L (`3` è l'arena del boss), ad esempio `--floor=2.3` |
| `--give=boia,fulmine,triplo,raven` · `--ossa=N` | regala reliquie, arcani, poteri o doni (id in `items.gd`, `arcana.gd`, `powers.gd`, `boons.gd`) · ossa |
| `--cenere=N` · `--page=santuario` | Cenere di prova (non si salva) · apre il Santuario dal titolo |
| `--near=chest\|shop\|grimoire\|fountain` | mette la strega accanto al primo oggetto di quel tipo |
| `--cards=boss\|relic\|arcano\|path` · `--finish=morte\|vittoria\|abbandono` | apre subito una scelta di carte · mostra il riepilogo con numeri di esempio |
| `--bosshp=k` | moltiplica la vita del boss, per vederne tutti gli attacchi |

Per provare senza finestre né audio (il gioco gira su un desktop di Windows nascosto, senza disturbare):
`powershell -File tools/prova_nascosta.ps1 -GodotArgs "--disable-vsync --resolution 1600x900 -- --play --bot=auto --god --mute --perf=60"`.
Senza `--disable-vsync` gli fps si fermano al valore del monitor; con `--resolution 3440x1440` o `3840x2160` si prova una
finestra grande. Le prove con argomenti di sviluppo (`--bot`, `--perf`, `--shot`, `--spawn`, `--tp`, `--state`, `--noai`,
`--boon`, `--rogue`, `--cenere`) non leggono né scrivono le impostazioni e i progressi del Santuario, e scrivono gli fps in
`fps_log_dev.txt`, senza sporcare il tuo `fps_log.txt`.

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
il valore più basso di un singolo secondo di gioco (97 fps nella prima prova, 106 nella seconda). Le altre due righe non sono state rimisurate. La tabella è stata misurata prima dello stile disegnato a mano, che è acceso di default e si regola in Impostazioni → Video → Stile disegnato: a 3440 × 1440 costa circa 0,4–0,6 ms di scheda video per immagine (misurato sulla prima versione dello stile, non rimisurato dopo le ultime regolazioni) (medie di due prove alternate sul livello intero: 5,9–7,2 ms con lo stile, 5,3–6,8 senza); nelle stesse prove gli fps restano nel rumore di misura.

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

**La discesa** (3440 × 1440, sincronia verticale spenta, build di debug dell'editor, con circa 4–5 core occupati da altri
programmi, quindi numeri prudenti): fermi in una sala, circa 137–156 fps al piano II e 129–147 al IV; scontro col Becchino
sotto la pioggia 136–160, col Re delle Ossa 128–140. Nelle stesse condizioni l'*Avventura* ha fatto 107–128 fps. Nessuna
immagine oltre i 50 ms dopo il primo secondo. La discesa non è stata misurata in 4K né con la versione esportata.

## Note

- Se cambi o aggiungi uno script con `class_name`, esegui una volta `Godot --headless --path . --import`.
- Nella discesa, col pilota automatico, nei livelli grandi compaiono picchi di circa 100 ms nei tempi di fisica: sono la
  ricerca dei percorsi del pilota (`LevelCheck.path`), non il gioco.
- Il pilota non sa raggiungere un nemico fermo in mezzo alle punte del pavimento: in una sala sigillata aspetta che la sala
  si apra da sola, dopo 90 secondi. Giocando lo si colpisce di lato o col mouse.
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
