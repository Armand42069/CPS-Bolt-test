/*
  # Initial CPS Quote & Invoice Database Schema

  ## Overview
  This migration creates the foundational database schema for the CPS Quote & Invoice application,
  including user management, client management, product catalog, and quote/invoice functionality.

  ## 1. New Tables

  ### users_extended
  - `id` (uuid, primary key, references auth.users)
  - `email` (text, unique, not null)
  - `full_name` (text, not null)
  - `pin` (text, not null) - Encrypted PIN for login
  - `role` (text, not null, default 'user') - user, admin, manager
  - `status` (text, not null, default 'pending') - pending, active, inactive
  - `phone` (text)
  - `avatar_url` (text)
  - `created_at` (timestamptz, default now())
  - `updated_at` (timestamptz, default now())

  ### permissions
  - `id` (uuid, primary key)
  - `user_id` (uuid, references users_extended)
  - `can_create_quotes` (boolean, default false)
  - `can_edit_quotes` (boolean, default false)
  - `can_delete_quotes` (boolean, default false)
  - `can_view_quotes` (boolean, default true)
  - `can_manage_clients` (boolean, default false)
  - `can_manage_products` (boolean, default false)
  - `can_manage_users` (boolean, default false)
  - `can_view_reports` (boolean, default false)
  - `can_generate_invoices` (boolean, default false)
  - `created_at` (timestamptz, default now())
  - `updated_at` (timestamptz, default now())

  ### access_requests
  - `id` (uuid, primary key)
  - `email` (text, not null)
  - `full_name` (text, not null)
  - `phone` (text)
  - `reason` (text)
  - `status` (text, default 'pending') - pending, approved, rejected
  - `reviewed_by` (uuid, references users_extended)
  - `reviewed_at` (timestamptz)
  - `created_at` (timestamptz, default now())

  ### clients
  - `id` (uuid, primary key)
  - `name` (text, not null)
  - `company_name` (text)
  - `email` (text)
  - `phone` (text)
  - `mobile` (text)
  - `fax` (text)
  - `website` (text)
  - `vat_number` (text)
  - `billing_address` (jsonb) - {street, city, state, postal_code, country}
  - `delivery_address` (jsonb)
  - `contact_person` (text)
  - `notes` (text)
  - `status` (text, default 'active') - active, inactive
  - `created_by` (uuid, references users_extended)
  - `created_at` (timestamptz, default now())
  - `updated_at` (timestamptz, default now())

  ### items
  - `id` (uuid, primary key)
  - `code` (text, unique, not null)
  - `name` (text, not null)
  - `description` (text)
  - `category` (text)
  - `price` (decimal, not null)
  - `cost` (decimal)
  - `unit` (text, default 'unit')
  - `image_url` (text)
  - `images` (jsonb) - Array of image URLs
  - `stock_quantity` (integer, default 0)
  - `status` (text, default 'active') - active, inactive
  - `created_by` (uuid, references users_extended)
  - `created_at` (timestamptz, default now())
  - `updated_at` (timestamptz, default now())

  ### quotes
  - `id` (uuid, primary key)
  - `quote_number` (text, unique, not null)
  - `client_id` (uuid, references clients, not null)
  - `status` (text, default 'draft') - draft, sent, accepted, rejected, expired
  - `version` (integer, default 1)
  - `parent_quote_id` (uuid, references quotes) - For versioning
  - `subtotal` (decimal, not null)
  - `tax_rate` (decimal, default 0)
  - `tax_amount` (decimal, default 0)
  - `discount_rate` (decimal, default 0)
  - `discount_amount` (decimal, default 0)
  - `total` (decimal, not null)
  - `notes` (text)
  - `terms` (text)
  - `valid_until` (date)
  - `created_by` (uuid, references users_extended)
  - `created_at` (timestamptz, default now())
  - `updated_at` (timestamptz, default now())

  ### quote_items
  - `id` (uuid, primary key)
  - `quote_id` (uuid, references quotes, not null)
  - `item_id` (uuid, references items)
  - `item_code` (text, not null)
  - `item_name` (text, not null)
  - `description` (text)
  - `quantity` (decimal, not null)
  - `unit_price` (decimal, not null)
  - `discount_rate` (decimal, default 0)
  - `discount_amount` (decimal, default 0)
  - `subtotal` (decimal, not null)
  - `tax_rate` (decimal, default 0)
  - `tax_amount` (decimal, default 0)
  - `total` (decimal, not null)
  - `sort_order` (integer, default 0)

  ### invoices
  - `id` (uuid, primary key)
  - `invoice_number` (text, unique, not null)
  - `quote_id` (uuid, references quotes)
  - `client_id` (uuid, references clients, not null)
  - `status` (text, default 'draft') - draft, sent, paid, overdue, cancelled
  - `subtotal` (decimal, not null)
  - `tax_rate` (decimal, default 0)
  - `tax_amount` (decimal, default 0)
  - `discount_rate` (decimal, default 0)
  - `discount_amount` (decimal, default 0)
  - `total` (decimal, not null)
  - `amount_paid` (decimal, default 0)
  - `balance` (decimal, not null)
  - `notes` (text)
  - `terms` (text)
  - `due_date` (date)
  - `paid_date` (date)
  - `created_by` (uuid, references users_extended)
  - `created_at` (timestamptz, default now())
  - `updated_at` (timestamptz, default now())

  ### invoice_items
  - `id` (uuid, primary key)
  - `invoice_id` (uuid, references invoices, not null)
  - `item_id` (uuid, references items)
  - `item_code` (text, not null)
  - `item_name` (text, not null)
  - `description` (text)
  - `quantity` (decimal, not null)
  - `unit_price` (decimal, not null)
  - `discount_rate` (decimal, default 0)
  - `discount_amount` (decimal, default 0)
  - `subtotal` (decimal, not null)
  - `tax_rate` (decimal, default 0)
  - `tax_amount` (decimal, default 0)
  - `total` (decimal, not null)
  - `sort_order` (integer, default 0)

  ### company_settings
  - `id` (uuid, primary key)
  - `company_name` (text, not null)
  - `logo_url` (text)
  - `address` (jsonb)
  - `phone` (text)
  - `email` (text)
  - `website` (text)
  - `vat_number` (text)
  - `registration_number` (text)
  - `default_terms` (text)
  - `default_tax_rate` (decimal, default 0)
  - `quote_prefix` (text, default 'QT')
  - `invoice_prefix` (text, default 'INV')
  - `next_quote_number` (integer, default 1)
  - `next_invoice_number` (integer, default 1)
  - `updated_at` (timestamptz, default now())

  ## 2. Security
  - Enable RLS on all tables
  - Policies for authenticated user access based on permissions
  - Admins have full access to all resources
  - Users can only access data according to their permissions

  ## 3. Important Notes
  - All monetary values use decimal type for precision
  - JSONB used for flexible address and metadata storage
  - Versioning system for quotes via parent_quote_id
  - Comprehensive audit trail with created_at/updated_at timestamps
*/

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create users_extended table
CREATE TABLE IF NOT EXISTS users_extended (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email text UNIQUE NOT NULL,
  full_name text NOT NULL,
  pin text NOT NULL,
  role text NOT NULL DEFAULT 'user' CHECK (role IN ('user', 'admin', 'manager')),
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'active', 'inactive')),
  phone text,
  avatar_url text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create permissions table
