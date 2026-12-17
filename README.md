# Dado d20

Una scatola di rovere a tutto schermo con dentro un dado ombra a venti facce: lo prendi con il dito e lo lanci. Quando esce un 20 parte una scena epica, quando esce un 1 una disastrosa: ogni volta diversa, e tutte con i loro suoni.

**App:** https://starnigallo.github.io/dado-d20/

Su iPhone: aprila in Safari, poi Condividi → Aggiungi alla schermata Home. Dopo la prima apertura funziona anche senza rete.

![Le sette scene del 20 e il dado fermo](docs/scene.jpg)

![Le sei scene dell'1](docs/scene-1.jpg)

## Come è fatta

È una pagina sola, senza librerie.

| Cosa | Dove |
|---|---|
| Scatola, dado e luci, calcolati per raggi in WebGL2 | `src/page/shader.glsl`, `src/page/light.glsl`, `src/page/oak.glsl` |
| Scintille, fuoco, fumo e ciò che passa davanti al dado | `src/page/sparks.glsl` |
| Lancio, urti e rotolamento | `src/page/physics.js` |
| Le sette scene del 20, e come si svolge una scena | `src/page/epic.js` |
| Le sei scene dell'1 | `src/page/fumble.js` |
| Suoni, tutti sintetizzati | `src/page/sounds.js`, con il volume di ognuno in `loud.json` |
| Le figure, scolpite in C++ e animate a pezzi | `src/figures/` |
| Pagina, tocco e gioco | `src/page/page.html` |
| Copia sul telefono per l'uso senza rete | `src/page/sw.js` |

`index.html`, `sw.js`, `fx-a.jpg` e `fx-b.jpg` nella cartella principale sono generati: le modifiche vanno fatte in `src/`.

## Modificarla

```sh
python3 src/build.py dev                    # pagina di prova in src/dev
python3 -m http.server -d src/dev 8000      # poi apri http://localhost:8000

python3 src/build.py                        # l'app: riscrive index.html e sw.js
git commit -am "Cosa è cambiato" && git push
sh src/online.sh                            # la mette online
```

- **Nuova scena:** si aggiunge una voce a `SCENES`, in `epic.js` per un 20 o in `fumble.js` per un 1 (con `n: 1`), con titolo, durata e una funzione `run(t, dt, s)` che dice dov'è ogni cosa al tempo `t`. I suoni si chiamano con `once('chiave', t, quando, () => sfx('nome'))`.
- **Nuovo suono:** si aggiunge una voce a `NOISES` in `sounds.js` e il suo posto a `PLACE` in `src/tests/sounds.py`, poi `python3 src/tests/sounds.py --set` ne calcola il volume per l'altoparlante di un telefono.
- **Nuova figura:** si scolpisce in `src/figures/`, si aggiungono i suoi pezzi all'elenco in `pack.py` e si lancia `sh src/figures/carve.sh`. Servono g++ e Python con numpy, scipy e opencv.

Nella pagina di prova `__d20.epicStart('drago')` fa partire una scena dalla console. Nell'app basta tenere premuta la targhetta con il numero: mostra prima una scena dell'1, poi una del 20, e così via.

## Prove

```sh
node src/tests/fair.mjs                     # il dado è equo?
python3 src/tests/flow.py                   # lanci, scene e suoni, con il dito
python3 src/tests/app.py                    # uso senza rete e aggiornamenti
python3 src/tests/scene.py out.png drago 1.2 2.1 4.2
python3 src/tests/sounds.py                 # altezza e volume di ogni suono
python3 src/tests/sounds.py --scenes        # i suoni di una scena tutti insieme
```

Quelle in Python usano Playwright. La variabile `CHROME` indica un browser diverso dal suo. `flow.py`, `scene.py` e `sounds.py` vogliono prima `python3 src/build.py dev`.

## Rami

- `main`: app e sorgenti.
- `gh-pages`: solo i file dell'app, quelli che GitHub Pages mette online.

## Crediti

Numeri e scritte in Cinzel, © 2020 The Cinzel Project Authors, licenza SIL Open Font License 1.1 (`OFL.txt`).
