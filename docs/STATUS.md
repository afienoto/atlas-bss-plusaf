# Stadiul proiectului

Ultima actualizare: 2 ianuarie 2027, versiunea `v2.15.0`.

Versiunea 2 pornește de la zero pe Atlas din 1 ianuarie 2027 (`b1263aa`), cu părțile Plus în `src/plus`. Versiunea dinainte, `v1.3.0-plus.30`, e pe ramura `plus-30` și are loadstring propriu (README).

Din 31 decembrie 2026 există și [instrumente de diagnostic offline](OFFLINE.md) pentru înregistrări, profiluri și jurnale. Verificările lor sunt separate de cele din joc.

## Ce este verificat

| Verificare | Rezultat |
|---|---|
| Build, sintaxă, compilare cu Luau 0.600, 0.650 și 0.700 | trece |
| Toate testele din `tests/`, și într-o copie curată | trec |
| `tests/boot.luau`: tot scriptul pornit într-un joc fals, cu toate opțiunile, butoanele și taskurile rulate; și pe un executor aproape fără funcții (`weak`) | nicio eroare |
| `tests/options.luau`: fiecare opțiune din meniu face ceva | 641 de opțiuni |
| Lumea simulată, 52 de partide noi: stup roșu, toate boosturile, haos în meniu, questuri, anomalii | nicio eroare |
| Red Farm și Red 21, partide de 60 de minute cu questuri și mobi | 94% și 72% din timp în câmpul propriu |
| Cele 7 combouri din ghiduri, verificate cu modulul `HiveCombos` al jocului | active la 420 din 420 de stupi |

### v2.15.0: simularea ca raportul real, ținte și nuci

**Simularea.** O greșeală făcea jocul simulat prea ușor: un Token Link care aduna mai multe tokenuri Target Practice aducea un singur grup de ținte. În joc, fiecare token aduce trei ținte, deci grupurile vin și câte două-trei deodată. Setări noi: `WORLD_SERVER` (cât de des se uită serverul unde e jucătorul), `WORLD_GROW` (cât crește steaua lângă o flacără), `WORLD_PRACTICE` și `WORLD_TOKENS`.

Raportul nu spune care e cauza, așa că am folosit patru lumi care seamănă cu el:

| | ținte | grupuri | stele | nuci | stea | Precision |
|---|---|---|---|---|---|---|
| Raportul (v2.13.0) | 41% | 23% | 30% | 21% | 173 | 8,9 |
| A: stup plin, serverul se uită la 0,17 s | 53% | 21% | 37% | 33% | 184 | 5,9 |
| B: tokenuri mai rare, serverul la 0,2 s | 50% | 16% | 38% | 35% | 176 | 3,9 |
| C: viteză reală mai mică, rază mai mică | 50% | 18% | 34% | 31% | 194 | 4,3 |
| D: multe grupuri deodată | 59% | 27% | 37% | 32% | 192 | 7,5 |

Nu s-a ajuns la abaterea de cel mult 5 puncte din plan: țintele sunt tot cu 9–18 puncte peste raport. Raportul făcut cu v2.14.0 sau mai nou spune de ce se ratează fiecare țintă și alege lumea potrivită.

**Ce s-a păstrat** (24 de partide de 14 minute în fiecare lume):

| | A | B | C | D |
|---|---|---|---|---|
| Scor înainte | 58,0 ± 1,2 | 30,0 ± 0,6 | 49,3 ± 1,1 | 50,1 ± 1,7 |
| Scor acum | 60,5 ± 1,0 | 31,0 ± 0,7 | 51,9 ± 0,8 | 52,7 ± 1,1 |
| Precision | 5,9 → 6,3 | 3,9 → 4,4 | 4,3 → 4,5 | 7,5 → 8,0 |

- **Statul pe ținte** (`NewConfirm` din `red_core.luau`): cu 0,03 s mai mult după fiecare țintă nevăzută de server, cu 0,006 s mai puțin după una văzută, cel mult 0,15 s. Un timp fix era mai rău în cel puțin o lume.
- **Nuci**: valoarea 3 → 1,5 cât sacul nu e plin. Cu sacul plin rămâne 6.

**Încercat și scos:** ținte mai valoroase (chiar și de zece ori: 54–68% ținte, dar același scor), flăcări mai valoroase în stea (steaua 173–210, scorul la fel), tokenuri Boost mai valoroase înainte de stea, tragerea albinei la 0,3 s înainte de sfârșit în loc de 0,2 (scor la fel, mai puține grupuri).

### v2.14.0: Stick Bug pornește și boosturile făcute de jucător

După primul raport din jocul real (v2.13.0, stup roșu, 30 de minute, 0 erori).