CREATE TABLE IF NOT EXISTS permissions (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid REFERENCES users_extended(id) ON DELETE CASCADE UNIQUE NOT NULL,
  can_create_quotes boolean DEFAULT false,
  can_edit_quotes boolean DEFAULT false,
  can_delete_quotes boolean DEFAULT false,
  can_view_quotes boolean DEFAULT true,
  can_manage_clients boolean DEFAULT false,
  can_manage_products boolean DEFAULT false,
  can_manage_users boolean DEFAULT false,
  can_view_reports boolean DEFAULT false,
  can_generate_invoices boolean DEFAULT false,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create access_requests table
CREATE TABLE IF NOT EXISTS access_requests (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  email text NOT NULL,
  full_name text NOT NULL,
  phone text,
  reason text,
  status text DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
  reviewed_by uuid REFERENCES users_extended(id),
  reviewed_at timestamptz,
  created_at timestamptz DEFAULT now()
);

-- Create clients table
CREATE TABLE IF NOT EXISTS clients (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  name text NOT NULL,
  company_name text,
  email text,
  phone text,
  mobile text,
  fax text,
  website text,
  vat_number text,
  billing_address jsonb,
  delivery_address jsonb,
  contact_person text,
  notes text,
  status text DEFAULT 'active' CHECK (status IN ('active', 'inactive')),
  created_by uuid REFERENCES users_extended(id),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create items table
CREATE TABLE IF NOT EXISTS items (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  code text UNIQUE NOT NULL,
  name text NOT NULL,
  description text,
  category text,
  price decimal NOT NULL CHECK (price >= 0),
  cost decimal CHECK (cost >= 0),
  unit text DEFAULT 'unit',
  image_url text,
  images jsonb,
  stock_quantity integer DEFAULT 0,
  status text DEFAULT 'active' CHECK (status IN ('active', 'inactive')),
  created_by uuid REFERENCES users_extended(id),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create quotes table
CREATE TABLE IF NOT EXISTS quotes (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  quote_number text UNIQUE NOT NULL,
  client_id uuid REFERENCES clients(id) NOT NULL,
  status text DEFAULT 'draft' CHECK (status IN ('draft', 'sent', 'accepted', 'rejected', 'expired')),
  version integer DEFAULT 1,
  parent_quote_id uuid REFERENCES quotes(id),
  subtotal decimal NOT NULL DEFAULT 0,
  tax_rate decimal DEFAULT 0,
  tax_amount decimal DEFAULT 0,
  discount_rate decimal DEFAULT 0,
  discount_amount decimal DEFAULT 0,
  total decimal NOT NULL DEFAULT 0,
  notes text,
  terms text,
  valid_until date,
  created_by uuid REFERENCES users_extended(id),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create quote_items table
CREATE TABLE IF NOT EXISTS quote_items (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  quote_id uuid REFERENCES quotes(id) ON DELETE CASCADE NOT NULL,
  item_id uuid REFERENCES items(id),
  item_code text NOT NULL,
  item_name text NOT NULL,
  description text,
  quantity decimal NOT NULL CHECK (quantity > 0),
  unit_price decimal NOT NULL CHECK (unit_price >= 0),
  discount_rate decimal DEFAULT 0,
  discount_amount decimal DEFAULT 0,
  subtotal decimal NOT NULL DEFAULT 0,
  tax_rate decimal DEFAULT 0,
  tax_amount decimal DEFAULT 0,
  total decimal NOT NULL DEFAULT 0,
  sort_order integer DEFAULT 0
);

-- Create invoices table
CREATE TABLE IF NOT EXISTS invoices (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  invoice_number text UNIQUE NOT NULL,
  quote_id uuid REFERENCES quotes(id),
  client_id uuid REFERENCES clients(id) NOT NULL,
  status text DEFAULT 'draft' CHECK (status IN ('draft', 'sent', 'paid', 'overdue', 'cancelled')),
  subtotal decimal NOT NULL DEFAULT 0,
  tax_rate decimal DEFAULT 0,
  tax_amount decimal DEFAULT 0,
  discount_rate decimal DEFAULT 0,
  discount_amount decimal DEFAULT 0,
  total decimal NOT NULL DEFAULT 0,
  amount_paid decimal DEFAULT 0,
  balance decimal NOT NULL DEFAULT 0,
  notes text,
  terms text,
  due_date date,
  paid_date date,
  created_by uuid REFERENCES users_extended(id),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create invoice_items table
CREATE TABLE IF NOT EXISTS invoice_items (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  invoice_id uuid REFERENCES invoices(id) ON DELETE CASCADE NOT NULL,
  item_id uuid REFERENCES items(id),
  item_code text NOT NULL,
  item_name text NOT NULL,
  description text,
  quantity decimal NOT NULL CHECK (quantity > 0),
  unit_price decimal NOT NULL CHECK (unit_price >= 0),
  discount_rate decimal DEFAULT 0,
  discount_amount decimal DEFAULT 0,
  subtotal decimal NOT NULL DEFAULT 0,
  tax_rate decimal DEFAULT 0,
  tax_amount decimal DEFAULT 0,
  total decimal NOT NULL DEFAULT 0,
  sort_order integer DEFAULT 0
);

-- Create company_settings table
CREATE TABLE IF NOT EXISTS company_settings (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  company_name text NOT NULL,
  logo_url text,
  address jsonb,
  phone text,
  email text,
  website text,
  vat_number text,
  registration_number text,
  default_terms text,
  default_tax_rate decimal DEFAULT 0,
  quote_prefix text DEFAULT 'QT',
  invoice_prefix text DEFAULT 'INV',
  next_quote_number integer DEFAULT 1,
  next_invoice_number integer DEFAULT 1,
  updated_at timestamptz DEFAULT now()
);

-- Enable RLS on all tables
ALTER TABLE users_extended ENABLE ROW LEVEL SECURITY;
ALTER TABLE permissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE access_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE clients ENABLE ROW LEVEL SECURITY;
ALTER TABLE items ENABLE ROW LEVEL SECURITY;
ALTER TABLE quotes ENABLE ROW LEVEL SECURITY;
ALTER TABLE quote_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE invoices ENABLE ROW LEVEL SECURITY;
ALTER TABLE invoice_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE company_settings ENABLE ROW LEVEL SECURITY;

-- RLS Policies for users_extended
CREATE POLICY "Users can view own profile"
  ON users_extended FOR SELECT
  TO authenticated
  USING (auth.uid() = id);

CREATE POLICY "Admins can view all users"
  ON users_extended FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM users_extended
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

CREATE POLICY "Users can update own profile"
  ON users_extended FOR UPDATE
  TO authenticated
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

CREATE POLICY "Admins can manage all users"
  ON users_extended FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM users_extended
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- RLS Policies for permissions
CREATE POLICY "Users can view own permissions"
  ON permissions FOR SELECT
  TO authenticated
  USING (user_id = auth.uid());

CREATE POLICY "Admins can view all permissions"
  ON permissions FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM users_extended
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

CREATE POLICY "Admins can manage permissions"
  ON permissions FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM users_extended
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- RLS Policies for access_requests
CREATE POLICY "Anyone can create access requests"
  ON access_requests FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "Admins can view all access requests"
  ON access_requests FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM users_extended
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

CREATE POLICY "Admins can update access requests"
  ON access_requests FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM users_extended
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- RLS Policies for clients
CREATE POLICY "Authenticated users can view clients"
  ON clients FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Users with permission can create clients"
  ON clients FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM permissions p
      JOIN users_extended u ON p.user_id = u.id
      WHERE u.id = auth.uid() AND (p.can_manage_clients = true OR u.role = 'admin')
    )
  );

CREATE POLICY "Users with permission can update clients"
  ON clients FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM permissions p
      JOIN users_extended u ON p.user_id = u.id
      WHERE u.id = auth.uid() AND (p.can_manage_clients = true OR u.role = 'admin')
    )
  );

CREATE POLICY "Admins can delete clients"
  ON clients FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM users_extended
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- RLS Policies for items
CREATE POLICY "Authenticated users can view items"
  ON items FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Users with permission can manage items"
  ON items FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM permissions p
      JOIN users_extended u ON p.user_id = u.id
      WHERE u.id = auth.uid() AND (p.can_manage_products = true OR u.role = 'admin')
    )
  );

