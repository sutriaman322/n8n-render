# n8n di Render — image resmi, versi disamakan dengan lokal (2.50.9)
FROM docker.io/n8nio/n8n:2.50.9

# Data n8n (database.sqlite, config berisi encryption key, binary data) ada di sini.
# Di Render folder ini WAJIB dipasangi Persistent Disk, kalau tidak semua
# workflow & kredensial hilang setiap deploy/restart.
ENV N8N_USER_FOLDER=/home/node/.n8n
ENV N8N_DIAGNOSTICS_ENABLED=false
ENV N8N_VERSION_NOTIFICATIONS_ENABLED=false
ENV N8N_RUNNERS_ENABLED=false
ENV GENERIC_TIMEZONE=Asia/Jakarta
ENV TZ=Asia/Jakarta
# n8n menolak start kalau file config dianggap permission-nya longgar.
ENV N8N_ENFORCE_SETTINGS_FILE_PERMISSIONS=false

EXPOSE 5678

# Render memberi $PORT; n8n membaca N8N_PORT. Jalankan sebagai user node (bukan root).
USER node
CMD ["sh", "-c", "export N8N_PORT=${PORT:-5678}; export N8N_HOST=${N8N_HOST:-0.0.0.0}; n8n start"]