- **Stick Bug nu pornea**: taskul lui era înaintea lui `errands`. Dacă pe drum nu era nimic altceva de făcut, drumul începea și se termina în aceeași trecere, iar el nu era întrebat niciodată. Acum `stick_start` vine imediat după `errands`. Testul (`tests/parts/world_stick.luau`) pică pe codul vechi.
- **Boost Watch** (`boost_mode.luau`, nivelul `Watch`): pornește când câmpul are cel puțin 2 trepte, din orice sursă, și se oprește la 3 secunde după ce boostul se termină. Folosește doar ce merge tot timpul (Star Saw, Jelly Beans, Snowflakes, Micro-Converter, plus Gumdrops, nuci și nori dacă sunt pornite). Limitele se numără din nou la fiecare 15 minute. Zaruri, Glitter și băuturi: niciodată singur (*Keep It Going With Glitter* e oprit).
- **Star Saw**: în joc, fiecare al treilea Stinger e dat înapoi și aduce ferăstrăul pentru 30 de secunde. Deci unul la 10 secunde îl ține pornit și costă 60 la 15 minute. Înainte mergea doar în stele, doar la Max.
- **Get Ready To Boost** (nivelul `Ready`): Mondo, Honeyday Candles, Honey Wreath, Onett's Lid Art, booster, sac gol, Precision x10, apoi anunță. Nu consumă nimic.
- **Istoric** (`boost_history.luau`): ultimele 10 boosturi în `atlas/_boosts.json`.
- **Raport**: de ce s-au ratat țintele (`target_watch_core.luau`), viteza reală, tokenuri pe minut, flăcări în stele, stupul și sfaturile Hive Maker.
- **Red Boost, versiunea 2**: Boost Watch pornit, iar între boosturi Mondo, Vicious zilnic și Stick Bug.

| Verificare | Rezultat |
|---|---|
| Boost de 7 minute făcut de jucător, fără niciun buton | Star Saw 95% din timp, 28 de Stingere, 100% în câmp, nimic folosit după |
| Cu 15 Stingere de folosit | toate, în stele, 50% din timp |
| Boost Watch oprit, Auto Materials cu *Only While My Field Is Boosted* | obiecte doar în boost |
| Get Ready, 4 partide | Precision x10 în toate, după 4–6 minute |
| Get Ready cu Mondo | învins, apoi jucăriile |

**De aflat din următorul raport:** de ce se ratează țintele în jocul real (41% prinse, în simulare 62–68%) și cât crește steaua. Ele sunt pentru v2.15.0.

### v2.13.0: beequip-uri și mutații

Pagina *Hive > Beequips*.

- **Cât valorează** (`beequips.luau`, `beequips_core.luau`): bonusurile vin din `GenerateModifiers`, funcția jocului, deci din beequip-ul real, cu ceara lui. Bonusurile pentru stup sunt punctate ca la combouri, tokenurile (Honey Mark, Melody, Token Link) după ce cer ghidurile. Greutățile sunt estimate și servesc doar la ordonare.
- **Unde se pun**: pe albinele din ghid, apoi pe cele non-mythic din țintă; albinele pe care Hive Maker le-ar schimba sunt ultimele. Cerințele le spune `CheckReqs` al jocului.
- **Cum se mută**: `Unequip`, `Store`, `MoveToCase`, `Equip`, fiecare verificat prin ce răspunde serverul la `RetrievePlayerStat`. Ce era purtat e salvat în `atlas/_beequips.json`, iar *Put Back What I Had* îl readuce. Totul e gratuit.
- **Mutații** (`Mutations` din `hive_maker_core.luau`, `Mutate` din `auto_jelly.luau`): un Neonberry, apoi Bitterberry cu număr exact cerut serverului. Doar din buton. Șansele pe feluri vin din `BaseChance`: Attack 21,6%, Movespeed, Ability Rate și Critical Chance câte 1,7%, deci o mutație anume de mers ia cam 5.800 de Bitterberry.

| Verificare | Rezultat |
|---|---|
| Alegerea față de toate variantele posibile, 400 de cazuri mici | 99,8% din cel mai bun |
| Modulele adevărate ale jocului, 14 jucători cu 20 de beequip-uri (local) | toate puse, 0 pași rămași, puse la loc identic |
| Ordinea pentru un stup roșu, cu beequip-uri făcute de codul jocului (local) | Camphor Lip Balm, Kazoo, Horn Ornament, Paper Angel, Poinsettia sus, ca în ghiduri |
| Partide cap-coadă cu un server fals care refuză mutările nepermise | nicio mutare refuzată |

### v2.12.0: Auto Hive Maker și Auto Combo Maker

Pagina *Hive > Hive Maker* recomandă ce albină să fie schimbată în care și o poate face, din buton sau singură. Oprit în toate configurile (`spending.luau`).

- **Cum schimbă** (`auto_jelly.luau`): folosește Auto-Jelly al jocului. Salvează setările jucătorului, cere albinele care lipsesc, întreabă modulul `AutoJellyTools` al jocului dacă s-ar opri la ele, pornește cu un singur jeleu și oprește serverul la limită. Setările sunt puse la loc și după o eroare, iar după un joc închis la mijloc din `atlas/_auto_jelly.json`.
- **Ce alege** (`hive_maker_core.luau`): întâi jeleuri și ouă de un singur fel, apoi ouă mythic (oprite implicit), apoi Royal Jelly pentru toate albinele care lipsesc deodată. O albină e dată la schimb doar dacă jeleurile permise ajung în cel puțin 80% din cazuri.
- **Ce nu atinge**: mythic, event, albinele din țintă și cele dintr-un combo activ, niciodată. Gifted, mutate și cu beequip doar dacă e oprită protecția, iar ultima gifted de un fel rămâne oricum.
- **Combouri** (`NextCombo`): dacă niciun combo bun nu se poate construi cu albinele de acum, face albinele care lipsesc celui mai bun și apoi îl construiește.

