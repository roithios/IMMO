package tg.immo.api.listing;

import jakarta.validation.constraints.*;
import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

public final class ListingDtos {
    private ListingDtos() {}
    public record ListingRequest(
            @NotBlank @Size(max=120) String title,
            @NotBlank @Size(max=5000) String description,
            @NotNull @DecimalMin("1000") BigDecimal monthlyPrice,
            @NotNull PropertyType propertyType,
            @Min(1) @Max(20) Integer bedroomCount,
            @Min(0) @Max(24) int depositMonths,
            @NotNull @DecimalMin("0") BigDecimal visitFee,
            @NotBlank @Size(max=80) String city,
            @NotBlank @Size(max=100) String neighborhood,
            @Size(max=240) String nearbyLandmark,
            @DecimalMin("-90.0") @DecimalMax("90.0") BigDecimal latitude,
            @DecimalMin("-180.0") @DecimalMax("180.0") BigDecimal longitude,
            @NotNull ElectricityType electricityType,
            @NotNull WaterType waterType,
            @NotNull SanitaryType sanitaryType,
            @NotNull KitchenType kitchenType,
            boolean garage, boolean caretaker, boolean airConditioning, boolean wifi, boolean tiledCourtyardOnly,
            @NotNull @Size(min=1, max=6) List<@NotBlank String> photos,
            @NotBlank @Size(max=100) String ownerName,
            @Pattern(regexp="^\\+?[0-9]{8,15}$") String callPhone,
            @Pattern(regexp="^\\+?[0-9]{8,15}$") String whatsappPhone) {
        @AssertTrue(message="Le nombre de chambres est obligatoire pour un logement Chambre-Salon")
        public boolean isBedroomCountValid() {
            return propertyType != PropertyType.CHAMBRE_SALON || bedroomCount != null;
        }
    }

    public record ListingResponse(UUID id, String title, String description, BigDecimal monthlyPrice,
            Instant publishedAt, ListingStatus status, PropertyType propertyType, Integer bedroomCount, int depositMonths,
            BigDecimal visitFee, BigDecimal totalEntryAmount, String city, String neighborhood,
            String nearbyLandmark, BigDecimal latitude, BigDecimal longitude,
            ElectricityType electricityType, WaterType waterType,
            SanitaryType sanitaryType, KitchenType kitchenType, boolean garage, boolean caretaker,
            boolean airConditioning, boolean wifi, boolean tiledCourtyardOnly, List<String> photos,
            String ownerName, String callPhone, String whatsappPhone) { }

    public record StatusRequest(@NotNull ListingStatus status) { }
}
