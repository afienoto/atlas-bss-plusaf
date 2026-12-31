# Stadiul proiectului

La 31 decembrie 2026 am adăugat [instrumente de diagnostic offline](OFFLINE.md) pentru înregistrări, profiluri și jurnale. Verificările lor sunt separate de cele din joc.

Secțiunile de mai jos păstrează rezultatele istorice din 29 decembrie 2026 pentru versiunea `v1.3.0-plus.30`. Această actualizare nu schimbă versiunea publică a scriptului.

## Ce este verificat

| Verificare | Rezultat |
|---|---|
| Build (`dist/dev.luau`, `dist/script.luau`) și sintaxă | trece |
| Testele din `tests/` | trec |
| `tests/boot.luau`: tot scriptul pornit într-un joc fals, cu toate opțiunile pornite, toate taskurile și butoanele rulate | nicio eroare |
| Ruta prin țintele Precise, comparată cu toate ordinile posibile | mereu cea mai bună; 194 de grupuri complete din 500, față de 132 mergând la cea mai apropiată cu aceeași marjă de timp și 62 cu marja veche |
| Ținte Precise cu lag de telefon, simulat | grupuri complete 31–47% → 55–91%, Precision în medie x4–8 → x7–9, polen +0,3–2,8% |
| Tot scriptul într-un joc simulat, pe harta reală (`tests/world.luau`) | configul Red 21: 90–93% din timp în câmp, cel mult 1 drum degeaba în 25 de minute, nicio resetare, nicio eroare |
| Boost Mode, un boost întreg cu un server simulat | ordinea, limitele *Keep*, băutura lipsă sau refuzată (3 încercări), Stop și raportul merg |
| Ordinea în boost, simulată | Glitter, zaruri, băutură: la 15 min egală cu altele, la 30 min cu până la 20% mai bună decât Glitter la final |
| Alegerea tokenurilor, într-un câmp simulat | cu circa 2% mai multă valoare decât „cel mai apropiat” |
| Locul din flăcări, comparat cu vechea grilă | niciodată mai slab |
| Rute blocate, pe harta reală de puncte | alt drum la 134 din 136 |
| King Beetle simulat în peștera reală | în medie 22 s până la prima lovitură, față de 5 s fugind drept |
| Cele 7 combouri din ghiduri, construite pe stupi aleatori și verificate cu modulul `HiveCombos` al jocului | active la 420 din 420 |
| Lob-uri, față de versiunea veche, în 8 jocuri simulate | 58% prinse față de 56%, cu 3% mai multe tokenuri |
| O anomalie Bramble simulată, cu și fără *Farm In The Right Place* | 25–27 de Bramble terminate față de 11–13 |
| Auto Combo pe 400 de stupi aleatori, cu regulile reale de mutare | 0 mutări refuzate, niciun combo stricat |

Simulările folosesc un model simplu. Arată că logica e corectă, nu cât câștigi în joc.

## Ce NU este verificat

**plus.9 a mers în jocul real, în Delta pe telefon (29 decembrie 2026):** pornește, farmează Rose Field cu circa 450B miere pe oră, iar meniul, caseta de status și consola se deschid. Restul funcțiilor nu sunt confirmate încă. Utilizatorul are stup roșu, nivel 21, și vrea Pepper Patch.

Planul în lucru: plus.10 reparații din capturi (gata), plus.11 meniu simplu și jurnal (gata), plus.12 interfața Atlas și balonul (gata, cerute după primul jurnal), plus.13 configul Red 21 (gata), plus.14 mersul pe câmp (gata: ținte Precise), plus.15 Boost Mode (gata: Easy / Medium / Max), plus.16 Stick Bug (gata), plus.17 combouri (gata), apoi 5 runde libere (5 din 5 făcute, bucla e oprită: plus.18 opțiuni moarte, plus.19 Farming Check, plus.20 lumea simulată și drumurile degeaba, plus.21 Stick Bug și Boost Max jucate în simulare, plus.22 pornire mai lină și un jucător care umblă în meniu).

