# Laboratoare de tehnologii web

Aici găsiți materialele pentru laboratoarele de tehnologii web. La finalul fiecărei pagini veți găsi linkul către pasul următor.

## Progresia

| Laborator | Ce faceți                                  |
| --------- | ------------------------------------------ |
| 1         | Învățați instrumentele                     |
| 2         | Investigați probleme                       |
| 3         | Depanați și securizați                     |
| 4         | Analizați incidente și proiectați          |

Pe măsură ce avansați, laboratoarele devin **intenționat mai puțin ghidate**. În Laboratorul 1 primiți comenzile pas cu pas. Din Laboratorul 2 primiți o problemă și instrumentele, iar soluția o găsiți voi. În Laboratorul 4 și în proiect primiți doar cerințele. Scopul este trecerea de la executarea unor comenzi la depanare și proiectare: să puteți rezolva și probleme pe care nu le-ați mai văzut.

## Laborator 1: Server web cu Nginx

La sfârșitul laboratorului veți avea propriul server web, instalat și configurat de voi, pe un server Linux accesibil de la distanță.

### Pașii laboratorului

1. [Mediul de lucru](Lab1.0-Mediul-de-lucru) — containerul și mediul de laborator

2. [Conectarea](Lab1.1-Conectare) — SSH și VS Code

3. [Primii pași în terminal](Lab1.2-Terminal) — comenzile Linux de bază

4. [Instalarea și pornirea Nginx](Lab1.3-Instalare-Nginx) — instalarea și verificarea serverului web

5. [Cerere și răspuns](Lab1.4-Cerere-si-raspuns) — HTTP și jurnalele Nginx

6. [Propria pagină](Lab1.5-Pagina-ta) — publicarea unei pagini HTML

7. [Propriul server web: al doilea site](Lab1.6-Al-doilea-site) — configurarea unui al doilea site

### Opțional

* [Provocări opționale](Lab1-Provocari) — pagina 404 proprie

## Cum lucrăm

Din Laboratorul 2, paginile nu mai dau toate comenzile. Fiecare exercițiu pornește de la o problemă:

1. **Problema:** ce nu funcționează sau ce trebuie construit.
2. **Predicție:** înainte de o comandă, spuneți ce credeți că se va întâmpla.
3. **Investigație:** folosiți `curl -v`, jurnalele și configurația ca să aflați ce se întâmplă de fapt.
4. **Rezolvare:** faceți modificarea.
5. **Verificare:** demonstrați cu o comandă că funcționează.
6. **Checkpoint:** explicați de ce funcționează.
7. **Challenge:** aplicați ideea într-o situație nouă (provocările opționale).

Paginile laboratoarelor vă dau informația necesară pentru a înțelege conceptul, dar nu și soluția problemei. Dacă vă blocați, fiecare laborator are o pagină de indicii, cu ajutor pas cu pas și soluția completă ca ultim pas. Încercați întâi singuri.

## Laborator 2: Mai multe servere, un singur punct de intrare

La sfârșitul laboratorului, Nginx va primi toate cererile și le va împărți între mai multe site-uri și mai multe servere, așa cum funcționează multe site-uri reale.

### Pașii laboratorului

1. [Apache lângă Nginx](Lab2.1-Apache) — al doilea server web, pe alt port

2. [Reverse proxy](Lab2.2-Reverse-proxy) — Nginx transmite cererile către Apache

3. [Mai multe site-uri pe același port](Lab2.3-Virtual-hosts) — antetul `Host` și virtual hosts

4. [Load balancing](Lab2.4-Load-balancing) — împărțirea cererilor și căderea unui server

### Opțional

* [Provocări opționale](Lab2-Provocari) — ponderi, redirecționări, Apache ascuns
* [Indicii pentru Lab 2](Indicii-Lab2)

## Laborator 3: Securitate

La sfârșitul laboratorului veți ști să diagnosticați un acces refuzat, să protejați o zonă cu parolă, să demonstrați de ce parola are nevoie de HTTPS și să limitați cererile unui client.

### Pașii laboratorului

1. [Permisiuni](Lab3.1-Permisiuni) — trei incidente: 403, 404 și un folder care spune prea mult

2. [Autentificare Basic](Lab3.2-Autentificare) — utilizator, parolă și codul `401`

3. [HTTPS](Lab3.3-HTTPS) — certificate și interceptarea traficului

4. [Limitarea cererilor](Lab3.4-Limitarea-cererilor) — prea multe cereri și codul `429`

### Opțional

* [Provocări opționale](Lab3-Provocari) — rafale permise, HTTPS obligatoriu, acces după adresă, fișiere ascunse
* [Indicii pentru Lab 3](Indicii-Lab3)

## Laborator 4: Performanță, incidente și proiect final

La sfârșitul laboratorului veți investiga un incident real dintr-un jurnal, veți configura singuri un site complet și veți ști ce urmează după un server static.

### Pașii laboratorului

1. [Cache și compresie](Lab4.1-Cache-si-compresie) — `304`, `Cache-Control` și gzip

2. [Analiza jurnalelor](Lab4.2-Analiza-jurnalelor) — incidentul de la cafenea

3. [Proiect: site de producție](Lab4.3-Proiect) — cerințe, verificare automată, demonstrație

4. [Ce nu poate face un server static](Lab4.4-Limitele-serverului-static) — de la server web la aplicație web

### Opțional

* [Indicii pentru Lab 4](Indicii-Lab4)

## Resurse

* [Cum depanezi un server web](Depanare) — metoda pas cu pas
* [Probleme frecvente](Probleme-frecvente) — după simptom: ce vedeți și ce înseamnă
* [Comenzi](Comenzi) — lista comenzilor folosite în laborator
