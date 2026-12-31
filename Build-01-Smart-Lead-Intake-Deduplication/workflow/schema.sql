CREATE TABLE public.leads (
    id BIGSERIAL,
    email TEXT NOT NULL,
    full_name TEXT NOT NULL,
    budget NUMERIC DEFAULT 0,
    is_qualified BOOLEAN DEFAULT FALSE,
    source TEXT DEFAULT 'website_webhook',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    last_seen_at TIMESTAMPTZ DEFAULT NOW(),
    budget_usd NUMERIC,
    status TEXT,
    PRIMARY KEY (id),
    UNIQUE (email)
);
