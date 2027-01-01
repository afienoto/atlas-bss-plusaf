# PlusAF · diagnostic offline

31 decembrie 2026 · [Analiza cadrelor](../offline/frame-review.html) · [Profil de raportare](red-hive-21.report.json) · [Jurnal și măsurători anterioare](PLAN-PLUSAF.md)

## Pe telefon

1. Descarcă `frame-review.html` cu opțiunea **Download raw file** din GitHub. Deschide fișierul salvat într-un browser recent care permite JavaScript, selectarea fișierelor și lucrători web locali. Previzualizarea dintr-o aplicație de mesagerie poate bloca aceste funcții.
2. Alege **RO** dacă pagina apare în engleză. Apasă **Alege un MP4** și selectează o înregistrare salvată. Analiza folosește doar fișierul ales. Poți întrerupe citirea cu **Anulează**.
3. Alege o pauză din listă sau apasă pe ceas și scrie timpul în secunde. Poți folosi virgulă sau punct. Cu săgețile avansezi câte un cadru. Poți marca și un moment în care imaginea pare nemișcată, chiar dacă graficul arată intervale uniforme.
4. **Marchează** păstrează poziția în memorie. **Salvează JSON** cere browserului o copie a raportului. Verifică descărcarea înainte de a alege un fișier nou, de a șterge analiza cu **×** sau de a închide pagina. Aceste acțiuni elimină selecția și marcajele din pagină. Înregistrarea originală rămâne intactă.

Pagina nu necesită APK, conexiune la joc, cont, server sau instalarea unor biblioteci. Dacă browserul nu poate reda codecul, graficele și marcajele rămân disponibile pentru un MP4 cu tabele de timp compatibile. Poziția afișată de player poate depinde de precizia de căutare a browserului.

## Ce măsoară graficul

Analiza folosește momentele de prezentare ale cadrelor video. Un clip cu `n` cadre are `n − 1` intervale. Durata ultimului cadru intră în durata pistei, fără să creeze un interval în plus. Durata sunetului poate fi diferită.

| Indicator | Interpretare |
|---|---|
| Mediană | Valoarea din mijloc după sortare sau media celor două valori centrale. |
| P95 și P99 | Valorile de la pozițiile `ceil(0,95 × număr_intervale)` și `ceil(0,99 × număr_intervale)`, numerotate de la 1. |
| Pauză | Un interval strict mai lung decât `1,5 × mediana`. Este un reper pentru examinare. |
| Peste 50, 100 și 250 ms | Contoare cumulative. Un interval de exact 100 ms apare doar la peste 50 ms. |
| Marcaj | Un cadru ales manual. Numărul cadrului începe la 1, iar timpul începe la 0. |

Graficul păstrează maximul fiecărui grup de intervale, în ordinea cadrelor. Lista permite accesul la toate pauzele, câte șase pe pagină. Selectarea unei coloane duce la începutul intervalului afișat. Un timp introdus între două cadre selectează cadrul început înainte de acel moment.

**Limita interpretării.** O înregistrare cu timpi uniformi poate repeta aceeași imagine. O pauză poate apărea și în timpul capturii sau codării. Aceste statistici nu stabilesc FPS-ul jocului, cauza unei întârzieri, traseul personajului sau randamentul unei sesiuni. Nu compara direct timpii video cu un contor de blocaje dintr-un jurnal.

### Fișiere și confidențialitate

