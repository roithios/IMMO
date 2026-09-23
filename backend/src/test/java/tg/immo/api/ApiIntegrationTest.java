package tg.immo.api;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import tg.immo.api.media.MediaService;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class ApiIntegrationTest {
    @Autowired MockMvc mvc;
    @Autowired ObjectMapper json;
    @MockitoBean MediaService mediaService;

    @Test void fullOwnerAndPublicListingJourneyIsConnected() throws Exception {
        mvc.perform(get("/actuator/health"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.status").value("UP"));

        mvc.perform(post("/api/owner/listings").contentType(MediaType.APPLICATION_JSON).content("{}"))
                .andExpect(status().isForbidden());

        String registerBody = """
                {"name":"Ama Mensah","phone":"+22890000001","password":"secret12"}
                """;
        String authJson = mvc.perform(post("/api/auth/register").contentType(MediaType.APPLICATION_JSON).content(registerBody))
                .andExpect(status().isCreated()).andExpect(jsonPath("$.token").isNotEmpty())
                .andReturn().getResponse().getContentAsString();
        String token = json.readTree(authJson).get("token").asText();

        when(mediaService.upload(any())).thenReturn("https://images.test/logement.webp");
        MockMultipartFile photo = new MockMultipartFile("file", "logement.webp", "image/webp", new byte[]{1, 2, 3});
        mvc.perform(multipart("/api/owner/media/images").file(photo).header("Authorization", "Bearer " + token))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.url").value("https://images.test/logement.webp"));

        String listingBody = """
                {
                  "title":"Chambre moderne à Adidogomé",
                  "description":"Chambre proche du goudron avec compteur personnel.",
                  "monthlyPrice":45000,
                  "propertyType":"CHAMBRE_SIMPLE",
                  "depositMonths":6,
                  "visitFee":2000,
                  "city":"Lomé",
                  "neighborhood":"Adidogomé",
                  "nearbyLandmark":"Derrière la pharmacie X",
                  "latitude":6.1725000,
                  "longitude":1.2314000,
                  "electricityType":"CASHPOWER_PERSONNEL",
                  "waterType":"TDE_PERSONNEL",
                  "sanitaryType":"INTERNE_PRIVE",
                  "kitchenType":"INTERNE",
                  "garage":true,
                  "caretaker":false,
                  "airConditioning":false,
                  "wifi":true,
                  "tiledCourtyardOnly":true,
                  "photos":["https://images.test/logement.webp"],
                  "ownerName":"Ama Mensah",
                  "callPhone":"+22890000001",
                  "whatsappPhone":"+22890000001"
                }
                """;
        String createdJson = mvc.perform(post("/api/owner/listings")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON).content(listingBody))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.totalEntryAmount").value(272000))
                .andExpect(jsonPath("$.latitude").value(6.1725))
                .andExpect(jsonPath("$.status").value("DISPONIBLE"))
                .andReturn().getResponse().getContentAsString();
        JsonNode created = json.readTree(createdJson);
        String id = created.get("id").asText();

        mvc.perform(get("/api/listings").param("city", "Lomé").param("maxPrice", "50000")
                        .param("electricity", "CASHPOWER_PERSONNEL").param("sanitary", "INTERNE_PRIVE")
                        .param("garage", "true").param("maxDepositMonths", "6"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.content.length()").value(1))
                .andExpect(jsonPath("$.content[0].id").value(id));

        mvc.perform(get("/api/listings").param("latitude", "6.1725").param("longitude", "1.2314")
                        .param("radiusKm", "5"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.content.length()").value(1));
        mvc.perform(get("/api/listings").param("latitude", "7.0").param("longitude", "1.0")
                        .param("radiusKm", "5"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.content.length()").value(0));

        mvc.perform(get("/api/owner/listings").header("Authorization", "Bearer " + token))
                .andExpect(status().isOk()).andExpect(jsonPath("$.content.length()").value(1));

        mvc.perform(patch("/api/owner/listings/{id}/status", id)
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON).content("{\"status\":\"LOUE\"}"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.status").value("LOUE"));

        mvc.perform(get("/api/listings/{id}", id)).andExpect(status().isNotFound());

        mvc.perform(put("/api/owner/listings/{id}", id)
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON).content(listingBody.replace("45000", "50000")))
                .andExpect(status().isOk()).andExpect(jsonPath("$.monthlyPrice").value(50000));

        mvc.perform(delete("/api/owner/listings/{id}", id).header("Authorization", "Bearer " + token))
                .andExpect(status().isNoContent());
        mvc.perform(get("/api/owner/listings").header("Authorization", "Bearer " + token))
                .andExpect(status().isOk()).andExpect(jsonPath("$.content.length()").value(0));
    }
}
