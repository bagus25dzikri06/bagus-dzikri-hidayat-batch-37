-- create di db hr_db
-- --- Create Schema Account ---
CREATE SCHEMA IF NOT EXISTS account;

-- --- TABLE: USERS ---
CREATE TABLE account.users (
  user_id             UUID          DEFAULT gen_random_uuid() NOT NULL,
  username            VARCHAR(100)  NOT NULL,
  email               VARCHAR(150)  NOT NULL,
  password_hash       VARCHAR(255)  NOT NULL,   -- Argon2id hash
  full_name           VARCHAR(200),
  phone_number        VARCHAR(20),
  profile_picture_url VARCHAR(500),
  -- Status
  is_active           BOOLEAN       DEFAULT FALSE NOT NULL,  -- false = belum verify email
  is_email_verified   BOOLEAN       DEFAULT FALSE NOT NULL,
  email_verified_at   TIMESTAMP,
  -- Security — lockout mechanism
  failed_attempts     INTEGER       DEFAULT 0 NOT NULL,  -- jumlah login gagal
  locked_until        TIMESTAMP,                                 -- null = tidak terkunci
  last_login_at       TIMESTAMP,
  last_login_ip       VARCHAR(45),                               -- IPv4 atau IPv6
  -- Password reset
  password_reset_token   VARCHAR(255),
  password_reset_expires TIMESTAMP,
  -- Timestamps
  created_at          TIMESTAMP     DEFAULT CURRENT_TIMESTAMP NOT NULL,
  updated_at          TIMESTAMP     DEFAULT CURRENT_TIMESTAMP NOT NULL,
  deleted_at          TIMESTAMP,                                 -- soft delete

  CONSTRAINT pk_users           PRIMARY KEY (user_id),
  CONSTRAINT uq_users_username  UNIQUE (username),
  CONSTRAINT uq_users_email     UNIQUE (email),
  CONSTRAINT ck_users_attempts  CHECK (failed_attempts >= 0)
);

-- --- TABLE: ROLES ---
CREATE TABLE account.roles (
  role_id     UUID          DEFAULT gen_random_uuid() NOT NULL,
  role_code   VARCHAR(50)   NOT NULL,   -- contoh: 'ADMIN', 'MANAGER', 'USER'
  role_name   VARCHAR(100)  NOT NULL,   -- contoh: 'Administrator'
  description VARCHAR(255),
  is_active   BOOLEAN       DEFAULT TRUE NOT NULL,
  created_at  TIMESTAMP     DEFAULT CURRENT_TIMESTAMP NOT NULL,
  updated_at  TIMESTAMP     DEFAULT CURRENT_TIMESTAMP NOT NULL,

  CONSTRAINT pk_roles         PRIMARY KEY (role_id),
  CONSTRAINT uq_roles_code    UNIQUE (role_code)
);

-- --- TABLE: USER_ROLES ---
CREATE TABLE account.user_roles (
  user_id     UUID      NOT NULL,
  role_id     UUID      NOT NULL,
  assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
  assigned_by UUID,   -- user_id yang assign role ini
  expires_at  TIMESTAMP,    -- NULL = tidak expired

  CONSTRAINT pk_user_roles  PRIMARY KEY (user_id, role_id),
  CONSTRAINT fk_ur_user     FOREIGN KEY (user_id) REFERENCES account.users(user_id) ON DELETE CASCADE,
  CONSTRAINT fk_ur_role     FOREIGN KEY (role_id) REFERENCES account.roles(role_id) ON DELETE CASCADE
);


-- --- TABLE: PERMISSIONS ---
CREATE TABLE account.permissions (
  permission_id   UUID          DEFAULT gen_random_uuid() NOT NULL,
  permission_code VARCHAR(100)  NOT NULL,   -- contoh: 'dept:read', 'dept:write'
  module          VARCHAR(50)   NOT NULL,   -- contoh: 'DEPARTMENT', 'EMPLOYEE'
  action  VARCHAR(50)   NOT NULL,   -- contoh: 'READ', 'WRITE', 'DELETE'
  description VARCHAR(255),
  created_at      TIMESTAMP     DEFAULT CURRENT_TIMESTAMP NOT NULL,

  CONSTRAINT pk_permissions       PRIMARY KEY (permission_id),
  CONSTRAINT uq_permissions_code  UNIQUE (permission_code)
);

-- --- TABLE: ROLE_PERMISSIONS ---
CREATE TABLE account.role_permissions (
  role_id       UUID      NOT NULL,
  permission_id UUID      NOT NULL,
  granted_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
  granted_by    UUID,   -- user_id yang assign permission account.ini (bisa nullable)

  CONSTRAINT pk_role_permissions
    PRIMARY KEY (role_id, permission_id),
  CONSTRAINT fk_rp_role
    FOREIGN KEY (role_id)   REFERENCES account.roles(role_id) ON DELETE CASCADE,
  CONSTRAINT fk_rp_permission
    FOREIGN KEY (permission_id) REFERENCES account.permissions(permission_id) ON DELETE CASCADE
);


