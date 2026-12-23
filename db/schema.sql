PRAGMA foreign_keys = ON;

-- 1. Roles / Users (Super Admin, Owner, Employee)
CREATE TABLE IF NOT EXISTS users (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  username TEXT UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,
  full_name TEXT NOT NULL,
  role TEXT NOT NULL CHECK(role IN ('admin', 'owner', 'employee')),
  phone TEXT,
  tenant_id INTEGER,
  salary_base REAL DEFAULT 0,
  commission_rate REAL DEFAULT 0,
  work_schedule TEXT DEFAULT 'Senin-Sabtu 08:00-17:00',
  is_active INTEGER DEFAULT 1,
  is_dummy INTEGER DEFAULT 0,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 2. Subscription Plans (Managed by Admin)
CREATE TABLE IF NOT EXISTS subscription_plans (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  price REAL NOT NULL,
  max_outlets INTEGER DEFAULT 1,
  max_employees INTEGER DEFAULT 3,
  duration_days INTEGER DEFAULT 30,
  features TEXT,
  is_dummy INTEGER DEFAULT 0
);

-- 3. Tenants / Business Data (Managed by Admin & Owner)
CREATE TABLE IF NOT EXISTS tenants (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  owner_id INTEGER,
  business_name TEXT NOT NULL,
  address TEXT,
  phone TEXT,
  logo_url TEXT,
  theme_color TEXT DEFAULT '#0284c7',
  theme_mode TEXT DEFAULT 'light',
  print_model TEXT DEFAULT 'thermal_58mm' CHECK(print_model IN ('thermal_58mm', 'thermal_80mm', 'a4_invoice')),
  print_header TEXT DEFAULT 'Terima kasih atas kepercayaan Anda!',
  print_footer TEXT DEFAULT 'Pakaian yang tidak diambil >30 hari di luar tanggung jawab kami.',
  plan_id INTEGER DEFAULT 1,
  plan_status TEXT DEFAULT 'active',
  plan_expires_at DATETIME,
  is_dummy INTEGER DEFAULT 0,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (plan_id) REFERENCES subscription_plans(id) ON DELETE SET NULL
);

-- 4. Services / Layanan (Managed by Owner)
CREATE TABLE IF NOT EXISTS services (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  tenant_id INTEGER NOT NULL,
  category_name TEXT DEFAULT 'Kiloan',
  service_name TEXT NOT NULL,
  unit TEXT DEFAULT 'kg',
  price REAL NOT NULL,
  duration_hours INTEGER DEFAULT 24,
  is_dummy INTEGER DEFAULT 0,
  FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE
);

-- 5. Landing Page Settings & Global Theme (Managed by Admin)
CREATE TABLE IF NOT EXISTS landing_page_settings (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  site_title TEXT DEFAULT 'LaundryPro SaaS',
  hero_title TEXT DEFAULT 'Sistem Kasir Laundry Multi-Role Modern',
  hero_subtitle TEXT DEFAULT 'Kelola order, karyawan, cetak struk Bluetooth, dan laporan keuangan dalam satu aplikasi.',
  theme_primary TEXT DEFAULT '#0284c7',
  support_wa TEXT DEFAULT '6281234567890',
  announcement TEXT DEFAULT 'Promo: Gratis coba 15 hari untuk outlet pertama!',
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 6. Dynamic LP Elements (Managed by Admin: Tambah Elements)
CREATE TABLE IF NOT EXISTS lp_elements (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  element_type TEXT NOT NULL CHECK(element_type IN ('feature', 'testimonial', 'faq', 'banner')),
  title TEXT NOT NULL,
  content TEXT NOT NULL,
  sort_order INTEGER DEFAULT 0,
  is_active INTEGER DEFAULT 1,
  is_dummy INTEGER DEFAULT 0
);

-- 7. Global Categories (Managed by Admin: Tambah Kategori)
CREATE TABLE IF NOT EXISTS global_categories (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  description TEXT,
  is_dummy INTEGER DEFAULT 0
);

-- 8. Orders (Managed by Employee & Owner)
CREATE TABLE IF NOT EXISTS orders (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  order_code TEXT UNIQUE NOT NULL,
  tenant_id INTEGER NOT NULL,
  employee_id INTEGER,
  customer_name TEXT NOT NULL,
  customer_phone TEXT,
  service_id INTEGER,
  service_name TEXT NOT NULL,
  qty REAL NOT NULL,
  total_price REAL NOT NULL,
  payment_status TEXT DEFAULT 'belum_lunas' CHECK(payment_status IN ('lunas', 'belum_lunas')),
  order_status TEXT DEFAULT 'diterima' CHECK(order_status IN ('diterima', 'proses', 'selesai', 'diambil')),
  notes TEXT,
  is_dummy INTEGER DEFAULT 0,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE,
  FOREIGN KEY (employee_id) REFERENCES users(id) ON DELETE SET NULL
);

-- 9. Finance Records / Catatan Keuangan (Owner & Employee)
CREATE TABLE IF NOT EXISTS finance_records (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  tenant_id INTEGER NOT NULL,
  user_id INTEGER,
  type TEXT NOT NULL CHECK(type IN ('pemasukan', 'pengeluaran')),
  category TEXT NOT NULL,
  amount REAL NOT NULL,
  description TEXT,
  is_dummy INTEGER DEFAULT 0,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE
);

-- 10. Notifications (Employee & Owner)
CREATE TABLE IF NOT EXISTS notifications (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  tenant_id INTEGER,
  target_role TEXT DEFAULT 'all',
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  is_read INTEGER DEFAULT 0,
  is_dummy INTEGER DEFAULT 0,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 11. Company Rules / Peraturan (Owner & Employee)
CREATE TABLE IF NOT EXISTS rules (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  tenant_id INTEGER,
  title TEXT NOT NULL,
  content TEXT NOT NULL,
  is_dummy INTEGER DEFAULT 0,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 12. Audit Logs (Employee, Owner, Admin)
CREATE TABLE IF NOT EXISTS audit_logs (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  tenant_id INTEGER,
  user_id INTEGER,
  user_name TEXT,
  role TEXT,
  action TEXT NOT NULL,
  detail TEXT,
  is_dummy INTEGER DEFAULT 0,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
