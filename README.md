# MagicJin

Platform 2D in cui un mago soprannaturale lancia **Fuoco** ed **Energia Viola** contro orde di scheletri,
fino al Re delle Ossa. Canvas + JavaScript puro: nessuna installazione, nessun asset esterno
(grafica e audio sono generati dal codice).

**Come giocare:** apri `index.html` con un doppio clic (Chrome, Edge o Firefox).

## Controlli

| Tasto | Azione |
|---|---|
| `A` `D` / `←` `→` | Muoversi |
| `Spazio` / `W` / `↑` | Saltare (di nuovo in aria = doppio salto) · `↓` + salto = scendere da una piattaforma |
| `J` / `Z` / click sinistro | **Fuoco** — esplode, danno ad area e fiamme che continuano a bruciare |
| `K` / `X` / click destro | **Energia Viola** — tieni premuto per caricare; trapassa i nemici e ignora gli scudi |
| Mouse | Mira con i click; con la tastiera la mira è assistita sul nemico più vicino davanti a te |
| `P` / `Esc` · `M` · `Invio` | Pausa · audio on/off · conferma |

Gli scheletri con lo scudo bloccano il Fuoco frontale: colpiscili alle spalle o usa l'Energia Viola.
Gli altari runici sono checkpoint (ripristinano vita e mana).

## Struttura

```
index.html        pagina, schermate (titolo, pausa, game over, vittoria)
js/core.js        costanti, utilità, input
js/audio.js       effetti sonori e musica procedurali (WebAudio)
js/fx.js          particelle, luci temporanee, scossoni, testi
js/level.js       mappa a tile, collisioni, disegno del terreno
js/scenery.js     cielo, parallasse, decorazioni
js/spells.js      incantesimi (SPELLS) e proiettili (Proj)
js/player.js      il mago
js/enemies.js     scheletri: guerriero, arciere, scudiero
js/boss.js        Re delle Ossa
js/world.js       entità, raccolta, altari, portale, illuminazione
js/hud.js         interfaccia
js/main.js        stato di gioco e ciclo principale
```

## Aggiungere un nuovo incantesimo

Gli incantesimi sono dati in `js/spells.js`. Una nuova magia è una voce in `SPELLS` con `cast(mago, direzione, potenza)`
che crea uno o più `Proj`; per il comportamento in volo / all'impatto aggiungi un `kind` in `Proj`
(`update`, `hitEnemy`, `draw`, `light`). Poi:

1. aggiungi un tasto in `BINDS` (`js/core.js`) e gestiscilo in `Player.spells` (`js/player.js`);
2. aggiungi uno slot in `HUD.slots` (`js/hud.js`).

## Debug

Apri `index.html?debug#tp=100` per partire dalla colonna 100 del livello (0–169; l'arena del boss inizia a ~138).