-- --- TABLE: USER_TOKENS ---
CREATE TABLE account.user_tokens (
  token_id    UUID          DEFAULT gen_random_uuid() NOT NULL,
  user_id     UUID          NOT NULL,
  token_type  VARCHAR(20)   NOT NULL,   -- 'REFRESH' | 'ACCESS_JTI'
  token_value VARCHAR(500)  NOT NULL,   -- refresh token value atau JTI dari JWT
  device_info VARCHAR(255),             -- user-agent / device name
  ip_address  VARCHAR(45),
  expires_at  TIMESTAMP     NOT NULL,
  is_revoked  BOOLEAN       DEFAULT FALSE NOT NULL,
  revoked_at  TIMESTAMP,
  revoked_by  VARCHAR(50),              -- 'LOGOUT' | 'ADMIN' | 'EXPIRED'
  created_at  TIMESTAMP     DEFAULT CURRENT_TIMESTAMP NOT NULL,

  CONSTRAINT pk_user_tokens         PRIMARY KEY (token_id),
  CONSTRAINT fk_ut_user             FOREIGN KEY (user_id) REFERENCES account.users(user_id) ON DELETE CASCADE,
  CONSTRAINT ck_ut_type             CHECK (token_type IN ('REFRESH', 'ACCESS_JTI'))
);


-- --- TABLE: OTP_CODES ---
CREATE TABLE account.otp_codes (
  otp_id       UUID         DEFAULT gen_random_uuid() NOT NULL,
  user_id      UUID         NOT NULL,
  otp_hash     VARCHAR(255) NOT NULL,   -- Argon2id hash dari OTP plain text
  purpose      VARCHAR(30)  NOT NULL,    -- tipe OTP
  expires_at   TIMESTAMP    NOT NULL,
  attempts     INTEGER      DEFAULT 0 NOT NULL,   -- jumlah percobaan salah
  max_attempts INTEGER      DEFAULT 3 NOT NULL,   -- batas max percobaan
  is_used      BOOLEAN      DEFAULT FALSE NOT NULL,   -- true = sudah dipakai
  used_at      TIMESTAMP,
  created_at   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP NOT NULL,

  CONSTRAINT pk_otp_codes     PRIMARY KEY (otp_id),
  CONSTRAINT fk_otp_user      FOREIGN KEY (user_id) REFERENCES account.users(user_id) ON DELETE CASCADE,
  CONSTRAINT ck_otp_purpose   CHECK (purpose IN (
                                'EMAIL_VERIFY',    -- verifikasi email signup
                                'PASSWORD_RESET',  -- reset password
                                'TWO_FACTOR',      -- 2FA login
                                'PIN_SETUP',       -- setup PIN pertama kali
                                'PIN_RESET'        -- reset PIN
                              )),
  CONSTRAINT ck_otp_attempts  CHECK (attempts >= 0)
);




-- --- TABLE: AUDIT_LOGS ---
CREATE TABLE account.audit_logs (
  log_id      UUID          DEFAULT gen_random_uuid() NOT NULL,
  user_id     UUID,                   -- NULL jika belum login (contoh: failed login)
  action VARCHAR(50)   NOT NULL,   -- tipe aksi
  status      VARCHAR(10)   NOT NULL,   -- 'SUCCESS' | 'FAILED'
  ip_address  VARCHAR(45),
  user_agent  VARCHAR(500),
  detail      VARCHAR(1000),           -- info tambahan (contoh: "wrong password attempt 3/5")
  created_at  TIMESTAMP     DEFAULT CURRENT_TIMESTAMP NOT NULL,

  CONSTRAINT pk_audit_logs    PRIMARY KEY (log_id),
  CONSTRAINT fk_al_user       FOREIGN KEY (user_id) REFERENCES account.users(user_id) ON DELETE SET NULL,
  CONSTRAINT ck_al_action CHECK (action IN (
                                'LOGIN',
                                'LOGOUT',
                                'REGISTER',
                                'EMAIL_VERIFY',
                                'PASSWORD_RESET',
                                'PASSWORD_CHANGE',
                                'PIN_SETUP',
                                'PIN_VERIFY',
                                'TOKEN_REFRESH',
                                'TOKEN_REVOKE',
                                'ROLE_ASSIGN',
                                'ROLE_REMOVE',
                                'ACCOUNT_LOCK',
                                'ACCOUNT_UNLOCK'
                              )),
  CONSTRAINT ck_al_status     CHECK (status IN ('SUCCESS', 'FAILED', 'BLOCKED'))
);




-- 2. CREATE INDEXES


-- users
CREATE INDEX idx_users_email      ON account.users(email);
CREATE INDEX idx_users_username   ON account.users(username);
CREATE INDEX idx_users_active     ON account.users(is_active, deleted_at);

-- user_tokens
CREATE INDEX idx_ut_user_type     ON account.user_tokens(user_id, token_type, is_revoked);
CREATE INDEX idx_ut_token_value   ON account.user_tokens(token_value);
CREATE INDEX idx_ut_expires       ON account.user_tokens(expires_at, is_revoked);

-- otp_codes
CREATE INDEX idx_otp_user_purpose ON account.otp_codes(user_id, purpose, is_used);
CREATE INDEX idx_otp_expires      ON account.otp_codes(expires_at, is_used);

-- audit_logs
CREATE INDEX idx_al_user_action   ON account.audit_logs(user_id, action);
CREATE INDEX idx_al_created       ON account.audit_logs(created_at);

-- user_roles
CREATE INDEX idx_ur_user          ON account.user_roles(user_id);
CREATE INDEX idx_ur_role          ON account.user_roles(role_id);

-- role_permissions
CREATE INDEX idx_rp_role          ON account.role_permissions(role_id);



-- 3. SEED DATA (Menggunakan UUID bawaan postgres otomatis)


-- Roles
INSERT INTO account.roles (role_code, role_name, description) VALUES
  ('SUPER_ADMIN', 'Super Administrator', 'Akses penuh ke semua fitur dan konfigurasi sistem'),
  ('ADMIN', 'Administrator', 'Kelola user, role, dan konfigurasi aplikasi'),
  ('MANAGER', 'Manager', 'Approve dan review data — akses read/write sebagian besar modul'),
  ('USER', 'Regular User', 'Akses standar — read dan submit data'),
  ('VIEWER', 'Viewer', 'Read-only — tidak bisa create/edit/delete');