Cauze găsite și reparate în plus.5:

- `const` apărea de circa 7000 de ori în `script.lua`. Luau 0.600, 0.650 și 0.700 refuză fișierul întreg, iar `loadstring` dă `nil` fără mesaj. Build-ul îl înlocuiește acum cu `local` (`.vscode/downgrade.luau`), iar CI compilează fișierul cu Luau 0.650. Ce versiune are Delta nu se știe.
- `clonefunction`, `getconnections(...)[1].Function` și altele erau folosite la pornire fără verificare. `.vscode/prelude.luau` le înlocuiește, iar `src/remotes/handler.luau` ascultă direct evenimentul când nu se poate face hook.
- O pornire blocată lăsa `_G.loading` setat și bloca orice încercare nouă. Acum expiră după 45 de secunde.
- Pe telefon nu se vedea nicio eroare. `src/startup.luau` arată pașii și eroarea pe ecran.
- Repo-ul era privat, deci loadstring-ul primea 404. E public din 29 decembrie 2026; linkul a fost descărcat și comparat cu build-ul.

De cerut: ce scrie în caseta de pe ecran, apoi rezultatul de la *Copy Report For Help*.

După planul inițial: plus.23 RBC (materiale proprii, prioritatea upgrade-urilor și a albinelor), plus.24 graficul de miere, fundalul ferestrei și Anonymous Mode, plus.25 *Stay In The Field* (după primul jurnal lung din joc), plus.27 presetul Red 21 cu jucării, furnici și RBC (cerut), plus.28 Red 21 nu consumă obiecte decât în Boost Mode (cerut), plus.29 șapte combouri roșii în Combo Maker, lob-urile, anomaliile, runele și Rune Shards (cerute), plus.30 eroarea din `runes` și cele găsite în jurnalul din 29 decembrie, ora 18.

De încercat, în ordinea asta:

