package tg.immo.api.listing;

import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.web.PageableDefault;
import org.springframework.web.bind.annotation.*;
import java.math.BigDecimal;
import java.util.UUID;
import static tg.immo.api.listing.ListingDtos.*;

@RestController @RequestMapping("/api/listings") @RequiredArgsConstructor
public class PublicListingController {
    private final ListingService service;
    @GetMapping public Page<ListingResponse> search(@RequestParam(required=false) PropertyType type,
            @RequestParam(required=false) String city, @RequestParam(required=false) String neighborhood,
            @RequestParam(required=false) BigDecimal maxPrice, @RequestParam(required=false) ElectricityType electricity,
            @RequestParam(required=false) SanitaryType sanitary, @RequestParam(required=false) Boolean garage,
            @RequestParam(required=false) Integer maxDepositMonths,
            @RequestParam(required=false) BigDecimal latitude, @RequestParam(required=false) BigDecimal longitude,
            @RequestParam(required=false) BigDecimal radiusKm,
            @PageableDefault(size=20, sort="publishedAt", direction=Sort.Direction.DESC) Pageable page) {
        return service.search(type, city, neighborhood, maxPrice, electricity, sanitary, garage,
                maxDepositMonths, latitude, longitude, radiusKm, page);
    }
    @GetMapping("/{id}") public ListingResponse get(@PathVariable UUID id) { return service.get(id); }
}