-- Permissions
INSERT INTO account.permissions (permission_code, module, action, description) VALUES
  ('user:read',        'USER',       'READ',   'Lihat daftar dan detail user'),
  ('user:write',       'USER',       'WRITE','Lihat daftar dan detail menus');

-- ============================================================
-- Support : Google, GitHub, Linkedin
-- Flow    : Authorization Code + PKCE
-- ============================================================


-- 1. OAUTH2 PROVIDERS — Master data provider yang didukung
CREATE TABLE account.oauth_providers (
  provider_id       UUID          DEFAULT gen_random_uuid() NOT NULL,
  provider_code     VARCHAR(30)   NOT NULL,   -- 'google' | 'github' | 'facebook' | 'microsoft' | 'apple' | 'linkedin'
  provider_name     VARCHAR(100)  NOT NULL,   -- 'Google', 'GitHub', dll
  client_id         VARCHAR(500)  NOT NULL,   -- OAuth client ID dari provider
  client_secret     VARCHAR(500)  NOT NULL,   -- OAuth client secret (encrypted di app layer)
  authorization_url VARCHAR(500)  NOT NULL,   -- endpoint untuk redirect user
  token_url         VARCHAR(500)  NOT NULL,   -- endpoint untuk tukar code → token
  userinfo_url      VARCHAR(500),             -- endpoint untuk ambil profile user
  scope             VARCHAR(500)  NOT NULL,   -- e.g. 'openid email profile'
  redirect_uri      VARCHAR(500)  NOT NULL,   -- callback URL di aplikasi kita
  is_active         BOOLEAN       DEFAULT TRUE NOT NULL,
  created_at        TIMESTAMP     DEFAULT CURRENT_TIMESTAMP NOT NULL,
  updated_at        TIMESTAMP     DEFAULT CURRENT_TIMESTAMP NOT NULL,

  CONSTRAINT pk_oauth_providers      PRIMARY KEY (provider_id),
  CONSTRAINT uq_oauth_provider_code  UNIQUE (provider_code),
  CONSTRAINT ck_oauth_provider_code  CHECK (provider_code IN (
    'google', 'github', 'facebook', 'microsoft', 'apple', 'linkedin'
  ))
);

COMMENT ON TABLE  account.oauth_providers             IS 'Master konfigurasi OAuth2 provider — satu baris per provider';
COMMENT ON COLUMN account.oauth_providers.client_secret IS 'Simpan terenkripsi — jangan plain text di DB production';

-- Seed default providers
INSERT INTO account.oauth_providers
  (provider_code, provider_name, client_id, client_secret, authorization_url, token_url, userinfo_url, scope, redirect_uri)
VALUES
(
  'google', 'Google',
  'your-google-client-id',
  'your-google-client-secret',
  'https://accounts.google.com/o/oauth2/v2/auth',
  'https://oauth2.googleapis.com/token',
  'https://www.googleapis.com/oauth2/v3/userinfo',
  'openid email profile',
  'http://localhost:3000/api/auth/oauth/google/callback'
),
(
  'github', 'GitHub',
  'your-github-client-id',
  'your-github-client-secret',
  'https://github.com/login/oauth/authorize',
  'https://github.com/login/oauth/access_token',
  'https://api.github.com/user',
  'read:user user:email',
  'http://localhost:3000/api/auth/oauth/github/callback'
);



-- 2. USER OAUTH ACCOUNTS — Link antara user kita dan akun OAuth provider
CREATE TABLE account.user_oauth_accounts (
  oauth_account_id    UUID          DEFAULT gen_random_uuid() NOT NULL,
  user_id             UUID          NOT NULL,   -- FK ke account.users
  provider_id         UUID          NOT NULL,   -- FK ke oauth_providers
  provider_code       VARCHAR(30)   NOT NULL,   -- denormalize untuk query cepat

  -- ID user di sisi provider
  provider_user_id    VARCHAR(255)  NOT NULL,   -- e.g. '1234567890' (Google sub)
  provider_username   VARCHAR(200),             -- username di provider (GitHub username)
  provider_email      VARCHAR(150),             -- email dari provider
  provider_name       VARCHAR(200),             -- display name dari provider
  provider_avatar_url VARCHAR(500),             -- foto profil dari provider

  -- Token dari provider (untuk keperluan API calls ke provider)
  access_token        TEXT,                     -- encrypted — token akses ke provider API
  refresh_token       TEXT,                     -- encrypted — untuk refresh access token
  token_expires_at    TIMESTAMP,                -- kapan access token expired
  id_token            TEXT,                     -- JWT id_token dari OpenID Connect

  -- Raw profile dari provider (untuk referensi/debugging)
  raw_profile         JSONB,                    -- full profile JSON dari provider

  -- Status
  is_active           BOOLEAN       DEFAULT TRUE NOT NULL,
  last_used_at        TIMESTAMP,               -- terakhir login via provider ini

  created_at          TIMESTAMP     DEFAULT CURRENT_TIMESTAMP NOT NULL,
  updated_at          TIMESTAMP     DEFAULT CURRENT_TIMESTAMP NOT NULL,

  CONSTRAINT pk_user_oauth_accounts      PRIMARY KEY (oauth_account_id),
  CONSTRAINT uq_oauth_provider_user      UNIQUE (provider_id, provider_user_id), -- satu akun provider hanya link ke satu user
  CONSTRAINT uq_oauth_user_provider      UNIQUE (user_id, provider_id),           -- satu user hanya satu akun per provider
  CONSTRAINT fk_uoa_user                 FOREIGN KEY (user_id)
    REFERENCES account.users(user_id) ON DELETE CASCADE,
  CONSTRAINT fk_uoa_provider             FOREIGN KEY (provider_id)
    REFERENCES account.oauth_providers(provider_id) ON DELETE RESTRICT
);

