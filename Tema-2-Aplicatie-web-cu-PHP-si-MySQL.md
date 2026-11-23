# Tema 2: Aplicație web cu PHP și MySQL

## Pe scurt

Construiți o aplicație web completă, cu un subiect ales de voi, și o puneți pe serverul din Tema 1. Aplicația păstrează datele într-o bază de date MySQL. Vizitatorii le pot vedea, iar voi, după autentificare, le puteți adăuga, modifica și șterge.

| Aspect | Detalii |
| --- | --- |
| Tehnologii | HTML, CSS, JavaScript, PHP, MySQL |
| Unde rulează | pe mașina virtuală din Tema 1, cu Nginx |
| Ce predați | un raport PDF + o arhivă ZIP cu codul și baza de date |
| Unde predați | prin e-mail, la dariaandone03@gmail.com |
| Termen | 14 ianuarie, ora 23:59 |
| Prezentarea | obligatorie, în laborator |
| Pondere | 20% din nota finală |

Nota de laborator reprezintă 50% din nota finală: prezența 10%, Tema 1 10%, Tema 2 20% și testul 10%.

### Cum se leagă componentele

```
LAPTOP                         │    MAȘINA VIRTUALĂ
                               │
Browser ──HTTP──▶ VirtualBox ──┼──▶ Nginx ──FastCGI──▶ PHP-FPM ──SQL──▶ MySQL
port 8017         8017 → 80    │    port 80            codul PHP        app_popescu
```

Browserul trimite cererea la portul 8017 al laptopului. VirtualBox o duce, prin regula de port forwarding din Tema 1, la portul 80 din mașină, unde ascultă Nginx. Nginx primește toate cererile. Fișierele statice (CSS, JavaScript, imagini) le trimite direct înapoi. Cererile pentru fișierele `.php` le dă mai departe la PHP-FPM, care rulează codul, citește sau scrie în MySQL și întoarce pagina HTML gata făcută.

FastCGI este felul în care Nginx îi transmite cererea lui PHP-FPM. Îl recunoașteți în configurația Nginx, la linia `fastcgi_pass`.

**Tema nu se notează fără prezentare.** La prezentare vă arătați aplicația pe laptopul vostru și răspundeți la câteva întrebări despre cod. Ce nu puteți explica nu se punctează, chiar dacă funcționează.

## Datele voastre personale

Folosiți aceleași valori ca în Tema 1, plus câteva noi. Capturile și codul cu alte nume nu sunt acceptate.

| Valoarea | Regula | Exemplu: Ioana Popescu, nr. 17 |
| --- | --- | --- |
| `N`, serverul, utilizatorul Linux, porturile | ca în Tema 1 | 17, `srv-popescu`, `ipopescu`, SSH 2217, site 8017 |
| Numele aplicației | `app-` + numele de familie + `.local` | `app-popescu.local` |
| Folderul aplicației | `/var/www/` + numele aplicației | `/var/www/app-popescu.local` |
| Baza de date | `app_` + numele de familie | `app_popescu` |
| Utilizatorul MySQL al aplicației | numele de familie + `_app` | `popescu_app` |

Aplicația se conectează la MySQL cu utilizatorul ei, care are drepturi **doar** pe baza ei de date, nu cu `root`.

Cele două site-uri din Tema 1 pot rămâne pe server, lângă aplicație.

Adăugați `app-popescu.local` în fișierul `hosts` din Windows, la aceeași linie cu site-urile din Tema 1:

```text
127.0.0.1    popescu.local    blog-popescu.local    app-popescu.local
```

### Dacă nu ați făcut Tema 1

Aveți nevoie mai întâi de mașina virtuală. Urmați din [Tema 1](Tema-1-Propriul-server-web-folosind-Nginx):

1. tabelul **Datele voastre personale**, ca să vă stabiliți `N`, numele serverului, utilizatorul și porturile;
2. **Partea A** în întregime (A1–A9): VirtualBox, Ubuntu Server, rețeaua, conectarea din PowerShell și din VS Code, snapshot-ul;
3. din **Partea B**, doar instalarea Nginx (cerința B1) și pasul **Cum ajunge browserul la numele site-urilor**, în care adăugați în fișierul `hosts` din Windows numele `app-popescu.local`. Cele două site-uri și experimentele din Partea C nu sunt necesare pentru Tema 2.

