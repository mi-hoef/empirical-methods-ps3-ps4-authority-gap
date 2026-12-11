# PS 4: Interactive Website

This Streamlit app summarizes the paper, presents our replication of columns 1 and 3 of Table 2 and Figure 3, and includes three exam-style questions.

## File Structure

- app.py: Entry point for the Streamlit app.
- pages/: Python files for the three website sections.
- data/: Dataset copied from PS3/replication/data/clean_data/.
- design.css: Styles shared by the app pages.

Python dependencies are listed in requirements.txt at the root of the repository.

## Running the App

Run the following commands in PowerShell from the root of the repository:

```powershell
Set-Location 'PS 4/App'
py -3.12 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r ../../requirements.txt
.\.venv\Scripts\python.exe -m streamlit run app.py
```

Open the local URL shown in the terminal.
