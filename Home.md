# Laboratoare de tehnologii web

Aici găsiți materialele pentru laboratoarele de tehnologii web. La finalul fiecărei pagini veți găsi linkul către pasul următor.

## Laborator 1: Server web cu Nginx

La sfârșitul laboratorului veți avea propriul server web, instalat și configurat de voi, pe un server Linux accesibil de la distanță.

### Pașii laboratorului

1. [Mediul de lucru](Lab1-0-Mediul-de-lucru) — containerul și mediul de laborator

2. [Conectarea](Lab1.1-Conectare) — SSH și VS Code

3. [Primii pași în terminal](Lab1.2-Terminal) — comenzile Linux de bază

4. [Instalarea și pornirea Nginx](Lab1.3-Instalare-Nginx) — instalarea și verificarea serverului web

5. [Cerere și răspuns](Lab1.4-Cerere-si-raspuns) — HTTP și jurnalele Nginx

6. [Propria pagină](Lab1.5-Pagina-ta) — publicarea unei pagini HTML

7. [Propriul server web: al doilea site](Lab1.6-Al-doilea-site) — configurarea unui al doilea site

### Opțional

* [Provocări opționale](Lab1-Provocari) — pagina 404 proprie

## Laborator 2: Mai multe servere, un singur punct de intrare

La sfârșitul laboratorului, Nginx va primi toate cererile și le va împărți între mai multe site-uri și mai multe servere, așa cum funcționează multe site-uri reale.

### Pașii laboratorului

1. [Apache lângă Nginx](Lab2.1-Apache) — al doilea server web, pe alt port

2. [Reverse proxy](Lab2.2-Reverse-proxy) — Nginx transmite cererile către Apache

3. [Mai multe site-uri pe același port](Lab2.3-Virtual-hosts) — antetul `Host` și virtual hosts

4. [Load balancing](Lab2.4-Load-balancing) — împărțirea cererilor între servere

### Opțional

* [Provocări opționale](Lab2-Provocari) — ponderi, redirecționări, securitate

## Laborator 3: Securitate

La sfârșitul laboratorului veți ști de ce un server refuză accesul, cum se protejează o zonă cu parolă și de ce parola are nevoie de HTTPS ca să fie cu adevărat protejată.

### Pașii laboratorului

1. [Permisiuni și 403](Lab3.1-Permisiuni) — cine are voie să citească fișierele și listarea folderelor

2. [Autentificare Basic](Lab3.2-Autentificare) — utilizator, parolă și codul `401`

3. [HTTPS](Lab3.3-HTTPS) — certificate și interceptarea traficului

4. [Limitarea cererilor](Lab3.4-Limitarea-cererilor) — protecție împotriva cererilor în rafală

### Opțional

* [Provocări opționale](Lab3-Provocari) — redirecționare spre HTTPS, acces după adresă, fișiere ascunse

## Laborator 4: Performanță și proiect final

La sfârșitul laboratorului veți configura singuri un site complet și veți ști ce urmează după un server static.

### Pașii laboratorului

1. [Cache și compresie](Lab4.1-Cache-si-compresie) — `304`, `Cache-Control` și gzip

2. [Analiza jurnalelor](Lab4.2-Analiza-jurnalelor) — o zi din viața unui site, în mii de linii

3. [Proiect: site de producție](Lab4.3-Proiect) — totul, de la zero, cu verificare automată

4. [Ce nu poate face un server static](Lab4.4-Limitele-serverului-static) — formulare și pasul spre programare

## Resurse

* [Comenzi](Comenzi) — lista comenzilor folosite în laborator
* [Probleme frecvente](Probleme-frecvente) — erorile întâlnite des și rezolvarea lor