Capturile și raportul Temei 1 nu se mai cer, iar Tema 1 nu se mai poate preda.

## Subiectul aplicației

Alegeți unul dintre cele 22 de subiecte de mai jos sau veniți cu o propunere proprie. Fiecare subiect are un tabel principal și un tabel de categorii, legat de el.

1. **Bibliotecă personală.** Cărți: titlu, autor, an, citită sau nu, notă. Categorii: genuri.
2. **Rețete.** Rețete: nume, timp de preparare, porții, dificultate (ușoară, medie, dificilă), mod de preparare. Categorii: tipuri de fel (supă, desert...).
3. **Evenimente din oraș.** Evenimente: nume, dată, oră, loc, prețul biletului (0 dacă intrarea e liberă). Categorii: tipuri (concert, teatru, conferință...).
4. **Inventarul casei.** Obiecte: nume, cantitate, preț, data achiziției. Categorii: camere.
5. **Cheltuieli personale.** Cheltuieli: descriere, sumă, dată. Categorii: mâncare, transport, chirie...
6. **Filme și seriale.** Titluri: nume, an, durată, văzut sau nu, notă. Categorii: genuri.
7. **Jurnal de antrenamente.** Antrenamente: dată, durată, distanță (poate lipsi, de exemplu la sală), observații. Categorii: tipuri de sport.
8. **Plante de apartament.** Plante: nume, locul din casă, data ultimei udări, intervalul de udare în zile. Categorii: tipuri (suculente, ferigi...).
9. **Colecție de albume muzicale.** Albume: titlu, artist, an, format (vinil, CD, digital), notă. Categorii: genuri muzicale.
10. **Jocuri video.** Jocuri: titlu, an, ore jucate, terminat sau nu. Categorii: platforme (PC, consolă, telefon).
11. **Călătorii.** Destinații: oraș, țară, data, bugetul, vizitată sau planificată. Categorii: tipuri (city break, munte, mare...).
12. **Sarcini și proiecte.** Sarcini: titlu, termen, prioritate de la 1 la 5, terminată sau nu. Categorii: proiecte.
13. **Notițe de curs.** Notițe: titlu, dată, conținut (text lung, de tip `TEXT`), importantă sau nu. Categorii: materii.
14. **Garderobă.** Haine: nume, mărime, culoare, preț, sezon. Categorii: tipuri (bluze, pantofi, geci...).
15. **Adăpost de animale.** Animale: nume, vârstă, data sosirii, adoptat sau nu. Categorii: specii.
16. **Întreținerea mașinii.** Intervenții: dată, kilometri, cost, descriere. Categorii: tipuri (revizie, anvelope, reparații...).
17. **Abonamente lunare.** Abonamente: serviciu, preț lunar, data reînnoirii, activ sau nu. Categorii: streaming, software, sală...
18. **Cursuri online.** Cursuri: titlu, platformă, ore, progres în procente, terminat sau nu. Categorii: domenii.
19. **Rezultate sportive.** Meciuri: echipa gazdă, echipa oaspete, dată, scorul fiecăreia (lipsește dacă meciul nu s-a jucat încă). Categorii: competiții.
20. **Jocuri de societate.** Jocuri: nume, număr minim și maxim de jucători, durată, vârsta minimă. Categorii: tipuri (strategie, party, cooperative...).
21. **Acțiuni de voluntariat.** Acțiuni: nume, dată, loc, ore, voluntari necesari. Categorii: cauze (mediu, educație, animale...).
22. **Apartamente de închiriat.** Anunțuri: titlu, suprafață în m², camere, preț lunar, disponibil sau nu. Categorii: cartiere (toate apartamentele sunt din același oraș).

Indiferent de subiect, aplicația are aceleași cerințe și se punctează la fel. Unele câmpuri nu au valoare la toate înregistrările: distanța la un antrenament de sală sau scorul unui meci care nu s-a jucat încă. Pentru ele, coloana acceptă `NULL`, iar câmpul din formular nu e obligatoriu. Când nu există valoare, salvați `NULL`, nu `0`: un scor de 0 înseamnă că meciul s-a jucat și nu s-a marcat.

**Puteți veni și cu propriile sugestii.** Un subiect propus de voi e binevenit, dacă are aceeași structură: un tabel principal, cu câteva tipuri de câmpuri (text, număr, dată, da/nu), și un tabel de categorii. Descrieți-l în e-mail în două-trei propoziții.