0. *Farming > Farm Lobs*: dacă fuge spre lob-uri și le prinde. *Lob Priorities* are 38 de feluri; *Other Lobs* sunt cele fără nume.
0. *Beesmas > Runes*: rândurile cu runele, apoi *Farm Anomalies* în Rose Field: dacă stă lângă Bramble și ce nivel scrie la final. *Use One Now* consumă un Rune Shard; de văzut dacă fereastra cu întrebarea primește singură răspunsul.
0. *Hive > Combo Maker*: combourile cu *(new)*. Dacă unul construit nu devine activ, scriptul spune asta și nu îl mai oferă.
0. *Config > Make Red 21 New Again*: ce jucării folosește într-o tură, dacă Memory Match se joacă singur, dacă RBC pornește o singură dată pe zi.
0. *Farming > Stay In The Field*: 15 minute în câmp, apoi o tură. De comparat mierea pe 10 minute cu cele 1,6B din jurnalul din 29 decembrie. *Start A Trip Now* pornește tura imediat.
0. *Beesmas > Runes* și *Hive > Hive Combos*: rândurile trebuie să se completeze acum. Înainte rămâneau probabil la „loading” pe Delta.
0. Rândul nou `Precise: all 3 targets …` din rezumatul de 10 minute: distanța și viteza spun de ce Precision e doar x2.
0. *Home > Boost*: nivelul *Easy*, apoi *Start Boost* de două ori. De urmărit în consolă (filtrul *Boost*): golirea sacului, boosterul, „The field is ready”, ce folosește și raportul de la final. Abia apoi *Medium* și *Max*.
0. *Combat > Stick Bug Challenge*: pornește *Join Stick Bug Challenge*, apoi vorbește tu cu Stick Bug prima dată. De urmărit: dacă ajunge în câmpul lui, dacă îl lovește des, și rândul „Defense Totem in … (…)”, care arată unde pune jocul totemul. Separat, *Start With Free Entry*: dacă urcă pe ciupercă.
0. *Hive > Hive Combos*: lista de sugestii, *What They Give* și harta stupului. De comparat harta cu stupul din joc (rândul 1 e jos). *Build This Combo* consumă Slot Swappers.
0. *Farming > Instant Convert* cu *Micro Converter*: la sac plin folosește unul în câmp și rămâne acolo. Dacă sacul nu se golește în 6 secunde, scrie în consolă și merge la stup.
0. *Home > Farming Check*: după 5 minute de farmat dă sfaturi. *Copy Farming Check* e textul cel mai util de trimis.
0. *RBC*: *Buy Custom Upgrades* pornit; de urmărit ce upgrade-uri cumpără. *Auto Use Materials* cu *Red Drive*: unul pe rundă, din runda 10, și rămân 5.
1. *Settings > Run Self Check*, apoi *Copy Errors*.
2. Tabul *Hive*: datele se potrivesc cu stupul. Apoi *Set Up For A Red Hive* și *Undo Setup*.
3. Farm pe un câmp roșu cu *Farm Precise*: ordinea țintelor.
4. *Planters*: timpul rămas, comparat cu jocul, după 2-3 minute.
5. O rută lungă, de la stup la Pepper Patch sau Coconut Field.
6. *Auto Kill King Beetle*. Apoi *Coconut Crab*, *Stump Snail*, *Windy Bee*.
7. *Tunnel Bear* la urmă: o lovitură omoară, iar tunelul ajunge pentru circa 17 secunde de retragere.
8. *Auto Rejoin*: merge complet doar cu repo-ul public sau cu scriptul în autoexec.
9. *Ant Challenge*: cum intri în câmp după pornire și dacă furnicile sunt ocolite.
10. *Craft Items*: dacă Blender acceptă comanda de la distanța platformei și dacă obiectele vin la colectare.
11. *Use Royal Jelly* cu un quest de 1 bucată, apoi *Level Up Bees*.
12. *Snowbear*, *Robo Party*, *Collect Festive Blessing* (doar de Beesmas).
13. O amuletă nouă, cu *Auto Ant Amulet* pornit.
14. *Quick Start*, *Sticker Stacker* (consumă 25 de tickete), *Nectar Condenser*, zaruri.
15. *Status Overlay*, *Battery Saver* (ecranul jocului rămâne gol, farmul continuă), *FPS Limit*, *Stop After*.
16. *Gummy Beacon*: numele mobilor (`Slime`, `Goo Ghost`) sunt din codul jocului, dar lupta nu a fost văzută.
17. *Purchase Treats To Level Up*: cel mult 5% din miere la o cumpărare.
18. *Collect Hidden Stickers*: dacă `fireclickdetector` ajunge la server și dacă ruta duce destul de aproape.
19. *Show What Is For Sale*, apoi *Auto Buy Beequips* cu un singur beequip ales. Magazinul cere pălărie și cizme bune.
20. *Auto Discard Stickers* cu un sticker ieftin și *Keep Of Each* pe 1. Ștergerea e definitivă.
21. *Redeem Codes*, *Copy Report For Help*, câmpurile noi din webhook.
22. *Update Now*: fereastra veche se închide și pornește cea nouă. *Honey Per Day* după o zi.
23. *Auto Sticker Stacker* din RBC, la o rundă mare.
24. *Auto Avoid Mobs* pe Rose Field (Scorpion) și Cactus Field (Werewolf): personajul se retrage și farmul continuă.
25. Din plus.2: *Auto Activate Runes*, *Farm Anomalies*, *Build One Now*, o rundă RBC, *Use Items*, *Feed Bees*.

## Decizii

