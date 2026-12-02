# PS 4 · Authority Gap

`app.py` startet die Streamlit-App und bindet die drei Seiten aus `pages/` ein. Die Seite **Paper summary** öffnet sich beim Start. In `data/` kommen die Datensätze für die App.

## Lokal starten

Wenn die lokale Umgebung bereits eingerichtet ist, starte die App aus dem Hauptordner des Repositorys:

```powershell
Set-Location 'PS 4/App'
.\.venv\Scripts\python.exe -m streamlit run app.py
```

## Umgebung auf einem neuen Rechner einrichten

Die folgenden Befehle verwenden Python 3.12 und den Windows-Python-Launcher. Führe sie in PowerShell im Hauptordner des Repositorys aus:

```powershell
Set-Location 'PS 4/App'
py -3.12 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r ../../requirements.txt
.\.venv\Scripts\python.exe -m streamlit run app.py
```

Streamlit zeigt die lokale Adresse im Terminal an. Mit `Ctrl+C` beendest du den Server.
