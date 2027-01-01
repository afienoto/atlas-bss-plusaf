# PlusAF · plan pentru diagnostic și rapoarte

**Implementare offline din 31 decembrie.** [Ghidul actual](OFFLINE.md) explică analiza cadrelor pe telefon, validarea și recuperarea profilurilor, precum și verificările pentru jurnale. Măsurătorile de mai jos descriu etapele anterioare.

31 decembrie 2026 UTC · [Baza analizată](https://github.com/afienoto/atlas-bss-plusaf/tree/afcf178d28d2ec31ec7ac8469e333c881c3f94fe) · [Rezultate](#rezultatele-verificărilor) · [Jurnal](#jurnalul-după-oprire) · [Timpul de deplasare](#timpul-de-deplasare) · [Raport Red Hive 21](#raport-red-hive-21)

Obiectivul este să reducem variațiile mari de timp la formatarea textului, să evităm expunerea informațiilor private și să putem interpreta corect o sesiune notată manual. Un vârf de timp în formatare și o întrerupere într-o activitate sunt incidente distincte. Fiecare are nevoie de o măsurătoare proprie.

**Ce ajunge pe telefon.** Această actualizare vizează sursele rapoartelor, instrumentul offline, documentația și testele. Fișierul public `script.lua` rămâne cel din [versiunea v1.3.0-plus.30](https://github.com/afienoto/atlas-bss-plusaf/tree/9d05a8c722550ba6d654c432ebece7c36fbd64a7). Citirea acestui fișier nu aplică automat modificările din `src/`. Nu există o versiune nouă pentru telefon în această actualizare.

## Ordinea de lucru

| Pas | Ce vrem să aflăm | Ce verificăm înainte de a continua |
|---|---|---|
| 1 · Reproducere | Ce fel de mesaj produce o întârziere repetabilă? | Folosim același text, același interpretor și aceeași unitate de măsură pentru ambele variante. Înregistrăm timpii pentru cel puțin patru dimensiuni. |
| 2 · Formatare | Putem păstra rezultatul și evita scanările repetate? | Verificăm mesajele scurte, spațiile interne, alinierea, liniile goale, combinațiile CRLF și limita de trei linii utile. |
| 3 · Confidențialitate | Ce rămâne vizibil în textul scurt și în export? | Verificăm separat adresele, antetele, câmpurile sensibile și valorile pe linia următoare. Testăm și mesaje obișnuite care trebuie păstrate. |
| 4 · Profil Red Hive 21 | Sunt comparabile valorile de miere, timp și cost? | Separăm timpul total de timpul activ. Înregistrăm manual Red Extract și jucăriile. Păstrăm datele lipsă ca necunoscute. |
| 5 · Două ture de verificare | Mai apar întârzieri sau rezultate divergente? | Prima tură acoperă corectitudinea. A doua repetă verificările și adaugă volume mari, măsurători ale distribuției timpilor și controlul fișierelor rămase. |
| 6 · Publicare și revenire | Exact ce se schimbă în GitHub? | Comparăm arborii Git, confirmăm lista fișierelor permise și verificăm referința de pe server. La regresie, revenim printr-un commit separat, fără rescrierea istoricului. |

## Criterii de acceptare

- Măsurăm timpii de procesor ai formatării pe intrări controlate. Raportăm mediana, percentila 95 și valoarea maximă împreună cu dimensiunea intrării. Un rezultat local nu garantează un anumit FPS pe telefon.
- Rezumatul scurt are cel mult 260 de octeți și cel mult trei linii utile. Fiecare mesaj de eroare stocat are cel mult 1.500 de octeți. Ambele păstrează un prefix UTF-8 valid.
- O observație neconfirmată rămâne neconfirmată. O avertizare nu este echivalentă cu o excepție. Jurnalele, identificatorii și configurațiile personale nu intră în istoric.
- Profilul pentru raportare trebuie să reducă riscul unei comparații greșite între sesiuni cu durate, costuri sau contexte diferite. Nu emite comenzi și nu se importă în joc.
- Nu schimbăm fișierele de lansare sau versiunea publică. Nu schimbăm conexiunile, controalele jocului, prioritățile activităților ori comportamentul automatizării.

## Rezultatele verificărilor

[Remedierea](https://github.com/afienoto/atlas-bss-plusaf/commit/c12335447d207842099325f4e73c5123b0cc36ef) pornește căutarea de la primul caracter diferit de spațiu. Expresia anterioară încerca repetat să trateze spațiile din interior drept spații de la final. Această diferență explică întârzierea reprodusă la formatare. Nu am stabilit cauza vreunei întârzieri pe telefon.

Filtrul verifică întreaga linie înainte să o scurteze. O cheie sensibilă fără valoare ascunde și următoarea linie nevidă din același mesaj. Pentru `Authorization`, schema `Basic` sau `Bearer` poate fi pe o linie separată de valoare. Am verificat și chei de acces, chei de sesiune, adrese HTTP și WebSocket, inclusiv unele reprezentări JSON. Am extins filtrul pentru `accessKeyId`, `webhook_url`, `Auth`, `private-key` și `passwd`, inclusiv în mesajele pe mai multe linii. Verificarea se aplică și orei stocate. Filtrul poate omite formate necunoscute. Verifică manual orice text înainte de a-l distribui.

### Timp de procesor în milisecunde

[Testul de timp](../tests/offline/report_benchmark.lua) folosește două litere separate de 8.192 de spații, cu spații și taburi la margini. Fiecare serie are o încălzire și 21 de apeluri individuale. Mediana este valoarea a 11-a, P95 a 20-a și maximul a 21-a după sortare.

| Interpretor | Operație | Mediană | P95 | Maxim |
|---|---|---:|---:|---:|
| Lua 5.3 | Curățare inițială | 421,509 | 495,711 | 497,782 |
| Lua 5.3 | Curățare actuală | 0,019 | 0,155 | 0,469 |
| Lua 5.3 | Rezumat actual cu filtrare și limitare | 0,055 | 0,484 | 0,694 |
| Lua 5.4 | Curățare inițială | 389,720 | 517,897 | 534,781 |
| Lua 5.4 | Curățare actuală | 0,014 | 0,044 | 0,167 |
| Lua 5.4 | Rezumat actual cu filtrare și limitare | 0,053 | 0,236 | 1,261 |

Comparația directă este între cele două operații de curățare. La 512, 1.024, 2.048 și 4.096 de spații, medianele vechi în Lua 5.3 au fost 1,986, 10,690, 24,837 și 99,625 ms. Cele actuale au fost 0,001, 0,002, 0,005 și 0,006 ms. Pentru 262.144 de spații am rulat doar varianta nouă. Rezumatul complet a atins 3,644 ms în Lua 5.3 și 2,403 ms în Lua 5.4. Timpii variază cu mediul și intrarea.

### Reproducere offline

Din rădăcina proiectului, cu Python 3 și `texlua` disponibile, se pot rula comenzile de mai jos.

```sh
python3 -I -B tests/offline/check_report.py
python3 -I -B tests/offline/check_report.py --stress
python3 -I -B tests/offline/check_report.py --benchmark
python3 -I -B tests/offline/check_report.py --journal-benchmark
python3 -I -B tests/offline/test_manual_report.py
python3 -I -B tests/offline/measure_manual_report.py
```

[Verificatorul](../tests/offline/check_report.py) izolează funcțiile de text, timp și jurnal și le verifică amprentele SHA-256 înainte de rulare. Orice modificare necesită o nouă inspecție. Parametrul `--engine lua5.4` cere un executabil instalat. Pentru Lua 5.3 am folosit `texlua --safer`, iar pentru Lua 5.4 am încărcat aceleași funcții și teste prin biblioteca locală `liblua5.4.so.0`.

| Tură | [Verificări de text](../tests/offline/report_cases.lua) pentru fiecare interpretor | [Raport local](../tests/offline/test_manual_report.py) |
|---|---|---|
| 1 | 339 trecute, din care 20 în bucla de repetare | 35 de teste trecute, inclusiv un lot de 40.040 de rânduri |
| 2 | 10.319 trecute, din care 10.000 în 5.000 de repetări cu câte 400 de linii | 35 de teste repetate și verificare separată pe 120.288 de linii de jurnal |

Pentru verificarea independentă a calculelor am comparat valorile din fișa salvată și din raportul local pe șapte seturi de date controlate. Au trecut 252 de comparații. Am verificat separat că amprenta greșită a blocului de text oprește testul înainte de evaluare. Nici fișa personală, nici datele reale ale utilizatorului nu sunt incluse în proiect.

Acestea sunt verificări de funcții și date locale. Nu acoperă aplicația completă, o noapte de funcționare, conexiunile sau execuția în Roblox. Testele Luau din `tests/errors.luau` rămân de rulat într-un mediu cu Lune. Nu s-au construit pachete pentru joc.

## Jurnalul după oprire

Modificarea PlusAF din 31 decembrie 2026 separă afișarea și gruparea din [modulul anterior](https://github.com/afienoto/atlas-bss-plusaf/blob/06481c98722ee7ac5e909b4736269c017895d6e9/src/features/journal_core.luau). Rămân aplicabile [licența AGPL-3.0](../LICENSE) și [atribuirea proiectului Atlas BSS](CREDITS.md).

În [versiunea analizată](https://github.com/afienoto/atlas-bss-plusaf/blob/06481c98722ee7ac5e909b4736269c017895d6e9/src/tasks/tabs/24.journal.luau#L141-L146), pot apărea mesaje despre efecte și după încheierea unei sesiuni. Ele nu confirmă o reluare.

- [Jurnalul](../src/utils/report_journal.luau) marchează rândurile `Farm` ulterioare unui mesaj `Stopped farming` cu `[after stop]`. Marcajul persistă când rândul de oprire iese din ultimele 200 de mesaje. Un mesaj explicit `Started farming` îl încheie. Un istoric gol pornește cu stare necunoscută.
- Procentul de ținte atinse se calculează din numărul de reușite și numărul total. Confirmările la prima încercare au o etichetă separată. Pentru zero observații nu se afișează un procent fictiv.
- O repetare actualizează ora și numărul de apariții. O listă supradimensionată se restrânge la ultimele 200 de rânduri cu o singură mutare. Ordinea și identitatea intrărilor păstrate rămân intacte.

### Analiza locală a unui extras salvat

Comanda următoare citește numai textul furnizat manual. Păstrează fișierul cu jurnalul în afara proiectului. Nu este nevoie să trimiți date de cont.

```sh
python3 -I -B offline/manual_report.py --journal < /cale/catre/extras.txt
```

Folosește un singur extras UTF-8 ordonat cronologic, mai scurt de 24 de ore, cu ore în formatul `HH:MM:SS`. Se acceptă trecerea peste miezul nopții. Când ceasul merge înapoi și interpretarea ar presupune o pauză de peste 12 ore, ora fără dată este ambiguă. În acest caz și la intervale suprapuse ori contradictorii, instrumentul refuză totalul.

Raportul adună o singură dată fiecare rezumat valid de zece minute. `displayedHoneyB` este suma valorilor afișate în miliarde. `nominalBPerHour` este echivalentul orar pentru ferestrele acceptate. Mesajele izolate, intervalele incomplete și rezumatele de după oprire nu contribuie la calcul. Fără ferestre eligibile, rezultatele sunt `null`. Cifrele nu reprezintă venitul net sau întreaga durată a unei nopți.

`lastExplicitMarker` indică ultimul mesaj de pornire sau oprire din extras. Rezultatul include contoare pentru duplicate, rezumate excluse după oprire și rezumate invalide. Nu conține textul original, orele sau locațiile. Comanda fără `--journal` folosește în continuare tabelul manual cu costuri.

- Mesajele de pornire sau oprire repetate cu `x2` sau mai mult au efect o singură dată. La pornire, oprire și repornire în aceeași secundă contează ordinea liniilor. Copiile repetate ale unui extras păstrează totalul inițial.
- Dacă ora unui mesaj de pornire sau oprire este invalidă, calculul se oprește fără rezultat parțial. Un rezumat cu oră invalidă crește contorul `invalidSummaries`. Același lucru se întâmplă la un rezumat comprimat cu `x2`, pentru care lipsesc orele individuale.
- Formatul vechi `on the way` admite un total între 99% și 101% din cauza rotunjirii. Formatul `travel and other activities` necesită exact 100%. O pauză de peste 12 ore este acceptată dacă ceasul avansează după trecerea peste miezul nopții.
- Copierea de pe telefon poate transforma spațiile dintre cuvinte în taburi sau spații Unicode. Importul recunoaște aceste variante inclusiv în mesajele de oprire și repornire.

### Cât timp acoperă un raport

Pentru a vedea și perioadele fără măsurători, folosește opțiunea `--coverage` cu un jurnal salvat local.

```sh
python3 -I -B offline/manual_report.py --journal --coverage < /cale/catre/extras.txt
```

Rezultatul adaugă obiectul `coverage`. Comanda obișnuită `--journal` păstrează structura JSON anterioară.

| Câmp | Interpretare |
|---|---|
| `windows` | Numărul intervalelor complete acceptate, după eliminarea copiilor. |
| `betweenWindowGapSeconds` | Suma secundelor dintre intervalele acceptate, dacă există cel puțin două. O diferență de o secundă poate ține de momentul afișării. |
| `lastReportToStopSeconds` | Timpul de la ultimul raport acceptat până la ultima oprire, dacă aceasta este ultimul marcaj de sesiune. |
| `lastStopToLastEntrySeconds` | Timpul de la oprirea finală până la ultimul mesaj cu oră, indiferent de conținut. Ordinea ambiguă dă `null`. Mesajele ulterioare pot apărea fără reluarea sesiunii. |
| `lastStopTimerHours` | Durata indicată de un mesaj de temporizator din aceeași secundă cu oprirea finală. Lipsa mesajului sau o contradicție dă `null`. |
| `matchedFrameWindows` | Numărul intervalelor acceptate cu un contor de blocări coerent în aceeași secundă. |
| `conflictingFrameWindows` | Numărul intervalelor în care acele contoare se contrazic. Copiile identice se numără o dată. |
| `reportedFreezes` | Suma blocărilor din intervalele cu contoare coerente. Fără date utilizabile apare `null`. Zero se aplică exclusiv intervalelor acoperite. |

O perioadă fără raport nu dovedește o blocare. Un mesaj de performanță cu o secundă mai devreme sau mai târziu rămâne neasociat. Nu se estimează câștiguri în perioadele lipsă. La verificarea separată a 2.000 de cronologii controlate, cu 31.081 de intervale, activarea diagnosticului a păstrat toate totalurile.

### Măsurători pentru gruparea observațiilor

Calculul numără o grupă o singură dată la a treia reușită. O grupă fără reușite rămâne inclusă în total. Numărul curent rămâne într-o variabilă locală până la schimbarea grupei. Datele incomplete, valorile nefinite, distanțele sau vitezele negative și rezultatele care nu sunt booleene produc mesajul `Group data unavailable`. [Testul comparativ](../tests/offline/journal_benchmark.lua) verifică egalitatea textului pentru date valide. În seria de mai jos, fiecare apel a primit 24.000 de observații în 6.000 de grupe.

| Interpretor | Variantă | Mediană CPU (ms) | P95 (ms) | Maxim (ms) | Memorie temporară Lua (KiB) |
|---|---|---:|---:|---:|---:|
| Lua 5.3 | Anterioară | 3,734 | 7,108 | 8,568 | 959,4 |
| Lua 5.3 | Actuală | 3,534 | 6,494 | 10,619 | 258,3 |
| Lua 5.4 | Anterioară | 3,565 | 5,125 | 9,404 | 801,6 |
| Lua 5.4 | Actuală | 2,678 | 3,628 | 3,904 | 192,3 |

Am alternat ordinea variantelor în 61 de probe cu gestionarea automată a memoriei activă. Memoria reprezintă mediana a cinci diferențe de memorie Lua măsurate separat, cu recuperarea memoriei oprită doar pe durata unui apel. Timpii mediani și P95 au scăzut în toate cele cinci serii pe fiecare interpretor în această rulare. Unele maxime au crescut, inclusiv cel din tabel pe Lua 5.3. În seria cu o singură grupă, consumul temporar în Lua 5.3 a crescut de la 0,312 la 2,305 KiB. Aceste măsurători locale nu prezic FPS-ul pe telefon.

[Testele jurnalului](../tests/offline/journal_cases.lua) au trecut 67.544 de verificări în prima tură și 77.524 în a doua, pentru fiecare interpretor. A doua tură a procesat 1.200.000 de observații în bucla de repetare. Au fost verificate și 65.536 de combinații de apartenență la două grupe și rezultate pentru opt observații, plus cele 256 de combinații de rezultate pentru două grupe intercalate de câte patru observații.

## Timpul de deplasare

Cele două rezumate folosesc categorii diferite. Compară doar intervale cu același început și sfârșit.

| Afișaj | Ce înseamnă |
|---|---|
| [Jurnal](../src/tasks/tabs/24.journal.luau#L159-L170) | `travel and other activities` include tot timpul rămas după activitatea în câmp și conversie. Eticheta veche `on the way` putea sugera că tot acest timp era petrecut în mișcare. |
| [Raport detaliat](../src/features/farm_check.luau#L70-L83) | `estimated travel` și `other` împart acest rest în două categorii. Deplasarea este o estimare. Din aceste date nu putem afla traseul, distanța sau durata unui blocaj. |
| `selected field` | Timpul în câmpul selectat se poate suprapune cu activitatea și conversia. Este afișat separat și nu se adună cu cele patru procente. |

[Formatarea comună](../src/utils/report_time.luau) rotunjește punctele de separare dintre categorii și scade valorile consecutive. De exemplu, pentru 1, 1, 1 și 5 secunde, rotunjirea separată dădea 13% + 13% + 13% + 63% = 102%. Afișajul actual arată 13% + 12% + 13% + 62% = 100%. Jurnalul prezintă aceleași valori ca 13%, 12% și 75%. Nicio secundă măsurată nu se redistribuie între activități.

Raportul detaliat arată minutele și secundele întregi. O durată sub o secundă nu permite afișarea ratei orare. O durată nulă sau nevalidă nu produce procente. Calculele din interfață nu modifică sursele de date sau comportamentul jocului.

### Verificare

[Testele](../tests/offline/time_cases.lua) acoperă toate cele 28.560 de combinații nenule cu patru durate întregi de la 0 la 12 secunde. La calculul anterior, 4.644 de combinații dădeau 99%, 4.932 dădeau 101% și 42 dădeau 102%. Toate dau acum 100%. Aceasta este o verificare aritmetică pe date controlate. Frecvența acestor cazuri în sesiuni reale este necunoscută.

Primele două comenzi din secțiunea de reproducere verifică și această grilă, plus 200 de cazuri cu fracțiuni de secundă în prima tură și 100.000 în tura de stres, separat pe Lua 5.3 și Lua 5.4. Au fost testate și limitele numerice, lipsa datelor și suprapunerea categoriilor. Integrarea Luau a fost inspectată static. Testele Lune și rularea pe telefon nu au fost efectuate.

## Raport Red Hive 21

[Profilul](red-hive-21.report.json) furnizează categoriile pentru comparație. [Instrumentul local](../offline/manual_report.py) citește prin intrarea standard rândurile copiate din coloanele A–G ale foii `Jurnal` și scrie un rezumat JSON. Nu citește fișiere ale jocului, nu scrie istoricul și nu transmite date. Fișa păstrează etichetele de la generare. Editarea JSON nu schimbă retroactiv o fișă deja salvată.

În foaia `Jurnal`, completează celulele galbene. Pentru instrumentul local, folosește un fișier UTF-8 fără antet, cu câmpuri separate prin taburi, și păstrează-l în afara proiectului.

Compararea etichetelor acceptă forme Unicode echivalente ale diacriticelor românești, diferențe între litere mari și mici și spații speciale între cuvinte. Etichetele din rezultatul JSON păstrează forma stabilită în profil. Cheile JSON repetate, câmpurile de tip greșit, etichetele goale și categoriile care se confundă după normalizare opresc calculul fără a rescrie profilul.

| Coloană | Ce se completează |
|---|---|
| A · Jucărie | `Fără jucării`, o jucărie din profil, `Mai multe`, `Alta` sau `Necunoscută` |
| B · Minute | Durata totală pozitivă, inclusiv pauzele |
| C · Brut | Mierea înainte de costuri, în miliarde (B) |
| D · Cost | Mierea cheltuită, în B. Lasă gol dacă suma este necunoscută. Scrie zero doar dacă nu a existat cost. |
| E · Material | `Red Extract` pentru comparația dedicată sau o altă categorie din profil |
| F · Context | `Comparabilă` pentru condiții similare ori activitatea observată |
| G · Pauze | Secunde măsurate, de la zero până la durata sesiunii. Lasă gol dacă nu ai măsurat. |

```sh
python3 -I -B offline/manual_report.py < /cale/catre/sesiuni.tsv
```

Folosește numere fără sufix și fără separatori de mii. În fișierul text poți scrie zecimalele cu punct sau virgulă. 1 T este 1.000 B și se introduce ca `1000`. Rezultatul păstrează zecimalele sub formă de text și valorile necunoscute ca `null`.

- **Totalul** cuprinde toate sesiunile cu durată, brut și cost valide. O pierdere rămâne vizibilă. Pauzele valide contribuie la mediana și maximul ponderii timpului întrerupt chiar când nu cunoști costul.
- **Comparația** cuprinde doar sesiunile marcate comparabile, cu Red Extract și o singură jucărie identificată sau fără jucării. Sesiunile cu Robo Bear Challenge, Puffshrooms, Stick Bug ori mai multe jucării rămân în total când au date complete.
- **Ritmul net** este `60 × suma(brut − cost) / suma(minute)`. Maximul observat apare de la două grupe cu date, la două zecimale. Grupele goale se exclud chiar când maximul este zero. Dacă reperul fără jucării lipsește ori nu este pozitiv, procentul diferenței rămâne necunoscut. O asociere observată nu demonstrează efectul unei jucării.

### Memoria necesară pentru pauze

Raportul afișează procentele pauzelor la o zecimală. Acum păstrează cel mult 1.001 grupe, de la 0,0% la 100,0%. În fiecare grupă reține numărul de observații și valorile extreme înainte de rotunjire. Dacă cele două valori centrale se află în grupe diferite, calculul folosește maximul grupei inferioare și minimul celei superioare. Astfel, media lor se rotunjește o singură dată.

[Verificarea independentă](../tests/offline/measure_manual_report.py) compară mediana și maximul cu un calcul pe fracții exacte. În ambele ture au trecut 4.000 de seturi cu 121.600 de măsurători. Testul citește rânduri generate pe rând și măsoară separat timpul de procesor și vârful alocărilor Python prin `tracemalloc`.

| Rânduri TSV | [Versiunea anterioară](https://github.com/afienoto/atlas-bss-plusaf/blob/8913921ab7883bfef8ee3818dd6e6e9592f11056/offline/manual_report.py) | Versiunea actuală |
|---:|---:|---:|
| 1.000 | 128,83 KiB | 193,72 KiB |
| 30.000 | 3.645,12 KiB | 366,56 KiB |
| 120.001 | 14.589,91 KiB | 366,47 KiB |

Pe lotul mic, grupele folosesc mai multă memorie. Pe lotul mare, vârful a scăzut cu aproximativ 97,5%. Măsurarea folosește Python 3.12.14 și exclude memoria pentru stocarea fișierului de intrare. Cifrele descriu instrumentul local de raportare.

## Dacă reapare un vârf

Înregistrează doar categoria operației, lungimea aproximativă a textului, durata observată și dacă interfața a rămas utilizabilă. Pentru comparare, păstrează aceeași unitate și aceeași perioadă. O medie de 60 FPS pe un interval lung nu exclude o întârziere scurtă. Lipsa unui mesaj de eroare nu confirmă finalizarea unei activități.
