package tg.immo.api.listing;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import tg.immo.api.auth.Owner;
import tg.immo.api.auth.OwnerRepository;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;
import static tg.immo.api.listing.ListingDtos.*;

@ExtendWith(MockitoExtension.class)
class ListingServiceTest {
    @Mock ListingRepository listings;
    @Mock OwnerRepository owners;
    @InjectMocks ListingService service;

    @Test void createsListingForAuthenticatedOwnerAndCalculatesEntryTotal() {
        Owner owner = Owner.builder().name("Ama").phone("+22890000000").passwordHash("hash").build();
        when(owners.findByPhone(owner.getPhone())).thenReturn(Optional.of(owner));
        when(listings.save(any(Listing.class))).thenAnswer(invocation -> invocation.getArgument(0));

        ListingResponse response = service.create(owner.getPhone(), request());

        assertThat(response.ownerName()).isEqualTo("Ama");
        assertThat(response.photos()).hasSize(1);
        assertThat(response.totalEntryAmount()).isEqualByComparingTo("272000");
    }

    private ListingRequest request() {
        return new ListingRequest("Chambre moderne", "Proche du goudron", new BigDecimal("45000"),
                PropertyType.CHAMBRE_SIMPLE, null, 6, new BigDecimal("2000"), "Lomé", "Adidogomé", "Pharmacie X",
                new BigDecimal("6.1725000"), new BigDecimal("1.2314000"),
                ElectricityType.CASHPOWER_PERSONNEL, WaterType.TDE_PERSONNEL, SanitaryType.INTERNE_PRIVE,
                KitchenType.INTERNE, true, false, false, false, true, List.of("https://images.test/photo.webp"),
                "Ama", "+22890000000", "+22890000000");
    }
}