| Verificare | Rezultat |
|---|---|
| Jeleuri calculate față de un joc care aruncă zarurile | 267 și 254 pentru un Carpenter, 938 și 920 pentru 11 albine |
| Setările trimise, în modulul `AutoJellyTools` adevărat (local) | se oprește exact la albinele cerute și la mythic |
| Combouri făcute prin schimbat albine, în modulul `HiveCombos` adevărat (local) | 82 din 82 active, 80 de jeleuri pe albină |
| Partide cap-coadă cu un server fals (`tests/parts/world_maker.luau`) | limitele și protecțiile țin, setările revin |

Greșeli găsite pe drum: a doua schimbare pentru un combo putea lua albina făcută cu o clipă înainte; butoanele *Build This Combo* și *Build This Layout* așteptau drumul următor, până la 30 de minute.

**Nu se știe din fișiere:** cât de repede aruncă serverul și cât de repede se oprește. De aceea limita pe albină e „cam”, cu o rezervă de 0,4 secunde.

### v2.11.0: Gumdrops, nuci și Cloud Vials în Boost Mode

Toate trei sunt oprite implicit și în configurile gata făcute. Regulile sunt în `Streams` din `boost_core.luau`, iar lumea simulată le joacă cu `WORLD_BAG` (`tests/parts/world_boost.luau`).

Cât de repede se umple sacul vine din consola utilizatorului: la farm normal era plin 0–1% din timp, fiindcă îl golesc stelele (`WORLD_BAG=2500`). Celelalte valori sunt pentru un stup la care se umple mai repede.

| Boost de 15 minute, *Red Boost* | înainte | acum |
|---|---|---|
| Ținte prinse cu 10 Cloud Vials | 65% | 79% |
| Scor în câmp cu 10 Cloud Vials | 47,4 ± 1,9 | 52,9 ± 0,9 |
| Polen păstrat, sac mic (`WORLD_BAG=400`) | 64% | 69%, cu nuci 74% |
| Polen păstrat, sac mediu (`WORLD_BAG=900`) | 85% | 88%, cu nuci tot 88% |

- **Nori**: erau o țintă cu valoarea 4, deci caracterul alerga după ei. Sub nor stătea la fel de mult (13%) și când nu-i urmărea deloc. Acum valoarea e 0,3: aleg doar între două drumuri la fel de bune. Se vede și la norii altora, pentru că *Farm Under Clouds* e pornit implicit.
- **Sac plin în stea**: se aștepta 6 secunde fără creștere până la Micro-Converter, acum 2,5. Afară din stea au rămas 6.
- **Nuci**: regula Atlas „după o nucă nu se convertește 10 secunde” bloca și Micro-Converter-ul, deci cu nuci pornite sacul stătea plin mai mult (20% față de 14%). În Boost Mode nu se mai aplică.
- **Gumdrops**: puține sunt păstrate pentru stele, peste 180 la un boost de 15 minute sunt puse și între ele. Câștigul (x1,06 cu 150, x1,13 cu 400) e o estimare: 40% miere în plus pe florile acoperite vine de la jucători, iar cât stă goo și cât acoperă nu e în fișierele jocului.

**Nu se știe din fișiere:** cât de mare e un nor, cât convertește exact o nucă folosită din inventar și unde cade. Codul lor e pe server.

### v2.10.0: peșteri, Gummy Invasion și fulgi în Boost Mode

| Lovituri pe minut, cel mai bun și cel mai rău din cele trei feluri de atac | înainte | acum |
|---|---|---|
| King Beetle (`tests/arena.luau`, punctele reale ale peșterii) | 5,8–8,7 | 0–0,7 |
| Gummy Invasion, 10 minute | 4,0–9,7, 13 morți | 0,3, nicio moarte |

- **Peșteri**: drumul se alegea la 0,2 secunde, dar caracterul primea doar primul punct, la 7 studs, și stătea pe loc până la următoarea alegere. Acum merge pe tot drumul, iar fiecare drum e jucat înainte cu saltul boss-ului (`Judge` din `dodge_core.luau`). Tunelul lui Tunnel Bear are 119 studs și un singur capăt, iar el lovește tot ce e la 15 studs, fără să țintească (`TargetingDistance = 0`). Nu se poate fugi la nesfârșit: albinele au cel mult 17 secunde, și acum le au pe toate (înainte 16). Ambele sunt jucate și cap-coadă, de la drum la pradă.
- **Snowflakes** (`boost_core.luau`): fiecare prelungește *Cool Breeze* cu 10 secunde, până la 15 minute. La maxim dă +25% la polenul strâns de albine și de unealtă, +5% miere pe polen și un sac de 1,25 ori mai mare. Calculat cu formulele jocului, un boost de 15 minute dă cu 19% mai mult cu 130 de fulgi. Doar la Medium și Max, doar de Beesmas, 100 rămân mereu.

**Încercat și scos, fiindcă nu a adus nimic măsurabil:** tokenuri de atac (Rage) mai valoroase în lupte (atac x3,04 față de x2,97), și începerea farmului de la marginea câmpului (RBC 73 față de 70 de runde, Red 21 scor 36,6 față de 36,4).

### v2.9.1: raza reală a fiecărui mob