COMMENT ON TABLE  account.user_oauth_accounts            IS 'Link user internal dengan akun OAuth provider — satu user bisa punya banyak provider';
COMMENT ON COLUMN account.user_oauth_accounts.access_token  IS 'Enkripsi sebelum simpan — AES-256 atau vault';
COMMENT ON COLUMN account.user_oauth_accounts.refresh_token IS 'Enkripsi sebelum simpan — dipakai untuk refresh token provider tanpa login ulang';
COMMENT ON COLUMN account.user_oauth_accounts.raw_profile   IS 'Full JSON dari provider userinfo endpoint — untuk audit/debugging';

CREATE INDEX idx_uoa_user_id       ON account.user_oauth_accounts(user_id);
CREATE INDEX idx_uoa_provider_user ON account.user_oauth_accounts(provider_id, provider_user_id);
CREATE INDEX idx_uoa_provider_code ON account.user_oauth_accounts(provider_code);



-- 3. OAUTH2 AUTHORIZATION STATES — PKCE + State untuk keamanan
-- Simpan state sementara saat Authorization Code Flow berlangsung
-- Dibersihkan setelah callback berhasil atau expired
CREATE TABLE account.oauth_states (
  state_id          UUID          DEFAULT gen_random_uuid() NOT NULL,
  state_value       VARCHAR(255)  NOT NULL,   -- random string, dikirim ke provider + dicek saat callback
  code_verifier     VARCHAR(500),             -- PKCE code verifier (plain text, hashed saat kirim ke provider)
  code_challenge    VARCHAR(500),             -- PKCE code challenge (S256 hash dari code_verifier)
  provider_code     VARCHAR(30)   NOT NULL,
  redirect_after    VARCHAR(500),             -- URL tujuan setelah OAuth selesai (deep link / dashboard)
  device_info       VARCHAR(500),             -- user agent saat memulai OAuth
  ip_address        VARCHAR(45),
  expires_at        TIMESTAMP     NOT NULL,   -- biasanya 10 menit
  is_used           BOOLEAN       DEFAULT FALSE NOT NULL,
  used_at           TIMESTAMP,

  created_at        TIMESTAMP     DEFAULT CURRENT_TIMESTAMP NOT NULL,

  CONSTRAINT pk_oauth_states      PRIMARY KEY (state_id),
  CONSTRAINT uq_oauth_state_value UNIQUE (state_value)
);

COMMENT ON TABLE  account.oauth_states             IS 'Temporary state untuk PKCE + CSRF protection saat OAuth flow berlangsung';
COMMENT ON COLUMN account.oauth_states.state_value IS 'Random UUID/string — dikirim ke provider sebagai ?state= param, dicek saat callback';
COMMENT ON COLUMN account.oauth_states.code_verifier IS 'PKCE: random 43-128 char string, disimpan server side';
COMMENT ON COLUMN account.oauth_states.code_challenge IS 'PKCE: BASE64URL(SHA256(code_verifier)) — dikirim ke provider';

CREATE INDEX idx_oauth_states_value   ON account.oauth_states(state_value, is_used);
CREATE INDEX idx_oauth_states_expires ON account.oauth_states(expires_at) WHERE is_used = FALSE;



-- 4. OAUTH2 CLIENT APPLICATIONS — Kalau system kita mo jadi OAuth2 Server
-- Third-party app yang mau OAuth ke sistem kita
CREATE TABLE account.oauth_clients (
  client_id           UUID          DEFAULT gen_random_uuid() NOT NULL,
  client_name         VARCHAR(200)  NOT NULL,   -- nama aplikasi
  client_key          VARCHAR(255)  NOT NULL,   -- public client ID (dikirim di request)
  client_secret_hash  VARCHAR(255),             -- Argon2 hash dari client secret (null untuk public client)
  client_type         VARCHAR(20)   DEFAULT 'CONFIDENTIAL' NOT NULL,
  -- 'CONFIDENTIAL' : punya client_secret (server-side app)
  -- 'PUBLIC'       : tidak punya secret (SPA, mobile app) — wajib PKCE

  -- Allowed redirect URIs (JSON array)
  allowed_redirect_uris JSONB       NOT NULL,
  -- e.g. ["https://google.co.id/callback", "  'http://localhost:3000/api/auth/oauth/github/callback'"]

  -- Allowed scopes
  allowed_scopes      VARCHAR(500),
  -- e.g. "openid email profile read:bookings"

  -- Grant types yang diizinkan
  allowed_grants      JSONB         DEFAULT '["authorization_code"]' NOT NULL,
  -- e.g. ["authorization_code", "refresh_token", "client_credentials"]

  -- Token lifetimes (detik)
  access_token_ttl    INTEGER       DEFAULT 900,     -- 15 menit
  refresh_token_ttl   INTEGER       DEFAULT 604800,  -- 7 hari

  -- Info apps
  app_description     TEXT,
  app_logo_url        VARCHAR(500),
  app_website_url     VARCHAR(500),
  contact_email       VARCHAR(150),

  -- Status
  is_active           BOOLEAN       DEFAULT TRUE  NOT NULL,
  is_trusted          BOOLEAN       DEFAULT FALSE NOT NULL, -- skip consent screen
  created_by          UUID          NOT NULL,
  created_at          TIMESTAMP     DEFAULT CURRENT_TIMESTAMP NOT NULL,
  updated_at          TIMESTAMP     DEFAULT CURRENT_TIMESTAMP NOT NULL,

  CONSTRAINT pk_oauth_clients        PRIMARY KEY (client_id),
  CONSTRAINT uq_oauth_client_key     UNIQUE (client_key),
  CONSTRAINT fk_oc_created_by        FOREIGN KEY (created_by)
    REFERENCES account.users(user_id),
  CONSTRAINT ck_oc_type              CHECK (client_type IN ('CONFIDENTIAL', 'PUBLIC'))
);

