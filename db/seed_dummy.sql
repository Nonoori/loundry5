PRAGMA foreign_keys = OFF;

INSERT INTO subscription_plans (id, name, price, max_outlets, max_employees, duration_days, features, is_dummy) VALUES
(1, 'Free Trial 15 Hari', 0, 1, 2, 15, '1 Outlet, Kasir Dasar, Struk 58mm', 1),
(2, 'Pro UMKM', 55000, 3, 10, 30, '3 Outlet, Multi Karyawan, Laporan Keuangan, Struk 58/80mm', 1),
(3, 'Enterprise 5G', 149000, 10, 50, 30, '10 Outlet, Custom Branding, Full Audit Log, Priority WA', 1);

INSERT INTO landing_page_settings (id, site_title, hero_title, hero_subtitle, theme_primary, support_wa, announcement) VALUES
(1, 'Laundry5G SaaS', 'Kasir Laundry Multi-Role Berbasis Cloudflare', 'Solusi lengkap Admin SaaS, Owner Outlet, dan Karyawan dengan sinkronisasi D1 SQLite real-time.', '#0284c7', '6281234567890', 'Update Info: Integrasi cetak thermal 58mm & 80mm kini lebih cepat!');

INSERT INTO lp_elements (element_type, title, content, sort_order, is_dummy) VALUES
('feature', 'Multi-Role Lengkap', 'Hak akses terpisah untuk Super Admin, Owner Bisnis, dan Karyawan Kasir.', 1, 1),
('feature', 'Cetak Struk Thermal', 'Dukung model thermal 58mm, 80mm, dan Invoice A4 sesuai kebutuhan outlet.', 2, 1),
('faq', 'Apakah bisa diakses dari HP?', 'Ya, antarmuka responsif dan ringan untuk Android maupun Desktop.', 3, 1);

INSERT INTO global_categories (name, description, is_dummy) VALUES
('Kiloan', 'Layanan cuci setrika berdasarkan berat kilogram', 1),
('Satuan', 'Layanan jas, bed cover, selimut, dan sepatu', 1),
('Express', 'Layanan kilat selesai 3-6 jam', 1);

INSERT INTO tenants (id, owner_id, business_name, address, phone, theme_color, print_model, plan_id, plan_status, is_dummy) VALUES
(1, 2, 'Berkah Laundry Bukittinggi', 'Jl. Patanangan No. 2, Gulai Bancah, Bukittinggi', '081234567891', '#0284c7', 'thermal_58mm', 2, 'active', 1);

INSERT INTO users (id, username, password_hash, full_name, role, phone, tenant_id, salary_base, commission_rate, work_schedule, is_dummy) VALUES
(1, 'admin', 'admin123', 'Super Admin 5G', 'admin', '081200000001', NULL, 0, 0, '24 Jam', 1),
(2, 'owner', 'owner123', 'Harizaro (Owner)', 'owner', '081200000002', 1, 0, 0, 'Fleksibel', 1),
(3, 'karyawan', 'karyawan123', 'Rina Kasir', 'employee', '081200000003', 1, 1800000, 10, 'Senin-Sabtu 08:00-17:00', 1);

INSERT INTO services (tenant_id, category_name, service_name, unit, price, duration_hours, is_dummy) VALUES
(1, 'Kiloan', 'Cuci + Setrika Reguler', 'kg', 7000, 48, 1),
(1, 'Kiloan', 'Cuci Lipat Kering', 'kg', 5000, 24, 1),
(1, 'Express', 'Cuci Setrika Kilat', 'kg', 12000, 6, 1),
(1, 'Satuan', 'Bed Cover Besar', 'pcs', 25000, 48, 1);

INSERT INTO orders (order_code, tenant_id, employee_id, customer_name, customer_phone, service_id, service_name, qty, total_price, payment_status, order_status, notes, is_dummy) VALUES
('ORD-2026-001', 1, 3, 'Budi Santoso', '081311112222', 1, 'Cuci + Setrika Reguler', 5, 35000, 'lunas', 'selesai', 'Pewangi lavender', 1),
('ORD-2026-002', 1, 3, 'Siti Aminah', '081333334444', 4, 'Bed Cover Besar', 1, 25000, 'belum_lunas', 'proses', 'Noda di sudut', 1);

INSERT INTO finance_records (tenant_id, user_id, type, category, amount, description, is_dummy) VALUES
(1, 2, 'pemasukan', 'Penjualan Laundry', 35000, 'Pembayaran ORD-2026-001', 1),
(1, 3, 'pengeluaran', 'Operasional', 25000, 'Beli deterjen & pewangi darurat', 1);

INSERT INTO notifications (tenant_id, target_role, title, message, is_dummy) VALUES
(1, 'employee', 'Stok Pewangi Menipis', 'Harap cek stok pewangi lavender sebelum shift sore selesai.', 1),
(1, 'all', 'Target Bulan Ini', 'Semangat capai 500 kg transaksi minggu ini!', 1);

INSERT INTO rules (tenant_id, title, content, is_dummy) VALUES
(1, 'SOP Penerimaan Pakaian', 'Selalu hitung jumlah lembar pakaian dan periksa kantong sebelum ditimbang.', 1),
(1, 'Jam Shift & Absensi', 'Wajib hadir 15 menit sebelum jam shift dimulai untuk serah terima kasir.', 1);

INSERT INTO audit_logs (tenant_id, user_id, user_name, role, action, detail, is_dummy) VALUES
(1, 3, 'Rina Kasir', 'employee', 'CREATE_ORDER', 'Membuat order baru ORD-2026-001 (Rp 35.000)', 1),
(1, 2, 'Harizaro (Owner)', 'owner', 'UPDATE_PRINT_MODEL', 'Mengubah model struk ke thermal_58mm', 1);

PRAGMA foreign_keys = ON;