## Structura orientativă

Puteți organiza fișierele cum vreți. Ca punct de plecare, o structură posibilă este:

```
/var/www/app-popescu.local/
├── index.php        lista publică, cu căutare și filtru
├── detalii.php      pagina de detalii a unei înregistrări
├── login.php
├── logout.php
├── admin/           paginile de adăugare, modificare și ștergere
├── inc/             conexiunea la baza de date, funcțiile, antetul și subsolul (blocat în Nginx)
└── assets/          fișierul CSS, fișierele JavaScript, imaginile
```

## Cerințele

Pentru fiecare cerință faceți captura din coloana a treia. Unde scrie o comandă, o rulați pe mașina virtuală, iar în captură trebuie să se vadă **comanda și rezultatul ei**. Înlocuiți `popescu` cu numele vostru, iar `TABEL` și `CATEGORII` cu numele tabelelor voastre. Unde apare o cale, ca `/admin/adauga.php`, puneți calea fișierului vostru.

### Serverul

| Nr. | Cerința | Captura pentru raport |
| --- | --- | --- |
| S1 | Pe mașina virtuală sunt instalate PHP-FPM și MySQL și pornesc singure după repornirea mașinii. | După o repornire (`sudo reboot`), rezultatul comenzilor `uptime` și `systemctl status nginx mysql 'php*-fpm.service' --no-pager -n 0`. Trebuie să se vadă `enabled` și `active (running)` la toate trei. Scrieți `'php*-fpm.service'` exact așa, cu ghilimele: steluța acoperă orice versiune de PHP (de exemplu `php8.3-fpm`). |
| S2 | Aplicația răspunde la `http://app-popescu.local:8017`, din browserul laptopului, cu un bloc `server` propriu în Nginx. | Browserul de pe Windows, cu `http://app-popescu.local:8017`, și rezultatul comenzii `ls -l /etc/nginx/sites-enabled/`. |
| S3 | Din browser se pot deschide doar paginile aplicației și fișierele din `assets/` (CSS, JavaScript, imagini). Celelalte fișiere (funcțiile, conexiunea la baza de date) nu pot fi deschise. Nu lăsați exporturi `.sql` sau copii de siguranță în folderul aplicației. | Rezultatul comenzii `curl -I -H "Host: app-popescu.local" localhost/inc/db.php`, cu calea fișierului vostru de conexiune la baza de date. Răspunsul trebuie să fie `403` sau `404`, nu `200`. |

### Baza de date

| Nr. | Cerința | Captura pentru raport |
| --- | --- | --- |
| D1 | Baza `app_popescu` are cel puțin două tabele, cel principal și cel de categorii, legate printr-o cheie străină. Alegeți ce se întâmplă cu înregistrările când se șterge o categorie și explicați alegerea în raport, la „Trei decizii”. | Rezultatul comenzii `sudo mysql -e "SHOW CREATE TABLE app_popescu.TABEL\G"`, pentru tabelul principal. |
| D2 | Fiecare coloană are tipul potrivit: numerele sunt numere, datele sunt date, nu text. | Rezultatul comenzii `sudo mysql -e "DESCRIBE app_popescu.TABEL"`. |
| D3 | Aplicația se conectează cu utilizatorul `popescu_app`, care are drepturi doar pe `app_popescu`. | Rezultatul comenzii `sudo mysql -e "SHOW GRANTS FOR 'popescu_app'@'localhost'"`. |
| D4 | La predare, baza are cel puțin 10 înregistrări în tabelul principal și 3 categorii. | Rezultatul comenzii `sudo mysql app_popescu -e "SELECT COUNT(*) FROM TABEL; SELECT COUNT(*) FROM CATEGORII"`. |

### Funcționalitatea

