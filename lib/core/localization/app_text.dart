import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';

const Map<String, String> _englishTextExtended = {
  "Antrean Sinkronisasi": "Sync Queue",
  "Akses Cepat": "Quick Access",
  "Bahasa Antarmuka": "Interface Language",
  "Bahasa Indonesia": "Bahasa Indonesia",
  "Zona Waktu Gudang": "Warehouse Time Zone",
  "Getar & Beep Scanner": "Scanner Vibration & Beep",
  "Konfirmasi audio saat barcode valid":
      "Audio confirmation when a barcode is valid",
  "Sinkronisasi Otomatis": "Automatic Sync",
  "Kirim antrean saat internet tersedia":
      "Send queued transactions when internet is available",
  "PENGATURAN AKUN & SISTEM": "ACCOUNT & SYSTEM SETTINGS",
  "Status Sinkronisasi": "Sync Status",
  "Data lokal menunggu dikirim ke server • Ketuk detail":
      "Local data is waiting to be sent • Tap for details",
  "Belum ada data tertunda • Ketuk untuk membuka antrean":
      "No pending data • Tap to open the queue",
  "Semua data lokal sudah tersinkron • Ketuk antrean":
      "All local data is synced • Tap to view the queue",
  "Cari...": "Search...",
  "Tidak ada hasil": "No results",
  "Pilih data": "Select an option",
  "Edit Informasi Profil & Kontak": "Edit Profile & Contact Information",
  "Keluar dari Akun (Logout)": "Log Out",
  "Masukkan Workspace ID untuk menghubungkan gudang Anda":
      "Enter the Workspace ID to connect your warehouse",
  "Workspace ID dapat diperoleh dari URL portal web gudang Anda (misal: /demo-tenant)":
      "Find your Workspace ID in your warehouse web portal URL (for example: /demo-tenant)",
  "Login Operator Gudang": "Warehouse Operator Login",
  "Masuk dengan Akun Operator": "Sign In with Operator Account",
  "Email Operator": "Operator Email",
  "Kata Sandi": "Password",
  "Lupa Sandi?": "Forgot Password?",
  "Kendala login? ": "Having trouble logging in? ",
  "Hubungi Supervisor Gudang": "Contact the Warehouse Supervisor",
  "Hubungi Supervisor Gudang jika ada kendala akun.":
      "Contact the Warehouse Supervisor if you have account issues.",
  "Antrean Offline Bersih": "Offline Queue Cleared",
  "DAFTAR ANTREAN TRANSAKSI": "TRANSACTION QUEUE",
  "Tidak ada antrean pending di warehouse saat ini.\nTarik ke bawah untuk memperbarui status.":
      "There are no pending warehouse items.\nPull down to refresh.",
  "Menunggu sync": "Pending sync",
  "perlu diperiksa": "needs review",
  "Lihat Payload JSON": "View JSON Payload",
  "Payload JSON Transaksi": "Transaction JSON Payload",
  "Hapus antrean offline?": "Delete offline queue item?",
  "Transaksi ini akan dihapus permanen dari perangkat dan tidak akan dicoba sinkron lagi. Jika server sempat menerima transaksi, backend harus tetap mengenali local_uuid yang sama.":
      "This transaction will be permanently deleted from this device and will no longer be synced. The backend must still recognize the same transaction key if it received the transaction.",
  "Kembali ke Dashboard": "Back to Dashboard",
  "Ekspor Log Sinkronisasi (.json)": "Export Sync Log (.json)",
  "Salin JSON": "Copy JSON",
  "Reset": "Reset",
  "Reset Filter": "Reset Filters",
  "Reset filter": "Reset Filters",
  "Muat ulang": "Reload",
  "Muat lainnya": "Load More",
  "Pengaturan Server": "Server Settings",
  "Pengaturan Alamat Server": "Server Address Settings",
  "Ubah host backend Laravel saat pengujian":
      "Change the Laravel backend host during testing",
  "Alamat URL Backend (Host & Port):": "Backend URL (Host & Port):",
  "Tugas Lapangan Hari Ini": "Today's Field Tasks",
  "Tugas Lapangan Baru (PO & SO)": "New Field Tasks (PO & SO)",
  "Semua Tugas Selesai": "All Tasks Completed",
  "Daftarkan kedatangan barang supplier": "Register supplier deliveries",
  "Picking dan pengiriman pesanan pelanggan": "Pick and ship customer orders",
  "Relokasi Rak & Distribusi Cabang": "Rack Relocation & Branch Distribution",
  "Mutasi & Transfer Stok": "Stock Transfers",
  "Stock Opname & Audit Fisik": "Stock Count & Physical Audit",
  "DAFTAR MANIFES INBOUND": "INBOUND MANIFESTS",
  "DAFTAR MANIFES OUTBOUND": "OUTBOUND MANIFESTS",
  "DAFTAR SESI STOCK OPNAME": "STOCK COUNT SESSIONS",
  "RIWAYAT MUTASI & TRANSFER": "TRANSFER HISTORY",
  "Tidak Ada Mutasi Ditemukan": "No Transfers Found",
  "Tidak Ada Sesi Opname Ditemukan": "No Stock Count Sessions Found",
  "Belum Ada Mutasi Stok": "No Stock Transfers Yet",
  "Belum Ada Sesi Stock Opname": "No Stock Count Sessions Yet",
  "Belum ada manifes inbound.": "No inbound manifests yet.",
  "Coba ubah kata kunci pencarian atau sesuaikan filter status.":
      "Try changing the search term or adjusting the status filter.",
  "Coba ubah kata kunci pencarian atau sesuaikan filter tipe/status.":
      "Try changing the search term or adjusting the type/status filter.",
  "Scan Barcode / Cari SKU": "Scan Barcode / Search SKU",
  "Scan Barcode / Cari SKU Picking": "Scan Barcode / Search Picking SKU",
  "Scan Barcode / SKU": "Scan Barcode / SKU",
  "Workspace Picking": "Picking Workspace",
  "Workspace Receiving": "Receiving Workspace",
  "Potong Stok & Commit": "Deduct Stock & Complete",
  "Pilih Supplier...": "Select Supplier...",
  "Pilih customer...": "Select Customer...",
  "Pilih SKU dan target jumlah unit yang di-pick":
      "Select a SKU and target picking quantity",
  "Pilih item dan jumlah unit target": "Select items and target quantities",
  "Pilih lokasi rak tujuan": "Select a destination rack",
  "Cari SKU, nama item, atau rak...": "Search SKU, item name, or rack...",
  "Pilih Gudang": "Select Warehouse",
  "Pilih Rak Sumber": "Select Source Rack",
  "Alasan hold (opsional)": "Hold reason (optional)",
  "Commit outbound": "Complete Outbound",
  "Hold sesi outbound": "Hold Outbound Session",
  "Coba lagi": "Try Again",
  "Lanjutkan": "Resume",
  "Muat ulang daftar sesi": "Reload Session List",
  "Sesi Tidak Ditemukan": "Session Not Found",
  "Kode sesi opname tidak valid.": "Invalid stock count session code.",
  "Selesaikan Hitungan Sesi?": "Complete This Counting Session?",
  "Simpan Hasil Hitung Fisik": "Save Physical Count",
  "Masuk ke Dashboard": "Go to Dashboard",
  "Lupa sandi": "Forgot password",
  "Email perusahaan terhubung dengan Single Sign-On (SSO).":
      "Company email is connected through Single Sign-On (SSO).",
  "Pusat Bantuan Operator": "Operator Help Center",
  "Notifikasi": "Notifications",
  "Sesuaikan jenis pemberitahuan operasional gudang":
      "Choose which warehouse operation notifications to receive",
  "Tandai dibaca": "Mark as Read",
  "Belum ada produk aktif untuk tenant ini.":
      "There are no active products for this workspace.",
  "Tidak ada SKU tersedia di master outbound.":
      "No SKUs are available in outbound master data.",
  "Data gudang dan stok per SKU belum tersedia.":
      "Warehouse and per-SKU stock data are unavailable.",
  "Stok SKU ini belum tersedia di rak gudang terpilih.":
      "Stock for this SKU is unavailable at the selected rack.",
  "Pilih gudang terlebih dahulu untuk melihat rak.":
      "Select a warehouse first to view its racks.",
  "Memuat data SKU dan lokasi...": "Loading SKU and location data...",
  "Jumlah fisik": "Physical Quantity",
  "Jumlah PO": "PO Quantity",
  "Jumlah Pindah:": "Transfer Quantity:",
  "Stok per rak": "Stock per Rack",
  "RUTE PERPINDAHAN STOK": "STOCK TRANSFER ROUTE",
  "DARI RAK": "FROM RACK",
  "KE RAK": "TO RACK",
  "CATATAN / NOMOR SURAT JALAN": "NOTES / DELIVERY NOTE NUMBER",
  "CATATAN TEMUAN (OPSIONAL)": "FINDINGS (OPTIONAL)",
  "Lokasi Asal (Dari):": "Source Location (From):",
  "Lokasi Tujuan (Ke):": "Destination Location (To):",
  "Lokasi Rak Tujuan Putaway": "Putaway Destination Rack",
  "LOKASI TOKO / GUDANG": "STORE / WAREHOUSE LOCATION",
  "JUDUL AUDIT / SESI": "AUDIT / SESSION TITLE",
  "JUMLAH FISIK DI RAK": "PHYSICAL RACK QUANTITY",
  "ZONA / RAK YANG DIHITUNG": "ZONE / RACK BEING COUNTED",
  "SISTEM & ANTREAN DATA": "SYSTEM & DATA QUEUE",
  "SIMULASI SCAN BARANG:": "ITEM SCAN SIMULATION:",
  "SCANNER SIAP DIGUNAKAN": "SCANNER READY",
  "OPERASIONAL LAPANGAN": "FIELD OPERATIONS",
  "Terkunci HR": "Locked by HR",
  "Terverifikasi": "Verified",
  "Simpan Perubahan Profil": "Save Profile Changes",
  "Unggah Foto Baru": "Upload New Photo",
  "Hapus Foto": "Remove Photo",
  "Data Pribadi & Kontak Lapangan": "Personal Details & Field Contact",
  "Informasi Penugasan": "Assignment Information",
  "Kembali ke Profil": "Back to Profile",
  "Asia/Jakarta (WIB)": "Asia/Jakarta (WIB)",
  "Notifikasi & Haptic Beep": "Notification Sound & Haptic Feedback",
  "Bunyi scanner saat ada transaksi baru":
      "Play a sound when a new transaction arrives",
  "Kirim untuk review?": "Submit for review?",
  "Sesi opname akan dikirim ke supervisor untuk ditinjau.":
      "The stock count session will be sent to a supervisor for review.",
  "Submit Review": "Submit for Review",
  "Hitung Sesi Aktif": "Count Active Session",
  "Hitung semua item sebelum mengirim sesi.":
      "Count all items before submitting the session.",
  "Inisiasi audit cepat tanpa menunggu sesi Web":
      "Start a quick audit without waiting for a web session",
  "Blind count · stok sistem disembunyikan":
      "Blind count · system stock is hidden",
  "Blind Count Aktif: Hitung murni fisik di rak secara akurat.":
      "Blind count is active: count the actual quantities on the racks.",
  "Scan satu SKU, lalu masukkan jumlah fisik total. Bisa gunakan kamera, laser PDA, atau ketik SKU.":
      "Scan one SKU, then enter the total physical quantity. Use the camera, PDA laser, or type the SKU.",
  "Tembak dengan laser PDA, buka kamera, atau ketik SKU jika barcode rusak.":
      "Scan with the PDA laser, open the camera, or type the SKU if the barcode is damaged.",
  "Pilih alur kerja gudang yang ingin dibuka": "Select a warehouse workflow",
  "Mulai Hitung Sekarang →": "Start Counting →",
  "Semua data transaksi lokal telah berhasil dikirim ke server pusat.":
      "All local transactions have been sent to the central server.",
  "Kembali": "Back",
  "Batal": "Cancel",
  "Batalkan": "Cancel",
  "Selesai": "Done",
  "Simpan": "Save",
  "Tambah": "Add",
  "Tutup": "Close",
  "Hapus": "Delete",
  "Buka": "Open",
  "Mengerti": "Got It",
  "Verifikasi Workspace": "Verify Workspace",
  "OMNIWAREHOUSE ID": "OMNIWAREHOUSE ID",
  "Aplikasi Handheld WMS": "WMS Handheld App",
  "Operasi logistik cepat, akurat, dan mendukung\npenuh mode offline untuk gudang modern.":
      "Fast, accurate logistics with full offline support\nfor modern warehouses.",
  "WMS ENTERPRISE": "WMS ENTERPRISE",
  "OmniWarehouse Ecosystem": "OmniWarehouse Ecosystem",
  "Go to historical notifications.": "Go to historical notifications.",
  "Missing notifications?": "Missing notifications?",
  "Previously": "Previously",
  "Customize your notifications!": "Customize your notifications!",
  "Tidak ada SKU untuk dihitung.": "No SKUs to count.",
  "Manifes ini belum memiliki item.": "This manifest has no items yet.",
  "Rincian item tidak disertakan pada respons daftar.":
      "Item details were not included in the list response.",
  "Tidak ada transaksi mutasi": "No stock transfer transactions yet",
  "Cek Stok Mandiri (UMKM)": "Independent Stock Check",
  "Daftar mutasi bersih. Pindahkan stok antar rak atau buat transfer antar cabang dengan mudah.":
      "No transfers yet. Move stock between racks or transfer it between branches.",
  "Daftar audit bersih. Buat audit kilat mandiri UMKM atau mulai scan barcode rak untuk hitung fisik.":
      "No audits yet. Start a quick stock audit or scan a rack barcode to count items.",
  "Eksekusi Pindah Rak Sekarang": "Move Stock Between Racks",
  "Pilihan Cepat (Presets):": "Quick Options (Presets):",
  "Pindah Rak Cepat": "Quick Rack Transfer",
  "Pindahkan stok antar rak dan gudang":
      "Move stock between racks and warehouses",
  "Daftar Barang Acuan PO": "PO Reference Items",
  "Daftar Barang Demand SO": "SO Demand Items",
  "Buat Manifes Inbound PO": "Create Inbound PO Manifest",
  "Buat Manifes SO Outbound": "Create Outbound SO Manifest",
  "Pemberitahuan kontainer tiba & order ekspres":
      "Container arrival and express order notifications",
  "Peringatan Selisih & Stok Kritis": "Variance & Critical Stock Alerts",
  "Defisit opname dan ambang batas minimum rak":
      "Stock count variance and rack minimum thresholds",
  "Jika Anda lupa sandi atau workspace ID tidak ditemukan, hubungi Supervisor Gudang atau tim IT WMS di shift Anda.":
      "If you forgot your password or cannot find the workspace ID, contact your Warehouse Supervisor or WMS IT team.",
  "Silakan hubungi Administrator untuk reset sandi.":
      "Contact an administrator to reset your password.",
  "Perubahan cabang DC hanya dapat diajukan melalui portal mutasi HRIS.":
      "DC branch changes can only be requested through the HRIS transfer portal.",
  "Format JPG/PNG, ukuran file maksimal 2 MB":
      "JPG/PNG format, maximum file size 2 MB",
  "Commit ke Rak": "Put Away to Rack",
  "Commit penerimaan inbound": "Complete Inbound Receiving",
  "Hold transaksi inbound": "Hold Inbound Transaction",
  "Hold": "Hold",
  "Batalkan mutasi?": "Cancel this transfer?",
  "Konfirmasi Penerimaan Cabang": "Confirm Branch Receipt",
  "Selesaikan dan simpan stok manifes": "Complete and save manifest stock",
  "Buka Kamera Scanner": "Open Scanner Camera",
  "Scan Rak": "Scan Rack",
  "Scan Pindah Rak": "Scan Rack Transfer",
  "Workspace Tenant ID": "Workspace Tenant ID",
  "Ya, Kirim ke Web": "Yes, Submit to Web",
  "Ya, Logout": "Yes, Log Out",
};