COMMENT ON TABLE  account.oauth_clients                IS 'Third-party apps yang OAuth ke sistem kita — kita sebagai Authorization Server';
COMMENT ON COLUMN account.oauth_clients.is_trusted     IS 'TRUE = skip consent screen (first-party apps)';
COMMENT ON COLUMN account.oauth_clients.client_type    IS 'CONFIDENTIAL=ada secret (server app), PUBLIC=no secret (SPA/mobile) wajib PKCE';



-- 6. TAMBAH KOLOM DI account.users — support OAuth user


-- User yang daftar via OAuth tidak punya password
-- Tambah flag untuk membedakan user password-based vs OAuth-only
ALTER TABLE account.users
  ADD COLUMN IF NOT EXISTS auth_provider    VARCHAR(30) DEFAULT 'local',
  -- 'local' | 'google' | 'github' | 'facebook' | 'microsoft' | 'apple'
  -- 'local' = daftar via email+password biasa
  -- selain 'local' = first provider yang dipakai saat pertama register

  ADD COLUMN IF NOT EXISTS has_password     BOOLEAN DEFAULT TRUE NOT NULL;
  -- FALSE kalau user daftar via OAuth dan belum set password

COMMENT ON COLUMN account.users.auth_provider IS 'Provider pertama yang dipakai saat register — local artinya email+password';
COMMENT ON COLUMN account.users.has_password  IS 'FALSE = user OAuth-only, belum punya password — perlu set password dulu kalau mau login local';

-- Update existing users (semua yang sudah ada dianggap local)
UPDATE account.users
SET auth_provider = 'local', has_password = TRUE
WHERE auth_provider IS NULL;



-- 7. UPDATE AUDIT_LOGS — tambah action OAuth
-- Drop dan recreate constraint untuk tambah OAuth actions
ALTER TABLE account.audit_logs
  DROP CONSTRAINT ck_al_action;

ALTER TABLE account.audit_logs
  ADD CONSTRAINT ck_al_action CHECK (action IN (
    -- Existing actions
    'LOGIN',
    'LOGOUT',
    'REGISTER',
    'EMAIL_VERIFY',
    'PASSWORD_RESET',
    'PASSWORD_CHANGE',
    'PIN_SETUP',
    'PIN_VERIFY',
    'TOKEN_REFRESH',
    'TOKEN_REVOKE',
    'ROLE_ASSIGN',
    'ROLE_REMOVE',
    'ACCOUNT_LOCK',
    'ACCOUNT_UNLOCK',
    -- OAuth2 actions baru
    'OAUTH_LOGIN',           -- login via OAuth provider berhasil
    'OAUTH_REGISTER',        -- register baru via OAuth
    'OAUTH_LINK',            -- link akun OAuth ke user yang sudah ada
    'OAUTH_UNLINK',          -- unlink provider dari user
    'OAUTH_TOKEN_EXCHANGE',  -- tukar auth code dengan token
    'OAUTH_CALLBACK_FAILED'  -- callback dari provider gagal
  ));



-- 8. INDEXES TAMBAHAN
CREATE INDEX idx_users_auth_provider ON account.users(auth_provider);
CREATE INDEX idx_users_has_password  ON account.users(has_password);

-- Dibutuhkan untuk flow "link akun" (user sudah login, lalu hubungkan provider)
ALTER TABLE account.oauth_states
  ADD COLUMN IF NOT EXISTS user_id UUID,
  ADD CONSTRAINT fk_oauth_states_user FOREIGN KEY (user_id)
    REFERENCES account.users(user_id) ON DELETE CASCADE;

COMMENT ON COLUMN account.oauth_states.user_id IS 'NULL = login/register via OAuth; terisi = link provider ke user yang sedang login';

CREATE SCHEMA IF NOT EXISTS hr;

-- Regions
CREATE TABLE hr.regions (
    region_id SERIAL PRIMARY KEY,
    region_name VARCHAR(25)
);

-- Countries
CREATE TABLE hr.countries (
    country_id CHAR(2) PRIMARY KEY,
    country_name VARCHAR(40),
    region_id INTEGER NOT NULL,
    CONSTRAINT fk_countries_region FOREIGN KEY (region_id) 
        REFERENCES hr.regions (region_id) ON UPDATE CASCADE ON DELETE CASCADE
);

-- Locations
CREATE TABLE hr.locations (
    location_id SERIAL PRIMARY KEY,
    street_address VARCHAR(40),
    postal_code VARCHAR(12),
    city VARCHAR(30) NOT NULL,
    state_province VARCHAR(25),
    country_id CHAR(2) NOT NULL,
    CONSTRAINT fk_locations_country FOREIGN KEY (country_id) 
        REFERENCES hr.countries (country_id) ON UPDATE CASCADE ON DELETE CASCADE
);

-- Departments
CREATE TABLE hr.departments (
    department_id SERIAL PRIMARY KEY,
    department_name VARCHAR(30) NOT NULL,
    location_id INTEGER,
    CONSTRAINT fk_departments_location FOREIGN KEY (location_id) 
        REFERENCES hr.locations (location_id) ON UPDATE CASCADE ON DELETE CASCADE
);