- `bss/` (codul decompilat al jocului) și scripturile obfuscate din Atlas (`script.lua`, `rewrite.lua`) nu sunt în repo. Build-ul nu are nevoie de ele; verificarea de tipuri are.
- `script.lua` din rădăcină este copia lui `dist/script.luau`, scrisă de build. Se comite, pentru loadstring.
- Fiecare task se încarcă separat (`src/tasks/setup.luau`, generat). Un task care cade de 5 ori într-un minut stă 3 minute, apoi tot mai mult.
- Jurnalul de erori nu conține numele contului și nu se trimite nicăieri.
- Boșii, badge-urile, rejoin-ul și Auto Best Field sunt oprite implicit. Două morți opresc un boss pentru o oră.
- Presetul de hive nu pornește nimic care consumă obiecte și salvează întâi setările vechi.
- Royal Jelly se folosește doar pe cele 10 tipuri simple permise, niciodată pe o albină gifted, cu mutație sau dintr-un combo activ. Nu pornește deloc dacă Auto-Jelly e activ în joc, pentru că ar putea consuma tot.
- O amuletă se schimbă singură doar dacă e clar mai bună. Pierderea unei pasive nu se decide niciodată automat, decât dacă noua amuletă e de rang mai mare.
- Craft folosește doar rețete ieftine și păstrează o rezervă din fiecare ingredient.
- Auto Rejoin nu reintră după kick sau ban.
- Auto Combo cere confirmare și simulează toate mutările înainte de prima.
- Nu se lucrează la ascunderea de anti-cheat.
- PR-uri neintegrate: #46 (foarte mare), #53 (se suprapune cu questurile), #58 (încarcă cod de la distanță), #61 (înlocuit de altele), #87 (setări de la distanță).
- *Prepare To Kill Mondo Chick* rămâne ascuns: codul jocului pe care îl avem nu spune când apare Mondo, iar o oră ghicită ar opri farmul degeaba.
- Taskul `ants` e printre primele din coadă, pentru că plecarea din câmp ar opri provocarea. Nu începe în timpul unui boost puternic.
- Rămân ascunse, pentru că datele lor sunt doar pe server: câmpurile cu vânt, recompensele lunare la plantere, *Stop Farming Degraded Loot*.
- *Auto Delete Beequips* nu se face: beequip-urile au calitate și ceruri diferite, iar ștergerea e definitivă.
- *Wait For Baby Love* a fost scos: tokenul e luat deja în lupta din câmp (e în lista de tokenuri cu efect), iar până la peșteri efectul de 30 s expiră.
- Ferestrele *Configure Amulet* au fost înlocuite de o singură listă, *Amulets > If Mixed, Decide By*. Un pasiv pierdut rămâne la alegerea jucătorului, în afară de cazul în care noua amuletă e de rang mai mare.
- `loader.lua` se scrie de mână, cu sintaxă veche, și se schimbă rar: jucătorii îl au în autoexec. `version.txt` îl scrie build-ul, iar scriptul pornit se compară cu el.
- `tests/boot.luau` verifică legăturile: o opțiune cu `OnChange` în două module (rulează doar ultimul) și nume de taskuri care nu există. Așa au fost găsite *Auto Avoid Mobs*, `quest_ants` și `antchallenge`.
- Razele din `src/features/mob_radius.luau` sunt raza de atac din codul jocului plus 3 studs.
- Opțiunile anti-lag (`src/utils/constants/session_options.luau`) nu se încarcă din config la pornire, doar cu *Keep These After A Restart*. Utilizatorul a cerut asta: *Phone Mode* le salva pe toate, inclusiv *Destroy Flowers* și *Destroy Textures*. Configul *Red* nu are voie să le pornească.
- Vederea simplă e o listă de id-uri în `src/utils/constants/advanced.luau`. O opțiune ascunsă funcționează în continuare.
- **Interfața trebuie să arate ca Atlas** (`.github/assets/thumbnail.png`): două coloane și pe telefon, roșu, toate opțiunile. Utilizatorul a respins vederea simplă ca implicită („now is too simple and with less features”).
- Primul jurnal din joc: Scorching Star ține 45 s și a ajuns la 241 de trepte. Maximul calculat din codul jocului e 250 (x5 polen roșu), deci steaua e folosită aproape perfect. Precision nu a ajuns la x10 în 2 minute; de urmărit în rezumatul de 10 minute.
- Balonul (`src/features/balloon_core.luau`): x100 la 10T polen (wiki), x50 la 165B (jucători, vechi). Formula exactă nu e în codul clientului, deci scriptul învață din baloanele convertite pe cont (`atlas/_balloon_<id>.json`).
- **Red 21** (`src/features/preset_config.luau`): opțiunile roșii din `hive_setups.luau`, plus nectare, plantere reutilizabile și balon Smart, peste setările curente ale jucătorului. `tests/boot.luau` oprește orice opțiune care consumă obiecte sau schimbă aspectul jocului.
- Ordinea nectarelor pentru roșu vine din `NectarTypes` din joc: Invigorating și Refreshing dau până la x1.5 polen roșu, Satisfying x2 conversie la albinele roșii și x1.5 miere la stup, Motivating x1.5 conversie.
- Orice token cu eticheta „Boost” (Red, Blue, White, Pollen) numără pentru Scorching Star: 30 pornesc steaua.
- Mersul pe câmp (plus.14), decis după simulări cu cifrele din joc (`tests/field.luau`): traseul fără întoarceri bruște și valorile diferite pe token **nu** au adus nimic măsurabil (sub 1%), deci nu au fost puse. Au rămas confirmarea țintelor, oprirea scurtă adaptivă, durata reală (`Config.TargetPracticeBeamDur`) și prioritatea tokenului *Target Practice* până la x10.
- De ce: când toate cele 3 ținte sunt atinse, jocul adună singur toate tokenurile, deci ordinea lor contează puțin.
- Boost Mode (plus.15), din codul jocului: orice treaptă nouă pe câmp reia cele 15 minute pentru toate (`StatModifiers`, `Stack = "Combo"`). Glitter se poate folosi la 905 s, boostul ține 900 s: dacă un zar nimerește după Glitter, următorul Glitter păstrează treptele. De aceea ordinea e Glitter, zaruri, băutură.
- Ceasul boostului pornește după zaruri, ca norocul să nu consume din timp. Băutura poate aștepta un număr minim de trepte (*Drink Only From Field Boost*).
- Red Field Booster nimerește Pepper Patch 1 din 6 dăți (Mushroom 3, Strawberry 1, Rose 1, Pepper 1). Zarurile sunt pe 17 câmpuri, deci un Smooth Dice nimerește câmpul ales în circa 12% din cazuri, dacă toate au șanse egale (codul serverului nu se vede).
- Glitter din *Allowed Boosters* nu făcea nimic în Atlas; acum e folosit de Auto Boosters.
- `tests/boot.luau` citea fișierele în timpul pornirii simulate și pica rar pe un calculator aglomerat. Acum le citește înainte.
- Stick Bug (plus.16). Din codul jocului: raza atacului 15, viteza 30 + 4 pe nivel, intrarea gratuită la 129600 s (36 h), textele din dialog. Din ghiduri (doar rezumate, wiki-ul e blocat aici): 10 minute, începe în Sunflower Field, totem de la nivelul 6 cu 25% apărare, scor = nivel² × damage.
- Totemul merită doar dacă timpul rămas e de cel puțin 4 ori drumul dus-întors plus 10 s de spart. Asta iese exact din −25% damage și e verificat în test pentru fiecare secundă.
- Necunoscute până la un test real: numele și locul modelului de totem (scriptul îl scrie în consolă), unde sunt capcanele *Splinter Trap*, și dacă treptele din `Decorations.JumpGames.Mushroom` ajung până la el. Ascunderea în flori nu e tratată separat: farmatul obișnuit scoate polenul din tot câmpul.
- Nu plătește niciodată cele 50 de tichete.
- Combouri (plus.17). Serverul trimite pentru fiecare combo descoperit albinele și bonusurile (`HiveBonus`, `BeeBonus`, `NeighborBonus`); pentru cele nedescoperite doar forma. Textele bonusurilor vin din `HiveComboText` al jocului.
- Ordinea sugestiilor e o estimare: cât se schimbă o statistică se calculează cu regulile jocului (`StatModifiers.Resolve`, deci +15% peste o sumă mare contează puțin), dar cât valorează fiecare statistică pentru un stup roșu e presupunere. De aceea se arată doar „great / good / small / not for your hive”, nu un procent.
- *Worth Discovering* vine din ghiduri (două surse de acord la Red Team Go!, Flames of Fury, Red Faction, Hot Shot). Forma e cunoscută doar la Red Team Go!.
- Opțiuni moarte (plus.18): `tests/unfinished.luau` pică acum și pentru o alegere dintr-o listă pe care niciun cod n-o cunoaște. Așa au ieșit la iveală *Micro Converter*, *Ticket Converters* și *Star Saw* pentru Snowbear.
- Rămân marcate „(soon)” opt grupuri: recompense plantere, prioritatea albinelor și a upgrade-urilor din RBC, materiale în RBC, *Stop Farming Degraded Loot*, ștergerea de beequips, fundalul ferestrei, *Anonymous*, graficul webhook și dashboardul.
- Mondo Chick: scriptul lui e doar pe server. Fără o apariție văzută se folosește ora fixă (după wiki), apoi ora la care a venit ultima dată plus 60 de minute.
- Performanță (plus.19), măsurat: ruta prin ținte, alegerea tokenurilor și locul din flăcări durează sub 0,4 ms în medie pe calculator, deci nu ele scad FPS-ul. Mersul mai încet pe ultimul cadru ajută doar sub circa 12 FPS (8 FPS, viteza 75: 0,59 s → 0,47 s până la țintă).
- Drumuri măsurate pe harta reală, la viteza 32: stup → Pepper Patch 19 s, înapoi 15 s, tunul nu ajută. Stup → Rose Field 27 s pe jos, 7 s cu tunul.
- Farming Check doar sfătuiește. Pragurile (20% din timp la convertit, 8% sac plin, sub 2 stele la 10 minute) sunt alese de mine și se pot schimba după date reale.
- Lumea simulată (plus.20): `lune run tests/boot.luau world 25 1` joacă 25 de minute în circa 2 secunde; `WORLD_LOG=1` scrie fiecare pas. Cifrele de polen și miere sunt inventate, deci arată blocaje și drumuri inutile, nu câștigul real. Nu are ferestrele Robo Bear Challenge.
- Scorching Star la final convertește tot sacul (descrierea din joc), deci în timpul ei nu se mai pleacă la stup. În simulare: drumuri degeaba 9 → 0 la 30 de minute, timp în câmp 72% → 89%, tokenuri +25%, miere +1–3%. Cu Micro-Converter în stea: încă circa 12% miere.
- Încercat și respins: mai puține schimbări de direcție între flăcări și ținte în timpul stelei. Cinci variante, 40 de minute × 8 jocuri: diferențe de 1–2%, adică zgomot.
- Stick Bug în lumea simulată (plus.21): mișcarea bossului e inventată (vine spre jucător, viteza din datele jocului), deci contează doar comparațiile. Intrarea pe margine plus `KeepAway` la 26: timpul în raza lui 15% → 4% la un boss lent, 20% → 13% la unul rapid, lovituri −31% și −10%. Costă 3–10% din timpul petrecut cu el.
- `3.movetofield.luau` verifică acum că punctul de intrare e chiar în câmpul cerut; altfel se putea bloca la marginea dintre două câmpuri.
- Cost de calcul, măsurat pe tot scriptul: în medie 0,08 ms pe cadru pe calculator. Singurul vârf, circa 100 ms, e la pornire.
- Umblat în meniu (plus.22): `lune run tests/boot.luau world 30 1 chaos` schimbă opțiuni, câmpul, Start/Stop și boostul la întâmplare. 24 de jocuri, 3.032 de schimbări pe 567 de opțiuni: nicio eroare, iar după ce totul e pus la loc revine de fiecare dată la 93% din timp în câmp.
- `WORLD_FPS`, `WORLD_SPEED` și `WORLD_STAR=0` schimbă telefonul și stupul din simulare. Între 5 și 20 FPS, Precision rămâne la x9,3–9,6. Fără Scorching Star: 68–75% din timp în câmp, restul e drum la stup și conversie.
- Viteza se măsoară cu vectori nativi, ca în `tests/pathfinding.luau`. Vectorii din `boot.luau` sunt tabele și fac căutarea unui drum să pară de zeci de ori mai lentă: 5–50 ms, față de 1,3 ms în realitate. Indexul punctelor hărții: 46 → 18 ms, mutat la încărcare.
- RBC (plus.23): valoarea unui upgrade se calculează din datele jocului (`RBCUpgrades.BuffMods`), pe nivelul următor și pe Cog cheltuit. Cât polen vine din flăcări, albine sau unealtă și cât contează criticele (0,6 la roșu) sunt estimări, în `TAG_SHARES` și `CRITICAL_SHARES` din `src/features/rbc.luau`. Pentru roșu ies primele: Overfit: Red, Wifi, Respec: Blue/White, Bruteforce; Normalize e la coadă, pentru că anulează criticele.
- În joc, `RBCDisable` oprește în runde: Cool Breeze (Snowflake), Conversion Boost, conversia și capacitatea de câmp. Boostul de câmp, băuturile și Drive-urile merg.
- Limita *Keep* de 5 la Drive-uri vine de la Glitched Drive, care cere câte 5 din fiecare culoare.
- Graficul de miere (plus.24): o bară e media a 5 minute, pentru că mierea vine în rafale, la conversie. Pe Discord e text (30 × 5 caractere), trimis direct la adresa din *Graph Settings* sau, dacă e goală, la cea a webhook-ului.
- *Anonymous Mode* înlocuiește numele jucătorilor din server în orice `TextLabel` din `workspace.Honeycombs` și din `ScreenGui.Alerts`. Structura exactă a plăcuțelor de la stupi nu e în codul clientului, deci e de văzut în joc.
- Primul jurnal lung (29 decembrie, plus.24): 1,6B miere în 10 minute, Precision x1,2, câmpuri schimbate după câteva secunde. Cauza: questurile și drumurile pleacă imediat ce sunt gata, iar un quest mic se termină în secunde. Lumea `busy` (`world 60 1 busy 0`) reproduce asta: 4% din timp în Pepper Patch.
- *Stay In The Field* (plus.25), 6 jocuri × 60 de minute, 0 față de 15 minute: timp în Pepper Patch 4% → 47%, plecări pe oră 6 → 2, questuri 39 → 20, mobi 60 → 37, jucării la fel. 20 de minute dau 51%, dar și mai puține questuri. Toate câmpurile dau la fel de mult polen în simulare, deci mierea de acolo nu arată câștigul.
- Fazele sunt în `errands_core.luau`: *Home* → *Trip* → *Quests* → *Home*. Sarcinile care așteaptă au condiția `"Stay"` și trebuie să fie înaintea lui `guiding` în coadă; `tests/errands.luau` verifică asta.
- Eroarea din `runes` (găsită cu jurnalul pentru plus.29, reparată în plus.30): pe Delta, după o funcție a jocului, firul rămâne cu drepturile unui script de joc și nu mai poate scrie în `CoreGui` („lacking capability Plugin”). `src/core/identity.luau` pune drepturile la loc; `game_module.luau` îl folosește pentru fiecare modul de Beesmas, iar consola, notificările și rândurile din meniu se apără și singure.
- Red 21, versiunea 2 (plus.27): pornește jucăriile fără preț (`CostAmount` lipsă sau 0, citit din joc), Memory Match, Ant Challenge doar cu permise gratis, un RBC pe zi, tură la 20 de minute. Regula „nu consumă obiecte” rămâne, cu o excepție: Glue Dispenser cere un Gumdrop la intrare. Când presetul primește setări noi, crește `VERSION` din `preset_config.luau`; jucătorul e anunțat, fișierul lui nu se schimbă singur.
- În simulare, 4 jocuri × 60 de minute: 81–82% din timp în câmp cu toate jucăriile, față de circa 92% fără ele. O tură durează între 40 de secunde și 4 minute. Pozițiile jucăriilor sunt aproximative.
- Boosterul de câmp nu mai grăbește o tură când *Farm Boosted Field* e oprit: își alege câmpul la noroc, deci rar nimerește Pepper Patch.
- Red 21, versiunea 3 (plus.28), cerință a utilizatorului: **nu consumă obiecte la farm, doar la boost și la convertit în boost**. Tot ce consumă e în `src/utils/constants/spending.luau`; o opțiune nouă care consumă ceva trebuie adăugată acolo. Presetul le scrie pe toate ca oprite, pentru că altfel rămâneau din configul folosit înainte. Lumea simulată pică dacă se folosește ceva fără boost.
- Excepții: Glue Dispenser cere un Gumdrop la intrare, iar Ant Challenge și RBC folosesc permisele, toate cerute explicit.

