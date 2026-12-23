export async function onRequest(context) {
  const { request, env } = context;
  const url = new URL(request.url);
  const path = url.pathname.replace('/api/', '');
  const method = request.method;

  const corsHeaders = {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type, Authorization',
    'Content-Type': 'application/json'
  };

  if (method === 'OPTIONS') {
    return new Response(null, { headers: corsHeaders });
  }

  const json = (data, status = 200) =>
    new Response(JSON.stringify(data), { status, headers: corsHeaders });

  const db = env.DB;
  if (!db) {
    return json({ error: 'Database D1 (binding: DB) belum terhubung di Cloudflare Pages.' }, 500);
  }

  try {
    // --- AUTH ---
    if (path === 'login' && method === 'POST') {
      const { username, password } = await request.json();
      const user = await db.prepare(
        'SELECT id, username, full_name, role, phone, tenant_id, salary_base, commission_rate, work_schedule FROM users WHERE username = ? AND password_hash = ? AND is_active = 1'
      ).bind(username, password).first();
      if (!user) return json({ error: 'Username atau password salah' }, 401);
      await db.prepare('INSERT INTO audit_logs (tenant_id, user_id, user_name, role, action, detail) VALUES (?, ?, ?, ?, ?, ?)')
        .bind(user.tenant_id, user.id, user.full_name, user.role, 'LOGIN', 'User login ke sistem').run();
      return json({ user });
    }

    // --- PUBLIC LANDING PAGE ---
    if (path === 'landing' && method === 'GET') {
      const settings = await db.prepare('SELECT * FROM landing_page_settings WHERE id = 1').first();
      const elements = await db.prepare('SELECT * FROM lp_elements WHERE is_active = 1 ORDER BY sort_order ASC').all();
      const plans = await db.prepare('SELECT * FROM subscription_plans ORDER BY price ASC').all();
      const categories = await db.prepare('SELECT * FROM global_categories').all();
      return json({ settings, elements: elements.results, plans: plans.results, categories: categories.results });
    }

    // --- ADMIN CRUD ---
    if (path === 'admin/settings' && method === 'PUT') {
      const b = await request.json();
      await db.prepare(
        'UPDATE landing_page_settings SET site_title=?, hero_title=?, hero_subtitle=?, theme_primary=?, support_wa=?, announcement=?, updated_at=CURRENT_TIMESTAMP WHERE id=1'
      ).bind(b.site_title, b.hero_title, b.hero_subtitle, b.theme_primary, b.support_wa, b.announcement).run();
      return json({ ok: true });
    }

    if (path === 'admin/plans') {
      if (method === 'GET') {
        const res = await db.prepare('SELECT * FROM subscription_plans').all();
        return json(res.results);
      }
      if (method === 'POST') {
        const b = await request.json();
        await db.prepare('INSERT INTO subscription_plans (name, price, max_outlets, max_employees, duration_days, features) VALUES (?,?,?,?,?,?)')
          .bind(b.name, b.price, b.max_outlets, b.max_employees, b.duration_days, b.features).run();
        return json({ ok: true });
      }
      if (method === 'DELETE') {
        const id = url.searchParams.get('id');
        await db.prepare('DELETE FROM subscription_plans WHERE id = ?').bind(id).run();
        return json({ ok: true });
      }
    }

    if (path === 'admin/elements') {
      if (method === 'GET') {
        const res = await db.prepare('SELECT * FROM lp_elements ORDER BY sort_order ASC').all();
        return json(res.results);
      }
      if (method === 'POST') {
        const b = await request.json();
        await db.prepare('INSERT INTO lp_elements (element_type, title, content, sort_order) VALUES (?,?,?,?)')
          .bind(b.element_type, b.title, b.content, b.sort_order || 0).run();
        return json({ ok: true });
      }
      if (method === 'DELETE') {
        const id = url.searchParams.get('id');
        await db.prepare('DELETE FROM lp_elements WHERE id = ?').bind(id).run();
        return json({ ok: true });
      }
    }

    if (path === 'admin/categories') {
      if (method === 'GET') {
        const res = await db.prepare('SELECT * FROM global_categories').all();
        return json(res.results);
      }
      if (method === 'POST') {
        const b = await request.json();
        await db.prepare('INSERT INTO global_categories (name, description) VALUES (?,?)').bind(b.name, b.description).run();
        return json({ ok: true });
      }
      if (method === 'DELETE') {
        const id = url.searchParams.get('id');
        await db.prepare('DELETE FROM global_categories WHERE id = ?').bind(id).run();
        return json({ ok: true });
      }
    }

    if (path === 'admin/owners') {
      if (method === 'GET') {
        const res = await db.prepare('SELECT u.id, u.username, u.full_name, u.phone, u.tenant_id, t.business_name, t.plan_id, t.plan_status FROM users u LEFT JOIN tenants t ON u.tenant_id = t.id WHERE u.role = "owner"').all();
        return json(res.results);
      }
      if (method === 'POST') {
        const b = await request.json();
        const t = await db.prepare('INSERT INTO tenants (business_name, phone, address, plan_id) VALUES (?,?,?,?)')
          .bind(b.business_name, b.phone, b.address || '', b.plan_id || 1).run();
        const tid = t.meta.last_row_id;
        const u = await db.prepare('INSERT INTO users (username, password_hash, full_name, role, phone, tenant_id) VALUES (?,?,?,"owner",?,?)')
          .bind(b.username, b.password || '123456', b.full_name, b.phone, tid).run();
        await db.prepare('UPDATE tenants SET owner_id = ? WHERE id = ?').bind(u.meta.last_row_id, tid).run();
        return json({ ok: true });
      }
      if (method === 'DELETE') {
        const id = url.searchParams.get('id');
        await db.prepare('DELETE FROM users WHERE id = ?').bind(id).run();
        return json({ ok: true });
      }
    }

    if (path === 'admin/tenants' && method === 'GET') {
      const res = await db.prepare('SELECT t.*, p.name as plan_name FROM tenants t LEFT JOIN subscription_plans p ON t.plan_id = p.id').all();
      return json(res.results);
    }

    // --- OWNER CRUD ---
    if (path === 'owner/tenant') {
      const tenantId = url.searchParams.get('tenant_id') || 1;
      if (method === 'GET') {
        const res = await db.prepare('SELECT * FROM tenants WHERE id = ?').bind(tenantId).first();
        return json(res);
      }
      if (method === 'PUT') {
        const b = await request.json();
        await db.prepare(
          'UPDATE tenants SET business_name=?, address=?, phone=?, logo_url=?, theme_color=?, theme_mode=?, print_model=?, print_header=?, print_footer=? WHERE id=?'
        ).bind(b.business_name, b.address, b.phone, b.logo_url, b.theme_color, b.theme_mode, b.print_model, b.print_header, b.print_footer, b.id).run();
        return json({ ok: true });
      }
    }

    if (path === 'services') {
      const tenantId = url.searchParams.get('tenant_id') || 1;
      if (method === 'GET') {
        const res = await db.prepare('SELECT * FROM services WHERE tenant_id = ?').bind(tenantId).all();
        return json(res.results);
      }
      if (method === 'POST') {
        const b = await request.json();
        await db.prepare('INSERT INTO services (tenant_id, category_name, service_name, unit, price, duration_hours) VALUES (?,?,?,?,?,?)')
          .bind(b.tenant_id || 1, b.category_name, b.service_name, b.unit, b.price, b.duration_hours || 24).run();
        return json({ ok: true });
      }
      if (method === 'DELETE') {
        const id = url.searchParams.get('id');
        await db.prepare('DELETE FROM services WHERE id = ?').bind(id).run();
        return json({ ok: true });
      }
    }

    if (path === 'employees') {
      const tenantId = url.searchParams.get('tenant_id') || 1;
      if (method === 'GET') {
        const res = await db.prepare('SELECT id, username, full_name, phone, salary_base, commission_rate, work_schedule FROM users WHERE role = "employee" AND tenant_id = ?').bind(tenantId).all();
        return json(res.results);
      }
      if (method === 'POST') {
        const b = await request.json();
        await db.prepare('INSERT INTO users (username, password_hash, full_name, role, phone, tenant_id, salary_base, commission_rate, work_schedule) VALUES (?,?,?,"employee",?,?,?,?,?)')
          .bind(b.username, b.password || '123456', b.full_name, b.phone, b.tenant_id || 1, b.salary_base || 0, b.commission_rate || 0, b.work_schedule || 'Senin-Sabtu 08:00-17:00').run();
        return json({ ok: true });
      }
      if (method === 'DELETE') {
        const id = url.searchParams.get('id');
        await db.prepare('DELETE FROM users WHERE id = ?').bind(id).run();
        return json({ ok: true });
      }
    }

    // --- ORDERS (Employee & Owner) ---
    if (path === 'orders') {
      const tenantId = url.searchParams.get('tenant_id') || 1;
      if (method === 'GET') {
        const res = await db.prepare('SELECT * FROM orders WHERE tenant_id = ? ORDER BY id DESC').bind(tenantId).all();
        return json(res.results);
      }
      if (method === 'POST') {
        const b = await request.json();
        const code = 'ORD-' + Date.now().toString().slice(-6);
        await db.prepare('INSERT INTO orders (order_code, tenant_id, employee_id, customer_name, customer_phone, service_name, qty, total_price, payment_status, order_status, notes) VALUES (?,?,?,?,?,?,?,?,?,?,?)')
          .bind(code, b.tenant_id || 1, b.employee_id || null, b.customer_name, b.customer_phone, b.service_name, b.qty, b.total_price, b.payment_status || 'belum_lunas', 'diterima', b.notes || '').run();
        await db.prepare('INSERT INTO audit_logs (tenant_id, user_id, user_name, role, action, detail) VALUES (?,?,?,?,?,?)')
          .bind(b.tenant_id || 1, b.employee_id || null, b.user_name || 'Kasir', b.role || 'employee', 'CREATE_ORDER', `Order ${code} - ${b.customer_name} (Rp ${b.total_price})`).run();
        return json({ ok: true, order_code: code });
      }
      if (method === 'PUT') {
        const b = await request.json();
        await db.prepare('UPDATE orders SET payment_status=?, order_status=? WHERE id=?')
          .bind(b.payment_status, b.order_status, b.id).run();
        return json({ ok: true });
      }
      if (method === 'DELETE') {
        const id = url.searchParams.get('id');
        await db.prepare('DELETE FROM orders WHERE id = ?').bind(id).run();
        return json({ ok: true });
      }
    }

    // --- FINANCE (Owner & Employee) ---
    if (path === 'finance') {
      const tenantId = url.searchParams.get('tenant_id') || 1;
      if (method === 'GET') {
        const res = await db.prepare('SELECT * FROM finance_records WHERE tenant_id = ? ORDER BY id DESC').bind(tenantId).all();
        return json(res.results);
      }
      if (method === 'POST') {
        const b = await request.json();
        await db.prepare('INSERT INTO finance_records (tenant_id, user_id, type, category, amount, description) VALUES (?,?,?,?,?,?)')
          .bind(b.tenant_id || 1, b.user_id || null, b.type, b.category, b.amount, b.description).run();
        return json({ ok: true });
      }
      if (method === 'DELETE') {
        const id = url.searchParams.get('id');
        await db.prepare('DELETE FROM finance_records WHERE id = ?').bind(id).run();
        return json({ ok: true });
      }
    }

    // --- NOTIFICATIONS ---
    if (path === 'notifications') {
      if (method === 'GET') {
        const res = await db.prepare('SELECT * FROM notifications ORDER BY id DESC').all();
        return json(res.results);
      }
      if (method === 'POST') {
        const b = await request.json();
        await db.prepare('INSERT INTO notifications (tenant_id, target_role, title, message) VALUES (?,?,?,?)')
          .bind(b.tenant_id || 1, b.target_role || 'all', b.title, b.message).run();
        return json({ ok: true });
      }
    }

    // --- RULES ---
    if (path === 'rules') {
      if (method === 'GET') {
        const res = await db.prepare('SELECT * FROM rules ORDER BY id DESC').all();
        return json(res.results);
      }
      if (method === 'POST') {
        const b = await request.json();
        await db.prepare('INSERT INTO rules (tenant_id, title, content) VALUES (?,?,?)')
          .bind(b.tenant_id || 1, b.title, b.content).run();
        return json({ ok: true });
      }
    }

    // --- AUDIT LOGS ---
    if (path === 'audit-logs' && method === 'GET') {
      const res = await db.prepare('SELECT * FROM audit_logs ORDER BY id DESC LIMIT 100').all();
      return json(res.results);
    }

    return json({ error: 'Endpoint tidak ditemukan: ' + path }, 404);
  } catch (err) {
    return json({ error: err.message }, 500);
  }
}
