# Laborator 22: Pregătire

**Obiectiv:** aduceți containerul în starea de care are nevoie acest laborator. Laboratorul 22 nu depinde de laboratoarele anterioare: ajunge să urmați această pagină, chiar dacă ați lipsit data trecută sau ați primit alt container.

Tema laboratorului: **fetch și JSON**. JavaScript-ul a lucrat până acum doar cu ce era deja pe pagină. Azi cere date noi de la server, fără să reîncarce pagina: serverul răspunde nu cu HTML, ci cu date, în formatul JSON.

## 1. Conectarea

Vă conectați prin SSH la containerul primit la laborator, cu `PORT_SSH`. Dacă nu ați mai făcut asta, urmați pașii din [Conectare](Lab1.1-Conectare).

| Nume        | La ce folosește                             | Port în container |
| ----------- | ------------------------------------------- | ----------------- |
| `PORT_SSH`  | conectarea prin SSH                         | 22                |
| `PORT_SITE` | site-ul, din browser: `http://IP:PORT_SITE` | 80                |

## 2. Pregătiți containerul

Copiați și rulați **o singură comandă**:

```bash
curl -fsSL https://raw.githubusercontent.com/dariaandone/pw-labs/main/setup/lab22.sh | bash
```

Scriptul:

1. instalează Nginx, PHP și MySQL, dacă lipsesc, și le pornește;
2. creează folderul `~/site` cu site-ul cafenelei de la finalul Laboratorului 21: „Comanda mea”, confirmarea ștergerii, tema închisă și filtrarea din meniu;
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

Deschideți meniul și adăugați câteva produse la „Comanda mea”. În panou, apăsați **Șterge** la un produs, apoi **Renunță**.

Dacă primiți `503` sau `Can't connect to local MySQL server through socket`, porniți MySQL: `sudo service mysql start`. Dacă primiți `502 Bad Gateway`, porniți PHP-FPM: `sudo service php8.3-fpm start`.

## 4. Pregătiți-vă locul de lucru

1. În VS Code: **Remote-SSH**, apoi **File → Open Folder...** → `/home/student/site`.
2. În browser, DevTools deschis tot laboratorul (**F12**), cu tabul **Console** la vedere. Erorile JavaScript apar acolo, nu în jurnalul serverului.
3. Un terminal pentru comenzi obișnuite.
4. În DevTools → **Network**, filtrul **Fetch/XHR**: arată doar cererile făcute de JavaScript.

**Pasul următor:** [1. JSON din PHP](Lab22.1-JSON-din-PHP)
