# Stadiul proiectului

Ultima actualizare: 1 ianuarie 2027, versiunea `v2.0.1`.

Versiunea 2 pornește de la zero pe Atlas din 1 ianuarie 2027 (`b1263aa`), cu părțile Plus în `src/plus`. Versiunea dinainte, `v1.3.0-plus.30`, e pe ramura `plus-30` și are loadstring propriu (README).

Din 31 decembrie 2026 există și [instrumente de diagnostic offline](OFFLINE.md) pentru înregistrări, profiluri și jurnale. Verificările lor sunt separate de cele din joc.

## Ce este verificat

| Verificare | Rezultat |
|---|---|
| Build, sintaxă, compilare cu Luau 0.600, 0.650 și 0.700 | trece |
| Toate testele din `tests/`, și într-o copie curată | trec |
| `tests/boot.luau`: tot scriptul pornit într-un joc fals, cu toate opțiunile, butoanele și taskurile rulate; și pe un executor aproape fără funcții (`weak`) | nicio eroare |
| `tests/options.luau`: fiecare opțiune din meniu face ceva | 572 de opțiuni |
| Lumea simulată, 52 de partide noi: stup roșu, toate boosturile, haos în meniu, questuri, anomalii | nicio eroare |
| Red 21, partide de 60 de minute, ținte la 40 de studs | 80–83% din timp în câmp, 0 resetări, 0 drumuri degeaba |
| Cele 7 combouri din ghiduri, verificate cu modulul `HiveCombos` al jocului | active la 420 din 420 de stupi |

### Atlas sau Plus, pe aceleași 12 partide

Partide de 10 minute, ținte de 2,5 secunde ca în joc. Raza unei ținte e 4,25 studs în codul jocului (`LocalTargetPracticeBeam`).

| | Atlas | v2 | plus.30 |
|---|---|---|---|
| Ținte Precise atinse | 30% | 60% | 58% |
| Precision, în medie | x0,2 | x7,9 | x8,1 |
| Lob-uri prinse | 59% | 68% | 68% |
| Tokenuri | 401 | 395 | 395 |

Coloana „Atlas” e același script, cu fișierele lor originale pentru ținte, tokenuri, lob-uri și mers. La tokenuri nu e nicio diferență.

Dacă serverul ar accepta ținta și de la 6,5 studs, varianta noastră tot nu ar pierde: 63% față de 62%, Precision x8,2 față de x7,1.

Încercate și lăsate deoparte, pentru că nu au adus nimic: alte ordini în *Farming Priorities* (tokenurile înaintea lob-urilor dau 10% mai multe tokenuri, dar jumătate din lob-uri), *Honey Wreath* în Instant Convert pentru Pepper Patch (10% din timp pe drum), *Stand In Mark*.

Simulările folosesc un model simplu. Arată că logica e corectă, nu cât câștigi în joc.

## Ce NU este verificat

**v2 nu a rulat încă în jocul real.** plus.9–plus.29 au mers în Delta pe telefon. Utilizatorul are stup roșu, nivel 21, 50 de albine, și vrea Pepper Patch.

De încercat, în ordinea asta:

1. Pornirea. Dacă apare caseta cu o eroare: butonul *Copy*.
2. *Settings > Run Self Check*, apoi *Copy Report For Help*.
3. *Config > Load Red 21* (sau *Make Red 21 New Again*, dacă exista). 20 de minute de farmat, apoi *Home > Farming Check* și consola.
4. Rândul `Precise: groups with at least 3 hits …` din rezumatul de 10 minute.
5. *Beesmas > Runes*: dacă rândurile se completează.
6. Un boost *Easy* de pe Home.
7. Ce e nou din Atlas și nu a fost văzut de noi: *Glider*, *Farm Winds*, Puffshrooms, Sprouts, *Auto Rejoin* cu server privat.

Dacă merge mai prost decât plus.30, loadstringul vechi rămâne bun, iar configul dinainte e copiat în `atlas/_plus30_<nume>.json`.

## Ce nu mai e față de plus.30

Cerut de utilizator („Atlas nou + esențialul pentru Red”): Stick Bug, balonul inteligent, Catalog, cutii cadou, crafting, coduri promo, graficul de miere, *Status Overlay*, *Battery Saver*, *Anonymous Mode*, *Field Report*, actualizări din meniu, *Stuck Recovery*, *Auto Discard Stickers*. Codul lor e pe ramura `plus-30`.

Planul spunea că boșii, RBC, Vicious și Mondo „rămân ale Atlas”. În codul public Atlas aceste taskuri sunt goale (25 de taskuri, 156 de opțiuni care nu fac nimic), deci au fost aduse ale noastre.

## Decizii

- `bss/` (codul decompilat al jocului) și fișierele obfuscate din Atlas nu sunt în repo.
- **Nicio opțiune anti-lag nu pornește dintr-un config** (`src/plus/constants/session_options.luau`), doar cu *Keep These After A Restart*. Atlas le încarcă pe toate, inclusiv *Destroy Flowers*. Cerut de utilizator.
- **Red 21 nu consumă obiecte decât în Boost Mode.** Lista completă e în `src/plus/constants/spending.luau`, iar testele o verifică. Aici intră și *Give Stickers*: Atlas dă singur stickere la unele questuri.
- Interfața arată ca Atlas: două coloane și pe telefon, roșu, toate opțiunile care fac ceva. Opțiunile fără cod sunt ascunse (`src/plus/hidden.luau`).
- Ordinea nectarelor pentru roșu: Satisfying înaintea lui Motivating (x2 conversie la albinele roșii).
- Boost Mode merge la stup doar cu peste 20% în sac. Cu pragul vechi de 5% pleca degeaba în aproape o treime din partidele simulate; acum în niciuna din 60.
- Un Micro-Converter care nu golește sacul e oprit 10 minute, ca să nu fie consumate mai multe.
- În timpul unui boost nu se începe convertirea balonului: lăsat la jumătate nu dă nimic.
- Steaua (*Scorching Star*) golește singură sacul la final, deci nu se pleacă la stup cât ține. Atlas pleca.
- Websocketul Atlas e oprit implicit: trimite date la serverul autorului.
- Un task care cade de 5 ori într-un minut stă 3 minute, apoi tot mai mult.
- Jurnalul de erori nu conține numele contului și nu se trimite nicăieri.
- Nu se lucrează la ascunderea de anti-cheat.

## Ce urmează

1. Primul raport din joc pentru v2.
2. *Configure Amulet*, *Monthly Rewards*, *Change Field (Alt)* pentru combouri: opțiuni Atlas fără cod public. Se iau de la ei dacă le publică.
3. Următoarea sincronizare cu Atlas: [UPSTREAM.md](UPSTREAM.md).
