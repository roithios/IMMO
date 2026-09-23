package tg.immo.api.listing;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import java.util.UUID;
import static tg.immo.api.listing.ListingDtos.*;

@RestController @RequestMapping("/api/owner/listings") @RequiredArgsConstructor
public class OwnerListingController {
    private final ListingService service;
    @GetMapping public Page<ListingResponse> mine(Authentication a, Pageable p) { return service.mine(a.getName(), p); }
    @PostMapping @ResponseStatus(HttpStatus.CREATED) public ListingResponse create(Authentication a, @Valid @RequestBody ListingRequest r) { return service.create(a.getName(), r); }
    @PutMapping("/{id}") public ListingResponse update(Authentication a, @PathVariable UUID id, @Valid @RequestBody ListingRequest r) { return service.update(a.getName(), id, r); }
    @PatchMapping("/{id}/status") public ListingResponse status(Authentication a, @PathVariable UUID id, @Valid @RequestBody StatusRequest r) { return service.status(a.getName(), id, r.status()); }
    @DeleteMapping("/{id}") @ResponseStatus(HttpStatus.NO_CONTENT) public void delete(Authentication a, @PathVariable UUID id) { service.delete(a.getName(), id); }
}
