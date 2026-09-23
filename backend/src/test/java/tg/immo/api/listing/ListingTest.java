package tg.immo.api.listing;

import org.junit.jupiter.api.Test;
import java.math.BigDecimal;
import static org.assertj.core.api.Assertions.assertThat;

class ListingTest {
    @Test void calculatesTotalEntryAmount() {
        Listing listing = new Listing();
        listing.setMonthlyPrice(new BigDecimal("45000"));
        listing.setDepositMonths(6);
        listing.setVisitFee(new BigDecimal("2000"));
        assertThat(listing.totalEntryAmount()).isEqualByComparingTo("272000");
    }
}