**Greșeală în v2.8.0 și v2.9.0:** toți mobii erau ocoliți la 6,5 studs. În fișierele jocului fiecare are `AttackRadius`, și după toate semnele asta e distanța la care lovește saltul: 4,5 la furnici, 10 la Ladybug, 15 la Stick Bug, 16 la Mondo Chick, 25 la Coconut Crab. Semnele: Tunnel Bear aproape nu sare (`LungePower = 5`) și tot lovește de la 15, iar Crab începe atacul abia la 16 studs și are raza 25. La Mondo și Stick Bug v2.9.0 te putea lăsa prea aproape. Tabelele de mai jos pentru v2.8.0 și v2.9.0 sunt măsurate cu raza greșită.

Ce spune jocul despre un atac: mobul începe de la `TargetingDistance`, se uită la tine `AimingPeriod` secunde, atacă după `AttackDelay`, sare cu `LungePower` și se întoarce după `LungeBackDelay`. Codul care le folosește e pe server, deci ferirea ține pentru toate cele trei feluri posibile (`WORLD_AI`): sare când termină de țintit, sare la sfârșit spre tine, sau sare la sfârșit spre locul unde erai.

Partide de 13 minute, lovituri pe minut, cel mai bun și cel mai rău dintre cele trei feluri:

| | *Dodge Attacks* oprit | v2.9.1 |
|---|---|---|
| Mondo Chick | 3,2–3,8 | 0–0,5 |
| Stick Bug | 4,1–9,7 | 0,1–1,1 |
| Stump Snail | 5,1–9,1 | 0,1–1,6 |
| Coconut Crab | 8,0–15,7 | 1,5–3,5 |
| Patru mobi care te urmăresc | 5,3–13,6 | 0,7–5,8 |
| Ant Challenge | 1,9–9,6 | 0–0,2 |

Tokenurile: mai multe la Mondo, Stick Bug și Crab, la fel la mobi și Snail, cu 10% mai puține la furnici.

### v2.9.0: ferirea și la boși, mai ieftină

Mondo Chick, Stump Snail, Coconut Crab și Windy Bee erau ținuți la distanță (25–40 de studs), deci o parte din câmp nu se farma. Acum se farmează tot câmpul și se evită doar salturile, atingerea lui Windy Bee și nucile Crabului, care rănesc abia când ating solul. Aceleași partide, cu *Dodge Attacks* oprit și pornit:

| | lovituri pe minut | tokenuri pe minut |
|---|---|---|
| Mondo Chick | 2,6 → 0,2 | 65 → 97 |
| Stump Snail | 2,6 → 0,2 | 95 → 103 |
| Coconut Crab | 3,3 → 0,5 | 66 → 91 |
| Windy Bee, 12 lupte | 14 → 3 în total | la fel |
| Roboții din Robo Bear | 9,5 → 8,1 față de v2.8.0 | la fel |

- **Viteză**: ce e comun tuturor locurilor încercate se calculează o singură dată, iar căutarea e întâi rară, apoi fină în jurul celui mai bun loc. 0,72 → 0,27 ms de fiecare dată aici, cel mult 0,8 ms (înainte 2,4).
- **Dacă jocul se poartă altfel** (`WORLD_ODD`): viteza mobilor lipsește, „țintește” e mereu pornit sau niciodată, luminile spun doar unde sunt, sau spun asta de 4 ori pe secundă. În toate, loviturile rămân sub cele din v2.7.0: cel mult 1,2 pe minut la mobi și 8 s pe minut în lumina roșie.
- **Farmul obișnuit**: 4 partide de 40 de minute cu *Red 21* și *Red Farm* față de v2.7.0: același timp în câmp, scor 42–56 → 44–61.
- King Beetle și Tunnel Bear nu sunt într-un câmp și rămân cu lupta lor din `arena.luau`.

### v2.8.0: ferirea de atacuri

`src/plus/dodge.luau` se uită de 10 ori pe secundă la tot ce poate lovi și joacă înainte 1,6 secunde: unde va fi atacul, unde va fi caracterul. Dacă drumul de acum duce într-o lovitură, oprește mersul și alege cel mai bun loc din câmp (`dodge_core.luau`). Opțiunea: *Combat > Dodge Attacks*. Oprită, rămâne purtarea din v2.7.0.

Ce știe despre fiecare atac, din codul jocului:

| Atac | De unde se știe dinainte |
|---|---|
| Luminile roșii din Sunflower (`beams_core.luau`) | atributele fiecărei lumini: `RagePath` (pe unde va fugi), `PulseAt` (când trage), `Chase` (pe cine urmărește), `Dark`; lumina bună care se schimbă arde abia după 1,5 s |
| Saltul unui mob, și la Stick Bug și furnici (`mob_dangers.luau`) | `LookAt` arată că țintește, `AttackDelay` cât mai e până sare, `LungePower` cât de repede |
| Cogmowers, Cogturrets, Mechsquitos | lista de roboți spune unde merg; efectele `CogSawProjectile` și `MechsquitoShot` spun unde și când cad |
| Florile aprinse din Ant Field, valul de spini de la Brambles | locul, respectiv `Start`, `Speed` și `Dist` |

Jucat cu scriptul întreg în lumea simulată (`WORLD_FIGHT`), condiții de telefon, aceleași partide cu opțiunea oprită și pornită:

