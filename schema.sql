-- PayCloud Cloudflare D1 Schema (bKash, Nagad, Rocket, Binance)
CREATE TABLE IF NOT EXISTS users (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  phone TEXT NOT NULL UNIQUE,
  email TEXT UNIQUE,
  password_hash TEXT NOT NULL,
  role TEXT NOT NULL DEFAULT 'user',       -- 'user' | 'admin'
  status TEXT NOT NULL DEFAULT 'active',   -- 'active' | 'blocked'
  balance REAL NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS transactions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  type TEXT NOT NULL,                      -- 'transfer' | 'deposit' | 'withdraw' | 'admin_credit' | 'admin_debit'
  from_user_id INTEGER,
  to_user_id INTEGER,
  amount REAL NOT NULL,
  fee REAL NOT NULL DEFAULT 0,
  method TEXT,                             -- 'bKash' | 'Nagad' | 'Rocket' | 'Binance' | 'Bank' | 'Wallet' | 'Admin'
  bank_name TEXT,
  account TEXT,
  trx_id TEXT NOT NULL UNIQUE,             -- Unique system Transaction ID (TXN-TR-... / TXN-DEP-... / TXN-WD-...)
  ext_trx_id TEXT,                         -- Payment gateway TrxID / Binance Order ID
  note TEXT,
  status TEXT NOT NULL DEFAULT 'completed', -- 'pending' | 'approved' | 'rejected' | 'completed'
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  FOREIGN KEY (from_user_id) REFERENCES users(id),
  FOREIGN KEY (to_user_id) REFERENCES users(id)
);

CREATE TABLE IF NOT EXISTS settings (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
);

INSERT OR IGNORE INTO settings (key, value) VALUES
  ('app_name', 'PayCloud'),
  ('currency', '৳'),
  ('transfer_fee_pct', '0'),
  ('bkash_number', '01700-000000'),
  ('nagad_number', '01800-000000'),
  ('rocket_number', '01900-000000'),
  ('binance_pay_id', '812345678'),
  ('binance_address', 'TXYourBinanceTRC20WalletAddress'),
  ('bank_name', 'Dutch-Bangla Bank (DBBL)'),
  ('bank_account_name', 'PayCloud Account'),
  ('bank_account_number', '101.102.000000'),
  ('bank_branch', 'Motijheel Branch'),
  ('min_deposit', '50'),
  ('min_withdraw', '100');

CREATE INDEX IF NOT EXISTS idx_tx_from ON transactions(from_user_id);
CREATE INDEX IF NOT EXISTS idx_tx_to ON transactions(to_user_id);
CREATE INDEX IF NOT EXISTS idx_tx_status ON transactions(status);
CREATE UNIQUE INDEX IF NOT EXISTS idx_tx_trx_id ON transactions(trx_id);
