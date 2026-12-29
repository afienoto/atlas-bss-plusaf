# Stadiul proiectului

Ultima actualizare: 29 decembrie 2026.

## Ce este verificat

| Verificare | Rezultat |
|---|---|
| Build (`dist/dev.luau`, `dist/script.luau`) și sintaxă | trece |
| Testele din `tests/` (10 fișiere) | trec |
| Planificatorul de combouri, comparat cu rezolvatorul din joc, pe 399 de stupi aleatori cu 3 combouri inventate | 398 formează comboul propus; la unul, alt combo a luat aceleași albine |
| Rute cu scurtături, comparate cu o căutare completă | același cost, circa 1,5 ms în loc de 4 ms (Lune, nu Roblox) |

## Ce NU este verificat

**Nimic nu a fost rulat în joc.** Funcțiile sunt scrise după codul decompilat al jocului. De încercat întâi, în ordinea asta:

1. Tabul *Beesmas* se deschide, iar etichetele arată runele, cutiile și soldul corect.
2. *Auto Activate Runes*: caracterul ajunge în fața runei. Poziția de lângă perete e calculată, nu măsurată.
3. *Farm Anomalies*: câmpul se schimbă la început și revine la sfârșit. La Sunflower Beams nu e confirmat că jocul trimite ora de sfârșit; fără ea se folosesc 5 minute sau mesajul de final.
4. *Auto Open Gift Boxes*, cu o cutie deja disponibilă.
5. *Auto Buy*: un singur articol ieftin, cu rezervă setată.
6. *Use Tools* la questuri: magazinele uneltelor obișnuite sunt puse din cunoștințe despre joc, nu din cod.
7. *Bloom Shaker* în Auto Materials.

## Decizii

- `bss/` (codul decompilat al jocului) și scripturile obfuscate `script.lua` / `rewrite.lua` nu sunt în repo. Build-ul nu are nevoie de ele; verificarea de tipuri are.
- Planificatorul de combouri doar sugerează. Nu mută albine.
- Magazinul cumpără câte o bucată, ca butonul din joc.
- Websocketul către serverul autorului Atlas este oprit implicit. Fără el nu merg graficele și urmărirea live a altor jucători.
- Nu se lucrează la ascunderea de anti-cheat.
- PR-uri neintegrate: #46 (foarte mare), #53 (se suprapune cu questurile), #58 (încarcă cod de la distanță), #61 (înlocuit de altele), #87 (setări de la distanță).

## Ce urmează

1. Testele în joc de mai sus și reparat ce iese.
2. Restul questurilor: *Craft Items*, *Use Items*, *Share Jelly Beans*, *Wind Shrine*.
3. Opțiunile din `src/utils/constants/unfinished.luau`, începând cu Tunnel Bear, King Beetle și Auto Rejoin.
4. Anomalia Bamboo cere sărituri pe lăstari; acum scriptul doar farmează câmpul.