- Combourile din ghiduri (plus.29): albinele vin din 6 capturi ale utilizatorului și din rezultate de căutare, locurile din capturi. Ghidurile scriu albinele coloană cu coloană, de jos în sus, iar ordinea asta se potrivește cu toate cele 7 poze. Nivelul cerut nu apare nicăieri, deci scriptul nu îl poate verifica înainte. Jocul trimite forma fiecărui combo nedescoperit fără albine, iar scriptul construiește doar o formă care există acolo. Asta nu dovedește albinele.
- *Red Team Go!*, *Fervent Wish* și *Hot Shot* rămân doar sfaturi: nu există o poză a formei.
- Lob-urile (plus.29): evenimentul `Lob` nu are nume, doar poza și culoarea. Bombele au toate aceeași poză, culoarea le deosebește. Traiectoria se calculează cu modulul `LobPath` al jocului. După 5 lob-uri la rând care au căzut lângă jucător fără să fie prinse, le lasă 60 de secunde, pentru cazul în care ale altora nu se pot prinde.
- Anomaliile (plus.29): starea lor e în `workspace.Happenings`, în atribute (`Need`, `Meter`, `State`, `Good`, `Pos`, `Radius`). Ce arie numără serverul la un Bramble nu se vede în client; scriptul stă la cel mult 10–20 de studs de mijloc, după mărimea lui.
- Rune Shards (plus.29): jocul întreabă cu `QuestionBox`. Scriptul răspunde „da” o singură dată, doar cât așteaptă anomalia și doar la o întrebare despre rune sau anomalii.
- Runele (plus.29): dacă `debug.getupvalues` nu merge, lista vine din evenimentul `RuneOwnEvent`. O rună care nu se poate citi nu le mai ascunde pe celelalte.
- Red 21, versiunea 4 (plus.29): runele și anomalia din Rose Field sunt pornite, pentru că nu costă nimic. Pleacă din Pepper Patch circa 3 minute la fiecare anomalie de acolo, și la cele pornite de alții.

## Ce urmează

1. Precision x1,8–2,6 în joc, deși circa 45% din ținte sunt atinse. În simulare iese la fel cu ținte la 40 de studs și viteza 24–34, dar nu cu 26 de studs. Alte ponderi pentru grupuri (4, 10) și o rază mai mare (3) nu au ajutat, iar *Stand In Mark* nu schimbă nimic. Trebuie rândul `Precise: all 3 targets …` din joc.
2. *Tunnel Bear* nu a fost atins de pe Mountain Top; consola scrie acum unde s-a oprit.
3. Restul din `src/utils/constants/unfinished.luau`: panoul web (cere un server), *Auto Delete Beequips* (șterge definitiv, deci abia după confirmare), *Stop Farming Degraded Loot* (codul clientului nu arată când scade prada).
4. De confirmat în joc cumpărarea de Treats: scriptul merge la Treat Shop, dar nu se vede în cod ce verifică serverul.
5. Anomalia Bamboo cere sărituri pe lăstari pentru tokenul de sus; acum scriptul doar îi crește. Valurile Bramble, care opresc jucătorul o clipă, nu sunt ocolite.