| | oprită | pornită |
|---|---|---|
| Sunflower, secunde în lumină roșie pe minut | 22–28 | 3,3–4,6 |
| Sunflower, morți în trei anomalii | 13–16 | 0 |
| Sunflower, nivel atins | 5–7 | 6–7 |
| Stick Bug, lovituri pe minut | 1,7–2,9 | 0,1–0,5 |
| Robo Bear, lovituri pe minut | 41–47 | 7–15 |
| Robo Bear, runde terminate în 4 partide de 14 minute | 13 | 22 |
| Mobi care te urmăresc în farm, lovituri pe minut | 1,3–3,8 | 0,2–1,0 |
| Ant Challenge, lovituri pe minut | 0,4–4,0 | 0–2,1 |

Tokenurile adunate rămân la fel sau cresc puțin. În Sunflower stă doar 35–46% din timp în lumina bună, fiindcă iese des din calea celor roșii; fără ferire stătea mai mult, dar murea.

**Ce e inventat în simulare:** cât de des te urmărește o lumină, cât rău face, cât de repede ies furnicile și cum își aleg roboții ținta. Serverul hotărăște asta și nu se vede în codul jocului. Vitezele, razele și întârzierile sunt din joc. Ce face sigur: se ferește de ce vede. Cât de des lovește totuși, spune raportul din joc: rândul `Got out of the way of …`.

La Bamboo nu am găsit niciun atac în codul jocului.

### v2.7.0: module jucate cap-coadă și Atlas până la #267

- **Pradă**: `Loot(câmp, așteptare, limită)` primea timpii inversați la Mondo Chick, Stick Bug și boșii din câmpuri, deci căuta 4 secunde.
- **Planters** (`features/planters/nectar.luau`): înainte umplea nectarele strict în ordinea priorității, și cu planters fără bonus acolo. Acum alege perechea care aduce cel mai mult: bonus × creștere × prioritate × cât loc mai e până la 24 de ore. Simulat 6 zile, cu planterele de mijloc (Candy, Red și Blue Clay, Tacky, Pesticide):

| Ore de nectar, în medie | înainte | acum |
|---|---|---|
| Invigorating | 17,8 | 20,3 |
| Refreshing | 16,8 | 20,5 |
| Satisfying | 13,5 | 18,5 |
| Motivating | 0,9 | 9,2 |

  Creșterea și bonusurile sunt din joc. Cât „obosește” câmpul după o recoltă e o estimare; cu trei estimări diferite ordinea variantelor rămâne aceeași.
- **Primul drum** vine la 3 minute după pornire, nu după tot timpul de stat în câmp (la Red Farm: 45 de minute fără planters).
- **Atlas #267**: luate interfața aliniată, traseul nou după tun, câmpul ales refăcut după boss. Ce am lăsat deoparte și de ce: [UPSTREAM.md](UPSTREAM.md).

### v2.6.0: stup roșu meta și combouri pentru tot stupul

- **Rețete** (`src/plus/constants/combo_recipes.luau`): toate cele 204 combouri, cu locul fiecărei albine. Vin din două liste ale jucătorilor (hivecombos.org și bssmeta.org, decembrie 2026), comparate automat: aceleași albine și aceleași locuri la toate. Testul le caută și într-un stup publicat cu 15 combouri și le găsește pe toate 15. Jocul spune forma combourilor nedescoperite, deci una greșită e lăsată deoparte.
- **Valoarea** (`combo_text.luau`, `combo_value.luau`): cuvintele unei rețete devin bonusuri ca în joc. Ce nu are număr (*Inferno lobs Rage*) primește o estimare, în ordinea în care le-au notat jucătorii. E bună pentru ordine, nu ca procent de miere.
- **Tot stupul** (`layout_core.luau`): căutare prin așezări, cu limită de mutări. 40 ms pe calculator, împărțită pe cadre. Din albinele stupului publicat, amestecate, găsește cel puțin 12 din 15 combouri. Mutările din 20 de stupuri au trecut toate de regulile din `SlotSwapper` al jocului.
- **Ținte** (`hive_goals.luau`, `hive_goal_core.luau`): *Red Meta*, *Red Endgame*, *Red Robo Bear*, *Blue Meta* și *White Meta* sunt din ghiduri. *Red Combos* este al nostru: o căutare după albinele care lasă cele mai multe combouri roșii recomandate să meargă împreună. Stupul din ghid poate ține doar 2 combouri; cu 8 albine schimbate ține 8. Nimeni nu a măsurat mierea.
- **Nu face singur**: nu clocește, nu dă jeleu și nu hrănește albine. Mută albine doar la apăsarea butonului sau cu *Auto Build Combos*.
- **Neverificat în jocul real**: construirea unui stup întreg și nivelul cerut de combourile nedescoperite, pe care listele nu îl spun.

### v2.5.1: configurile gata făcute

Raportat din joc: *Red Farm* nu se încarcă. În jocul fals butonul mergea, dar numai dacă nu exista deja un fișier cu acel nume. Cu unul gol, tăiat la jumătate sau dintr-o versiune mai veche, încărca setările lui sau dădea eroare. Acum configul se face din nou, cel vechi rămâne ca `<nume> before`, iar rezultatul se compară opțiune cu opțiune și apare în consolă. *Red Farm* și *Red 21* pornesc singure și data viitoare; înainte țineau doar până la ieșire.

### v2.5.0: două configuri și lupte jucate cap-coadă

Câte 4 partide de o oră, condiții de telefon, cu questuri și mobi:

| | Red 21 în v2.3.1 | Red 21 | Red Farm |
|---|---|---|---|
| Scor | 36,3 | 48,3 | 59,2 |
| Timp în câmpul propriu | 71% | 72% | 94% |
| Questuri | 9,8 | 12,0 | 0 |
| Mobi | 12,5 | 9,5 | 0 |

