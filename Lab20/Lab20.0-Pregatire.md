# Laborator 20: Pregătire

**Obiectiv:** aduceți containerul în starea de care are nevoie acest laborator. Laboratorul 20 nu depinde de laboratoarele anterioare: ajunge să urmați această pagină, chiar dacă ați lipsit data trecută sau ați primit alt container.

Tema laboratorului: **Validarea în timp ce scrieți**. Formularele verifică datele pe server, iar browserul afișează propriile bule de eroare, diferite de la un browser la altul. Azi scrieți voi verificarea în JavaScript, cu mesaje în pagină, lângă fiecare câmp, care apar în timp ce vizitatorul scrie.

## 1. Conectarea

Vă conectați prin SSH la containerul primit la laborator, cu `PORT_SSH`. Dacă nu ați mai făcut asta, urmați pașii din [Conectare](Lab1.1-Conectare).

| Nume        | La ce folosește                             | Port în container |
| ----------- | ------------------------------------------- | ----------------- |
| `PORT_SSH`  | conectarea prin SSH                         | 22                |
| `PORT_SITE` | site-ul, din browser: `http://IP:PORT_SITE` | 80                |

## 2. Pregătiți containerul

Copiați și rulați **o singură comandă**:

```bash
curl -fsSL https://raw.githubusercontent.com/dariaandone/pw-labs/main/setup/lab20.sh | bash
```

Scriptul:

1. instalează Nginx, PHP și MySQL, dacă lipsesc, și le pornește;
2. creează folderul `~/site` cu site-ul cafenelei de la finalul Laboratorului 19: `js/site.js`, legat de toate paginile, cu ziua de azi, „Citește mai mult” și meniul pentru telefon;
3. creează baza de date `cafenea` de la finalul Laboratorului 18, cu utilizatorii `ioana` (parola `Cafea-Ioana-2026`) și `mihai` (parola `Cafea-Mihai-2026`);
4. configurează Nginx pentru PHP;
5. verifică dacă serverul web și MySQL răspund.

La final trebuie să vedeți:

```text
Gata! Serverul raspunde cu 200, iar MySQL ruleaza.
```

> [!TIP]
> Dacă rulați scriptul a doua oară, nimic nu se pierde: site-ul existent e mutat în `site-vechi-...`, iar o bază de date `cafenea` existentă e salvată în `cafenea-vechi-....sql`, în folderul personal.

## 3. Verificați

Deschideți pagina principală, cu DevTools → **Console**: trebuie să apară `site.js a pornit`, fără erori roșii.

Deschideți pagina de rezervare și trimiteți formularul gol. Vedeți bulele de eroare ale browserului.

Dacă primiți `503` sau `Can't connect to local MySQL server through socket`, porniți MySQL: `sudo service mysql start`. Dacă primiți `502 Bad Gateway`, porniți PHP-FPM: `sudo service php8.3-fpm start`.

## 4. Pregătiți-vă locul de lucru

1. În VS Code: **Remote-SSH**, apoi **File → Open Folder...** → `/home/student/site`.
2. În browser, DevTools deschis tot laboratorul (**F12**), cu tabul **Console** la vedere. Erorile JavaScript apar acolo, nu în jurnalul serverului.
3. Un terminal pentru comenzi obișnuite.

**Pasul următor:** [1. Contorul de caractere](Lab20.1-Contorul-de-caractere)