- Instrumentul acceptă un MP4 obișnuit cu o singură pistă video locală, tabele `stts` și `stsz`, poziții `stco` sau `co64` și, opțional, compensări `ctts`. Suportă o editare simplă la viteză normală care elimină decalajul inițial de compoziție. Respinge fluxurile fragmentate, mai multe piste video, mostrele cu poziții ambigue, referințele video externe, pistele video criptate cunoscute și montajele complexe.
- Cititorul trece peste datele audio și video, citește metadatele `moov` și validează limitele mostrelor. Redarea folosește fișierul local original. Limitele sunt 32 MiB pentru `moov`, 1.200.000 de cadre, 4.096 de casete pe nivel citit și 30 de secunde pentru analiză. Încearcă un clip mai scurt dacă browserul are puțină memorie.
- Sortarea și identificarea pauzelor se fac într-un `Worker`. Redesenarea folosește cel mult 4.096 de puncte. Pozițiile tuturor cadrelor rămân disponibile pentru selecție. Închiderea analizei oprește cititorul și eliberează adresa temporară a fișierului.
- `plusaf-timing.json`, format `plusaf.frame-timing.v1`, include statistici, primele 200 de pauze și cel mult 100 de marcaje. `gapCount` indică totalul, iar `gapsTruncated` arată dacă lista a fost scurtată. Raportul exclude numele și calea fișierului, imagini, sunet, ora din zi, identificatori, metadate ale dispozitivului și textul jurnalului. Verifică datele înainte de a le distribui. Durata și tiparul pauzelor pot fi distinctive.
- Pagina nu are analiză de trafic, stocare persistentă sau cereri către servicii externe. Politica de securitate blochează conexiunile de rețea și permite codul inclus în fișier după verificarea amprentelor. Nu deschide fișiere HTML din surse necunoscute.

## Profiluri și jurnale pe calculator

Din rădăcina proiectului, cu Python 3.12, păstrează `offline/manual_report.py` și directorul `offline/plusaf_reports/` împreună. Raportarea folosește biblioteca standard. Poți folosi un director privat din afara proiectului pentru toate fișierele personale.

```sh
python3 -I -B offline/manual_report.py --check-profile
python3 -I -B offline/manual_report.py --profile raport.local.json --check-profile
python3 -I -B offline/manual_report.py --profile raport.local.json < sesiuni.tsv
python3 -I -B offline/manual_report.py --journal --coverage < jurnal.log
```