*Precise Marks* sunt oprite pentru stup roșu: cu efectul lor din joc pus în simulare, scorul e 53,4 cu ele și 59,7 fără.

**Ce module sunt jucate cap-coadă în lumea simulată:**

| Modul | Rezultat |
|---|---|
| Windy Bee (`WORLD_BOSS`), 5 lupte | lovituri 48 → 2–8, morți 16 → 1–2 |
| Vicious Bee (`WORLD_VICIOUS`), 270 de țepi | lovit de 0,6% (v2.3.1: 1,1%), 93% din timp aproape de el (79%) |
| Trei mobi care urmăresc jucătorul (`WORLD_MOBS`), 6 minute | 9–13 lovituri (41–69), 61–76 de tokenuri pe minut (56–69) |
| Puffshrooms (`WORLD_PUFF`) | 97–99% din timp lângă ciupercă (70%) |
| Boost Mode cu nuci și stele, Easy, Medium, Max | 100% din boost în câmp |
| Planters, pe drumuri (`WORLD_PLANTERS`) și zile întregi (`tests/planters.luau`) | niciunul refuzat sau pierdut; nectar mai jos |
| Prada de la Mondo Chick și Sprouts (`WORLD_LOOT`) | 100% adunată (Mondo înainte: 65%) |
| Balonul de la stup (`WORLD_BALLOON`) | binecuvântare 96% din timp, niciodată lăsat la jumătate |
| Memory Match (`tests/memory_match.luau`), 1.000 de jocuri | toate jucate până la capăt |
| Ant Challenge, Stick Bug, roboții din Robo Bear, Sunflower, Gummy Invasion, King Beetle, Tunnel Bear, mobi care sar (`WORLD_FIGHT`) | tabelele din v2.9.1 și v2.10.0 |
| Robo Bear Challenge, anomalii, questuri, toys, lob-uri, stele, nuci | vezi secțiunile de mai jos |

La Windy Bee erau două greșeli vechi. Când ajungea peste caracter, direcția de fugă se schimba la fiecare cadru și caracterul stătea pe loc. Iar după două morți, sau în Boost Mode, scriptul farma lângă el fără să-l mai evite.

**Drumurile (etapa 4 din plan) nu s-au schimbat.** Măsurat pe harta scriptului: îndreptate în limita a 7 studs ar fi cu 0,9% mai scurte, adică 0,1% din timp, cu risc de blocaj la gropi și ziduri.

### v2.4.0: un singur plan pentru tot ce se adună

Până acum 15 taskuri alegeau fiecare pentru el și se întrerupeau. Acum `farm_things.luau` adună tot ce merită din câmp, cu valoarea în „secunde de farm” și fereastra de timp, `plan_core.luau` caută drumul cel mai bun (6 pași înainte), iar `farm_plan.luau` merge pe el. Taskurile vechi au rămas pentru ce rămâne după un toy sau o luptă.

Valorile vin din descrierile din joc, citite din codul lui:

- Majoritatea tokenurilor stau 4 secunde. Valoarea lor (`token_value_core.luau`) depinde de ce buff-uri sunt active.
- Trei ținte atinse adună toate tokenurile din câmp și dau o treaptă de Precision. O țintă ratată lasă un Red Boost, deci una singură nu merită un drum lung.
- Cine stă pe o țintă exact când trage albina adună iar toate tokenurile.

Lumea simulată are pentru asta un mod nou, `WORLD_REAL=1`: tokenurile a 50 de albine cu duratele din joc, ținte doar din *Target Practice*, stea din 30 de tokenuri Boost și un **scor**, adică polenul tuturor efectelor la un loc. Scorul e un model, nu miere reală. Contează doar comparația.

Câte 32 de partide de 9 minute, condiții de telefon, viteză 30:

| | v2.3.1 | v2.4.0 |
|---|---|---|
| Scor | 35,4 | 46,0 |
| Tokenuri adunate | 681 | 830 |
| Grupuri de ținte complete | 8,4 | 9,9 |
| Precision, în medie | x1,4 | x1,7 |
| Stele prinse | 26% | 30% |
| Cadre pe loc, în câmp | 14,9% | 5,6% |
| Combo Coconuts prinse | 65 | 48 |
| Ținte atinse, una câte una | 54% | 43% |

La viteză 40: scor 44,0 → 52,8, Precision x5,8 → x6,3. Calculul costă mai mult: 0,05 → 0,13 ms pe cadru aici. Se face de cel mult 7 ori pe secundă, iar pe un telefon de 5–8 ori mai lent durează câteva milisecunde de fiecare dată. Dacă raportul arată mai puține FPS decât înainte, `WIDTH` din `plan_core.luau` e primul lucru de micșorat.

### v2.3.1: nuci de cocos, obiecte pentru questuri, stat pe loc

Raportul din joc pe v2.2.0 spunea „se blochează la boosturi când ia coconut”. Lumea simulată nu avea nuci. Acum are (`WORLD_COCONUTS`, `WORLD_COMBO`), la fel și X-Flame. Blocajul s-a reprodus: la un Combo Coconut caracterul stătea la 8 studs de mijloc până la 4 secunde, în afara cercului albastru, și comboul se termina după prima nucă.

