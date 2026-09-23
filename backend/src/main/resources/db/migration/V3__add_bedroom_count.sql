ALTER TABLE listings ADD COLUMN bedroom_count INTEGER;

UPDATE listings
SET bedroom_count = 1
WHERE property_type = 'CHAMBRE_SALON';

ALTER TABLE listings
ADD CONSTRAINT chk_listings_bedroom_count
CHECK (
    (property_type = 'CHAMBRE_SALON' AND bedroom_count BETWEEN 1 AND 20)
    OR (property_type <> 'CHAMBRE_SALON' AND bedroom_count IS NULL)
);
