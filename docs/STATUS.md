# Stadiul proiectului

Ultima actualizare: 29 decembrie 2026.

## Ce este verificat

| Verificare | Rezultat |
|---|---|
| Build (`dist/dev.luau`, `dist/script.luau`) și sintaxă | trece |
| Testele din `tests/` (10 fișiere) | trec |
| Planificatorul de combouri, comparat cu rezolvatorul din joc, pe 399 de stupi aleatori cu 3 combouri inventate | 398 formează comboul propus; la unul, alt combo a luat aceleași albine |
| Auto Combo rulat pe 400 de stupi aleatori, cu regulile reale de mutare din joc | 284 construite, 116 fără nimic de făcut, 363 de mutări, 0 refuzate, rezerva neatinsă, niciun combo activ stricat |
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
8. *Build One Now* (Auto Combo): întâi cu un combo de 1-2 mutări. Consumă Slot Swappers.
9. Cronometrele pentru mobi din *Combat*, comparate cu cele din joc.
10. Robo Bear Challenge: o rundă întreagă, cu ochii pe pauzele scurtate dintre meniuri și pe *Auto Boosters*.
11. *Use Items* și *Feed Bees*, cu un quest care cere puține obiecte. Hrănirea dă obiectele albinei cu cel mai mic nivel.
12. *Do Quests From Everyone* și *Claim Quests From Everyone*.

## Decizii

- `bss/` (codul decompilat al jocului) și scripturile obfuscate din Atlas (`script.lua`, `rewrite.lua`) nu sunt în repo. Build-ul nu are nevoie de ele; verificarea de tipuri are.
- Auto Combo este oprit implicit și cere confirmare. Simulează toate mutările înainte de prima și se oprește 10 minute dacă jocul refuză una.
- *Use Items* nu folosește niciodată Magic Bean, Loaded Dice, Star Jelly, Royal Jelly, drive-uri, Star/Atomic Treat sau Whirligig.
- `script.lua` din rădăcină este copia lui `dist/script.luau`, scrisă de build. Se comite, pentru loadstring.
- În `plus.1`, 18 opțiuni RBC care mergeau erau ascunse greșit ca neterminate. Testul `tests/unfinished.luau` nu vedea numele construite din bucăți; acum le vede.
- Magazinul cumpără câte o bucată, ca butonul din joc.
- Websocketul către serverul autorului Atlas este oprit implicit. Fără el nu merg graficele și urmărirea live a altor jucători.
- Nu se lucrează la ascunderea de anti-cheat.
- PR-uri neintegrate: #46 (foarte mare), #53 (se suprapune cu questurile), #58 (încarcă cod de la distanță), #61 (înlocuit de altele), #87 (setări de la distanță).

## Ce urmează

1. Testele în joc de mai sus și reparat ce iese.
2. Restul questurilor: *Craft Items*, *Use Royal Jelly*, *Level Bees*, furnici.
3. Opțiunile din `src/utils/constants/unfinished.luau`, începând cu Tunnel Bear, King Beetle și Auto Rejoin.
4. Anomalia Bamboo cere sărituri pe lăstari; acum scriptul doar farmează câmpul.