const Map<String, String> _englishText = {
  "Alamat URL Backend (Host & Port):": "Backend URL (Host & Port):",
  "Antrean Offline Bersih": "Offline Queue Cleared",
  "Aplikasi Handheld WMS": "WMS Handheld App",
  "Arahkan kamera ke Dokumen PO Inbound, Surat Jalan SO, Rak, atau SKU":
      "Point the camera at an inbound PO, sales order, rack, or SKU barcode",
  "Arahkan kamera ke barcode produk atau SKU":
      "Point the camera at a product or SKU barcode",
  "Batal": "Cancel",
  "Batal & Kembali": "Cancel and Go Back",
  "Batalkan": "Cancel",
  "Batalkan mutasi?": "Cancel this transfer?",
  "Batalkan transaksi": "Cancel transaction",
  "Belum Ada Mutasi Stok": "No Stock Transfers Yet",
  "Belum Ada Sesi Stock Opname": "No Stock Count Sessions Yet",
  "Belum ada manifes inbound.": "No inbound manifests yet.",
  "Belum ada produk aktif untuk tenant ini.":
      "There are no active products for this workspace.",
  "Belum ada transaksi mutasi": "No stock transfer transactions yet",
  "Blind Count Aktif: Hitung murni fisik di rak secara akurat.":
      "Blind count is active: count the actual quantities on the racks.",
  "Blind count · stok sistem disembunyikan":
      "Blind count · system stock is hidden",
  "Buat Manifes Inbound PO": "Create Inbound PO Manifest",
  "Buat Manifes PO": "Create PO Manifest",
  "Buat Manifes SO Outbound": "Create Outbound SO Manifest",
  "Buat Mutasi Stok": "Create Stock Transfer",
  "Buat mutasi stok untuk memindahkan barang antar lokasi.":
      "Create a stock transfer to move items between locations.",
  "Buka": "Open",
  "Buka Kamera Scanner": "Open Scanner Camera",
  "Buka Manifes": "Open Manifest",
  "Buka Profil Operator": "Open Operator Profile",
  "Bunyi scanner saat ada transaksi baru":
      "Play a sound when a new transaction arrives",
  "CATATAN / NOMOR SURAT JALAN": "NOTES / DELIVERY NOTE NUMBER",
  "CATATAN TEMUAN (OPSIONAL)": "FINDINGS (OPTIONAL)",
  "Catatan": "Notes",
  "Cek Stok Mandiri (UMKM)": "Independent Stock Check",
  "Coba Lagi": "Try Again",
  "Coba lagi": "Try Again",
  "Coba muat ulang": "Try Reloading",
  "Coba ubah kata kunci pencarian atau sesuaikan filter status.":
      "Try changing the search term or adjusting the status filter.",
  "Coba ubah kata kunci pencarian atau sesuaikan filter tipe/status.":
      "Try changing the search term or adjusting the type/status filter.",
  "Commit ke Rak": "Put Away to Rack",
  "Commit outbound": "Complete Outbound",
  "Commit penerimaan inbound": "Complete Inbound Receiving",
  "Cycle Count & Verifikasi Fisik Lantai":
      "Cycle Count & Physical Floor Verification",
  "DAFTAR ANTREAN TRANSAKSI": "TRANSACTION QUEUE",
  "DAFTAR MANIFES INBOUND": "INBOUND MANIFESTS",
  "DAFTAR MANIFES OUTBOUND": "OUTBOUND MANIFESTS",
  "DAFTAR SESI STOCK OPNAME": "STOCK COUNT SESSIONS",
  "DARI RAK": "FROM RACK",
  "Daftar Barang Acuan PO": "PO Reference Items",
  "Daftar Barang Demand SO": "SO Demand Items",
  "Daftar audit bersih. Buat audit kilat mandiri UMKM atau mulai scan barcode rak untuk hitung fisik.":
      "No audits yet. Start a quick stock audit or scan a rack barcode to count items.",
  "Daftar mutasi bersih. Pindahkan stok antar rak atau buat transfer antar cabang dengan mudah.":
      "No transfers yet. Move stock between racks or transfer it between branches.",
  "Daftarkan kedatangan barang supplier": "Register supplier deliveries",
  "Data Pribadi & Kontak Lapangan": "Personal Details & Field Contact",
  "Data gudang dan stok per SKU belum tersedia.":
      "Warehouse and per-SKU stock data are unavailable.",
  "Defisit opname dan ambang batas minimum rak":
      "Stock count variance and rack minimum thresholds",
  "Detail Item Picking & Source Rack": "Picking Details & Source Rack",
  "Detail Item Receiving & Putaway": "Receiving & Putaway Details",
  "Digunakan untuk notifikasi darurat operasional & staging bay hub.":
      "Used for operational emergency and hub staging notifications.",
  "Edit Informasi Profil & Kontak": "Edit Profile & Contact Information",
  "Eksekusi Pindah Rak Sekarang": "Move Stock Between Racks",
  "Ekspor Log Sinkronisasi (.json)": "Export Sync Log (.json)",
  "Email Operator": "Operator Email",
  "Email perusahaan terhubung dengan Single Sign-On (SSO).":
      "Company email is connected through Single Sign-On (SSO).",
  "Fitur Lainnya": "More Features",
  "Format JPG/PNG, ukuran file maksimal 2 MB":
      "JPG/PNG format, maximum file size 2 MB",
  "Hapus": "Delete",
  "Hapus Foto": "Remove Photo",
  "Hapus antrean offline?": "Delete offline queue item?",
  "Hitung Sesi Aktif": "Count Active Session",
  "Hitung semua item sebelum mengirim sesi.":
      "Count all items before submitting the session.",
  "Hubungi Supervisor Gudang": "Contact the Warehouse Supervisor",
  "Hubungi Supervisor Gudang jika ada kendala akun.":
      "Contact the Warehouse Supervisor if you have account issues.",
  "Informasi Penugasan": "Assignment Information",
  "Ingat perangkat scanner ini": "Remember this scanner",
  "Inisiasi audit cepat tanpa menunggu sesi Web":
      "Start a quick audit without waiting for a web session",
  "JUDUL AUDIT / SESI": "AUDIT / SESSION TITLE",
  "JUMLAH FISIK DI RAK": "PHYSICAL RACK QUANTITY",
  "JUMLAH MUTASI": "TRANSFER QUANTITY",
  "Jika Anda lupa sandi atau workspace ID tidak ditemukan, hubungi Supervisor Gudang atau tim IT WMS di shift Anda.":
      "If you forgot your password or cannot find the workspace ID, contact your Warehouse Supervisor or WMS IT team.",
  "Jumlah PO": "PO Quantity",
  "Jumlah Pindah:": "Transfer Quantity:",
  "Jumlah fisik": "Physical Quantity",
  "KE RAK": "TO RACK",
  "Kata Sandi": "Password",
  "Keluar dari Akun (Logout)": "Log Out",
  "Kembali": "Back",
  "Kembali ke Dashboard": "Back to Dashboard",
  "Kembali ke Profil": "Back to Profile",
  "Kendala login? ": "Having trouble logging in? ",
  "Kirim untuk review?": "Submit for review?",
  "Kode sesi opname tidak valid.": "Invalid stock count session code.",
  "Konfirmasi Keluar": "Confirm Logout",
  "Konfirmasi Penerimaan Cabang": "Confirm Branch Receipt",
  "LOKASI TOKO / GUDANG": "STORE / WAREHOUSE LOCATION",
  "Lanjut Hitung": "Continue Counting",
  "Lihat Payload JSON": "View JSON Payload",
  "Login Operator Gudang": "Warehouse Operator Login",
  "Lokasi Asal (Dari):": "Source Location (From):",
  "Lokasi Rak Tujuan Putaway": "Putaway Destination Rack",
  "Lokasi Tujuan (Ke):": "Destination Location (To):",
  "Lupa Sandi?": "Forgot Password?",
  "MODE EDIT": "EDIT MODE",
  "Manifes ini belum memiliki item.": "This manifest has no items yet.",
  "Masuk dengan Akun Operator": "Sign In with Operator Account",
  "Masuk ke Dashboard": "Go to Dashboard",
  "Masukkan Workspace ID untuk menghubungkan gudang Anda":
      "Enter the Workspace ID to connect your warehouse",
  "Masukkan kredensial operator untuk\nsinkronisasi inventaris":
      "Enter operator credentials to\nsync inventory",
  "Memuat data SKU dan lokasi...": "Loading SKU and location data...",
  "Mengerti": "Got It",
  "Menu Inbound": "Inbound",
  "Menu Outbound": "Outbound",
  "Muat lainnya": "Load More",
  "Muat ulang": "Reload",
  "Mulai Hitung Sekarang →": "Start Counting →",
  "Mutasi & Transfer Stok": "Stock Transfers",
  "Notification Settings": "Notification Settings",
  "Notifications": "Notifications",
  "OMNIWAREHOUSE ID": "OMNIWAREHOUSE ID",
  "OPERASIONAL LAPANGAN": "FIELD OPERATIONS",
  "Offline: master data tersimpan di perangkat. Isi jumlah diterima agar transaksi siap disinkronkan.":
      "Offline: master data is saved on this device. Enter received quantities to prepare the transaction for sync.",
  "Operasi logistik cepat, akurat, dan mendukung\npenuh mode offline untuk gudang modern.":
      "Fast, accurate logistics with full offline support\nfor modern warehouses.",
  "PENGATURAN AKUN & SISTEM": "ACCOUNT & SYSTEM SETTINGS",
  "PILIH PRODUK": "SELECT PRODUCT",
  "Pastikan semua data transaksi lokal Isar telah tersinkronisasi sebelum keluar dari aplikasi.":
      "Make sure all local transactions are synced before leaving the app.",
  "Payload JSON Transaksi": "Transaction JSON Payload",
  "Pemberitahuan kontainer tiba & order ekspres":
      "Container arrival and express order notifications",
  "Pengaturan Alamat Server": "Server Address Settings",
  "Pengaturan Server": "Server Settings",
  "Peringatan Selisih & Stok Kritis": "Variance & Critical Stock Alerts",
  "Perubahan cabang DC hanya dapat diajukan melalui portal mutasi HRIS.":
      "DC branch changes can only be requested through the HRIS transfer portal.",
  "Picking dan pengiriman pesanan pelanggan": "Pick and ship customer orders",
  "Pilih SKU dan target jumlah unit yang di-pick":
      "Select a SKU and target picking quantity",
  "Pilih Supplier...": "Select Supplier...",
  "Pilih alur kerja gudang yang ingin dibuka": "Select a warehouse workflow",
  "Pilih customer...": "Select Customer...",
  "Pilih gudang terlebih dahulu untuk melihat rak.":
      "Select a warehouse first to view its racks.",
  "Pilih item dan jumlah unit target": "Select items and target quantities",
  "Pilih lokasi rak tujuan": "Select a destination rack",
  "Pilihan Cepat (Presets):": "Quick Options (Presets):",
  "Pindah Rak Cepat": "Quick Rack Transfer",
  "Pindahkan stok antar rak dan gudang":
      "Move stock between racks and warehouses",
  "Pindai Barcode Transaksi": "Scan Transaction Barcode",
  "Potong Stok & Commit": "Deduct Stock & Complete",
  "Progres Picking": "Picking Progress",
  "Pusat Bantuan Operator": "Operator Help Center",
  "RIWAYAT MUTASI & TRANSFER": "TRANSFER HISTORY",
  "RUTE PERPINDAHAN STOK": "STOCK TRANSFER ROUTE",
  "Realisasi Lapangan": "Field Results",
  "Registrasi pengeluaran barang & picking ke pelanggan":
      "Register outbound goods and customer picking",
  "Relokasi Rak & Distribusi Cabang": "Rack Relocation & Branch Distribution",
  "Reset": "Reset",
  "Reset Filter": "Reset Filters",
  "Reset filter": "Reset Filters",
  "Rincian item tidak disertakan pada respons daftar.":
      "Item details were not included in the list response.",
  "SCANNER SIAP DIGUNAKAN": "SCANNER READY",
  "SIMULASI SCAN BARANG:": "ITEM SCAN SIMULATION:",
  "SISTEM & ANTREAN DATA": "SYSTEM & DATA QUEUE",
  "SKU TARGET": "TARGET SKU",
  "Salin JSON": "Copy JSON",
  "Scan Barcode / Cari SKU": "Scan Barcode / Search SKU",
  "Scan Barcode / Cari SKU Picking": "Scan Barcode / Search Picking SKU",
  "Scan Barcode / SKU": "Scan Barcode / SKU",
  "Scan Pindah Rak": "Scan Rack Transfer",
  "Scan Rak": "Scan Rack",
  "Scan satu SKU, lalu masukkan jumlah fisik total. Bisa gunakan kamera, laser PDA, atau ketik SKU.":
      "Scan one SKU, then enter the total physical quantity. Use the camera, PDA laser, or type the SKU.",
  "Selesai": "Done",
  "Selesaikan Hitungan Sesi?": "Complete This Counting Session?",
  "Semua Tugas Selesai": "All Tasks Completed",
  "Semua data transaksi lokal telah berhasil dikirim ke server pusat.":
      "All local transactions have been sent to the central server.",
  "Sesi Tidak Ditemukan": "Session Not Found",
  "Sesi opname akan dikirim ke supervisor untuk ditinjau.":
      "The stock count session will be sent to a supervisor for review.",
  "Sesuaikan jenis pemberitahuan operasional gudang":
      "Choose which warehouse operation notifications to receive",
  "Silakan hubungi Administrator untuk reset sandi.":
      "Contact an administrator to reset your password.",
  "Simpan": "Save",
  "Simpan Hasil Hitung Fisik": "Save Physical Count",
  "Simpan Perubahan Profil": "Save Profile Changes",
  "Sinkronisasi Otomatis Aktif": "Automatic Sync Enabled",
  "Stock Opname": "Stock Count",
  "Stock Opname & Audit Fisik": "Stock Count & Physical Audit",
  "Stok SKU ini belum tersedia di rak gudang terpilih.":
      "Stock for this SKU is unavailable at the selected rack.",
  "Stok per rak": "Stock per Rack",
  "Suara Notifikasi & Haptic Beep": "Notification Sound & Haptic Feedback",
  "Submit Review": "Submit for Review",
  "Tambah": "Add",
  "Tambah baris item mutasi": "Add Transfer Item",
  "Tandai dibaca": "Mark as Read",
  "Tembak dengan laser PDA, buka kamera, atau ketik SKU jika barcode rusak.":
      "Scan with the PDA laser, open the camera, or type the SKU if the barcode is damaged.",
  "Terkunci HR": "Locked by HR",
  "Terverifikasi": "Verified",
  "Tidak Ada Mutasi Ditemukan": "No Transfers Found",
  "Tidak Ada Sesi Opname Ditemukan": "No Stock Count Sessions Found",
  "Tidak ada SKU tersedia di master outbound.":
      "No SKUs are available in outbound master data.",
  "Tidak ada SKU untuk dihitung.": "No SKUs to count.",
  "Tidak ada antrean pending di warehouse saat ini.\nTarik ke bawah untuk memperbarui status.":
      "There are no pending warehouse items.\nPull down to refresh.",
  "Transaksi ini akan dihapus permanen dari perangkat dan tidak akan dicoba sinkron lagi. Jika server sempat menerima transaksi, backend harus tetap mengenali local_uuid yang sama.":
      "This transaction will be permanently deleted from this device and will no longer be synced. If the server received it, the backend must continue recognizing the same transaction key.",
  "Tugas Lapangan Baru (PO & SO)": "New Field Tasks (PO & SO)",
  "Tugas Lapangan Hari Ini": "Today's Field Tasks",
  "Tutup": "Close",
  "Ubah draft": "Edit Draft",
  "Ubah host backend Laravel saat pengujian":
      "Change the Laravel backend host during testing",
  "Unggah Foto Baru": "Upload New Photo",
  "Verifikasi 3-Langkah WMS": "3-Step WMS Verification",
  "Verifikasi Workspace": "Verify Workspace",
  "Workspace ID dapat diperoleh dari URL portal web gudang Anda (misal: /demo-tenant)":
      "Find your Workspace ID in your warehouse web portal URL (for example: /demo-tenant)",
  "Workspace Picking": "Picking Workspace",
  "Workspace Receiving": "Receiving Workspace",
  "Workspace Tenant ID": "Workspace Tenant ID",
  "Ya, Kirim ke Web": "Yes, Submit to Web",
  "Ya, Logout": "Yes, Log Out",
  "ZONA / RAK YANG DIHITUNG": "ZONE / RACK BEING COUNTED",
};

