CREATE TABLE owners (
    id UUID PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE listings (
    id UUID PRIMARY KEY,
    owner_id UUID NOT NULL REFERENCES owners(id) ON DELETE CASCADE,
    title VARCHAR(120) NOT NULL,
    description TEXT NOT NULL,
    monthly_price NUMERIC(12,0) NOT NULL CHECK (monthly_price >= 1000),
    published_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    status VARCHAR(20) NOT NULL CHECK (status IN ('DISPONIBLE','LOUE','MASQUE')),
    property_type VARCHAR(30) NOT NULL CHECK (property_type IN ('CHAMBRE_SIMPLE','CHAMBRE_SALON','APPARTEMENT','MAISON_ENTIERE','VILLA')),
    deposit_months INTEGER NOT NULL CHECK (deposit_months BETWEEN 0 AND 24),
    visit_fee NUMERIC(12,0) NOT NULL DEFAULT 0 CHECK (visit_fee >= 0),
    city VARCHAR(80) NOT NULL,
    neighborhood VARCHAR(100) NOT NULL,
    nearby_landmark VARCHAR(240),
    electricity_type VARCHAR(30) NOT NULL CHECK (electricity_type IN ('CASHPOWER_PERSONNEL','DECOMPTEUR_PARTAGE','CEET_RESEAU_CLASSIQUE')),
    water_type VARCHAR(30) NOT NULL CHECK (water_type IN ('TDE_PERSONNEL','TDE_PARTAGE','FORAGE','PUITS')),
    sanitary_type VARCHAR(30) NOT NULL CHECK (sanitary_type IN ('INTERNE_PRIVE','EXTERNE_PRIVE','COMMUN_PARTAGE')),
    kitchen_type VARCHAR(30) NOT NULL CHECK (kitchen_type IN ('INTERNE','PARTAGEE','BALCON_VERANDA')),
    garage BOOLEAN NOT NULL DEFAULT FALSE,
    caretaker BOOLEAN NOT NULL DEFAULT FALSE,
    air_conditioning BOOLEAN NOT NULL DEFAULT FALSE,
    wifi BOOLEAN NOT NULL DEFAULT FALSE,
    tiled_courtyard_only BOOLEAN NOT NULL DEFAULT FALSE,
    owner_name VARCHAR(100) NOT NULL,
    call_phone VARCHAR(20) NOT NULL,
    whatsapp_phone VARCHAR(20) NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE listing_photos (
    listing_id UUID NOT NULL REFERENCES listings(id) ON DELETE CASCADE,
    display_order INTEGER NOT NULL CHECK (display_order BETWEEN 0 AND 5),
    url VARCHAR(500) NOT NULL,
    PRIMARY KEY (listing_id, display_order)
);

CREATE INDEX idx_listings_public_recent ON listings (published_at DESC) WHERE status = 'DISPONIBLE';
CREATE INDEX idx_listings_location ON listings (lower(city), lower(neighborhood));
CREATE INDEX idx_listings_price ON listings (monthly_price);
CREATE INDEX idx_listings_filters ON listings (property_type, electricity_type, sanitary_type, garage, deposit_months);
CREATE INDEX idx_listings_owner ON listings (owner_id, updated_at DESC);
