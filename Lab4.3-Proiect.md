# 3. Proiect: site de producție

**Obiectiv:** configurați singuri, de la zero, un site complet, folosind tot ce ați învățat în cele patru laboratoare.

Până acum ați urmat pași dați. În acest proiect primiți doar **cerințele**, ca un administrator care primește o comandă de la un client. Cum le îndepliniți decideți voi.

> [!TIP]
> Toate cerințele au fost rezolvate deja, separat, în laboratoarele anterioare. Lângă fiecare cerință găsiți pagina unde a apărut. Recitiți-o dacă nu știți cum să începeți.
>
> Nu este obligatoriu să folosiți aceeași configurație ca în laboratoarele anterioare. Trebuie respectat comportamentul cerut.

## Comanda clientului

Un client vrea un site de prezentare personală, la adresa `portofoliu.local`. Iată ce cere:

| Nr. | Cerință                                                                            | Unde ați mai văzut      |
| --- | ---------------------------------------------------------------------------------- | ----------------------- |
| 1   | Fișierele site-ului sunt în `/var/www/portofoliu`                                   | Lab 1.6                 |
| 2   | Site-ul răspunde la numele `portofoliu.local`, nu pe un port separat                | Lab 2.3                 |
| 3   | Site-ul funcționează prin HTTPS                                                     | Lab 3.3                 |
| 4   | Cine accesează site-ul prin HTTP este trimis automat spre HTTPS                     | Lab 3, provocarea 2     |
| 5   | Există o pagină `index.html` și o pagină `despre.html`                              | Lab 1.5                 |
| 6   | Paginile care nu există afișează o pagină 404 proprie                               | Lab 1, provocări        |
| 7   | Adresa veche `/vechi.html` trimite permanent spre `/despre.html`                    | Lab 2, provocarea 3     |
| 8   | Zona `/admin/` este protejată cu utilizator și parolă                               | Lab 3.2                 |
| 9   | Fișierele din `/stil/` sunt păstrate de browser o oră și sunt comprimate            | Lab 4.1                 |
| 10  | Fișierele ascunse (care încep cu punct) nu pot fi descărcate                        | Lab 3, provocarea 4     |
| 11  | Site-ul are propriul jurnal: `/var/log/nginx/portofoliu.access.log`                 | nou, vezi indiciul      |

Puneți toată configurația într-un singur fișier: `/etc/nginx/sites-available/portofoliu`.

## Cum începeți

1. Creați folderul și fișierele site-ului (cerințele 1, 5, 6, 8 și 9).
2. Scrieți configurația, începând doar cu cerințele 2 și 3.
3. Activați site-ul, testați cu `sudo nginx -t`, aplicați cu `reload`.
4. Verificați că pagina principală funcționează.
5. Adăugați celelalte cerințe **una câte una**, cu `nginx -t` și verificare după fiecare.

> [!WARNING]
> Nu scrieți toată configurația deodată. Dacă apar cinci erori simultan, e greu de găsit care e de vină. O cerință, un test.

## Cum testați

Site-ul răspunde la numele `portofoliu.local`. Din container, testați cu:

```bash
curl -I -H "Host: portofoliu.local" http://localhost/
curl -k --resolve portofoliu.local:443:127.0.0.1 https://portofoliu.local/
```

`--resolve` îi spune lui `curl`: „pentru `portofoliu.local` pe portul 443, folosește adresa `127.0.0.1`”. Este echivalentul fișierului `hosts` din Lab 2.3.

Din browser, puteți folosi fișierul `hosts` ca în [Lab 2.3](Lab2.3-Virtual-hosts) și accesa `https://portofoliu.local:PORT_HTTPS`.

## Indicii

Încercați întâi fără ele. Pentru proiect nu există soluție completă publicată.

<details>
<summary>Cerința 4: redirecționarea spre HTTPS</summary>

Aveți nevoie de **două** blocuri `server` cu același `server_name`: unul pe portul 80, care doar redirecționează, și unul pe portul 443, cu tot restul configurației. Nu uitați portul extern în adresa de redirecționare.

</details>

<details>
<summary>Cerința 7: redirecționarea fără port greșit</summary>

`return 301 /despre.html;` trimite o adresă fără nume și port, iar Nginx o completează cu portul lui intern. Adăugați în blocul `server` directiva:

```nginx
absolute_redirect off;
```

Astfel, browserul primește doar `/despre.html` și păstrează singur adresa și portul la care se află.

Pentru a potrivi exact o singură adresă, folosiți `location = /vechi.html`.

</details>

<details>
<summary>Cerința 11: jurnalul propriu</summary>

Directiva `access_log`, pusă în blocul `server`, stabilește unde se scriu cererile acelui site:

```nginx
access_log /var/log/nginx/portofoliu.access.log;
```

</details>

<details>
<summary>Ce pot reutiliza</summary>

* certificatul din Lab 3.3 (`/etc/ssl/certs/laborator.crt` și cheia lui);
* fișierul de parole din Lab 3.2 (`/etc/nginx/.htpasswd`);
* compresia CSS din Lab 4.1 este deja activă pentru toate site-urile.

</details>

## Verificarea finală

Descărcați scriptul de verificare:

```bash
cd ~
curl -O https://raw.githubusercontent.com/wiki/dariaandone/pw-labs/verifica.sh
bash verifica.sh
```

Scriptul trimite cereri către site și afișează, pentru fiecare cerință, `OK` sau `LIPSĂ`:

```text
[ OK ]  1. HTTP redirecționează spre HTTPS
[ OK ]  2. Pagina principală răspunde prin HTTPS
[LIPSĂ] 4. Pagina 404 este proprie și păstrează codul 404
...
Rezultat: 9 din 10
```

Rulați-l oricât de des doriți. Când toate liniile sunt `OK`, arătați rezultatul cadrului didactic.

> [!NOTE]
> Scriptul nu poate verifica totul. De exemplu, nu știe parola voastră. Cadrul didactic poate cere să vedeți fișierul de configurare și să explicați fiecare bloc.

## Demonstrația

Un site care trece toate verificările nu înseamnă automat că știți de ce funcționează. La evaluare, cadrul didactic va alege câteva cerințe și vă va cere, pentru fiecare:

1. să o demonstrați cu o comandă `curl`, citind din rezultat linia care dovedește cerința;
2. să arătați partea de configurație care o realizează;
3. să explicați ce s-ar întâmpla dacă ați șterge acea parte.

Pregătiți-vă: pentru fiecare cerință, notați comanda de demonstrare și linia din rezultat pe care o arătați.

## Proba de depanare

Lucrați în perechi. Fiecare strică, în secret, **un singur lucru** în site-ul colegului (o permisiune, o directivă, o legătură din `sites-enabled`, un serviciu oprit). Apoi schimbați rolurile:

* rulați `verifica.sh` și observați simptomul;
* formulați o ipoteză;
* investigați cu instrumentele cunoscute (vedeți [Cum depanezi un server web](Depanare));
* reparați și rulați din nou scriptul.

Notați: simptomul, ipoteza, comenzile folosite, cauza, reparația.

## Evaluare

| Criteriu                                              | Pondere |
| ----------------------------------------------------- | ------: |
| Funcționalitate (`verifica.sh`)                       | 40%     |
| Demonstrație și explicație                            | 40%     |
| Proba de depanare                                     | 20%     |

**Pasul următor:** [4. Ce nu poate face un server static](Lab4.4-Limitele-serverului-static)
