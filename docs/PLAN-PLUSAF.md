# PlusAF · plan pentru diagnostic și rapoarte

30 decembrie 2026 · [Baza analizată](https://github.com/afienoto/atlas-bss-plusaf/tree/afcf178d28d2ec31ec7ac8469e333c881c3f94fe)

Obiectivul este să reducem variațiile mari de timp la formatarea textului, să evităm expunerea informațiilor private și să putem interpreta corect o sesiune notată manual. Un vârf de timp în formatare și o întrerupere într-o activitate sunt incidente distincte. Fiecare are nevoie de o măsurătoare proprie.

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

## Dacă reapare un vârf

Înregistrează doar categoria operației, lungimea aproximativă a textului, durata observată și dacă interfața a rămas utilizabilă. Pentru comparare, păstrează aceeași unitate și aceeași perioadă. O medie de 60 FPS pe un interval lung nu exclude o întârziere scurtă. Lipsa unui mesaj de eroare nu confirmă finalizarea unei activități.