| Nr. | Cerința | Captura pentru raport |
| --- | --- | --- |
| F1 | O pagină publică cu lista înregistrărilor, cu numele categoriei afișat lângă fiecare. | Browserul, cu lista înregistrărilor. |
| F2 | Căutare după un câmp text și filtrare după categorie, cu GET. | Browserul, după o căutare și un filtru pe categorie. În bara de adrese trebuie să se vadă parametrii, de exemplu `?q=...&categorie=...`. |
| F3 | O pagină de detalii pentru fiecare înregistrare. | Browserul, cu pagina de detalii a unei înregistrări. |
| F4 | Adăugare, modificare și ștergere de înregistrări, prin formulare trimise cu POST. | Browserul, cu formularul de modificare completat, înainte de trimitere. |
| F5 | Adăugarea, modificarea și ștergerea sunt posibile doar după autentificare, cu pagină de login și buton de logout. Parola e păstrată în baza de date ca hash, nu în clar. | Rezultatul comenzii `sudo mysql app_popescu -e "SELECT * FROM utilizatori"`, cu numele tabelului vostru de utilizatori. Parola trebuie să apară ca hash, de exemplu `$2y$10$...`, nu în clar. |
| F6 | După adăugare, modificare sau ștergere, browserul e trimis la altă pagină (Post/Redirect/Get). | DevTools (**F12**) → **Network**, cu **Preserve log** bifat, după ce ați adăugat o înregistrare: se vede cererea `POST` cu codul `302`, urmată de cererea `GET` cu codul `200`. |

### Securitatea

| Nr. | Cerința | Captura pentru raport |
| --- | --- | --- |
| P1 | Toate datele primite sunt verificate pe server. La date greșite, utilizatorul vede ce anume e greșit. | Formularul de adăugare trimis cu date greșite, cu mesajele de eroare venite de la server. Opriți întâi verificările din browser, în această ordine:<br>1. Deschideți pagina cu formularul.<br>2. În DevTools, **Ctrl+Shift+P** → *Disable JavaScript* → **Enter**.<br>3. În **Elements**, adăugați atributul `novalidate` la `<form>`. Atributul se pierde la reîncărcarea paginii, deci adăugați-l chiar înainte de trimitere.<br>4. Completați date greșite și trimiteți formularul. |
| P2 | Interogările SQL folosesc instrucțiuni pregătite (*prepared statements*). Nicio valoare primită nu e lipită direct în textul unei interogări. | Nu se cere captură. Puneți în raport, sub formă de text, o interogare din codul vostru care primește o valoare de la utilizator. |
| P3 | Tot ce vine de la utilizator sau din baza de date e trecut prin `htmlspecialchars()` la afișare, inclusiv în atributul `value` al câmpurilor din formulare. | Browserul, cu lista în care ați adăugat o înregistrare cu numele `<b>test</b>`. Trebuie să apară exact textul `<b>test</b>`, nu cuvântul *test* îngroșat. |
| P4 | Paginile de administrare verifică sesiunea și se opresc imediat dacă utilizatorul nu e autentificat. | Rezultatul comenzii `curl -i -H "Host: app-popescu.local" localhost/admin/adauga.php`, fără să fiți autentificați. Trebuie să se vadă redirecționarea spre pagina de login (`302` și `Location:`) și niciun conținut din pagina de administrare. |

### Interfața: HTML și CSS

| Nr. | Cerința | Captura pentru raport |
| --- | --- | --- |
| H1 | Antetul, meniul și subsolul sunt scrise o singură dată și incluse în toate paginile. | Nu se cere captură. Puneți în raport, sub formă de text, începutul unei pagini, cu liniile care includ antetul și subsolul. |
| H2 | HTML semantic: `header`, `nav`, `main`, `footer`, titluri în ordine, etichete `label` pentru toate câmpurile. | Nu se cere captură. Puneți în raport, sub formă de text, HTML-ul primit de browser pentru pagina cu lista (**Ctrl+U** în browser), până la primele două înregistrări. |
| H3 | Un singur fișier CSS, scris de voi. Fără Bootstrap, Tailwind sau alte biblioteci CSS, inclusiv biblioteci de iconuri (de exemplu Font Awesome). Sunt permise un font extern, de exemplu din Google Fonts, și iconuri ca imagini SVG. | Rezultatul comenzii `find /var/www/app-popescu.local -name "*.css" -o -name "*.js"`. |
| H4 | Paginile se citesc ușor pe telefon (verificat în DevTools, la 375 px lățime). | Browserul, cu DevTools în modul telefon (**Ctrl+Shift+M**), la 375 px lățime, pe pagina cu lista. |
| H5 | Aplicația are un aspect unitar și îngrijit: aceleași culori și fonturi pe toate paginile, spații egale între elemente, butoane și câmpuri stilizate (nu cele implicite ale browserului), stare vizibilă la trecerea cu mouse-ul și la selectare (`:hover`, `:focus`), mesajele de eroare și de succes evidențiate prin culoare. | Două pagini diferite ale aplicației, una lângă alta: lista și formularul de adăugare. |

