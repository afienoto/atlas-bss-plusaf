# Sursa

Atlas BSS Plus v2 pornește de la [Chris12089/atlasbss](https://github.com/Chris12089/atlasbss), licența AGPL-3.0-only. Drepturile asupra codului original rămân la Chris12089 și la contribuitorii lui.

| | |
|---|---|
| Ultimul commit luat | `b1263aaa9977e2061b03e9ea0a3db7c2bf7789b6` (1 ianuarie 2027, #250) |

Nu sunt luate: `bss/` (codul decompilat al jocului), `script.lua` (fișierul obfuscat) și `rewrite.lua`. Din cauza lor nici istoricul original nu e aici.

## O sincronizare nouă

1. Clonează originalul și fă un patch de la commitul de mai sus până la cel nou: `git diff <vechi> <nou> -- src .vscode`.
2. Aplică-l cu `git apply --3way`. Fișierele proprii ale variantei Plus sunt separate, deci conflictele apar doar unde o legăm de Atlas.
3. Rulează `lune run .vscode/build.luau` și testele din `tests/`.
4. Schimbă commitul din tabel.
