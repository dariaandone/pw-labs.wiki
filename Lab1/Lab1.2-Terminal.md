# 2. Primii pași în terminal

**Obiectiv:** să vă familiarizați cu comenzile de bază ale unui terminal Linux.

Terminalul permite interacțiunea cu serverul prin comenzi scrise. În această secțiune veți folosi câteva comenzi de bază pe care le veți întâlni pe parcursul laboratoarelor.

## Comenzi de bază

| Comandă        | Ce face                                             |
| -------------- | --------------------------------------------------- |
| `pwd`          | Afișează folderul în care vă aflați                 |
| `ls`           | Listează fișierele și folderele din locația curentă |
| `cd nume`      | Intră în folderul `nume`                            |
| `cd ..`        | Urcă un nivel în structura de foldere               |
| `mkdir nume`   | Creează folderul `nume`                             |
| `nano fisier`  | Deschide fișierul în editorul `nano`                |
| `cat fisier`   | Afișează conținutul unui fișier                     |
| `sudo comanda` | Execută o comandă cu drepturi de administrator      |

### Editorul `nano`

Pentru a salva un fișier deschis în `nano`:

* **Ctrl + O** → salvați fișierul;
* **Enter** → confirmați numele;
* **Ctrl + X** → ieșiți din editor.

## Sarcini

Parcurgeți următorii pași direct în terminal.

* [ ] Rulați:

  ```bash
  pwd
  ```

  În ce folder vă aflați?

* [ ] Creați un folder numit `lab1`:

  ```bash
  mkdir lab1
  ```

  Intrați în el:

  ```bash
  cd lab1
  ```

* [ ] Creați fișierul `salut.txt`:

  ```bash
  nano salut.txt
  ```

  Scrieți o propoziție, salvați fișierul și ieșiți din `nano`.

* [ ] Afișați conținutul fișierului:

  ```bash
  cat salut.txt
  ```

* [ ] Verificați structura folderului destinat site-ului:

  ```bash
  ls /var/www
  ```

  Ar trebui să existe folderul `html`. În laboratoarele următoare, aici vor fi plasate paginile site-ului vostru.

* [ ] Aflați ce opțiuni oferă comanda `ls`:

  ```bash
  ls --help
  ```

  Multe comenzi Linux oferă informații de ajutor prin opțiunea `--help`.

## De reținut

### Linux face diferența între litere mari și mici

`Lab1` și `lab1` reprezintă două nume diferite.

### Istoricul comenzilor

Folosiți **săgeata ↑** pentru a recupera comenzile executate anterior.

### Completarea automată

Apăsați **Tab** pentru a completa automat numele fișierelor, folderelor și comenzilor.

### Comenzile fără rezultat

Unele comenzi nu afișează nimic atunci când se execută cu succes. De exemplu:

```bash
mkdir test
```

Dacă nu apare niciun mesaj de eroare, folderul a fost creat.

## `sudo`

`sudo` permite utilizatorului să execute o comandă cu drepturi de administrator.

În laboratoarele următoare îl veți folosi, de exemplu, pentru instalarea unor programe sau pentru modificarea unor fișiere la care utilizatorul obișnuit nu are drept de scriere.

> [!WARNING]
> Nu folosiți `sudo` pentru comenzi pe care nu le înțelegeți. Fiți în mod special atenți la comenzile care șterg sau modifică fișiere.

**Pasul următor:** [3. Instalare Nginx](Lab1/Lab1.3-Instalare-Nginx)