String translateAppText(String text, String languageCode) {
  if (languageCode != 'en') return text;
  return _englishTextExtended[text] ?? _englishText[text] ?? text;
}

class AppLanguageScope extends InheritedWidget {
  const AppLanguageScope({
    required this.languageCode,
    required super.child,
    super.key,
  });

  final String languageCode;

  static AppLanguageScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppLanguageScope>();

  @override
  bool updateShouldNotify(AppLanguageScope oldWidget) =>
      languageCode != oldWidget.languageCode;
}

class Text extends StatelessWidget {
  const Text(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.textScaler,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
  }) : textSpan = null;

  const Text.rich(
    this.textSpan, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.textScaler,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
  }) : data = null;

  final String? data;
  final InlineSpan? textSpan;
  final material.TextStyle? style;
  final material.StrutStyle? strutStyle;
  final material.TextAlign? textAlign;
  final material.TextDirection? textDirection;
  final material.Locale? locale;
  final bool? softWrap;
  final material.TextOverflow? overflow;
  final material.TextScaler? textScaler;
  final int? maxLines;
  final String? semanticsLabel;
  final material.TextWidthBasis? textWidthBasis;
  final material.TextHeightBehavior? textHeightBehavior;
  final material.Color? selectionColor;

  @override
  Widget build(BuildContext context) {
    final languageCode =
        AppLanguageScope.maybeOf(context)?.languageCode ?? 'id';
    final effectiveLocale = locale ?? Locale(languageCode);
    if (textSpan != null) {
      return material.Text.rich(
        textSpan!,
        style: style,
        strutStyle: strutStyle,
        textAlign: textAlign,
        textDirection: textDirection,
        locale: effectiveLocale,
        softWrap: softWrap,
        overflow: overflow,
        textScaler: textScaler,
        maxLines: maxLines,
        semanticsLabel: semanticsLabel,
        textWidthBasis: textWidthBasis,
        textHeightBehavior: textHeightBehavior,
        selectionColor: selectionColor,
      );
    }
    return material.Text(
      translateAppText(data ?? '', languageCode),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: effectiveLocale,
      softWrap: softWrap,
      overflow: overflow,
      textScaler: textScaler,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
    );
  }
}
