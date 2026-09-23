package tg.immo.api.listing;

import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import tg.immo.api.auth.Owner;
import tg.immo.api.auth.OwnerRepository;

import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;

import static tg.immo.api.listing.ListingDtos.*;

@Service @RequiredArgsConstructor
public class ListingService {
    private final ListingRepository listings; private final OwnerRepository owners;
    @Transactional(readOnly=true) public Page<ListingResponse> search(PropertyType type, String city, String neighborhood,
            BigDecimal maxPrice, ElectricityType electricity, SanitaryType sanitary, Boolean garage, Integer maxDeposit,
            BigDecimal latitude, BigDecimal longitude, BigDecimal radiusKm, Pageable page) {
        return listings.findAll(ListingSpecifications.publicFilter(type, city, neighborhood, maxPrice, electricity,
                sanitary, garage, maxDeposit, latitude, longitude, radiusKm), page).map(this::toResponse);
    }
    @Transactional(readOnly=true) public ListingResponse get(UUID id) {
        Listing listing = listings.findById(id).filter(l -> l.getStatus() == ListingStatus.DISPONIBLE).orElseThrow(() -> new EntityNotFoundException("Annonce introuvable"));
        return toResponse(listing);
    }
    @Transactional(readOnly=true) public Page<ListingResponse> mine(String phone, Pageable page) { return listings.findAll(ListingSpecifications.ownedBy(phone), page).map(this::toResponse); }
    @Transactional public ListingResponse create(String phone, ListingRequest r) {
        Owner owner = owners.findByPhone(phone).orElseThrow(); Listing listing = new Listing(); listing.setOwner(owner); apply(listing, r); return toResponse(listings.save(listing));
    }
    @Transactional public ListingResponse update(String phone, UUID id, ListingRequest r) { Listing listing = owned(phone, id); apply(listing, r); return toResponse(listing); }
    @Transactional public ListingResponse status(String phone, UUID id, ListingStatus status) { Listing listing = owned(phone, id); listing.setStatus(status); return toResponse(listing); }
    @Transactional public void delete(String phone, UUID id) { listings.delete(owned(phone, id)); }
    private Listing owned(String phone, UUID id) { return listings.findById(id).filter(l -> l.getOwner().getPhone().equals(phone)).orElseThrow(() -> new EntityNotFoundException("Annonce introuvable")); }
    private void apply(Listing l, ListingRequest r) {
        l.setTitle(r.title().trim()); l.setDescription(r.description().trim()); l.setMonthlyPrice(r.monthlyPrice()); l.setPropertyType(r.propertyType());
        l.setBedroomCount(r.propertyType() == PropertyType.CHAMBRE_SALON ? r.bedroomCount() : null);
        l.setDepositMonths(r.depositMonths()); l.setVisitFee(r.visitFee()); l.setCity(r.city().trim()); l.setNeighborhood(r.neighborhood().trim());
        l.setNearbyLandmark(r.nearbyLandmark()); l.setLatitude(r.latitude()); l.setLongitude(r.longitude());
        l.setElectricityType(r.electricityType()); l.setWaterType(r.waterType()); l.setSanitaryType(r.sanitaryType());
        l.setKitchenType(r.kitchenType()); l.setGarage(r.garage()); l.setCaretaker(r.caretaker()); l.setAirConditioning(r.airConditioning());
        l.setWifi(r.wifi()); l.setTiledCourtyardOnly(r.tiledCourtyardOnly()); l.setPhotos(List.copyOf(r.photos())); l.setOwnerName(r.ownerName().trim());
        l.setCallPhone(r.callPhone()); l.setWhatsappPhone(r.whatsappPhone());
    }
    ListingResponse toResponse(Listing l) { return new ListingResponse(l.getId(), l.getTitle(), l.getDescription(), l.getMonthlyPrice(), l.getPublishedAt(), l.getStatus(), l.getPropertyType(), l.getBedroomCount(), l.getDepositMonths(), l.getVisitFee(), l.totalEntryAmount(), l.getCity(), l.getNeighborhood(), l.getNearbyLandmark(), l.getLatitude(), l.getLongitude(), l.getElectricityType(), l.getWaterType(), l.getSanitaryType(), l.getKitchenType(), l.isGarage(), l.isCaretaker(), l.isAirConditioning(), l.isWifi(), l.isTiledCourtyardOnly(), List.copyOf(l.getPhotos()), l.getOwnerName(), l.getCallPhone(), l.getWhatsappPhone()); }
}
