# Laborator 18: Pregătire

**Obiectiv:** aduceți containerul în starea de care are nevoie acest laborator. Laboratorul 18 nu depinde de laboratoarele anterioare: ajunge să urmați această pagină, chiar dacă ați lipsit data trecută sau ați primit alt container.

Tema laboratorului: **Utilizatori și autentificare**. Panoul are o singură parolă, scrisă în cod, pe care o știu toți angajații. Azi fiecare angajat primește contul lui, păstrat în baza de date. Apoi legați tot ce ați învățat în Laboratoarele 15–18 de cerințele Temei 2.

## 1. Conectarea

Vă conectați prin SSH la containerul primit la laborator, cu `PORT_SSH`. Dacă nu ați mai făcut asta, urmați pașii din [Conectare](Lab1.1-Conectare).

| Nume        | La ce folosește                             | Port în container |
| ----------- | ------------------------------------------- | ----------------- |
| `PORT_SSH`  | conectarea prin SSH                         | 22                |
| `PORT_SITE` | site-ul, din browser: `http://IP:PORT_SITE` | 80                |

## 2. Pregătiți containerul

Copiați și rulați **o singură comandă**:

```bash
curl -fsSL https://raw.githubusercontent.com/dariaandone/pw-labs/main/setup/lab18.sh | bash
```

Scriptul:

1. instalează Nginx, PHP și MySQL, dacă lipsesc, și le pornește;
2. creează folderul `~/site` cu site-ul cafenelei de la finalul Laboratorului 17: panoul are paginile pentru produse, cu adăugare, modificare și ștergere;
3. creează baza de date `cafenea` de la finalul Laboratorului 17;
4. configurează Nginx pentru PHP;
5. verifică dacă serverul web și MySQL răspund.

La final trebuie să vedeți:

```text
Gata! Serverul raspunde cu 200, iar MySQL ruleaza.
```

> [!TIP]
> Dacă rulați scriptul a doua oară, nimic nu se pierde: site-ul existent e mutat în `site-vechi-...`, iar o bază de date `cafenea` existentă e salvată în `cafenea-vechi-....sql`, în folderul personal.

## 3. Verificați

Autentificați-vă în panou (`cafea-buna`) și deschideți **Produse**. Modificați un preț și verificați că apare în meniu.

Dacă primiți `503` sau `Can't connect to local MySQL server through socket`, porniți MySQL: `sudo service mysql start`. Dacă primiți `502 Bad Gateway`, porniți PHP-FPM: `sudo service php8.3-fpm start`.

## 4. Pregătiți-vă locul de lucru

1. În VS Code: **Remote-SSH**, apoi **File → Open Folder...** → `/home/student/site`.
2. Un terminal cu jurnalul de erori, deschis tot laboratorul:

```bash
sudo tail -f /var/log/nginx/error.log
```

3. Un al doilea terminal pentru MySQL: `sudo mysql cafenea`.
4. Un al treilea terminal pentru comenzi obișnuite.

**Pasul următor:** [1. Tabelul utilizatorilor](Lab18.1-Tabelul-utilizatorilor)