### JavaScript

| Nr. | Cerința | Captura pentru raport |
| --- | --- | --- |
| J1 | Validarea formularului de adăugare în timp ce utilizatorul scrie, cu un mesaj afișat de codul vostru JavaScript lângă câmp, nu doar mesajele afișate automat de browser pentru `required` sau `type`. Validarea pe server (P1) rămâne. | Formularul de adăugare, cu mesajul de eroare afișat lângă câmp în timp ce scrieți. |
| J2 | Confirmare înainte de ștergere, fără `alert` sau `confirm`: un mesaj în pagină, cu butoanele **Șterge** și **Renunță**. **Șterge** trimite formularul cu POST (F4), iar **Renunță** închide mesajul. | Mesajul de confirmare a ștergerii, afișat în pagină. |
| J3 | Încă o funcționalitate aleasă de voi, de exemplu: căutare care filtrează lista fără reîncărcarea paginii, un contor de caractere, comutarea între temă deschisă și închisă, meniul pentru telefon. | O captură în care se vede ce face funcționalitatea aleasă. În raport, explicați-o. |

JavaScript-ul stă în fișiere `.js` separate, nu în atribute ca `onclick` în HTML.

## Ce predați

Un singur e-mail la dariaandone03@gmail.com, cu subiectul `Tema 2 - Nume Prenume - grupa`, de exemplu `Tema 2 - Popescu Ioana - 1234`, și două fișiere atașate.

### 1. Arhiva `Tema2_Nume_Prenume.zip`

- folderul aplicației, `/var/www/app-popescu.local`, cu tot codul;
- `baza.sql`: exportul bazei de date, făcut cu `mysqldump`, cu structura și înregistrările;
- `nginx.conf`: fișierul de configurare Nginx al aplicației.


### 2. Raportul `Tema2_Nume_Prenume.pdf`


1. **Prima pagină:** numele, grupa, tabelul cu datele personale și subiectul ales, într-o propoziție.
2. **Baza de date:** comenzile `CREATE TABLE`, sub formă de text, și o propoziție despre legătura dintre tabele.
3. **Paginile:** o listă cu fișierele aplicației și rolul fiecăruia, într-un rând.
4. **Cerințele:** pentru fiecare cerință, captura cerută în tabelul cerințelor (S1–J3) și fișierul în care e rezolvată.
5. **Trei decizii:** trei alegeri pe care le-ați făcut în cod și de ce. De exemplu: ce reguli de validare ați pus pentru un câmp, ce se întâmplă cu înregistrările când ștergeți o categorie, ce ați ales pentru J3.
6. **O problemă:** o eroare care v-a blocat, cum ați găsit cauza (jurnal, DevTools, `curl`) și cum ați rezolvat-o.
7. **Cum am folosit AI:** ca la Tema 1, două-trei propoziții: la ce parte, de ce și ce ați făcut cu răspunsul.

Regulile pentru capturi sunt cele de la Tema 1: se vede promptul cu numele serverului vostru în terminal și bara de adrese cu `app-popescu.local` în browser. Codul și configurațiile se pun sub formă de text, nu ca imagine.

## Prezentarea în laborator

Fiecare student își prezintă aplicația în laborator, pe laptopul lui.

## Punctajul

| Criteriu | Cerințe | Puncte |
| --- | --- | --- |
| Serverul | S1–S3 | 10 |
| Baza de date | D1–D4 | 15 |
| Funcționalitatea | F1–F6 | 25 |
| Securitatea | P1–P4 | 15 |
| Interfața | H1–H5 | 10 |
| JavaScript | J1–J3 | 10 |
| Raportul | secțiunile 1–7 | 5 |
| Prezentarea | în laborator | 10 |
| **Total** | | **100** |

Prezentarea este obligatorie. Fără prezentare, tema primește 0 puncte, oricât de bine ar funcționa aplicația. Cele 10 puncte de la prezentare se acordă pentru cum vă prezentați aplicația și cum răspundeți la întrebări.

Reguli:

- O cerință care funcționează, dar pe care nu o puteți explica la prezentare, nu se punctează.
- Folosirea AI nu scade nota, dacă e declarată în raport. Codul pe care nu îl înțelegeți, da.
