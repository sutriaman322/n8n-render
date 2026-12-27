# n8n di Render (menggantikan tunnel cloudflared)

Tujuan: n8n punya URL tetap (https://n8n-xxxx.onrender.com), tidak lagi bergantung
pada `trycloudflare` yang berganti setiap restart. Dashboard Vercel cukup mengganti
`N8N_BASE_URL` ke URL Render.

## Kenyataan yang harus diterima dulu

| Hal | Free plan | Starter $7/bln |
|---|---|---|
| URL tetap | ya | ya |
| Persistent disk (`/home/node/.n8n`) | **tidak ada** | ya, 1 GB |
| Data setelah deploy/restart | **hilang total** | aman |
| Tidur karena idle | ya, 15 menit (cold start ±30–60 s) | tidak |
| Webhook Telegram & cron | **tidak andal** (bot diam saat tidur) | andal |

Artinya: n8n yang benar-benar dipakai bot Telegram **butuh plan Starter + disk**.
Free plan hanya layak untuk uji coba sekali jalan.

Alternatif gratis-tapi-durable: Render free web + Postgres gratis (Neon/Supabase).
Data aman, tapi service tetap tidur → webhook Telegram tetap tidak andal. Tidak disarankan.

## Isi repo

- `Dockerfile` — image resmi `n8nio/n8n:2.50.9`, disamakan dengan versi lokal
- `render.yaml` — blueprint: plan starter, region singapore, disk 1 GB, health check `/healthz`
- `README.md` — dokumen ini

## Langkah deploy

### A. Lewat dashboard (tanpa token)
1. Push repo ini ke GitHub (sudah dilakukan: `sutriaman322/n8n-render`).
2. Render → **New → Blueprint** → pilih repo → Apply.
3. Render minta nilai dua env `sync: false`: `N8N_ENCRYPTION_KEY` (isi dari
   `~/n8n-data/.n8n/config` di Termux) dan `N8N_API_KEY` (buat di n8n UI:
   Settings → API → Create API key).
4. Tunggu status Live → buka `https://<service>.onrender.com`.

### B. Lewat API (bisa dijalankan agen dari Termux, butuh token)
```
POST https://api.render.com/v1/services          (ownerId, repo, branch, runtime docker, plan starter)
POST https://api.render.com/v1/services/{id}/disks (mountPath /home/node/.n8n, sizeGB 1)
PUT  https://api.render.com/v1/services/{id}/env-vars
POST https://api.render.com/v1/services/{id}/deploys
```

## Migrasi data dari Termux

Data yang wajib dibawa: `database.sqlite` (workflow + kredensial + riwayat) dan
`config` (berisi encryption key). Tanpa keduanya, kredensial Telegram/AivoKey
harus dimasukkan ulang manual.

Cara paling aman (tidak menaruh berkas berisi token di repo):
1. Isi env `N8N_ENCRYPTION_KEY` di Render = nilai dari `~/n8n-data/.n8n/config`.
2. Buka **Render Shell** lalu unduh berkas lewat URL sementara, atau
3. Import ulang lewat CLI/UI: `n8n import:workflow --input=workflows.json`
   (hanya definisi workflow; kredensial diisi ulang sekali di UI).

## Setelah live

1. Telegram: daftarkan ulang webhook ke URL Render, bukan tunnel:
   `curl "https://api.telegram.org/bot<TOKEN>/setWebhook?url=https://<service>.onrender.com/webhook/<path>"`
2. Vercel: ganti `N8N_BASE_URL` = `https://<service>.onrender.com` (dan `N8N_API_KEY` bila baru), redeploy.
3. Matikan tunnel lokal + n8n lokal di Termux supaya tidak ada dua instance dengan
   nama bot yang sama (dua instance = webhook saling menimpa).
4. Verifikasi: `curl https://<service>.onrender.com/healthz` → `{"status":"ok"}`
   dan `curl -H "X-N8N-API-KEY: ..." https://<service>.onrender.com/api/v1/workflows`.
