# Laborator 14: Pregătire

**Obiectiv:** aduceți containerul în starea de care are nevoie acest laborator. Laboratorul 14 nu depinde de laboratoarele anterioare: ajunge să urmați această pagină, chiar dacă ați lipsit data trecută sau ați primit alt container.

Tema laboratorului: **Indexuri, utilizatori și copii de siguranță**. Pregătiți baza de date pentru o aplicație reală: rapidă și cu sute de mii de rânduri, sigură când lucrează mai mulți oameni deodată, cu un utilizator propriu pentru site și cu o copie de siguranță.

## 1. Conectarea

Vă conectați prin SSH la containerul primit la laborator, cu `PORT_SSH`. Dacă nu ați mai făcut asta, urmați pașii din [Conectare](Lab1.1-Conectare).

| Nume        | La ce folosește                             | Port în container |
| ----------- | ------------------------------------------- | ----------------- |
| `PORT_SSH`  | conectarea prin SSH                         | 22                |
| `PORT_SITE` | site-ul, din browser: `http://IP:PORT_SITE` | 80                |

## 2. Pregătiți containerul

Copiați și rulați **o singură comandă**:

```bash
curl -fsSL https://raw.githubusercontent.com/dariaandone/pw-labs/main/setup/lab14.sh | bash
```

Scriptul:

1. instalează Nginx, PHP și MySQL, dacă lipsesc, și le pornește;
2. creează folderul `~/site` cu site-ul cafenelei de la finalul Laboratorului 10;
3. creează folderul `~/date` cu rezervările din ultimele zile și din următoarele două săptămâni;
4. creează baza de date `cafenea` de la finalul Laboratorului 13: produsele împărțite în categorii și rezervările;
5. configurează Nginx pentru PHP;
6. verifică dacă serverul web și MySQL răspund.

La final trebuie să vedeți:

```text
Gata! Serverul raspunde cu 200, iar MySQL ruleaza.
```

> [!TIP]
> Dacă rulați scriptul a doua oară, nimic nu se pierde: site-ul existent e mutat în `site-vechi-...`, datele în `date-vechi-...`, iar o bază de date `cafenea` existentă e salvată în `cafenea-vechi-....sql`, în folderul personal.

## 3. Verificați

În terminal:

```bash
sudo mysql cafenea -e "SHOW TABLES; SELECT COUNT(*) FROM rezervari;"
```

Trebuie să vedeți tabelele `categorii`, `produse` și `rezervari` și 48 de rezervări.

Dacă primiți `Can't connect to local MySQL server through socket`, porniți MySQL: `sudo service mysql start`.

## 4. Pregătiți-vă locul de lucru

1. Un terminal cu MySQL, deschis tot laboratorul:

```bash
sudo mysql cafenea
```

2. Un al doilea terminal pentru comenzi obișnuite.
3. Opțional, în VS Code, folderul `/home/student/sql`, pentru comenzile lungi.
4. Pentru pagina 2, un al **treilea** terminal, tot cu `sudo mysql cafenea`.

**Pasul următor:** [1. Indexuri](Lab14.1-Indexuri)