-- RLS Policies for quotes
CREATE POLICY "Authenticated users can view quotes"
  ON quotes FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Users with permission can create quotes"
  ON quotes FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM permissions p
      JOIN users_extended u ON p.user_id = u.id
      WHERE u.id = auth.uid() AND (p.can_create_quotes = true OR u.role = 'admin')
    )
  );

CREATE POLICY "Users with permission can update quotes"
  ON quotes FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM permissions p
      JOIN users_extended u ON p.user_id = u.id
      WHERE u.id = auth.uid() AND (p.can_edit_quotes = true OR u.role = 'admin')
    )
  );

CREATE POLICY "Users with permission can delete quotes"
  ON quotes FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM permissions p
      JOIN users_extended u ON p.user_id = u.id
      WHERE u.id = auth.uid() AND (p.can_delete_quotes = true OR u.role = 'admin')
    )
  );

-- RLS Policies for quote_items
CREATE POLICY "Authenticated users can view quote items"
  ON quote_items FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Users with quote permission can manage quote items"
  ON quote_items FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM permissions p
      JOIN users_extended u ON p.user_id = u.id
      WHERE u.id = auth.uid() AND (p.can_create_quotes = true OR p.can_edit_quotes = true OR u.role = 'admin')
    )
  );

-- RLS Policies for invoices
CREATE POLICY "Authenticated users can view invoices"
  ON invoices FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Users with permission can manage invoices"
  ON invoices FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM permissions p
      JOIN users_extended u ON p.user_id = u.id
      WHERE u.id = auth.uid() AND (p.can_generate_invoices = true OR u.role = 'admin')
    )
  );