Câte 24 de partide de 9 minute, în condiții de telefon, cu un Combo Coconut la 90 de secunde:

| | v2.3.0 | v2.3.1 |
|---|---|---|
| Timp stat pe loc peste o secundă | 6,4% | 0,5% |
| Cea mai lungă oprire | 4,3 s | 1,9 s |
| Combo Coconuts prinse într-o partidă | 9 | 57 |
| Cel mai lung șir | 3,7 | 17,6 |
| Nuci obișnuite prinse | 21% | 33% |
| Precision, în medie | x2,3 | x1,9 |

Precision scade cât ține un combo, fiindcă personajul aleargă după nuci. Fără centura de cocos rămâne la fel (x2,4 și x2,3).

- `quest_items`: un Gumdrop se consuma oriunde. Acum doar în câmpul farmat, după 3 secunde acolo. În lumea cu questuri: 155 în câmp, 0 în altă parte.
- Stick Bug: *Hide Decorations* ștergea folderul `JumpGames`, adică treptele de pe ciupercă. Rămân pe loc. Dacă urcarea tot nu merge, consola spune la ce săritură s-a oprit.
- Consola scrie „Stood still for …” la fiecare oprire de peste 2 secunde în câmp, iar raportul le adună pe cauze.

### v2.3.0: scriptul comparat cu jocul

După bug-ul RBC, tot ce folosește scriptul a fost comparat cu codul decompilat al jocului (local, `bss/` nu e în repo):

- Evenimentele trimise și ascultate, cu argumentele lor: toate există în joc și au aceeași formă.
- Nume de buff-uri, obiecte, jucării, NPC-i, ferestre și module: niciunul necunoscut.
- 657 de questuri reale, 3376 de sarcini, date cititorului din `src/features/quests.luau`: nicio eroare în afară de una din lipsa datelor jucătorului. Cu toate opțiunile pornite face ceva pentru 2961 de sarcini (88%).
- Dialogurile: cu un *Present* în inventar, NPC-ii oferă întâi cadoul, iar `claim_quests` nu mai vedea questul. La Gummy Bear apăsa „Return to your hive”. Ambele reparate și testate.

Lumea simulată are acum teren: jucătorul cade de pe platforme (`WORLD_FALL=0` pentru varianta veche). Așa se pot măsura drumurile, 12 partide:

| | v2.2.0 | v2.3.0 |
|---|---|---|
| Un drum la 16 jucării | 357 s | 278 s |
| Timp în câmpul propriu, cu questuri | 62% | 65% |

Ordinea (`tour_core.luau`) e cu cel mult 4,4% mai lungă decât cea mai bună posibilă, pe 60 de drumuri cu 6 opriri.

### v2.2.0: RBC, mers, questuri

**RBC nu a mers deloc în v2.0.0–v2.1.0.** Două bucăți din plus.30 s-au pierdut la trecerea pe Atlas nou: cea care răspunde la meniuri (`rbc_menus.luau`) și cea care alege butonul în dialogul cu Robo Bear, unde scriptul apăsa *Cancel*. Testele nu le vedeau. Acum:

- `tests/parts/rbc.luau` e un server RBC inventat: dialog, quest, două albine, upgrade-uri, runde de 5 minute, Cogmowers. Cu oricare dintre cele două bucăți lipsă face 0 runde.
- `tests/wiring.luau` pică dacă o funcție din `src/plus` nu e chemată de nimeni sau o etichetă din meniu nu e completată.

16 partide de câte o oră. Creșterea dificultății și calitatea câmpurilor sunt inventate, deci contează doar comparația:

| | fără plan | cu plan (`rbc_plan.luau`) |
|---|---|---|
| Runde pe oră | 21,4 | 25,6 |
| Cea mai bună rundă | 11,8 | 13,8 |
| Secunde pe rundă | 114 | 94 |

Blocarea upgrade-urilor: 20,1 → 21,2 runde pe oră. Golden Cogmower merită drumul (fără el: 24,4).

Mersul, 12 partide în condiții de telefon, viteză 30:

| | v2.1.0 | v2.2.0 |
|---|---|---|
| Cadre pe loc, în câmp | 17,2% | 7,3% |
| Ținte atinse | 58% | 61% |
| Precision, în medie | x2,0 | x2,5 |
| Tokenuri | 317 | 348 |
| Lob-uri prinse | 60% | 56% |

Questurile Beesmas 2026 din codul jocului: scriptul face ceva pentru 89 din 117 sarcini, față de 42. Restul (combouri de descoperit, stickere de dat, mutații) apare în *Quests > Left For You*.

### v2.1.0 față de v2.0.1, în condiții de telefon

Primul raport de pe telefon (v2.0.1, 8 minute) arăta 33% ținte atinse și Precision x2,0, mult sub simulare. Simularea era prea blândă: nu avea întârziere de rețea, țintele apăreau aproape, iar stelele căzătoare lipseau. `WORLD_PHONE=1` le adaugă. Câte 12 partide de 9 minute:

| | v2.0.1, viteză 26 | v2.1.0, viteză 26 | v2.0.1, viteză 32 | v2.1.0, viteză 32 |
|---|---|---|---|---|
| Ținte atinse | 38% | 52% | 46% | 61% |
| Grupuri complete | 2,0 | 6,6 | 5,9 | 12,2 |
| Precision, în medie | x0,2 | x1,1 | x0,9 | x2,3 |
| Stele prinse | 10% | 30% | 11% | 33% |
| Tokenuri | 303 | 295 | 336 | 326 |
| Flăcări lângă stea | 1,50 | 1,28 | 1,38 | 1,16 |

