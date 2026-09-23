package tg.immo.api.listing;

import org.springframework.data.jpa.domain.Specification;
import java.math.BigDecimal;

final class ListingSpecifications {
    private ListingSpecifications() {}
    static Specification<Listing> publicFilter(PropertyType type, String city, String neighborhood, BigDecimal maxPrice,
            ElectricityType electricity, SanitaryType sanitary, Boolean garage, Integer maxDepositMonths,
            BigDecimal latitude, BigDecimal longitude, BigDecimal radiusKm) {
        return (root, query, cb) -> {
            var p = cb.conjunction();
            p = cb.and(p, cb.equal(root.get("status"), ListingStatus.DISPONIBLE));
            if (type != null) p = cb.and(p, cb.equal(root.get("propertyType"), type));
            if (city != null && !city.isBlank()) p = cb.and(p, cb.equal(cb.lower(root.get("city")), city.toLowerCase()));
            if (neighborhood != null && !neighborhood.isBlank()) p = cb.and(p, cb.like(cb.lower(root.get("neighborhood")), "%" + neighborhood.toLowerCase() + "%"));
            if (maxPrice != null) p = cb.and(p, cb.lessThanOrEqualTo(root.get("monthlyPrice"), maxPrice));
            if (electricity != null) p = cb.and(p, cb.equal(root.get("electricityType"), electricity));
            if (sanitary != null) p = cb.and(p, cb.equal(root.get("sanitaryType"), sanitary));
            if (garage != null) p = cb.and(p, cb.equal(root.get("garage"), garage));
            if (maxDepositMonths != null) p = cb.and(p, cb.lessThanOrEqualTo(root.get("depositMonths"), maxDepositMonths));
            if (latitude != null && longitude != null && radiusKm != null && radiusKm.signum() > 0) {
                // Boîte géographique couvrant le rayon demandé. Le client applique ensuite
                // la distance Haversine exacte pour exclure les angles de cette boîte.
                double lat = latitude.doubleValue();
                double radius = Math.min(radiusKm.doubleValue(), 100.0);
                double latitudeDelta = radius / 111.0;
                double longitudeDelta = radius / (111.0 * Math.max(0.1, Math.cos(Math.toRadians(lat))));
                p = cb.and(p,
                        cb.between(root.get("latitude"), BigDecimal.valueOf(lat - latitudeDelta), BigDecimal.valueOf(lat + latitudeDelta)),
                        cb.between(root.get("longitude"), BigDecimal.valueOf(longitude.doubleValue() - longitudeDelta),
                                BigDecimal.valueOf(longitude.doubleValue() + longitudeDelta)));
            }
            return p;
        };
    }
    static Specification<Listing> ownedBy(String phone) { return (r, q, cb) -> cb.equal(r.get("owner").get("phone"), phone); }
}
