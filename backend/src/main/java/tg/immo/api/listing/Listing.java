package tg.immo.api.listing;

import jakarta.persistence.*;
import lombok.*;
import tg.immo.api.auth.Owner;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@Entity @Table(name="listings") @Getter @Setter @Builder @NoArgsConstructor @AllArgsConstructor
public class Listing {
    @Id @GeneratedValue(strategy=GenerationType.UUID) private UUID id;
    @ManyToOne(fetch=FetchType.LAZY, optional=false) @JoinColumn(name="owner_id") private Owner owner;
    @Column(nullable=false, length=120) private String title;
    @Column(nullable=false, columnDefinition="text") private String description;
    @Column(nullable=false, precision=12, scale=0) private BigDecimal monthlyPrice;
    @Column(nullable=false, updatable=false) @Builder.Default private Instant publishedAt = Instant.now();
    @Column(nullable=false) @Enumerated(EnumType.STRING) @Builder.Default private ListingStatus status = ListingStatus.DISPONIBLE;
    @Column(nullable=false) @Enumerated(EnumType.STRING) private PropertyType propertyType;
    private Integer bedroomCount;
    @Column(nullable=false) private int depositMonths;
    @Column(nullable=false, precision=12, scale=0) @Builder.Default private BigDecimal visitFee = BigDecimal.ZERO;
    @Column(nullable=false, length=80) private String city;
    @Column(nullable=false, length=100) private String neighborhood;
    @Column(length=240) private String nearbyLandmark;
    @Column(precision=10, scale=7) private BigDecimal latitude;
    @Column(precision=10, scale=7) private BigDecimal longitude;
    @Column(nullable=false) @Enumerated(EnumType.STRING) private ElectricityType electricityType;
    @Column(nullable=false) @Enumerated(EnumType.STRING) private WaterType waterType;
    @Column(nullable=false) @Enumerated(EnumType.STRING) private SanitaryType sanitaryType;
    @Column(nullable=false) @Enumerated(EnumType.STRING) private KitchenType kitchenType;
    @Column(nullable=false) @Builder.Default private boolean garage = false;
    @Column(nullable=false) @Builder.Default private boolean caretaker = false;
    @Column(nullable=false) @Builder.Default private boolean airConditioning = false;
    @Column(nullable=false) @Builder.Default private boolean wifi = false;
    @Column(nullable=false) @Builder.Default private boolean tiledCourtyardOnly = false;
    @ElementCollection @CollectionTable(name="listing_photos", joinColumns=@JoinColumn(name="listing_id"))
    @OrderColumn(name="display_order") @Column(name="url", nullable=false, length=500) @Builder.Default private List<String> photos = new ArrayList<>();
    @Column(nullable=false, length=100) private String ownerName;
    @Column(nullable=false, length=20) private String callPhone;
    @Column(nullable=false, length=20) private String whatsappPhone;
    @Column(nullable=false) @Builder.Default private Instant updatedAt = Instant.now();

    @PreUpdate void touch() { updatedAt = Instant.now(); }
    public BigDecimal totalEntryAmount() { return monthlyPrice.multiply(BigDecimal.valueOf(depositMonths)).add(visitFee); }
}