-- RLS Policies for invoice_items
CREATE POLICY "Authenticated users can view invoice items"
  ON invoice_items FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Users with invoice permission can manage invoice items"
  ON invoice_items FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM permissions p
      JOIN users_extended u ON p.user_id = u.id
      WHERE u.id = auth.uid() AND (p.can_generate_invoices = true OR u.role = 'admin')
    )
  );

-- RLS Policies for company_settings
CREATE POLICY "Authenticated users can view company settings"
  ON company_settings FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Admins can manage company settings"
  ON company_settings FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM users_extended
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_users_extended_email ON users_extended(email);
CREATE INDEX IF NOT EXISTS idx_users_extended_status ON users_extended(status);
CREATE INDEX IF NOT EXISTS idx_permissions_user_id ON permissions(user_id);
CREATE INDEX IF NOT EXISTS idx_clients_created_by ON clients(created_by);
CREATE INDEX IF NOT EXISTS idx_items_code ON items(code);
CREATE INDEX IF NOT EXISTS idx_items_category ON items(category);
CREATE INDEX IF NOT EXISTS idx_quotes_client_id ON quotes(client_id);
CREATE INDEX IF NOT EXISTS idx_quotes_status ON quotes(status);
CREATE INDEX IF NOT EXISTS idx_quotes_created_by ON quotes(created_by);
CREATE INDEX IF NOT EXISTS idx_quote_items_quote_id ON quote_items(quote_id);
CREATE INDEX IF NOT EXISTS idx_invoices_client_id ON invoices(client_id);
CREATE INDEX IF NOT EXISTS idx_invoices_quote_id ON invoices(quote_id);
CREATE INDEX IF NOT EXISTS idx_invoices_status ON invoices(status);
CREATE INDEX IF NOT EXISTS idx_invoice_items_invoice_id ON invoice_items(invoice_id);

-- Insert default company settings
INSERT INTO company_settings (company_name, default_terms, default_tax_rate)
VALUES ('CPS - Camera Protection Services', 
        'Payment is due within 30 days of invoice date. Late payments may incur interest charges.',
        15.0)
ON CONFLICT DO NOTHING;