Prețul: în Scorching Star stă mai puțin lângă flăcări, deci steaua poate crește ceva mai încet. Restul țintelor ratate țin de viteză: la 30 de studs pe secundă toate trei sunt la îndemână doar în vreun sfert din cazuri, la 45 în vreo 70%.

Încercate și lăsate deoparte: tokenuri doar lângă centru, raze mai mari, marjă mai mică pentru server. Diferențele erau sub zgomot.

Locul unde cade prima stea e luat din efectul `StarShowerGuide` al jocului. Nu știu sigur că arată locul primei stele. Consola scrie la câți studs distanță a căzut prima, ca să aflăm.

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

**v2.0.1 a mers în jocul real** (Delta 1.2.750, telefon, 8 minute): toate cele 23 de verificări din *Self Check* OK, nicio eroare, 88% din timp în câmp, 59 FPS, 276 B miere pe oră. Slab: 33% ținte, Precision x2,0, stelele din shower. **v2.2.0 a rulat și ea** (consola din 1 ianuarie 2027, 6 minute): toate verificările OK, stea la 250 din 250, Precision x10, dar blocaje la nuci, Gumdrops în afara câmpului și Stick Bug fără cale. Toate trei sunt reparate în v2.3.1. **v2.3.0–v2.10.0 nu au rulat încă în joc**, sau nu am primit un raport. Utilizatorul are stup roșu, nivel 21, 50 de albine, și vrea Pepper Patch.

De încercat, în ordinea asta:

1. Pornirea. Dacă apare caseta cu o eroare: butonul *Copy*.
2. *Settings > Run Self Check*, apoi *Copy Report For Help*.
3. *Config > Load Red Farm*. 30 de minute de farmat, apoi *Settings > Copy Report For Help*. La fel cu *Load Red 21* și *Make It New Again*.
4. În raport: rândul `Walk speed …` (viteza, grupurile complete, stelele, nucile, întârzierea serverului), rândul `Stood still …` și FPS-ul. Planul nou calculează mai mult, deci FPS-ul arată dacă telefonul îl duce.
5. În consolă, `Star Shower: stood under …`.
6. *Beesmas > Runes*: dacă rândurile se completează.
7. *Load Red Boost* și un boost de pe Home: dacă golește sacul pe loc.
8. *Load Red RBC* cu cel puțin un Robo Pass: dacă pornește singur, răspunde la meniuri și trece la runda următoare.
9. Questurile: *Quests > Left For You*, urcatul pe ciupercă la Stick Bug, intrarea la Gummy Bear (un Gumdrop) și zborul cu tunurile.
10. Anomalia din Sunflower, Stick Bug sau Ant Challenge cu *Dodge Attacks* pornit, apoi rândul `Got out of the way of …` din raport.
11. Ce e nou din Atlas și nu a fost văzut de noi: *Glider*, *Farm Winds*, Puffshrooms, Sprouts, *Auto Rejoin* cu server privat.

Dacă merge mai prost decât plus.30, loadstringul vechi rămâne bun, iar configul dinainte e copiat în `atlas/_plus30_<nume>.json`.

## Ce nu mai e față de plus.30

Cerut de utilizator („Atlas nou + esențialul pentru Red”): balonul inteligent, Catalog, cutii cadou, crafting, coduri promo, graficul de miere, *Status Overlay*, *Battery Saver*, *Anonymous Mode*, *Field Report*, actualizări din meniu, *Stuck Recovery*, *Auto Discard Stickers*. Codul lor e pe ramura `plus-30`.

Planul spunea că boșii, RBC, Vicious și Mondo „rămân ale Atlas”. În codul public Atlas aceste taskuri sunt goale (25 de taskuri, 156 de opțiuni care nu fac nimic), deci au fost aduse ale noastre.

## Decizii

- `bss/` (codul decompilat al jocului) și fișierele obfuscate din Atlas nu sunt în repo.
- **Nicio opțiune anti-lag nu pornește dintr-un config** (`src/plus/constants/session_options.luau`), doar cu *Keep These After A Restart*. Atlas le încarcă pe toate, inclusiv *Destroy Flowers*. Cerut de utilizator.
- *Auto Give Presents* nu e pornit de niciun config, pentru că dă obiecte.
- **Configurile gata făcute nu consumă obiecte decât în Boost Mode.** Excepția e *Red RBC*, care folosește Robo Pass-urile pe care le ai, dar nu cumpără. Lista completă e în `src/plus/constants/spending.luau`, iar testele o verifică. Aici intră și *Give Stickers*: Atlas dă singur stickere la unele questuri.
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

1. Raportul din joc pentru v2.13.0. Cu el se reglează simularea: câte tokenuri apar, cât stau, viteza reală.
2. Boost Mode: după un boost real cu Gumdrops, comparat cu unul fără, se vede dacă merită pornite în *Red Boost*.
3. *Configure Amulet*, *Monthly Rewards*, *Change Field (Alt)* pentru combouri: opțiuni Atlas fără cod public. Se iau de la ei dacă le publică.
4. Următoarea sincronizare cu Atlas: [UPSTREAM.md](UPSTREAM.md).