Comanda fără opțiuni păstrează coloanele A–G și [regulile de calcul](PLAN-PLUSAF.md#raport-red-hive-21). `--journal` citește un singur extras cronologic de mai puțin de 24 de ore. `--coverage` separă ferestrele măsurate, pauzele dintre ele și timpul rămas după oprire. O valoare necunoscută rămâne `null`. Rapoartele repetate cu aceeași oră se numără o singură dată. Ferestrele suprapuse sau contradictorii întrerup comanda fără un total parțial. Liniile pot avea până la 65.536 de caractere, fără terminatorul de linie.

### Recuperare fără suprascriere

```sh
python3 -I -B offline/manual_report.py --recover-profile curat.local.json
python3 -I -B offline/manual_report.py --profile copie.local.json --recover-profile recuperat.local.json
python3 -I -B offline/manual_report.py --profile recuperat.local.json --check-profile
```

Prima comandă generează un profil de raportare implicit, chiar dacă fișierul din `docs/` lipsește sau este deteriorat. A doua validează o copie bună aleasă explicit. Un fișier corupt nu poate reconstitui etichetele originale. Ambele comenzi cer un nume nou și un director existent. Scrierea folosește un fișier temporar privat în același director și o legătură fizică creată exclusiv la destinație. Dacă discul nu acceptă legături fizice, operația se oprește. Nu există înlocuire automată sau revenire tăcută la valori implicite.

Formatul `plusaf.manual-session.v1` și unitățile sunt păstrate. Limitele sunt 64 KiB pe profil, 128 de caractere pe etichetă și 128 de etichete pe listă. Sunt respinse câmpuri necunoscute, chei repetate, unități incompatibile și etichete echivalente după normalizare Unicode în aceeași categorie. `--check-profile` afișează doar formatul și validitatea. În raportul TSV apar numele profilului și etichetele grupurilor. Folosește etichete generice, fără date personale. Profilul descrie doar comparații între observații introduse manual.

## Verificări pentru dezvoltatori

[CLI-ul](../offline/manual_report.py) gestionează opțiunile și citirea limitată pe linii. În [`plusaf_reports`](../offline/plusaf_reports/), `profile.py` validează și recuperează fișiere, `sessions.py` calculează statistici TSV, `journal.py` interpretează mesajele, iar `formatting.py` formatează valorile zecimale și JSON. Pagina HTML este autonomă. Niciuna dintre aceste componente nu importă codul jocului.

```sh
python3 -I -B tests/offline/check_sources.py
python3 -I -B tests/offline/test_manual_report.py
python3 -I -B tests/offline/test_profile_recovery.py
python3 -I -B tests/offline/measure_manual_report.py
python3 -I -B tests/offline/check_report.py --engine lua5.3 --stress
python3 -I -B tests/offline/check_report.py --engine lua5.4 --stress
python3 -I -B tests/offline/test_frame_review.py --stress
```

- `check_sources.py` verifică sintaxa Python și JavaScript, referințele paginii și politica de securitate. Pentru JavaScript e necesar Node.js. După revizuirea unei modificări la codul inclus, `--hashes` afișează amprentele de comparat cu `script-src`. Nu modifică pagina.
- Testele profilului și jurnalului rulează CLI-ul în procese separate. Includ scrieri concurente, fișiere deteriorate, intrări supradimensionate, duplicate, miezul nopții și evenimente după oprire. Testul de memorie generează rândurile pe parcurs și măsoară alocările Python. Nu măsoară memoria întregului telefon.
- `check_report.py` selectează numai funcțiile de raportare revizuite, le verifică amprentele și oprește testul dacă sursa s-a schimbat. Pentru Lua 5.3 se poate folosi și `--engine texlua`. Aceste verificări nu pornesc proiectul complet.
- Testele video cer Chromium sau Google Chrome cu suport H.264, FFmpeg cu `libx264`, FFprobe și Playwright pentru Python. [Versiunile cu amprente](../tests/offline/browser-requirements.txt) sunt pentru CPython 3.12 pe Linux x86-64. Testele verifică suportul pentru codec înainte de selecția browserului și cer redarea efectivă a fișierelor H.264. Un MP4 cu o altă codare verifică separat analiza și exportul când redarea nu e disponibilă.
- Browserul rulează izolat, offline, cu pagina încărcată în memorie. Se verifică interfața în română și engleză, dimensiuni de la 320 la 1.440 pixeli, anularea, schimbarea fișierelor, ordinea cadrelor, erorile și raportul descărcat. FFprobe furnizează timpii de referință pentru fișierele generate local. `--clip` acceptă și o înregistrare privată de pe calculator. Nu o adăuga în Git.
- `--stress` pentru video verifică 120.000 de momente de prezentare, 20 de anulări și limita de 1.200.000 de cadre cu două fișiere reale care diferă cu un cadru. Browserul de test nu reproduce toate limitările aplicației de fișiere și ale browserului de pe Android. O verificare pe dispozitiv rămâne utilă pentru selecția fișierului, redare, rotirea ecranului și descărcarea JSON.

## Dependențe și publicare

Profilul, jurnalul și pagina HTML funcționează fără servicii externe. Testele folosesc doar fișiere generate local sau un MP4 ales explicit. Directorul `priv/`, înregistrările MP4, extensiile `.log`, `.tsv`, `.local.json` și descărcările `plusaf-timing*.json` sunt în `.gitignore`. Acest filtru nu protejează fișiere deja urmărite în Git. Verifică manual lista de publicare.

Verificările automate offline sunt definite separat de build și de redactarea versiunilor. Pregătirea unui runner necesită rețea pentru instrumentele de test. Versiunile directe pentru Lua și FFmpeg sunt fixate, acțiunea de checkout are o referință completă, iar pachetele Python au amprente. Imaginea de sistem, Chrome, Node.js și dependențele de sistem pot primi actualizări. Verificările locale nu necesită publicarea unei înregistrări sau a unui jurnal.

Păstrează [licența AGPL-3.0-only](../LICENSE) și [atribuirea proiectului](CREDITS.md) la redistribuire. Pentru o versiune modificată distribuită trebuie să fie disponibilă sursa corespunzătoare. Pentru un serviciu în rețea care rulează o versiune modificată se aplică și secțiunea 13. Acesta este un instrument independent. Nu există afiliere cu Roblox, Onett sau autorul Atlas.

În caz de regresie, păstrează originalele și copiile personale. Revino printr-un commit separat la ultima versiune verificată a componentei offline și repetă testele. Pentru CLI restaurează împreună `manual_report.py` și pachetul său. Nu este necesară modificarea `loader.lua`, `script.lua` sau `version.txt`.
