# Modul 14: CI/CD & Deployment Workflow (Docker Architecture)

**Mahasiswa:** Udi Adhahaska Arta Ananta  
**NRP:** 3324600052  
**Kelas:** 3 Sains Data Terapan B  
**Mata Kuliah:** Data Processing Workflow — PENS  

Studi kasus: otomatisasi validasi (`black`, `flake8`, `unittest`) dan deployment definisi DAG pemrosesan data penjualan dengan **GitHub Actions** dan **Docker** (pengganti VM Ubuntu & self-hosted runner).

---

## Struktur Proyek
```text
cicd-deployment-practicum/
├── .github/workflows/ci-cd.yml   # Pipeline CI/CD GitHub Actions (validate -> deploy via Docker)
├── dags/sales_daily_dag.py       # Definisi DAG Python demonstrasi
├── src/sales_transform.py        # Fungsi transformasi (termasuk average_transaction_value)
├── tests/test_sales_transform.py # Unit test (6 test cases)
├── data/sales.csv                # Dataset transaksi penjualan (8 baris)
├── scripts/
│   ├── deploy.sh                 # Script release directory & symlink current/previous
│   └── rollback.sh               # Script rollback symlink current -> previous
├── Dockerfile                    # Target deployment container (user non-root ghrunner)
├── docker-compose.yml            # Stack Docker dengan persistent volume /opt/data-cluster
├── .flake8
├── pyproject.toml
└── requirements-dev.txt
```

---

## Menjalankan Validasi Lokal
```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements-dev.txt

python -m dags.sales_daily_dag
black --check .
flake8 .
python -m unittest discover -s tests -v
```

---

## Menjalankan Arsitektur Target Deployment & Rollback via Docker
```powershell
# 1. Build & jalankan container target
docker compose up -d --build

# 2. Deployment release ke-1
docker exec -e GITHUB_SHA=release111111 -e GITHUB_RUN_ID=101 cicd-target-cluster bash scripts/deploy.sh

# 3. Deployment release ke-2
docker exec -e GITHUB_SHA=release222222 -e GITHUB_RUN_ID=102 cicd-target-cluster bash scripts/deploy.sh

# 4. Cek symlink current & previous
docker exec cicd-target-cluster ls -la /opt/data-cluster

# 5. Uji rollback ke release sebelumnya
docker exec cicd-target-cluster bash scripts/rollback.sh
docker exec cicd-target-cluster readlink -f /opt/data-cluster/current
```
