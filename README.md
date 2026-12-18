# Overview

This is the code used to create the tutorial at [https://www.kingcopeland.com/fam450-corrected-py/](https://www.kingcopeland.com/fam450-corrected-py/).

## Dev container

With Docker running and the VS Code Dev Containers extension installed, open
this repository in VS Code and run **Dev Containers: Reopen in Container**.

- Open Codex in the sidebar or run `codex` in the container terminal and sign in.
- Right-click `index.html` or another HTML file in Explorer and choose
  **Show Preview** (Microsoft Live Preview).
- To use an external browser, run `python -m http.server 8000 --bind 127.0.0.1`
  from the repository root and open [localhost:8000](http://localhost:8000/).
  Stop the server with Ctrl+C.
- Run `bash render.sh` to regenerate the tracked `index.html` from the tutorial.

The image supplies Python 3.15.3, R 4.6.2, and Quarto. It installs Python
packages from `requirements.txt` and restores R packages from `renv.lock`
separately from the local `.venv` and `renv` environments. Rebuild the
container after changing dependencies.
