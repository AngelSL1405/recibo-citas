# Material Receiving Appointments (`recibo-citas`) — Practice 3.1

A web system for scheduling and tracking supplier material receiving appointments at distribution center docks, backed by PostgreSQL 16 and Python/Flask.

## Live Public URLs
- **GitHub Pages (Primary Static Site):** https://angelsl1405.github.io/recibo-citas/
- **Repository:** https://github.com/AngelSL1405/recibo-citas
- **Assigned Project Fork:** https://github.com/AngelSL1405/Data_Warehouse_IJCOPI
- **Assigned Project GitHub Pages:** https://angelsl1405.github.io/Data_Warehouse_IJCOPI/
- **Secondary Static Host 1 (Netlify):** https://gregarious-nougat-2bf1bb.netlify.app/
- **Secondary Static Host 2 (Vercel):** https://recibo-citas-docs-shtp.vercel.app

## Team & Contributions
- **Angel Ignacio Saavedra Lopez (`@AngelSL1405`, Group 3CV4, individual):** Designed and published the static `docs/` site on GitHub Pages and additional static hosts, authored the frontend/backend/hosting research, inspected the assigned repository (`Data_Warehouse_IJCOPI`), and documented the Python/Flask backend choice.

## How to View & Run Locally
Open the live site directly at `https://angelsl1405.github.io/recibo-citas/`, or serve the static `docs/` folder locally from the repository root:

```bash
git clone https://github.com/AngelSL1405/recibo-citas.git
cd recibo-citas/docs
python3 -m http.server 8000
```

Then visit `http://127.0.0.1:8000` in your browser.

## Practice 3.1 Index
- [Frontend, Backend & Hosting Research (Spanish)](investigacion.md)
- [Frontend & Backend Identification in Assigned Project](identificacion.md)
- [Static Hosting Comparison](comparacion.md)
- [Individual Backend Language Selection (`AngelSL1405`)](lenguajes/lenguaje-AngelSL1405.md)

## Project Status
- **Completed:** Static public landing page in `docs/` with EER and relational diagrams, PostgreSQL 16 Docker schema (`recibo_citas`), and Python/Flask transactional backend (`app/app.py`, `app/db.py`, `app/validacion.py`).
- **Next Steps:** Complete numbered DDL migrations, automated idempotent seed scripts, relational algebra/calculus containers, triggers, stored procedures, and GitHub Actions CI.

## Generative AI Disclosure
Gemini was used as a writing and structuring assistant for technical documentation; deployment, repository inspection, and verification were carried out by the student.
