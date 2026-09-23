ALTER TABLE listings ADD COLUMN latitude NUMERIC(10,7);
ALTER TABLE listings ADD COLUMN longitude NUMERIC(10,7);

ALTER TABLE listings ADD CONSTRAINT chk_listings_latitude
    CHECK (latitude IS NULL OR latitude BETWEEN -90 AND 90);
ALTER TABLE listings ADD CONSTRAINT chk_listings_longitude
    CHECK (longitude IS NULL OR longitude BETWEEN -180 AND 180);
