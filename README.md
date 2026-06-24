---

## Tagging Strategy Documentation

Kami menerapkan tiga pilar strategi tagging untuk memastikan traceability (keterlacakan) dan stabilitas deployment:

1. **Semantic Versioning (SemVer) - Contoh: `v1.0.0`**
   * **Kapan digunakan:** Ketika merilis versi aplikasi yang stabil (Release/Milestone).
   * **Mengapa:** Memudahkan tim operasi dan developer tahu apakah ada perubahan besar (Major), fitur baru (Minor), atau perbaikan bug (Patch).

2. **Git Commit SHA - Contoh: `sha-a1b2c3d`**
   * **Kapan digunakan:** Setiap kali ada commit baru di branch (otomatis melalui pipeline/script).
   * **Mengapa:** Menjamin *immutability* (image tidak akan berubah) dan memberikan *traceability* penuh. Kita bisa tahu persis baris kode mana yang berjalan di container tersebut berdasarkan commit SHA-nya.

3. **Environment Tags - Contoh: `latest`, `staging`, `prod`**
   * **Kapan digunakan:** Menunjuk pada versi terakhir yang siap untuk lingkungan tertentu.
   * **Mengapa:** Memudahkan server/cluster (seperti Kubernetes atau Docker Compose) untuk selalu menarik image terbaru tanpa perlu mengubah manifest file setiap kali ada update.
