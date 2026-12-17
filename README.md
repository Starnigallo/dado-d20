# Dado d20

Una scatola di rovere a tutto schermo con dentro un dado ombra a venti facce: lo prendi con il dito e lo lanci. Quando esce un 20 parte una scena animata, ogni volta diversa.

**App:** https://starnigallo.github.io/dado-d20/

Su iPhone: aprila in Safari, poi Condividi → Aggiungi alla schermata Home. Dopo la prima apertura funziona anche senza rete.

![Le sette scene del 20 e il dado fermo](docs/scene.jpg)

## Come è fatta

È una pagina sola, senza librerie.

| Cosa | Dove |
|---|---|
| Scatola, dado e luci, calcolati per raggi in WebGL2 | `src/page/shader.glsl`, `src/page/oak.glsl` |
| Lancio, urti e rotolamento | `src/page/physics.js` |
| Le sette scene del 20 | `src/page/epic.js` |
| Suoni, tutti sintetizzati | `src/page/sounds.js` (quello degli urti è in `page.html`) |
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

- **Nuova scena:** si aggiunge una voce a `SCENES` in `epic.js`, con titolo, durata e una funzione `run(t, dt, s)` che dice dov'è ogni cosa al tempo `t`.
- **Nuova figura:** si scolpisce in `src/figures/`, si aggiungono i suoi pezzi all'elenco in `pack.py` e si lancia `sh src/figures/carve.sh`. Servono g++ e Python con numpy, scipy e opencv.

Nella pagina di prova `__d20.epicStart('drago')` fa partire una scena dalla console. Nell'app basta tenere premuta la targhetta con il numero.

## Prove

```sh
node src/tests/fair.mjs                     # il dado è equo?
python3 src/tests/flow.py                   # lanci e scene con il dito
python3 src/tests/app.py                    # uso senza rete e aggiornamenti
python3 src/tests/scene.py out.png drago 1.2 2.1 4.2
python3 src/tests/sounds.py
```

Quelle in Python usano Playwright. La variabile `CHROME` indica un browser diverso dal suo. `flow.py`, `scene.py` e `sounds.py` vogliono prima `python3 src/build.py dev`.

## Rami

- `main`: app e sorgenti.
- `gh-pages`: solo i file dell'app, quelli che GitHub Pages mette online.

## Crediti

Numeri e scritte in Cinzel, © 2020 The Cinzel Project Authors, licenza SIL Open Font License 1.1 (`OFL.txt`).