-- Jobs
CREATE TABLE hr.jobs (
    job_id SERIAL PRIMARY KEY,
    job_title VARCHAR(35) NOT NULL,
    min_salary NUMERIC(8, 2),
    max_salary NUMERIC(8, 2)
);

-- Fungsi generik: auto-update kolom updated_at tiap kali row di-UPDATE.
-- Dipakai lewat trigger di tabel yang punya kolom updated_at (employees, employee_bank_accounts).
CREATE OR REPLACE FUNCTION hr.set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Employees
CREATE TABLE hr.employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(20),
    last_name VARCHAR(25) NOT NULL,
    email VARCHAR(100) NOT NULL,
    phone_number VARCHAR(20),
    hire_date DATE NOT NULL,
    job_id INTEGER NOT NULL,
    salary NUMERIC(8, 2) NOT NULL,
    manager_id INTEGER,
    department_id INTEGER,
    -- status kepegawaian, wajib dicek sebelum generate payroll_runs
    employment_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    -- 'ACTIVE' | 'ON_LEAVE' | 'SUSPENDED' | 'RESIGNED' | 'TERMINATED'
    employment_type VARCHAR(20) NOT NULL DEFAULT 'PERMANENT',
    -- 'PERMANENT' | 'CONTRACT' | 'INTERN' | 'PROBATION'
    termination_date DATE, -- tanggal resign/berhenti, untuk prorate gaji terakhir
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_employees_email UNIQUE (email),
    CONSTRAINT ck_employees_salary CHECK (salary > 0),
    CONSTRAINT ck_employees_status CHECK (
        employment_status IN (
            'ACTIVE',
            'ON_LEAVE',
            'SUSPENDED',
            'RESIGNED',
            'TERMINATED'
        )
    ),
    CONSTRAINT ck_employees_type CHECK (
        employment_type IN ('PERMANENT', 'CONTRACT', 'INTERN', 'PROBATION')
    ),
    CONSTRAINT ck_employees_termination_date CHECK (
        termination_date IS NULL
        OR termination_date >= hire_date
    ),
    -- (RESTRICT/SET NULL), manager jangan cascade-hapus bawahan
    CONSTRAINT fk_employees_job FOREIGN KEY (job_id)
        REFERENCES hr.jobs (job_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_employees_dept FOREIGN KEY (department_id)
        REFERENCES hr.departments (department_id) ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_employees_manager FOREIGN KEY (manager_id)
        REFERENCES hr.employees (employee_id) ON UPDATE CASCADE ON DELETE SET NULL
);

CREATE TRIGGER trg_employees_set_updated_at
    BEFORE UPDATE ON hr.employees
    FOR EACH ROW
    EXECUTE FUNCTION hr.set_updated_at();


CREATE INDEX idx_employees_dept_status ON hr.employees (department_id, employment_status, employee_id);


CREATE TABLE hr.employee_bank_accounts (
    bank_account_id SERIAL PRIMARY KEY,
    employee_id INTEGER NOT NULL,
    bank_name VARCHAR(50) NOT NULL,
    bank_code VARCHAR(10), 
    account_number VARCHAR(34) NOT NULL, -- 34 char cukup utk nomor rekening bank
    account_holder_name VARCHAR(100) NOT NULL,
    is_primary BOOLEAN NOT NULL DEFAULT true,
    is_verified BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_employee_bank_accounts_employee FOREIGN KEY (employee_id)
        REFERENCES hr.employees (employee_id) ON UPDATE CASCADE ON DELETE CASCADE
);


CREATE UNIQUE INDEX uq_employee_bank_accounts_one_primary
    ON hr.employee_bank_accounts (employee_id)
    WHERE is_primary = true;

CREATE TRIGGER trg_employee_bank_accounts_set_updated_at
    BEFORE UPDATE ON hr.employee_bank_accounts
    FOR EACH ROW
    EXECUTE FUNCTION hr.set_updated_at();

-- Dependents
CREATE TABLE hr.dependents (
    dependent_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    relationship VARCHAR(25) NOT NULL,
    employee_id INTEGER NOT NULL,
    CONSTRAINT fk_dependents_emp FOREIGN KEY (employee_id) 
        REFERENCES hr.employees (employee_id) ON UPDATE CASCADE ON DELETE CASCADE
);

/*Data for the table regions*/
INSERT INTO hr.regions(region_id,region_name) VALUES (1,'Europe');
INSERT INTO hr.regions(region_id,region_name) VALUES (2,'Americas');
INSERT INTO hr.regions(region_id,region_name) VALUES (3,'Asia');
INSERT INTO hr.regions(region_id,region_name) VALUES (4,'Middle East and Africa');
 
 
/*Data for the table countries */
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('AR','Argentina',2);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('AU','Australia',3);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('BE','Belgium',1);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('BR','Brazil',2);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('CA','Canada',2);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('CH','Switzerland',1);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('CN','China',3);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('DE','Germany',1);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('DK','Denmark',1);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('EG','Egypt',4);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('FR','France',1);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('HK','HongKong',3);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('IL','Israel',4);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('IN','India',3);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('IT','Italy',1);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('JP','Japan',3);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('KW','Kuwait',4);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('MX','Mexico',2);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('NG','Nigeria',4);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('NL','Netherlands',1);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('SG','Singapore',3);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('UK','United Kingdom',1);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('US','United States of America',2);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('ZM','Zambia',4);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('ZW','Zimbabwe',4);
 
