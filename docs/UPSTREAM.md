# Sursa

Atlas BSS Plus v2 pornește de la [Chris12089/atlasbss](https://github.com/Chris12089/atlasbss), licența AGPL-3.0-only. Drepturile asupra codului original rămân la Chris12089 și la contribuitorii lui.

| | |
|---|---|
| Ultimul commit luat | `b1263aaa9977e2061b03e9ea0a3db7c2bf7789b6` (1 ianuarie 2027, #250) |

Nu sunt luate: `bss/` (codul decompilat al jocului), `script.lua` (fișierul obfuscat) și `rewrite.lua`. Din cauza lor nici istoricul original nu e aici.

## Cum e legat Plus de Atlas

- Tot ce e al nostru stă în `src/plus`. Un task din `src/plus/tasks` înlocuiește taskul gol cu același nume din Atlas; ordinea e în `src/tasks/order.luau`.
- Opțiunile noastre sunt pagini în `src/plus/ui/pages`, puse peste meniul Atlas de `src/plus/ui/merge.luau`. Ce nu face nimic e ascuns prin `src/plus/hidden.luau`; `tests/options.luau` pică dacă apare o opțiune moartă nouă.
- Opțiunile Plus se citesc și în câteva fișiere Atlas modificate. Lista lor: `git diff 3bb6a88 --stat -- src ':!src/plus'` (3bb6a88 e codul Atlas curat).

Fișiere Atlas scoase, pentru că varianta noastră a ieșit mai bună în simulare sau face mai mult:

| Fișierul Atlas | Înlocuit de |
|---|---|
| `tasks/farm/red/precise.luau`, `precise_avoid.luau`, `precise_maintain.luau` | `plus/tasks/farm/` cu aceleași nume |
| `tasks/farm/tokens/token.luau`, `prio_token.luau` | la fel |
| `tasks/farm/particles/lobs.luau`, `utils/constants/lobs.luau` | `plus/tasks/farm/lobs.luau`, `plus/constants/lobs.luau` |
| `tasks/farm/materials.luau` | `plus/tasks/farm/materials.luau` (materiale pentru RBC) |
| `tasks/main/toys.luau`, `quests.luau` | `plus/tasks/main/` cu aceleași nume |

## O sincronizare nouă

1. Clonează originalul și fă un patch de la commitul de mai sus până la cel nou: `git diff <vechi> <nou> -- src .vscode`.
2. Aplică-l cu `git apply --3way`. Conflictele apar doar în fișierele legate de Plus. Dacă patch-ul atinge un fișier scos (tabelul de mai sus), uită-te dacă reparația trebuie și la noi.
3. Dacă Atlas a publicat un task care era gol, compară-l cu al nostru în simulare și păstrează-l pe cel mai bun.
4. Rulează `lune run .vscode/build.luau` și testele din `tests/`.
5. Schimbă commitul din tabel.