/*Data for the table locations */
INSERT INTO hr.locations(location_id,street_address,postal_code,city,state_province,country_id) VALUES (1400,'2014 Jabberwocky Rd','26192','Southlake','Texas','US');
INSERT INTO hr.locations(location_id,street_address,postal_code,city,state_province,country_id) VALUES (1500,'2011 Interiors Blvd','99236','South San Francisco','California','US');
INSERT INTO hr.locations(location_id,street_address,postal_code,city,state_province,country_id) VALUES (1700,'2004 Charade Rd','98199','Seattle','Washington','US');
INSERT INTO hr.locations(location_id,street_address,postal_code,city,state_province,country_id) VALUES (1800,'147 Spadina Ave','M5V 2L7','Toronto','Ontario','CA');
INSERT INTO hr.locations(location_id,street_address,postal_code,city,state_province,country_id) VALUES (2400,'8204 Arthur St',NULL,'London',NULL,'UK');
INSERT INTO hr.locations(location_id,street_address,postal_code,city,state_province,country_id) VALUES (2500,'Magdalen Centre, The Oxford Science Park','OX9 9ZB','Oxford','Oxford','UK');
INSERT INTO hr.locations(location_id,street_address,postal_code,city,state_province,country_id) VALUES (2700,'Schwanthalerstr. 7031','80925','Munich','Bavaria','DE');
 
 
/*Data for the table jobs */
 
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (1,'Public Accountant',4200.00,9000.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (2,'Accounting Manager',8200.00,16000.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (3,'Administration Assistant',3000.00,6000.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (4,'President',20000.00,40000.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (5,'Administration Vice President',15000.00,30000.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (6,'Accountant',4200.00,9000.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (7,'Finance Manager',8200.00,16000.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (8,'Human Resources Representative',4000.00,9000.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (9,'Programmer',4000.00,10000.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (10,'Marketing Manager',9000.00,15000.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (11,'Marketing Representative',4000.00,9000.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (12,'Public Relations Representative',4500.00,10500.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (13,'Purchasing Clerk',2500.00,5500.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (14,'Purchasing Manager',8000.00,15000.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (15,'Sales Manager',10000.00,20000.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (16,'Sales Representative',6000.00,12000.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (17,'Shipping Clerk',2500.00,5500.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (18,'Stock Clerk',2000.00,5000.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (19,'Stock Manager',5500.00,8500.00);
 
 
/*Data for the table departments */
 
INSERT INTO hr.departments(department_id,department_name,location_id) VALUES (1,'Administration',1700);
INSERT INTO hr.departments(department_id,department_name,location_id) VALUES (2,'Marketing',1800);
INSERT INTO hr.departments(department_id,department_name,location_id) VALUES (3,'Purchasing',1700);
INSERT INTO hr.departments(department_id,department_name,location_id) VALUES (4,'Human Resources',2400);
INSERT INTO hr.departments(department_id,department_name,location_id) VALUES (5,'Shipping',1500);
INSERT INTO hr.departments(department_id,department_name,location_id) VALUES (6,'IT',1400);
INSERT INTO hr.departments(department_id,department_name,location_id) VALUES (7,'Public Relations',2700);
INSERT INTO hr.departments(department_id,department_name,location_id) VALUES (8,'Sales',2500);
INSERT INTO hr.departments(department_id,department_name,location_id) VALUES (9,'Executive',1700);
INSERT INTO hr.departments(department_id,department_name,location_id) VALUES (10,'Finance',1700);
INSERT INTO hr.departments(department_id,department_name,location_id) VALUES (11,'Accounting',1700);
 
 
 
/*Data for the table employees */
 
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (100,'Steven','King','steven.king@acme.us','515.123.4567',DATE '1987-06-17',4,24000.00,NULL,9);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (101,'Neena','Kochhar','neena.kochhar@acme.us','515.123.4568',DATE '1989-09-21',5,17000.00,100,9);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (102,'Lex','De Haan','lex.de haan@acme.us','515.123.4569',DATE '1993-01-13',5,17000.00,100,9);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (103,'Alexander','Hunold','alexander.hunold@acme.us','590.423.4567',DATE '1990-01-03',9,9000.00,102,6);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (104,'Bruce','Ernst','bruce.ernst@acme.us','590.423.4568',DATE '1991-05-21',9,6000.00,103,6);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (105,'David','Austin','david.austin@acme.us','590.423.4569',DATE '1997-06-25',9,4800.00,103,6);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (106,'Valli','Pataballa','valli.pataballa@acme.us','590.423.4560',DATE '1998-02-05',9,4800.00,103,6);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (107,'Diana','Lorentz','diana.lorentz@acme.us','590.423.5567',DATE '1999-02-07',9,4200.00,103,6);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (108,'Nancy','Greenberg','nancy.greenberg@acme.us','515.124.4569',DATE '1994-08-17',7,12000.00,101,10);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (109,'Daniel','Faviet','daniel.faviet@acme.us','515.124.4169',DATE '1994-08-16',6,9000.00,108,10);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (110,'John','Chen','john.chen@acme.us','515.124.4269',DATE '1997-09-28',6,8200.00,108,10);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (111,'Ismael','Sciarra','ismael.sciarra@acme.us','515.124.4369',DATE '1997-09-30',6,7700.00,108,10);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (112,'Jose Manuel','Urman','jose manuel.urman@acme.us','515.124.4469',DATE '1998-03-07',6,7800.00,108,10);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (113,'Luis','Popp','luis.popp@acme.us','515.124.4567',DATE '1999-12-07',6,6900.00,108,10);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (114,'Den','Raphaely','den.raphaely@acme.us','515.127.4561',DATE '1994-12-07',14,11000.00,100,3);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (115,'Alexander','Khoo','alexander.khoo@acme.us','515.127.4562',DATE '1995-05-18',13,3100.00,114,3);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (116,'Shelli','Baida','shelli.baida@acme.us','515.127.4563',DATE '1997-12-24',13,2900.00,114,3);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (117,'Sigal','Tobias','sigal.tobias@acme.us','515.127.4564',DATE '1997-07-24',13,2800.00,114,3);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (118,'Guy','Himuro','guy.himuro@acme.us','515.127.4565',DATE '1998-11-15',13,2600.00,114,3);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (119,'Karen','Colmenares','karen.colmenares@acme.us','515.127.4566',DATE '1999-08-10',13,2500.00,114,3);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (120,'Matthew','Weiss','matthew.weiss@acme.us','650.123.1234',DATE '1996-07-18',19,8000.00,100,5);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (121,'Adam','Fripp','adam.fripp@acme.us','650.123.2234',DATE '1997-04-10',19,8200.00,100,5);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (122,'Payam','Kaufling','payam.kaufling@acme.us','650.123.3234',DATE '1995-05-01',19,7900.00,100,5);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (123,'Shanta','Vollman','shanta.vollman@acme.us','650.123.4234',DATE '1997-10-10',19,6500.00,100,5);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (126,'Irene','Mikkilineni','irene.mikkilineni@acme.us','650.124.1224',DATE '1998-09-28',18,2700.00,120,5);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (145,'John','Russell','john.russell@acme.us',NULL,DATE '1996-10-01',15,14000.00,100,8);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (146,'Karen','Partners','karen.partners@acme.us',NULL,DATE '1997-01-05',15,13500.00,100,8);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (176,'Jonathon','Taylor','jonathon.taylor@acme.us',NULL,DATE '1998-03-24',16,8600.00,100,8);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (177,'Jack','Livingston','jack.livingston@acme.us',NULL,DATE '1998-04-23',16,8400.00,100,8);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (178,'Kimberely','Grant','kimberely.grant@acme.us',NULL,DATE '1999-05-24',16,7000.00,100,8);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (179,'Charles','Johnson','charles.johnson@acme.us',NULL,DATE '2000-01-04',16,6200.00,100,8);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (192,'Sarah','Bell','sarah.bell@acme.us','650.501.1876',DATE '1996-02-04',17,4000.00,123,5);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (193,'Britney','Everett','britney.everett@acme.us','650.501.2876',DATE '1997-03-03',17,3900.00,123,5);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (200,'Jennifer','Whalen','jennifer.whalen@acme.us','515.123.4444',DATE '1987-09-17',3,4400.00,101,1);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (201,'Michael','Hartstein','michael.hartstein@acme.us','515.123.5555',DATE '1996-02-17',10,13000.00,100,2);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (202,'Pat','Fay','pat.fay@acme.us','603.123.6666',DATE '1997-08-17',11,6000.00,201,2);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (203,'Susan','Mavris','susan.mavris@acme.us','515.123.7777',DATE '1994-06-07',8,6500.00,101,4);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (204,'Hermann','Baer','hermann.baer@acme.us','515.123.8888',DATE '1994-06-07',12,10000.00,101,7);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (205,'Shelley','Higgins','shelley.higgins@acme.us','515.123.8080',DATE '1994-06-07',2,12000.00,101,11);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (206,'William','Gietz','william.gietz@acme.us','515.123.8181',DATE '1994-06-07',1,8300.00,205,11);
 
 
/*Data for the table dependents */
 
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (1,'Penelope','Gietz','Child',206);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (2,'Nick','Higgins','Child',205);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (3,'Ed','Whalen','Child',200);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (4,'Jennifer','King','Child',100);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (5,'Johnny','Kochhar','Child',101);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (6,'Bette','De Haan','Child',102);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (7,'Grace','Faviet','Child',109);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (8,'Matthew','Chen','Child',110);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (9,'Joe','Sciarra','Child',111);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (10,'Christian','Urman','Child',112);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (11,'Zero','Popp','Child',113);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (12,'Karl','Greenberg','Child',108);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (13,'Uma','Mavris','Child',203);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (14,'Vivien','Hunold','Child',103);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (15,'Cuba','Ernst','Child',104);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (16,'Fred','Austin','Child',105);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (17,'Helen','Pataballa','Child',106);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (18,'Dan','Lorentz','Child',107);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (19,'Bob','Hartstein','Child',201);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (20,'Lucille','Fay','Child',202);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (21,'Kirsten','Baer','Child',204);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (22,'Elvis','Khoo','Child',115);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (23,'Sandra','Baida','Child',116);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (24,'Cameron','Tobias','Child',117);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (25,'Kevin','Himuro','Child',118);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (26,'Rip','Colmenares','Child',119);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (27,'Julia','Raphaely','Child',114);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (28,'Woody','Russell','Child',145);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (29,'Alec','Partners','Child',146);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (30,'Sandra','Taylor','Child',176);

ALTER TABLE hr.jobs 
ALTER COLUMN max_salary TYPE NUMERIC(15, 2);

ALTER TABLE hr.employees 
ALTER COLUMN salary TYPE NUMERIC(15, 2);

ALTER TABLE hr.employees 
ALTER COLUMN first_name TYPE varchar(25),
ALTER COLUMN email TYPE varchar(55),
ALTER COLUMN phone_number TYPE varchar(25),
ALTER COLUMN employment_status TYPE varchar(25),
ALTER COLUMN employment_type TYPE varchar(25);


ALTER TABLE hr.jobs 
ALTER COLUMN min_salary TYPE NUMERIC(15, 2),
ALTER COLUMN max_salary TYPE NUMERIC(15, 2);